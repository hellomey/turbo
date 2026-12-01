"""OCR for scanned papers (r22). Tesseract only: open source and light enough for a small Render instance.

A scanned PDF has no text layer, so each page is rendered to an image (one page at a time, so memory stays flat) and read
with Tesseract. Languages come from PAPERS_OCR_LANGS (default English, Tamil and Hindi; the matching `tesseract-ocr-*`
language packs must be installed, see the Dockerfile). If Tesseract is not installed, scanned papers are reported as
"ocr_unavailable" and left for Ops; nothing crashes. PaddleOCR and EasyOCR were considered and left out: both need
hundreds of MB of models and PyTorch or Paddle, which does not fit a 512 MB instance.
"""

from __future__ import annotations

import os
import shutil
from dataclasses import dataclass
from typing import Any

import pypdfium2 as pdfium

from .layout import words_to_lines

DEFAULT_LANGS = "eng+tam+hin"
MIN_CHARS_PER_PAGE = 15


def configured_langs() -> str:
    return os.environ.get("PAPERS_OCR_LANGS", DEFAULT_LANGS)


def dpi() -> int:
    return max(100, min(400, int(os.environ.get("PAPERS_OCR_DPI", "200"))))


def available() -> bool:
    if shutil.which("tesseract") is None:
        return False
    try:
        import pytesseract  # noqa: F401
    except ImportError:
        return False
    return True


def usable_langs(requested: str | None = None) -> str:
    """The requested languages that are really installed, as a Tesseract `a+b` string. Falls back to English."""
    import pytesseract

    want = [x for x in (requested or configured_langs()).split("+") if x]
    have = set(pytesseract.get_languages(config=""))
    use = [x for x in want if x in have]
    return "+".join(use) if use else "eng"


def page_count(pdf_bytes: bytes) -> int:
    doc = pdfium.PdfDocument(pdf_bytes)
    try:
        return len(doc)
    finally:
        doc.close()


def has_text_layer(pdf_bytes: bytes, sample: int = 6) -> bool:
    """True when most sampled pages carry real text. Evenly spaced pages are sampled so a cover page does not decide."""
    doc = pdfium.PdfDocument(pdf_bytes)
    try:
        n = len(doc)
        if n == 0:
            return False
        step = max(1, n // sample)
        idx = list(range(0, n, step))[:sample]
        good = 0
        for i in idx:
            page = doc[i]
            tp = page.get_textpage()
            text = tp.get_text_range() or ""
            tp.close()
            page.close()
            if sum(ch.isalnum() for ch in text) >= MIN_CHARS_PER_PAGE:
                good += 1
        return good * 2 >= len(idx)
    finally:
        doc.close()


@dataclass
class OcrPage:
    page: int
    lines: list[dict]
    mean_conf: float


def ocr_pages(pdf_bytes: bytes, pages: list[int], langs: str | None = None) -> list[OcrPage]:
    """OCR the given 0-based pages. Lines use PDF points, same shape as the text-layer lines."""
    import pytesseract

    lang = usable_langs(langs)
    scale = dpi() / 72.0
    doc = pdfium.PdfDocument(pdf_bytes)
    out: list[OcrPage] = []
    try:
        for pno in pages:
            page = doc[pno]
            width_pt, height_pt = page.get_size()
            img = page.render(scale=scale).to_pil().convert("L")
            page.close()
            data = pytesseract.image_to_data(img, lang=lang, config="--psm 3", output_type=pytesseract.Output.DICT)
            img.close()
            words: list[Any] = []
            for i, text in enumerate(data["text"]):
                conf = float(data["conf"][i])
                if not text.strip() or conf < 0:
                    continue
                x, y, w, h = (data[k][i] for k in ("left", "top", "width", "height"))
                words.append(
                    {"text": text, "x0": x / scale, "x1": (x + w) / scale, "top": y / scale, "bottom": (y + h) / scale, "conf": conf}
                )
            lines = words_to_lines(words, width_pt, height_pt, pno)
            mean = sum(w["conf"] for w in words) / len(words) if words else 0.0
            out.append(OcrPage(pno, lines, mean))
    finally:
        doc.close()
    return out


def pages_with_text(pdf_bytes: bytes, indices: list[int]) -> set[int]:
    """Which of the given 0-based pages already carry a text layer (they need no OCR)."""
    doc = pdfium.PdfDocument(pdf_bytes)
    have: set[int] = set()
    try:
        for i in indices:
            page = doc[i]
            tp = page.get_textpage()
            if sum(ch.isalnum() for ch in (tp.get_text_range() or "")) >= MIN_CHARS_PER_PAGE:
                have.add(i)
            tp.close()
            page.close()
    finally:
        doc.close()
    return have
