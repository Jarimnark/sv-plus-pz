# ADR 0001 — Resource-based data (`.tres` over JSON/CSV)

**Date:** 2026-04-24
**Status:** Proposed — pending human confirmation
**Decider:** Tech Lead hat
**Linked:** [[../engineering_design]], [[../data_schema]], [[../data_pipeline]], [[../save_system]]

---

## Context

The game has many authored data tables: crops, plants, enemies, waves, items, tools, recipes. Where does that data physically live, and in what format?

The decision affects:
- Designer authoring ergonomics (inspector vs. spreadsheet vs. text editor)
- Diff quality in version control
- Save system coupling (see [[../save_system]])
- Validation and error surface

---

## Options considered

1. **Godot `Resource` subclasses saved as `.tres`** — typed fields, Godot inspector UI, native references to other assets
2. **JSON files** — portable, trivially diffable, no typed editor
3. **CSV / Google Sheets exports** — great for bulk designer edits, but lossy on nested structures (e.g. `WaveSpawnEntry` arrays)
4. **Godot `ConfigFile` (.cfg / .ini)** — fine for small configs, clumsy for structured data
5. **SQLite** — overkill; introduces a runtime dependency for no real win at MVP scale

---

## Decision

**Adopt option 1: `Resource` subclasses saved as `.tres`.**

See [[../data_schema]] for the full class catalogue and [[../data_pipeline]] for the loader design.

---

## Consequences

**Positive:**
- Typed fields; inspector UI is free
- `PackedScene`, `Texture2D`, nested `Resource` references work natively — no asset-path strings that rot
- Hot reload in editor works out of the box
- No parser or validator layer to maintain (beyond [[../data_pipeline]]'s registry validation)
- Renaming a field produces editor warnings across all `.tres` files that use it

**Negative:**
- `.tres` diffs are noisier than JSON (extra metadata lines) — accepted tradeoff
- Renaming a Resource class breaks every `.tres` referencing it — mitigated by keeping a short rename checklist and avoiding class renames once playtested
- External tooling (Excel, Sheets) not supported directly — acceptable: designers author in Godot
- `.tres` files are plain text but not trivially human-editable outside Godot — accepted; the inspector is the authoring surface

---

## Mitigations for the known pain points

- **Class renames:** if a `Resource` subclass must be renamed, the ADR process requires a scripted pass that rewrites every `.tres`'s `script = ExtResource(...)` line. Not automated yet; add to the cut/must list when scale warrants.
- **Bulk editing:** if a designer ever needs to bulk-edit 200+ crops in a spreadsheet, write a one-way CSV → `.tres` importer (separate future ADR). Keep `.tres` as the in-engine source of truth; the spreadsheet is an authoring tool, not a storage format.

---

## Revisit triggers

Revisit this decision if any of the following become true:

- A non-programmer content author (not a designer using Godot) needs to edit data directly
- Content scale crosses ~1,000 resources and authoring feels slow
- We decide to support user modding — JSON or a plain-text format may be preferable for modders

---

## Status history

- 2026-04-24 — Proposed (Tech Lead hat, first draft of engineering design)
