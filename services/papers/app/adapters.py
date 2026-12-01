"""Per-source adapters and the generic fallback (r22).

An adapter decides, for one official site, which pages to follow and which PDF links look like question papers or
answer keys. The generic adapter works for any site: it follows links whose address or text mentions papers, keys or
previous years, and keeps PDFs whose name or row says paper, key or marking scheme. A specific adapter only overrides
what a site does differently. Every PDF link becomes a Candidate with a confidence score from simple signals (paper or
key words, a year, a known exam, a language); a candidate below MIN_CONFIDENCE is logged and not downloaded.

Adapters with their own behaviour: tnpsc (keeps every PDF of the previous-questions and answer-key pages, skips
departmental material), ssc, ibps (exam read from the row), cbse-academic (previous papers and marking schemes by subject).
Every other registry source uses the generic adapter; see the table in README.md.
"""

from __future__ import annotations

import re
from collections.abc import Callable
from dataclasses import dataclass
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

from .crawler import SKIP_PATHS, PaperLink, PoliteSession, _clean, _row_text, describe
from .registry import Source

MIN_CONFIDENCE = 0.5
PAPER_WORDS = re.compile(r"question|paper|answer|key|\bqp\b|marking|scheme|previous|pyq|sample|solution|memorandum", re.I)
PAGE_WORDS = re.compile(r"question|answer|key|qpaper|previous|paper|archive|marking|scheme|download", re.I)
KEY_OR_PAPER = re.compile(r"question|paper|answer|key|\bqp\b|marking|scheme|memorandum", re.I)


@dataclass
class Candidate:
    url: str
    page: str
    text: str
    source: str
    exam: str
    kind: str
    year: int | None
    language: str | None
    title: str
    confidence: float

    def as_row(self) -> dict:
        return {"url": self.url, "source": self.source, "page": self.page, "text": self.text[:400], "title": self.title,
                "exam": self.exam, "kind": self.kind, "year": self.year, "language": self.language, "confidence": self.confidence}


class GenericAdapter:
    name = "generic"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        if SKIP_PATHS.search(path):
            return False
        return bool(KEY_OR_PAPER.search(f"{path} {label}"))

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        is_page = path.endswith((".html", ".htm", ".aspx", ".php", ".jsp")) or "." not in path.rsplit("/", 1)[-1]
        return is_page and bool(PAGE_WORDS.search(f"{path} {label}"))

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        d = describe(link)
        text = f"{link.url} {link.text}"
        score = 0.2  # an official host served a PDF
        if PAPER_WORDS.search(text):
            score += 0.3
        if d["year"]:
            score += 0.2
        if not d["exam"].endswith("-other"):
            score += 0.2
        if d["language"]:
            score += 0.1
        return Candidate(link.url, link.page, link.text, src.name, d["exam"], d["kind"], d["year"], d["language"], d["title"], round(min(score, 1.0), 2))


class TnpscAdapter(GenericAdapter):
    name = "tnpsc"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return not SKIP_PATHS.search(path)  # the listing pages are the previous-paper and answer-key pages

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        c.confidence = max(c.confidence, 0.6)
        return c


class CbseAdapter(GenericAdapter):
    name = "cbse-academic"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return bool(re.search(r"question|paper|marking|scheme|sqp|\bmsc?\b|sample|previous", f"{path} {label}", re.I)) and not SKIP_PATHS.search(path)


ADAPTERS: dict[str, GenericAdapter] = {
    "generic": GenericAdapter(),
    "tnpsc": TnpscAdapter(),
    "ssc": GenericAdapter(),
    "ibps": GenericAdapter(),
    "cbse-academic": CbseAdapter(),
}


def adapter_for(src: Source) -> GenericAdapter:
    return ADAPTERS.get(src.name) or ADAPTERS.get(src.adapter) or ADAPTERS["generic"]


def extract_links(html: str, page: str, src: Source, adapter: GenericAdapter) -> tuple[list[PaperLink], list[str]]:
    """(PDF links worth keeping, pages worth following) from one HTML page of an official site."""
    soup = BeautifulSoup(html, "html.parser")
    pdfs: list[PaperLink] = []
    pages: list[str] = []
    for a in soup.find_all("a", href=True):
        href = urljoin(page, a["href"].strip()).split("#")[0]
        if urlparse(href).netloc.lower() not in src.hosts:
            continue
        path = urlparse(href).path.lower()
        label = _clean(a.get_text(" ")).lower()
        if path.endswith(".pdf"):
            if adapter.accept_pdf(src, path, label):
                pdfs.append(PaperLink(url=href, page=page, text=_row_text(a), source=src.name))
        elif adapter.follow_page(src, path, label):
            pages.append(href)
    return pdfs, pages


@dataclass
class Discovery:
    candidates: list[Candidate]
    pages: int
    status: str  # ok | skipped_by_robots | failed
    queue: list[str]  # pages still to read: pass back in to continue
    seen: list[str]


def discover_source(
    session: PoliteSession,
    src: Source,
    log: Callable[[str], None],
    event: Callable[[str, str | None, str | None], None] | None = None,
    max_pages: int | None = None,
    queue: list[str] | None = None,
    seen: list[str] | None = None,
) -> Discovery:
    """Walk one source breadth-first from its seeds, at most `max_pages` pages per call.

    Pass the returned `queue` and `seen` back in to continue where the last call stopped (the crawl job does this so no
    single job runs long). Status is ok, skipped_by_robots (robots.txt refused us or the site blocks bots) or failed
    (nothing could be read).
    """
    adapter = adapter_for(src)
    budget = max_pages if max_pages else src.max_pages
    todo = list(queue) if queue else list(src.seeds)
    visited: set[str] = set(seen or [])
    found: dict[str, Candidate] = {}
    reached = False
    read = 0

    def note(kind: str, url: str | None, detail: str | None = None) -> None:
        if event:
            event(kind, url, detail)

    if not any(session.allowed(s) for s in src.seeds):
        log(f"{src.name}: robots.txt refuses us or the site blocks automated access; skipped")
        for s in src.seeds:
            note("robots_skip", s, ",".join(f"{h}={v}" for h, v in session.robots_status.items()))
        return Discovery([], 0, "skipped_by_robots", [], list(visited))
    while todo and read < budget:
        page = todo.pop(0)
        if page in visited or not session.allowed(page):
            continue
        visited.add(page)
        read += 1
        try:
            r = session.get(page)
        except requests.RequestException as e:
            log(f"page failed: {page} ({e.__class__.__name__})")
            note("fetch_failed", page, e.__class__.__name__)
            continue
        if not r.ok:
            note("fetch_failed", page, f"HTTP {r.status_code}")
            continue
        reached = True
        if "html" not in r.headers.get("content-type", "html"):
            continue
        pdfs, pages = extract_links(r.text, page, src, adapter)
        for link in pdfs:
            if link.url not in found:
                c = adapter.classify(src, link)
                if c.confidence >= MIN_CONFIDENCE:
                    found[link.url] = c
                else:
                    note("low_confidence", link.url, f"{c.confidence}")
        todo.extend(p for p in pages if p not in visited and p not in todo)
    for host, status in session.robots_status.items():
        if host in src.hosts and not status.startswith(("allowed", "no_robots")):
            note("blocked_host", host, status)
    for url in session.robots_skipped:
        if urlparse(url).netloc.lower() in src.hosts:
            note("robots_skip", url, None)
    session.robots_skipped.clear()
    return Discovery(list(found.values()), read, "ok" if reached or queue else "failed", todo, sorted(visited))
