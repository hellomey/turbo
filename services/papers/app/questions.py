"""Question extraction from official papers (r21 bolt D).

Input is an official PDF the crawler already downloaded from an exam body's own site. Output is DRAFT questions: the
question number, the stem, options A to D, the answer from the matching official key when there is one, and a cropped
picture when the question has a figure. Nothing here is shown to learners: every draft waits in Desk until a person
approves it. Text is read with pdfplumber and pages are rendered with pypdfium2 (both permissive licences).
Scanned papers have no text layer; they yield nothing and Ops adds those questions by hand.
"""

from __future__ import annotations

import io
import re
from dataclasses import dataclass, field

import pdfplumber
import pypdfium2 as pdfium

MAX_IMAGE_WIDTH = 1000
WEBP_QUALITY = 70
RENDER_SCALE = 2.0
# A question number sits at the left margin as "12." or "12)"; options as "(A)", "A.", "A)".
_Q_START = re.compile(r"^\s*(?:Q\.?\s*)?(\d{1,3})\s*[.)]\s+(\S.*)$")
_OPT_START = re.compile(r"^\s*\(?([A-Da-d])[.)]\s*(.*)$")


@dataclass
class ParsedQuestion:
    number: int
    stem: str
    options: dict[str, str]
    page: int
    top: float
    bottom: float
    page_height: float
    has_figure: bool = False
    figure_webp: bytes | None = field(default=None, repr=False)
    answer: str | None = None

    @property
    def valid(self) -> bool:
        return len(self.stem) >= 8 and len(self.options) >= 2


def _lines(pdf) -> list[dict]:
    out: list[dict] = []
    for pno, page in enumerate(pdf.pages):
        for ln in page.extract_text_lines(layout=False, strip=True):
            out.append({"text": ln["text"], "top": ln["top"], "bottom": ln["bottom"], "page": pno, "h": float(page.height)})
    return out


def parse_lines(lines: list[dict]) -> list[ParsedQuestion]:
    """Group text lines into questions. Question numbers must rise from 1, which drops stray numbers like years."""
    qs: list[ParsedQuestion] = []
    cur: ParsedQuestion | None = None
    opt: str | None = None
    for ln in lines:
        text = ln["text"]
        m = _Q_START.match(text)
        expected = (qs[-1].number + 1) if qs else 1
        if m and int(m.group(1)) == expected:
            cur = ParsedQuestion(int(m.group(1)), m.group(2).strip(), {}, ln["page"], ln["top"], ln["bottom"], ln["h"])
            qs.append(cur)
            opt = None
            continue
        if cur is None:
            continue
        om = _OPT_START.match(text)
        if om and om.group(1).upper() not in cur.options:
            opt = om.group(1).upper()
            cur.options[opt] = om.group(2).strip()
        elif opt:
            cur.options[opt] = f"{cur.options[opt]} {text.strip()}".strip()
        else:
            cur.stem = f"{cur.stem} {text.strip()}".strip()
        if ln["page"] == cur.page:
            cur.bottom = max(cur.bottom, ln["bottom"])
    return [q for q in qs if q.valid]


_KEY_PAIR = re.compile(r"(?<![\w])(\d{1,3})\s*[.:\-)]?\s*\(?([A-Da-d])\)?(?![A-Za-z0-9])")


def parse_key(text: str) -> dict[int, str]:
    """{question number: letter} from an official answer key's text. First entry for a number wins."""
    out: dict[int, str] = {}
    for n, letter in _KEY_PAIR.findall(text):
        out.setdefault(int(n), letter.upper())
    return out


def key_text(pdf_bytes: bytes) -> str:
    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        return "\n".join((p.extract_text() or "") for p in pdf.pages)


def _to_webp(img) -> bytes:
    if img.width > MAX_IMAGE_WIDTH:
        img = img.resize((MAX_IMAGE_WIDTH, round(img.height * MAX_IMAGE_WIDTH / img.width)))
    buf = io.BytesIO()
    img.convert("RGB").save(buf, "WEBP", quality=WEBP_QUALITY)
    return buf.getvalue()


def extract(pdf_bytes: bytes, key: dict[int, str] | None = None, max_questions: int = 300) -> list[ParsedQuestion]:
    """Draft questions from a question paper. Figures are cropped to WebP (about 70 quality, at most 1000 px wide)."""
    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        qs = parse_lines(_lines(pdf))[:max_questions]
        images = {
            i: [im for im in p.images if im["bottom"] - im["top"] > 20 and im["x1"] - im["x0"] > 20]
            for i, p in enumerate(pdf.pages)
        }
    if not qs:
        return []
    render = pdfium.PdfDocument(pdf_bytes)
    try:
        for i, q in enumerate(qs):
            nxt = next((n for n in qs[i + 1 :] if n.page == q.page), None)
            region_end = nxt.top if nxt else q.page_height
            figs = [im for im in images.get(q.page, []) if q.top - 2 <= im["top"] < region_end]
            if key and q.number in key and key[q.number] in q.options:
                q.answer = key[q.number]
            if not figs:
                continue
            q.has_figure = True
            top = max(0.0, min(q.top, *(im["top"] for im in figs)) - 4)
            bottom = min(q.page_height, max(q.bottom, *(im["bottom"] for im in figs)) + 4)
            page_img = render[q.page].render(scale=RENDER_SCALE).to_pil()
            box = (0, int(top * RENDER_SCALE), page_img.width, int(bottom * RENDER_SCALE))
            q.figure_webp = _to_webp(page_img.crop(box))
    finally:
        render.close()
    return qs
