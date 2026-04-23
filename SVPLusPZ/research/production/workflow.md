# Workflow — from zero to playable prototype

This is the canonical phased plan. Each phase has a **hat**, a **deliverable**, a **done-criterion**, and a **cut-line**. Small targets, ordered so each feeds the next.

See [[../../CLAUDE]] for persona definitions.

---

## Phase map

| # | Phase | Hat | Deliverable | Done when |
|---|-------|-----|-------------|-----------|
| 1 | Reference teardowns | Designer + Tech Lead | 2 mental-model docs | A new contributor can name ~5 systems in each game and how they talk |
| 2 | Core mechanic spec | Designer | `core_loop.md` (+ farming, combat) | Stranger can sketch the loop on a napkin unaided |
| 3 | Data schema | Tech Lead | `data_schema.md` + ADR 0001 | Every runtime "thing" maps to a Resource class or save field |
| 4 | Architecture | Tech Lead | `architecture.md` | Scene tree + autoload list + signal map fit on one page |
| 5 | MVP scope | Producer | `scope.md` + `milestones.md` | Must list ≤ 8 items; Won't list is longer |
| 6 | UI (ugly pass) | UX | `hud_v0.md` | Every MVP screen has an ASCII wireframe |
| 7 | MVP build | Programmer | `godot/` vertical slice | Must list is playable end-to-end; save round-trips |
| 8 | Test cases | QA | `playtest/mvp_tests.md` | Every MUST item has ≥1 test case |

QA is explicitly activated **after Producer locks phase 5**, not before.

---

## Phase 1 — Reference teardowns (Designer + Tech Lead)

**Goal:** build mental models of how Stardew and PvZ actually work under the hood — not just what the player sees.

Two docs, same structure:

### 1a. `research/references/stardew_valley.md`
- **Systems inventory** — the ~10 systems (farming, NPC relationships, energy/time, inventory, combat, fishing, crafting, mining, save, weather)
- **OOP model** — likely classes (`Crop`, `Tool`, `NPC`, `FarmTile`, `InventoryItem`) and their fields/methods
- **Interfaces / contracts** — what does something need to be "plantable," "harvestable," "gift-able," "usable-on-tile"
- **Type relationships** — polymorphism (every `ItemStack` holds *something*; `Tool` is a specialization of `Item`)
- **Data vs. behavior split** — what's authored in spreadsheets/XML, what's coded
- **Borrow vs. reject** — explicit list for our project

### 1b. `research/references/plants_vs_zombies.md`
Same structure, focused on:
- Lane grid geometry
- Plant classes (shooter, wall, producer, area-effect, instant)
- Zombie classes (basic, armored, fast, special, boss)
- Wave scripting (timing, density, mix)
- Sun economy (on-screen currency loop)
- Per-level setup screen

**Done when:** a contributor new to the project can read both docs and explain, in 2 minutes: "Stardew thinks about crops like X; PvZ thinks about plants like Y; they're doing different things even though both live on a grid."

**Cut line:** drop the `adjacent/` folder. Keep the two core docs.

---

## Phase 2 — Core mechanic spec (Designer)

**Goal:** lock the minute-to-minute gameplay hypothesis.

`research/design/core_loop.md`:
- Player fantasy (one paragraph)
- Core verbs (6–10 words: plant, water, harvest, place-defender, fight, talk, sleep…)
- Day / dusk / night / dawn timing (minutes per phase)
- Failure states (what does losing look like — farm destroyed? energy out? crop count?)
- Two explicit cut-lines

Then split:
- `research/design/farming.md` — daytime loop detail
- `research/design/combat_lanes.md` — nighttime loop detail

**Done when:** a stranger can read these three docs and sketch the loop without asking a question.

---

## Phase 3 — Data schema (Tech Lead)

**Goal:** decide what is data and what is code, *before* any code is written.

`research/engineering/data_schema.md`:
- **Resource classes:** `CropData`, `PlantDefenderData`, `EnemyData`, `WaveData`, `ItemData`, `NPCData`, `RecipeData`, `ToolData` — fields per class
- **Save state schema** — persisted per save, **versioned `v1` from day one**
- **Runtime state that is NOT persisted** — wave spawn timer, AI state, animation state
- **Data loading pipeline** — where `.tres` files live, how they're discovered

ADR: `research/engineering/adr/0001-resource-based-data.md` locks in Godot `Resource` + `.tres` over JSON/CSV.

**Done when:** you can answer "where does a tomato's grow-time live?" with a file path and a field name.

**Cut line:** skip `NPCData` for MVP.

---

## Phase 4 — Architecture (Tech Lead)

**Goal:** one-page overview of how the game is wired.

`research/engineering/architecture.md`:
- Autoload list (`GameState`, `EventBus`, `SaveSystem`, `AudioDirector`) + one-sentence purpose each
- Scene ownership tree (`Main → Farm + CombatGrid + HUD`)
- Signal map: what emits what, who listens
- Frame loop split: `_process` vs `_physics_process` vs event-driven

ADR 0002 only if we deviate from the scene-as-class / composition defaults in CLAUDE.md §5.

**Done when:** any new mechanic has an obvious home.

---

## Phase 5 — MVP scope (Producer)

**Goal:** protect the project from itself.

`research/production/scope_must_should_could_wont.md`:
- **Must** (≤8 items): single farm, 1 crop, 1 defender-plant, 1 enemy type, 1 lane, 1 day-night cycle, save/load, minimal HUD
- **Should:** 3 crops, 2 defenders, 2 enemies, 2 lanes, seasonal week, 1 NPC
- **Could:** weather, friendship mechanic, cooking, multiple farms
- **Won't (this prototype):** multiplayer, mobile, online, modding, full storyline

`research/production/milestones.md`:
- **M0 — paper:** phases 1–5 complete
- **M1 — boxes move:** Godot project boots; a box walks down a lane; a box shoots it; save/load works
- **M2 — MVP:** full Must list playable end-to-end
- **M3 — fun check:** playtest; write `research/playtest/m2_report.md`; decide go / no-go / pivot

**Done when:** Must list is ≤ 8 items and Won't list is written down.

---

## Phase 6 — UI (UX, ugly pass)

**Goal:** cover every screen the MVP needs with the ugliest version that still answers "can the player find the info they need?"

`research/design/ux/hud_v0.md` — ASCII wireframes for:
- Day HUD (time, energy, inventory, money)
- Combat HUD (lane grid, defender selection tray, wave counter, crop HP)
- Inventory / crafting screen
- Save / load / title

Rule: no color, no art, no polish. Stopwatch test — can a player locate the current wave number in 0.5s? Then the layout works.

**Done when:** every screen in the Must list has a wireframe.

**Cut line:** title/save can reuse Godot defaults at first.

---

## Phase 7 — MVP build (Programmer)

**Goal:** make the Must list move.

Sub-targets (each ≈ one session / one commit):
- 7a. Godot project boots; empty scene loads
- 7b. Farm tile scene exists; one tile renders
- 7c. Crop plants, grows over time (driven by `CropData.tres`)
- 7d. Day-night clock advances; HUD shows time
- 7e. Combat grid scene exists; one lane
- 7f. Enemy walks the lane; defender shoots it
- 7g. Save/load round-trips the farm + inventory state

**Done when:** you can plant a crop, sleep, defend a wave, wake up — and the save file survives a restart.

---

## Phase 8 — Test cases (QA, post-Producer)

Activated *only after* phase 5's Must list is locked.

`research/playtest/mvp_tests.md`:
- For each MUST item, ≥1 test case: preconditions, steps, expected result
- Separate section for save/load round-trip tests (version migration is where save systems break)
- Separate section for economy sanity (if one crop pays better than another, note the ratio — even at MVP)

**Done when:** every MUST has a test; every test has a clear pass/fail.

---

## Skills each hat leans on

- **Designer** — reference literacy, numeric tuning, constraint awareness
- **Tech Lead** — Godot scene/resource system, OOP (composition, duck-typed interfaces in GDScript), data modeling
- **Programmer** — GDScript, signals, scene instancing, Resources, `SceneTree`
- **UX** — information hierarchy, readability under time pressure, wireframing (even in ASCII)
- **Producer** — scoping, sequencing, cut decisions, saying no
- **QA** — test case writing, reproduction steps, regression awareness

---

## How a session should run

1. State the phase we're in
2. State the hat
3. Pick **one** sub-target from that phase
4. Produce it — a doc or a working scene
5. Update this doc's phase status
6. If new questions opened up, append them below with `#open-question`

If any phase output contradicts this workflow, **update this workflow in the same session.**

---

## Status tracker

- [ ] Phase 1 — reference teardowns
- [ ] Phase 2 — core mechanic spec
- [~] Phase 3 — data schema — **first draft, hypothesis-based.** See [[../engineering/data_schema]]. Revisit after Phase 2.
- [~] Phase 4 — architecture — **first draft, hypothesis-based.** See [[../engineering/architecture]]. Revisit after Phase 2.
- [ ] Phase 5 — MVP scope
- [ ] Phase 6 — UI ugly pass
- [ ] Phase 7 — MVP build
- [ ] Phase 8 — test cases

---

## Open questions

> **Open:** Is combat every night or only triggered (story beats, full moon, stormy nights)? Load-bearing for phase 2. `#open-question`
> **Open:** Is the farm itself the defense grid, or is the farm separate from a dedicated lane screen at night? `#open-question`
