# Architecture

Scene tree, autoloads, signal map, frame loop. Child of [[engineering_design]]. `#engineering`

---

## Runtime scene tree

```mermaid
graph TD
  Main --> Game
  Main --> UIRoot[UI root]
  Game --> Farm
  Game --> Combat[CombatArena]
  Game --> NPCDirector
  UIRoot --> HUD
  UIRoot --> PauseMenu
  UIRoot --> SaveLoadScreen
  Farm --> TileGrid
  Farm --> CropsContainer
  Farm --> PlayerChar[PlayerCharacter]
  Combat --> LaneGrid
  Combat --> Defenders[DefenderContainer]
  Combat --> Enemies[EnemyContainer]
  Combat --> WaveDirector
```

**Key choices:**
- `Farm` and `CombatArena` are siblings under `Game`, both always instantiated. `TimeOfDay` toggles which is visible/active via `EventBus`. `#hypothesis` — revisit if memory becomes an issue.
- `UIRoot` sits under `Main`, not under `Game`, so transitions between scenes don't rebuild the HUD.
- `NPCDirector` is a gameplay-facing node, not an autoload — its state lives in `GameState` but its behavior is scene-tree-owned.

---

## Autoloads

Five autoloads. A sixth requires an ADR in [[adr/|adr/]].

| Name | Responsibility | Owns persistent state? | Notes |
|---|---|---|---|
| `GameState` | Current day, phase, active slot, gold, energy, `DataRegistry` | **Yes — authoritative** | The only autoload that holds gameplay truth |
| `EventBus` | Router for all cross-system signals | No | Declares every signal in one file |
| `TimeOfDay` | Clock tick, phase transitions | **Yes — current time** | Drives day/night on [[#Signal map]] |
| `SaveSystem` | Serialize / deserialize / migrate | No (reads `GameState`) | Migration functions live under `godot/scripts/save/migrations/` |
| `AudioDirector` | Music layers, SFX bus management | **Yes — layer state** | Reacts to phase signals |

**Principle:** autoloads hold state or service singletons. Autoloads **do not** hold references to gameplay nodes.

---

## Signal map

The `EventBus` autoload declares every cross-system signal in one place. If two systems need to talk, **add a signal to `EventBus` before either imports the other**.

Current signal catalogue (first draft):

| Signal | Emitter | Listeners | Payload |
|---|---|---|---|
| `day_phase_changed` | `TimeOfDay` | `Farm`, `Combat`, `HUD`, `AudioDirector` | `new_phase: String` — "DAY", "DUSK", "NIGHT", "DAWN" |
| `minute_ticked` | `TimeOfDay` | `Crops`, `HUD` | `in_game_minute: int` |
| `crop_planted` | `Farm` | `HUD`, `SaveSystem` (via `GameState`) | `crop_data: CropData, tile_id: String` |
| `crop_harvested` | `Crop` | `Inventory`, `HUD` | `crop_data, yield: int` |
| `enemy_spawned` | `WaveDirector` | — | `enemy: Node` |
| `enemy_killed` | `HealthComponent` on enemy | `WaveDirector`, `GameState` (gold) | `enemy_data, by: Node` |
| `wave_started` | `WaveDirector` | `HUD`, `AudioDirector` | `wave_index: int, night: int` |
| `wave_cleared` | `WaveDirector` | `GameState`, `HUD`, `AudioDirector` | `wave_index: int, survivors_hp_pct: float` |
| `save_requested` | `PauseMenu`, `TimeOfDay` (auto at dawn) | `SaveSystem` | — |
| `save_loaded` | `SaveSystem` | everyone | — |

---

## Frame loop

| Responsibility | Where |
|---|---|
| Player movement, enemy movement, projectile motion, collisions | `_physics_process` |
| Camera lerp, HUD counters, UI animations | `_process` |
| Crop growth stage advancement | **Event-driven** on `minute_ticked`, NOT polled in `_process` |
| Wave spawn scheduling | `WaveDirector` uses a `Timer` node, driven by `WaveData.spawns[].at_second` |
| Save write | Async task triggered by `save_requested`, gated by a "saving…" overlay |

**Rule:** if it's easy to express as "when X happens, do Y", it's an event — not a per-frame check.

---

## Startup sequence

1. Godot boots; autoloads initialize in declaration order: `GameState` → `EventBus` → `TimeOfDay` → `SaveSystem` → `AudioDirector`
2. `GameState._ready()` instantiates `DataRegistry` and scans `res://resources/**/*.tres`
3. Boot screen probes `user://saves/`:
   - If any valid slot exists, show "Continue / Load / New"
   - Otherwise route to "New Game"
4. `Main` scene loads → `Game` scene loads → `Farm` + `CombatArena` instantiate
5. `TimeOfDay.resume()` fires `day_phase_changed` with current phase; listeners react

---

## Cross-cutting concerns

- **Pausing:** `get_tree().paused = true` stops `_process` and `_physics_process`; signals still fire. `EventBus` signals sent during pause are queued by listeners that care (e.g. `SaveSystem`).
- **Determinism:** for wave timing we want repeatability. `WaveDirector` uses in-game seconds (a counter that pauses with the game), not `OS.get_ticks_msec()`.
- **Error handling:** `DataRegistry` validation failures halt boot with a clear error screen. Save load failures fall back to the most recent backup (see [[save_system#Corruption handling]]).

---

## Open questions

> **Open:** Do we instantiate `CombatArena` permanently (RAM cost) or lazy-load it at dusk (latency spike)? Benchmark both at MVP and decide. `#open-question`

> **Open:** Should `NPCDirector` be an autoload instead of a scene node? Leaning no (NPCs are gameplay entities, not services) but revisit if multiple scenes need to query NPC state. `#open-question`
