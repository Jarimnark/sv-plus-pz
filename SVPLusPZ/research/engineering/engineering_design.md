# Engineering Design — hub

**Status:** first draft · 2026-04-24 · `#engineering`
**Author hat:** Tech Lead
**Review surface:** this doc + its wikilinked children. Open Obsidian's graph view on this file to see the shape.

> [!warning] Hypothesis-based
> Statements below assume the core loop hypothesis in [[../../CLAUDE]] §1 (day / dusk / night / dawn with lane combat at night). Anything load-bearing on that hypothesis is tagged `#hypothesis` inline. Revisit after [[../production/workflow|Phase 2]] lands a locked core loop.

---

## TL;DR

The game is a single Godot 4.x project where **scenes own behavior** ("scene-as-class"), **behavior splits into Component nodes** (composition over inheritance), **authored data lives in `Resource` subclasses saved as `.tres`**, and **cross-system communication routes through a small set of autoload services** (`GameState`, `EventBus`, `TimeOfDay`, `SaveSystem`, `AudioDirector`). Saves are **versioned from day one**. The day/night rhythm is driven by `TimeOfDay` emitting phase-change signals on `EventBus`.

---

## Read order for reviewers

1. [[architecture]] — scene tree, autoloads, signal map, frame loop
2. [[oop_conventions]] — composition patterns, "interfaces" in GDScript
3. [[data_schema]] — every `Resource` subclass and its fields
4. [[save_system]] — format, versioning, migration
5. [[data_pipeline]] — how `.tres` data gets into the running game
6. [[adr/0001-resource-based-data]] — the foundational decision

---

## Core principles (priority order)

1. **Reversible > clever.** Prefer a boring choice that can be swapped over a brilliant one that locks us in.
2. **Data over code.** Anything a content hat touches is a `.tres`, never a literal in a script.
3. **Decouple via signals.** Systems do not hold direct references to each other.
4. **Scene-as-class.** The scene file IS the class declaration.
5. **One reason to exist.** Components are small and single-purpose. Two responsibilities → two components.

Violations are allowed — but require a line in an ADR under [[adr/|adr/]] explaining why.

---

## Architectural boundaries at a glance

```mermaid
flowchart LR
  subgraph Autoloads
    GS[GameState]
    EB[EventBus]
    TOD[TimeOfDay]
    SS[SaveSystem]
    AD[AudioDirector]
  end

  subgraph Scene[Main scene tree]
    Farm
    Combat[CombatArena]
    HUD
  end

  subgraph Data
    TRES[(.tres files)]
    DR[DataRegistry]
  end

  TOD -->|phase_changed| EB
  EB --> Farm
  EB --> Combat
  EB --> HUD
  Farm -->|save_to| SS
  Combat -->|save_to| SS
  SS --> GS
  DR --> TRES
  Farm --> DR
  Combat --> DR
```

---

## Scope of this document

**In scope:**
- Scene hierarchy, autoload catalogue, signal conventions
- OOP patterns (composition, interfaces-by-convention, naming)
- Data modelling (every Resource subclass)
- Save format and versioning strategy
- Runtime data loading

**Out of scope (separate docs later):**
- Rendering / shader pipeline
- Input remapping
- Networking (deferred — see [[../../CLAUDE]] §7 non-goals)
- Localisation (deferred; `id` fields are i18n-ready)
- CI / build pipeline

---

## Decisions already made

- **GDScript primary, C# only if forced.** ([[../../CLAUDE]] §1) `#decided`
- **Godot 4.x.** `#decided`
- **Resource-based data over JSON/CSV.** ([[adr/0001-resource-based-data]]) `#decided`
- **JSON save format, versioned from v1.** ([[save_system]]) `#decided`
- **Maximum 5 autoloads; 6th requires ADR.** ([[architecture#Autoloads]]) `#decided`

## Decisions deferred

- Exact turn/tick rate for crop growth (data or code?) — ADR when Phase 3 data schema is playtested
- Whether `CombatArena` is permanently instantiated or lazily loaded at dusk — benchmark first
- Save compaction strategy — defer until we have a real save size
- Editor plugin for data validation — defer until we have >30 `.tres` files

---

## Cut lines

If engineering time is short:
- **Cut:** 3 rolling save backups → 1 backup
- **Cut:** `AudioDirector` autoload → play SFX directly from nodes for prototype
- **Cut:** `DataRegistry` validation layer → trust filenames, fail at runtime
- **Do not cut:** save versioning. Retrofitting a schema version into saves that don't have one is a weekend of bugs.

---

## Open questions

> **Open:** Is combat every night, or only triggered (story beats, full moon, stormy nights)? Load-bearing for `WaveData` schema and for whether `CombatArena` should even be always-instantiated. `#open-question`

> **Open:** Does the farm tile grid serve double duty as the defense lane grid, or are they two distinct grids rendered separately? Affects whether `FarmTile` and `LaneTile` share a base class or stay separate. `#open-question`

> **Open:** Do we target 60 fps fixed-step or rely on `delta`? Matters for determinism of wave timing and save replay. `#open-question`

---

## Related

- [[../production/workflow]] — where this doc sits in the phased plan (phases 3 + 4)
- [[../../CLAUDE]] — personas, folder layout, coding conventions
