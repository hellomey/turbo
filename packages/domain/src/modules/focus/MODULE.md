# Module: `focus`

Study Timer: focus sessions, subject stats, daily planner, focus settings.

| | |
|---|---|
| Build week (blueprint §43) | 4 |
| Coverage target (§44) | 80% |
| Founder approval on every change | No (normal review) |

## Owns (tables, in `packages/db/prisma/schema/focus.prisma`)
- FocusSession
- StudyTask
- FocusSettings

## Responsibilities
- server-timed focus sessions
- subject-wise daily/weekly/monthly stats
- daily planner and to-dos
- never rewards money

## May depend on (public `index.ts` only)
Nothing. This module is a leaf.

## Publishes domain events
None yet.

## Layout
```
focus/
├─ index.ts          PUBLIC API. The only file other modules / apps may import.
├─ module.json       Boundary metadata (read by dependency-cruiser in CI). Change via an ADR.
├─ domain/           Entities, value objects, pure rules. No I/O, no framework, no Prisma.
├─ application/      Use cases. Orchestrate domain + ports. One file per use case.
└─ infrastructure/   Port adapters (Prisma repositories, Valkey, queues). Only place that touches @heymey/db.
```

## AIDLC
Unit of work: see `aidlc/inception/units.md`. Design artefacts for this module live in
`aidlc/construction/units/focus/` (domain-model.md, logical-design.md) once its first bolt starts.
