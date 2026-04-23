# Data schema

Every `Resource` subclass, every field. Child of [[engineering_design]]. Pairs with [[adr/0001-resource-based-data]] and [[data_pipeline]]. `#engineering`

All classes extend `Resource`. Files live under `godot/resources/<category>/<id>.tres`. Class definitions (the `.gd` files) live under `godot/scripts/data/`.

---

## Inheritance chart

```mermaid
classDiagram
  Resource <|-- ItemData
  ItemData <|-- CropData
  ItemData <|-- ToolData
  ItemData <|-- PlantDefenderData
  Resource <|-- EnemyData
  Resource <|-- WaveData
  WaveData *-- WaveSpawnEntry
  Resource <|-- NPCData
  Resource <|-- RecipeData
```

---

## `ItemData` (abstract — don't instantiate directly)

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | Unique across all items. Matches filename. |
| `display_name` | `String` | i18n key later |
| `icon` | `Texture2D` | 32 × 32 suggested |
| `stack_size` | `int` | 1 if not stackable |
| `rarity` | `int` | 0 = common, 4 = legendary |
| `description` | `String` | Tooltip text |

---

## `CropData extends ItemData`

| Field | Type | Notes |
|---|---|---|
| `seed_price` | `int` | Buy cost |
| `harvest_price` | `int` | Sell cost per yielded unit |
| `growth_stages` | `Array[Texture2D]` | One sprite per stage |
| `stage_duration_minutes` | `Array[int]` | Game-minutes per stage; same length as stages |
| `season_flags` | `int` | Bitflags: Spring=1, Summer=2, Fall=4, Winter=8 |
| `water_required` | `bool` | If true, skipped water day → one stage's worth of delay |
| `yield_min` | `int` | |
| `yield_max` | `int` | |
| `defensive_property_id` | `String` | Optional — if this crop doubles as a [[#PlantDefenderData]] when placed on a lane tile. `#hypothesis` |

---

## `PlantDefenderData extends ItemData`

| Field | Type | Notes |
|---|---|---|
| `cost_to_place` | `int` | In "sun"/equivalent resource |
| `cooldown_after_place_s` | `float` | Lockout after placing |
| `hp` | `int` | |
| `damage` | `int` | |
| `fire_rate_s` | `float` | 0 = non-offensive |
| `range_tiles` | `int` | |
| `role` | `String` | "shooter", "wall", "producer", "aoe", "instant" |
| `projectile_scene` | `PackedScene` | Optional |
| `placement_mask` | `int` | Bitflags: Ground=1, Water=2, Sky=4 |

---

## `EnemyData`

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | |
| `display_name` | `String` | |
| `sprite_frames` | `SpriteFrames` | |
| `hp` | `int` | |
| `damage` | `int` | Per hit |
| `move_speed` | `float` | Tiles per second |
| `armor` | `int` | Flat damage reduction |
| `special_ability_id` | `String` | "", "jump", "summon", "burrow"… drives behavior tree |
| `reward_gold` | `int` | On kill |
| `reward_xp` | `int` | |

---

## `WaveData`

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | |
| `night_index` | `int` | Which in-game night this wave corresponds to |
| `spawns` | `Array[WaveSpawnEntry]` | See below |
| `boss_enemy` | `EnemyData` | Optional — final spawn |
| `music_layer_id` | `String` | Hands off to [[architecture#Autoloads]] `AudioDirector` |
| `duration_s` | `float` | Soft cap; wave ends earlier if all spawns are cleared |

### `WaveSpawnEntry` (nested Resource)

| Field | Type | Notes |
|---|---|---|
| `enemy` | `EnemyData` | |
| `at_second` | `float` | Offset from wave start |
| `lane` | `int` | Lane index |
| `count` | `int` | Burst size; default 1 |

---

## `ToolData extends ItemData`

| Field | Type | Notes |
|---|---|---|
| `tool_type` | `String` | "hoe", "watering_can", "axe", "pickaxe", "sword" |
| `level` | `int` | Upgrade tier |
| `energy_cost` | `int` | Per use |
| `area_of_effect` | `Vector2i` | In tiles |

---

## `NPCData` (deferred for MVP)

Per [[../production/workflow#Phase 3]] — cut from initial schema. Placeholder fields when revived: `id`, `display_name`, `portrait`, `dialogue_tree_path`, `gift_preferences: Dictionary`, `schedule: Array[ScheduleEntry]`.

---

## `RecipeData` (MVP-optional)

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | |
| `inputs` | `Array[RecipeInput]` | `{item: ItemData, count: int}` |
| `outputs` | `Array[RecipeInput]` | Same structure |
| `station` | `String` | "cookpot", "craftbench", "kiln" — empty = hand-craft |
| `time_minutes` | `int` | |

---

## Runtime state (NOT held in Resources)

Resources are authored data. Runtime state lives on nodes and is serialized by [[save_system]].

- **`Crop` node:** `planted_at_min: int`, `current_stage: int`, `watered_today: bool`, `tile_id: String`
- **`Defender` node:** `hp_current: int`, `cooldown_remaining: float`, `lane: int`, `tile_id: String`
- **`Enemy` node:** transient — not persisted across save; saves only happen at dawn when no enemies exist
- **`GameState`:** `day_number: int`, `phase: String`, `slot_id: int`, `gold: int`, `energy: int`, `weather: String`

---

## File layout

```
godot/resources/
├── crops/              ← CropData .tres
├── defenders/          ← PlantDefenderData .tres
├── enemies/            ← EnemyData .tres
├── waves/              ← WaveData .tres
├── items/              ← ItemData .tres (generic / unspecialized)
├── tools/              ← ToolData .tres
└── recipes/            ← RecipeData .tres (when enabled)
```

---

## Open questions

> **Open:** Should `defensive_property_id` on `CropData` exist at all, or are combat-plants a separate concept authored as `PlantDefenderData` only? Hinges on Phase 2's answer to "does the farm double as the lane grid?" `#open-question`

> **Open:** Is `WaveData.duration_s` needed, or do waves end strictly when the `spawns` array is exhausted and all spawned enemies are cleared? `#open-question`
