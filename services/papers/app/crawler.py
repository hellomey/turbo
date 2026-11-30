"""Fetch official question papers and answer keys from exam bodies' own websites (BOLT-0136, plan v2 Phase 3).

Rules (CLAUDE.md section 6): official sites only, robots.txt respected, one request per second or slower, a crawler
name that says who we are. Third-party mirrors (coaching sites, Google Drive copies) are never fetched. A site that
refuses automated access (403 on robots.txt, as UPSC and NTA's JEE/NEET sites do) is skipped and logged; Ops adds
those papers by hand.
"""

from __future__ import annotations

import hashlib
import re
import time
import urllib.robotparser
from dataclasses import dataclass, field
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

USER_AGENT = "HeyMeyPapersBot/1.1 (+https://heymey.app/bot; official exam papers only)"


@dataclass(frozen=True)
class Source:
    """One exam body's official website. `exam` names the exam when the site serves one exam only."""

    name: str
    hosts: frozenset
    seeds: tuple
    exam: str | None = None
    max_pages: int = 60


SOURCES = (
    Source(
        "tnpsc",
        frozenset({"tnpsc.gov.in", "www.tnpsc.gov.in"}),
        ("https://www.tnpsc.gov.in/English/previous-questions.html", "https://www.tnpsc.gov.in/english/answerkeys.aspx"),
        max_pages=200,
    ),
    Source("ssc", frozenset({"ssc.gov.in", "www.ssc.gov.in"}), ("https://ssc.gov.in/",)),
    Source("ibps", frozenset({"ibps.in", "www.ibps.in"}), ("https://www.ibps.in/",)),
    Source("ctet", frozenset({"ctet.nic.in"}), ("https://ctet.nic.in/",), exam="ctet"),
    Source("ugcnet", frozenset({"ugcnet.nta.ac.in"}), ("https://ugcnet.nta.ac.in/",), exam="ugc-net"),
    Source("cuet", frozenset({"cuet.nta.nic.in"}), ("https://cuet.nta.nic.in/",), exam="cuet-ug"),
    Source("icai", frozenset({"www.icai.org", "icai.org"}), ("https://www.icai.org/",), exam="ca"),
)
ALLOWED_HOSTS = set().union(*(src.hosts for src in SOURCES))
SEED_PAGES = list(SOURCES[0].seeds)
MAX_PAGES = 200


def source_of(url: str) -> Source | None:
    """The official source whose website serves `url`, or None for any other host."""
    host = urlparse(url).netloc.lower()
    return next((src for src in SOURCES if host in src.hosts), None)

# Site-wide menu PDFs (rules, forms, departmental tests for serving staff) are not exam papers for aspirants.
SKIP_PATHS = re.compile(
    r"/static_pdf/(document|departmental|halfyearly|governmentusers|mvi_[^/]*|dptpreviousyearquestion)/|/deptl/",
    re.I,
)
MAX_PDF_BYTES = 60 * 1024 * 1024
MIN_GAP_SECONDS = 1.2


@dataclass
class PaperLink:
    url: str
    page: str
    text: str
    source: str = "tnpsc"


@dataclass
class Paper:
    exam_code: str
    title: str
    year: int | None
    kind: str
    language: str | None
    source_url: str
    source_page: str
    data: bytes = field(repr=False)
    sha256: str = ""


class PoliteSession:
    """requests.Session that obeys robots.txt and waits between requests."""

    def __init__(self) -> None:
        self.s = requests.Session()
        self.s.headers["User-Agent"] = USER_AGENT
        self._last = 0.0
        self._robots: dict[str, urllib.robotparser.RobotFileParser] = {}

    def allowed(self, url: str) -> bool:
        host = urlparse(url).netloc.lower()
        if host not in ALLOWED_HOSTS:
            return False
        rp = self._robots.get(host)
        if rp is None:
            rp = urllib.robotparser.RobotFileParser()
            try:
                self._wait()
                r = self.s.get(f"https://{host}/robots.txt", timeout=20)
                # No robots.txt (404) means no restrictions; any other failure means we stay out to be safe.
                if r.status_code == 404:
                    rp.parse([])
                elif r.ok:
                    rp.parse(r.text.splitlines())
                else:
                    rp.parse(["User-agent: *", "Disallow: /"])
            except requests.RequestException:
                rp.parse(["User-agent: *", "Disallow: /"])
            self._robots[host] = rp
        return rp.can_fetch(USER_AGENT, url)

    def _wait(self) -> None:
        gap = time.monotonic() - self._last
        if gap < MIN_GAP_SECONDS:
            time.sleep(MIN_GAP_SECONDS - gap)
        self._last = time.monotonic()

    def get(self, url: str, **kw) -> requests.Response:
        self._wait()
        return self.s.get(url, timeout=kw.pop("timeout", 60), **kw)


def _clean(text: str) -> str:
    return re.sub(r"\s+", " ", text or "").strip()


def guess_exam(text: str, source: str = "tnpsc") -> str:
    t = re.sub(r"[_]+", " ", text.lower())
    if source == "ssc":
        for key, code in (("cgl", "ssc-cgl"), ("chsl", "ssc-chsl"), ("mts", "ssc-mts"), (r"\bgd\b|constable", "ssc-gd")):
            if re.search(key, t):
                return code
        return "ssc-other"
    if source == "ibps":
        if re.search(r"\bpo\b|probationary", t):
            return "ibps-po"
        if re.search(r"clerk", t):
            return "ibps-clerk"
        return "ibps-other"
    fixed = next((src.exam for src in SOURCES if src.name == source), None)
    if fixed:
        return fixed
    t = re.sub(r"\bgr\b", "group", t)
    if re.search(r"group[\s-]*(iv|4)\b|ccse[\s-]*(iv|4)|\bvao\b", t):
        return "tnpsc-group-4"
    if re.search(r"group[\s-]*(ii|2)\s*a\b|group[\s-]*iia\b|group[\s-]*2a\b", t):
        return "tnpsc-group-2a"
    if re.search(r"group[\s-]*(ii|2)\b|ccse[\s-]*(ii|2)\b", t):
        return "tnpsc-group-2"
    if re.search(r"group[\s-]*(i|1)\b", t):
        return "tnpsc-group-1"
    return "tnpsc-other"


def guess_year(text: str, filename: str = "") -> int | None:
    """The year in the file name (e.g. 07_2025_CCSE_IV) wins; otherwise the first year in the listing row."""
    named = re.findall(r"(?<!\d)(19[89]\d|20[0-4]\d)(?!\d)", filename.replace("_", " "))
    if named:
        return int(named[0])
    # Rows list notification, exam, key and result dates; the earliest is the exam's own year.
    years = [int(y) for y in re.findall(r"(?<!\d)(19[89]\d|20[0-4]\d)(?!\d)", text)]
    return min(years) if years else None


def guess_kind(text: str, page: str = "", filename: str = "") -> str:
    """File name first (FINAL_KEY, FAK, KEY, QP), then the listing row, then which official page listed it."""
    name = filename.lower().replace("_", " ").replace("-", " ")
    row = text.lower().replace("_", " ")
    if re.search(r"\bfak\b|final.*(key|answer)", name) or re.search(r"final\s+answer\s+key", row):
        return "final_key"
    if re.search(r"\bkey\b|answer", name):
        return "answer_key"
    if re.search(r"\bqp\b|question", name):
        return "question_paper"
    if re.search(r"final\s+(answer\s+)?key", row):
        return "final_key"
    if re.search(r"(tentative|answer)\s+key", row):
        return "answer_key"
    p = page.lower()
    if "withoutkey" in p or "question" in p:
        return "question_paper"
    if "answerkey" in p or "tentative" in p:
        return "answer_key"
    return "question_paper"


def is_group_exam(exam_code: str) -> bool:
    """An exam learners can pick. Departmental and unrecognised papers ("...-other") are skipped by default."""
    return not exam_code.endswith("-other")


def guess_language(text: str) -> str | None:
    t = text.lower()
    if "tamil" in t and "english" in t:
        return "both"
    if "tamil" in t:
        return "ta"
    if "english" in t:
        return "en"
    return None


def _row_text(a) -> str:
    """The link text plus its table row or list item, which usually names the exam and the date."""
    parts = [a.get_text(" ")]
    row = a.find_parent("tr") or a.find_parent(["li", "p"])
    if row is not None:
        parts.append(row.get_text(" "))
    return _clean(" ".join(parts))[:400]


def _discover_source(session: PoliteSession, src: Source, log, links: dict) -> int:
    queue = list(src.seeds)
    seen: set[str] = set()
    if not session.allowed(src.seeds[0]):
        log(f"{src.name}: robots.txt refuses us or the site blocks automated access; skipped")
        return 0
    while queue and len(seen) < src.max_pages:
        page = queue.pop(0)
        if page in seen or not session.allowed(page):
            continue
        seen.add(page)
        try:
            r = session.get(page)
        except requests.RequestException as e:
            log(f"page failed: {page} ({e.__class__.__name__})")
            continue
        if not r.ok or "html" not in r.headers.get("content-type", "html"):
            continue
        soup = BeautifulSoup(r.text, "html.parser")
        for a in soup.find_all("a", href=True):
            href = urljoin(page, a["href"].strip())
            if urlparse(href).netloc.lower() not in src.hosts:
                continue
            path = urlparse(href).path.lower()
            label = _clean(a.get_text(" ")).lower()
            if path.endswith(".pdf"):
                if SKIP_PATHS.search(path):
                    continue
                # Other sites list many PDFs (notices, forms); keep only papers and keys.
                if src.name != "tnpsc" and not re.search(r"question|paper|answer|key|qp", f"{path} {label}"):
                    continue
                if href not in links:
                    links[href] = PaperLink(url=href, page=page, text=_row_text(a), source=src.name)
            elif re.search(r"(question|answer|key|qpaper|previous|paper)", f"{path} {label}") and (
                path.endswith((".html", ".htm", ".aspx", ".php")) or "." not in path.rsplit("/", 1)[-1]
            ):
                if href not in seen and href not in queue:
                    queue.append(href)
    return len(seen)


def discover(session: PoliteSession, log, sources: tuple = SOURCES) -> list[PaperLink]:
    """Every official source in turn, each with its own page budget. Returns PDF links of papers and keys."""
    links: dict[str, PaperLink] = {}
    for src in sources:
        pages = _discover_source(session, src, log, links)
        log(f"{src.name}: pages read {pages}, PDF links so far {len(links)}")
    return list(links.values())


def download(session: PoliteSession, link: PaperLink) -> Paper | None:
    if not session.allowed(link.url):
        return None
    r = session.get(link.url, stream=True, timeout=120)
    if not r.ok:
        return None
    data = bytearray()
    for chunk in r.iter_content(64 * 1024):
        data.extend(chunk)
        if len(data) > MAX_PDF_BYTES:
            return None
    raw = bytes(data)
    if not raw.startswith(b"%PDF"):
        return None
    d = describe(link)
    return Paper(
        exam_code=d['exam'],
        title=d['title'],
        year=d['year'],
        kind=d['kind'],
        language=d['language'],
        source_url=link.url,
        source_page=link.page,
        data=raw,
        sha256=hashlib.sha256(raw).hexdigest(),
    )


def _filename(url: str) -> str:
    return _clean(urlparse(url).path.rsplit("/", 1)[-1].rsplit(".", 1)[0])


def describe(link: PaperLink) -> dict:
    """Exam, kind, year, language and a readable title, from the listing row and the file name only."""
    name = _filename(link.url)
    row = re.sub(r"\b(view|click here|download)\b", " ", link.text, flags=re.I)
    row = _clean(row)
    context = f"{row} {name}"
    # Title: the exam name from the row, without dates, serial numbers or time slots.
    words = re.sub(r"\b\d{1,2}[./-]\d{1,2}[./-]\d{2,4}\b|\b(FN|AN)\b|^\s*\d+\s+|\s\d+\s", " ", row)
    words = _clean(re.sub(r"[,&/]\s*(?=[,&/]|$)", " ", words)).strip(" ,&/-")
    title = words if 8 <= len(words) <= 200 else name.replace("_", " ")
    return {
        "exam": guess_exam(context, link.source),
        "kind": guess_kind(row, link.page, name),
        "year": guess_year(row, name),
        "language": guess_language(context),
        "title": (title or "TNPSC paper")[:200],
    }


PRIORITY = {"tnpsc-group-4": 0, "tnpsc-group-2": 1, "tnpsc-group-2a": 1, "ssc-cgl": 1, "ibps-po": 1, "tnpsc-group-1": 2, "tnpsc-other": 3}


def prioritise(links: list[PaperLink], include_other: bool = False) -> list[PaperLink]:
    """Group 4 first, then Group 2/2A, then Group 1; question papers and final keys before tentative keys.
    Other exams (technical, departmental) only when include_other is set."""
    def key(l: PaperLink):
        d = describe(l)
        return (PRIORITY.get(d["exam"], 2), {"question_paper": 0, "final_key": 1}.get(d["kind"], 2))
    chosen = [l for l in links if include_other or is_group_exam(describe(l)["exam"])]
    return sorted(chosen, key=key)
