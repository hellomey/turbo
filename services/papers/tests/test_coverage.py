"""Every exam in the track catalogue has an official source, or a written reason why it cannot."""

from __future__ import annotations

import re
from pathlib import Path

from app.coverage import COVERAGE, NOT_IN_CATALOGUE, PRIORITY, sources_for, table
from app.registry import SEED

TRACKS = Path(__file__).resolve().parents[3] / "packages" / "db" / "prisma" / "seed" / "tracks.ts"


def catalogue_codes() -> set[str]:
    text = TRACKS.read_text(encoding="utf8")
    codes = set(re.findall(r'\bcode: "([a-z0-9-]+)"', text))
    codes |= set(re.findall(r'^\s*"([a-z0-9-]+)": \{ category:', text, re.M))  # EXISTING (TNPSC, SSC) tracks
    return codes


def test_every_catalogue_exam_is_covered_or_explained():
    codes = catalogue_codes()
    assert len(codes) > 40 and "tnpsc-group-4" in codes and "ca-final" in codes
    missing = sorted(codes - set(COVERAGE))
    assert missing == [], f"add these exams to app/coverage.py: {missing}"
    stale = sorted(set(COVERAGE) - codes)
    assert stale == [], f"not in the track seed any more: {stale}"


def test_sources_exist_and_reasons_are_written():
    names = {s.name for s in SEED}
    enabled = {s.name for s in SEED if s.enabled}
    for code, c in {**COVERAGE, **NOT_IN_CATALOGUE}.items():
        assert c.status in {"specific", "generic", "off", "none"}, code
        assert set(c.sources) <= names, (code, set(c.sources) - names)
        if c.status == "none":
            assert not c.sources and len(c.note) > 20, code
        if c.status in {"specific", "generic"}:
            assert c.sources and set(c.sources) <= enabled, code
        if c.status == "off":
            assert not set(c.sources) & enabled and c.note, code


def test_priority_exams_have_specific_adapters():
    for code in PRIORITY:
        c = COVERAGE.get(code) or NOT_IN_CATALOGUE[code]
        assert c.status == "specific", code


def test_sources_for_and_table():
    assert sources_for("tnpsc-group-4") == ("tnpsc",)
    assert sources_for("acca") == ()  # off
    assert sources_for("placements") == ()
    assert sources_for("unknown") == ()
    rows = table()
    assert rows[0][0] in PRIORITY and len(rows) == len(COVERAGE) + len(NOT_IN_CATALOGUE)
