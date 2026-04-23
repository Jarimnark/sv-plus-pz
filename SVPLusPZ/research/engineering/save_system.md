# Save system

Format, versioning, migration. Child of [[engineering_design]]. `#engineering`

---

## Format

**Decision:** JSON, stored at `user://saves/slot_N.save`. `#decided`

**Why:**
- Human-readable — diffable during development, invaluable for reproducing player bug reports
- Decoupled from Godot class names — renaming `Crop` doesn't invalidate saves
- Trivial to migrate via dictionary transforms

**Rejected — `ResourceSaver` on a `SaveGame` resource:** couples save schema to code shape; renaming or refactoring a class breaks every save. Refactoring fear slows the project.

**Rejected — binary (`FileAccess` + `store_var`):** opaque, unprintable, hard to debug. Reconsider only if save size becomes a real problem (ADR required).

**Rejected — Godot `ConfigFile`:** fine for small configs, clumsy for nested structures.

---

## Schema v1

```json
{
  "schema_version": 1,
  "saved_at_iso": "2026-04-24T12:34:56",
  "slot_id": 1,
  "game": {
    "day_number": 7,
    "phase": "DAY",
    "gold": 340,
    "energy": 80,
    "weather": "clear"
  },
  "farm": {
    "crops": [
      {"tile_id": "3,5", "crop_id": "tomato", "planted_at_min": 102, "current_stage": 1, "watered_today": true}
    ],
    "defenders": [
      {"tile_id": "0,2", "defender_id": "pea_shooter", "hp_current": 30, "lane": 2}
    ]
  },
  "inventory": [
    {"item_id": "tomato_seed", "count": 12},
    {"item_id": "watering_can", "count": 1, "meta": {"level": 1}}
  ],
  "relationships": {},
  "world_flags": {}
}
```

---

## Versioning from day one

Every save starts with `schema_version`. This is the single most important field and must never be removed.

On load:

```
read file
├── schema_version missing?    → treat as v1, log a warning
├── schema_version > CURRENT?  → abort, show "save from a newer version" dialog
├── schema_version < CURRENT?  → run migration chain v_n → v_n+1 → ... → CURRENT
└── schema_version == CURRENT? → validate and apply
```

Migrations live in `godot/scripts/save/migrations/` as ordered functions:
```
migrations/
├── v1_to_v2.gd
├── v2_to_v3.gd
└── registry.gd
```

Each migration is a pure `Dictionary -> Dictionary` function. Never skip a step.

---

## Save triggers

| Trigger | When | Blocking UI? |
|---|---|---|
| **Explicit save** (pause menu) | Player clicks Save | Yes — "saving…" overlay |
| **Auto-save at dawn** | `day_phase_changed("DAWN")` | Brief toast, non-blocking |
| **Auto-save on quit** | App about to exit | Yes — modal until complete |
| **Mid-combat save** | — | **Disabled.** Wave must end first. |

Rationale for no mid-combat save: enemy AI state is transient; trying to serialize it adds bug surface for marginal value.

---

## Corruption handling

Write path:
1. Write to `slot_N.save.tmp`
2. `fsync()`
3. Rename `.tmp` → `slot_N.save` (atomic on most filesystems)
4. Rotate backups: `.bak3` discarded, `.bak2` → `.bak3`, `.bak1` → `.bak2`, previous `slot_N.save` → `.bak1`

Load path:
1. Try `slot_N.save` → validate → apply
2. If parse fails or validation fails, try `.bak1` → `.bak2` → `.bak3`
3. If all fail, show dialog: "Save appears corrupted. Load the most recent backup from <timestamp>?"

---

## What is NOT saved

- Enemy nodes and their transient state (cleared at save time, which only happens at dawn/pause with no combat)
- Wave timing counters (reset to zero on load; dawn save = no active wave)
- Animation frame, camera position, open menu stack
- Particle system state, tween progress, audio playback position

---

## What IS saved

Everything needed to reconstruct the farm at a stable moment: day number, phase, gold, energy, crop plantings and their growth progress, placed defenders and their HP, inventory, relationships, any world flags narrative needs.

**Rule:** if an object is `Saveable` (see [[oop_conventions#Conventions we commit to]]), it contributes to save. If it's not, it doesn't.

---

## Testing requirements (QA hat will write these in Phase 8)

Minimum test coverage the save system must pass before MVP is considered done:
- Round-trip: save → load → save → diff. Second save must byte-match first save.
- Rename resilience: rename a `.tres` file; reload save that referenced it → clear error, not silent data loss
- Version bump: place a v1 save in the fixtures folder, load against v2 code, expect clean migration
- Corruption: truncate a save at every 10% boundary; reload; expect fallback to backup with warning

---

## Open questions

> **Open:** Cloud save sync (Steam Cloud, etc.) — defer until launch platform chosen, but schema should already support it (slot ids are stable). `#open-question`

> **Open:** Should saves be zipped? Probably not for MVP — JSON is already small — but revisit if a save ever crosses ~500 KB. `#open-question`
