"""Which official source feeds each exam in the track catalogue, or why none can (r24).

`tests/test_coverage.py` reads every exam code from the track seed (packages/db/prisma/seed/tracks.ts) and fails when
an exam is missing here, or names a source that is not in the registry. So adding a track forces a decision: name its
official source, or write down why there is none.

Statuses:
  specific  a site-specific adapter with recorded-HTML tests
  generic   link discovery and heuristics from the seed URL; not yet proven against the live site
  off       an official source exists but is seeded off (terms of use need the founder's decision)
  none      no official previous-paper source exists; the reason says what to do instead
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Coverage:
    sources: tuple[str, ...]
    status: str  # specific | generic | off | none
    note: str = ""


PRIORITY = ("ca", "ca-foundation", "ca-inter", "ca-final", "cs", "cs-foundation", "cs-executive", "cs-professional",
            "tnpsc-group-1", "tnpsc-group-2", "tnpsc-group-2a", "tnpsc-group-4", "upsc-cse", "ctet", "tn-tet", "trb-pg", "trb-bt", "trb-poly")

_NONE_SELF = "Self-paced track with no conducting body, so there are no official papers. Content is written by staff."
_NONE_UNI = "Each university sets its own papers; there is no single official source. Content is written by staff."

COVERAGE: dict[str, Coverage] = {
    # Priority: CA, CS, TNPSC, UPSC, TET, TRB.
    "ca": Coverage(("icai",), "specific", "Umbrella track; papers land under ca-foundation, ca-inter or ca-final."),
    "ca-foundation": Coverage(("icai",), "specific"),
    "ca-inter": Coverage(("icai",), "specific"),
    "ca-final": Coverage(("icai",), "specific"),
    "cs": Coverage(("icsi",), "specific", "Umbrella track; papers land under the three CS levels."),
    "cs-foundation": Coverage(("icsi",), "specific", "CSEET papers."),
    "cs-executive": Coverage(("icsi",), "specific"),
    "cs-professional": Coverage(("icsi",), "specific"),
    "tnpsc-group-1": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-2": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-2a": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-4": Coverage(("tnpsc",), "specific"),
    "upsc-cse": Coverage(("upsc",), "specific", "upsc.gov.in may refuse crawlers; refusals are logged and Ops adds papers in Desk."),
    "ctet": Coverage(("ctet", "trb-tn"), "specific", "CTET from ctet.nic.in; TN TET papers from trb.tn.gov.in arrive as tn-tet."),
    # Entrance.
    "jee": Coverage(("jee-main", "jee-advanced"), "generic"),
    "jee-repeater": Coverage(("jee-main", "jee-advanced"), "generic", "Same papers as jee."),
    "neet-ug": Coverage(("neet-ug",), "generic", "NTA's NEET host refused robots.txt on 2026-12-01: skipped and logged; Ops adds papers by hand."),
    "neet-repeater": Coverage(("neet-ug",), "generic", "Same papers as neet-ug."),
    "cuet-ug": Coverage(("cuet",), "generic"),
    "clat": Coverage(("clat",), "generic"),
    "nda": Coverage(("upsc",), "specific"),
    "gate": Coverage(("gate",), "generic", "The organising IIT changes yearly; update the seed URL each cycle."),
    "cat": Coverage(("cat",), "generic", "IIMs publish sample papers, rarely full papers."),
    # Government.
    "ssc-cgl": Coverage(("ssc",), "specific"),
    "ssc-chsl": Coverage(("ssc",), "specific"),
    "ssc-mts": Coverage(("ssc",), "specific"),
    "ssc-gd": Coverage(("ssc",), "specific"),
    "ibps-po": Coverage(("ibps",), "specific"),
    "ibps-clerk": Coverage(("ibps",), "specific"),
    "sbi-po": Coverage(("sbi",), "generic"),
    "rbi-grade-b": Coverage(("rbi",), "generic"),
    "rrb-ntpc": Coverage(("rrb",), "generic"),
    "rrb-group-d": Coverage(("rrb",), "generic"),
    "rrb-alp": Coverage(("rrb",), "generic"),
    "cds": Coverage(("upsc", "afcat"), "specific"),
    "judicial-services": Coverage(("madras-hc",), "generic"),
    # Professional.
    "cma": Coverage(("icmai",), "generic"),
    "ugc-net": Coverage(("ugcnet", "csirnet"), "generic"),
    "neet-pg": Coverage(("natboard", "aiims"), "generic", "natboard refused robots.txt on 2026-12-01: skipped and logged."),
    "acca": Coverage(("acca",), "off", "Seeded off: ACCA's terms restrict copying. Founder decision before enabling."),
    "ielts": Coverage(("ielts", "ets", "gmac"), "off", "Seeded off: test makers' terms restrict copying. Founder decision before enabling."),
    # School (under-18 tracks wait for the guardian flow; papers can still be collected as drafts).
    "school-board-10": Coverage(("cbse-academic", "dge-tn"), "generic"),
    "school-12-science": Coverage(("cbse-academic", "dge-tn"), "generic"),
    "school-12-commerce": Coverage(("cbse-academic", "dge-tn"), "generic"),
    "school-12-arts": Coverage(("cbse-academic", "dge-tn"), "generic"),
    "school-middle": Coverage((), "none", "No board exam below Class 10, so no official papers. Write from NCERT and Samacheer Kalvi."),
    "school-primary": Coverage((), "none", "No board exam below Class 10, so no official papers. Write from NCERT and Samacheer Kalvi."),
    # No official previous papers.
    "ug-college": Coverage((), "none", _NONE_UNI),
    "pg-masters": Coverage((), "none", _NONE_UNI),
    "placements": Coverage((), "none", "Company tests are private; no official source. Content is written by staff."),
    "language-learning": Coverage((), "none", _NONE_SELF),
    "self-study": Coverage((), "none", _NONE_SELF),
}

# Exam codes the adapters emit that are NOT tracks yet. Their drafts are collected and wait in Desk; a track must be
# added (Desk, Tracks) before learners can choose them.
NOT_IN_CATALOGUE: dict[str, Coverage] = {
    "tn-tet": Coverage(("trb-tn",), "specific", "TN TET papers. Today shown under the ctet track family; a separate track is a Desk decision."),
    "trb-pg": Coverage(("trb-tn",), "specific", "TN TRB PG Assistant. No track yet."),
    "trb-bt": Coverage(("trb-tn",), "specific", "TN TRB BT Assistant. No track yet."),
    "trb-poly": Coverage(("trb-tn",), "specific", "TN TRB Polytechnic Lecturer. No track yet."),
    "upsc-csat": Coverage(("upsc",), "specific", "UPSC Prelims paper II, filed under upsc-cse in Desk."),
}


def sources_for(exam: str) -> tuple[str, ...]:
    c = COVERAGE.get(exam) or NOT_IN_CATALOGUE.get(exam)
    return c.sources if c and c.status != "off" else ()


def table() -> list[tuple[str, str, str, str]]:
    """Rows of (exam, sources, status, note) for the README and the CLI."""
    out = []
    for code, c in sorted({**COVERAGE, **NOT_IN_CATALOGUE}.items(), key=lambda kv: (kv[0] not in PRIORITY, kv[0])):
        out.append((code, ", ".join(c.sources) or "-", c.status, c.note))
    return out
