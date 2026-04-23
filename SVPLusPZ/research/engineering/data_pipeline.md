# Data pipeline

How `.tres` data gets into the running game. Child of [[engineering_design]]. Pairs with [[data_schema]]. `#engineering`

---

## `DataRegistry` — owned by `GameState` autoload

At boot:

1. Scan `res://resources/**/*.tres` recursively
2. For each file: load it; read `resource.id`; file the reference by category
3. Build typed indices:
   - `crops: Dictionary[String, CropData]`
   - `defenders: Dictionary[String, PlantDefenderData]`
   - `enemies: Dictionary[String, EnemyData]`
   - `waves_by_night: Dictionary[int, Array[WaveData]]`
   - `items: Dictionary[String, ItemData]`
   - `tools: Dictionary[String, ToolData]`
4. Validate:
   - Every resource has a non-empty `id`
   - No duplicate `id` within a category
   - Every `EnemyData` referenced by a `WaveData.spawns[].enemy` actually exists in the registry
   - Every sprite/texture reference resolves
5. **Fail fast on validation error.** The game cannot start with broken data — halt boot and show a clear error screen listing every failure.

---

## Lookup API

Call sites never `preload` data `.tres` files directly. They always go through the registry.

```gdscript
DataRegistry.crop("tomato")           # -> CropData or null
DataRegistry.defender("pea_shooter")  # -> PlantDefenderData or null
DataRegistry.enemy("shambler")        # -> EnemyData or null
DataRegistry.waves_for_night(3)       # -> Array[WaveData]
DataRegistry.item("bread")            # -> ItemData or null
DataRegistry.all(CropData)            # -> Array[CropData]
```

---

## Editor hot-reload

In the editor, `.tres` file changes are picked up automatically by Godot. The registry subscribes to `EditorFileSystem.sources_changed` when running in the editor and rebuilds its indices on change.

In exported builds, data is frozen at export time — no filesystem scan past boot.

---

## Authoring workflow (designer-facing)

1. Open Godot. Right-click the appropriate folder under `godot/resources/`.
2. "New Resource" → pick the type (e.g. `CropData`).
3. Save as `<id>.tres` where `<id>` matches the resource's `id` field.
4. Fill fields in the inspector. Reference sprites, other resources, packed scenes — typed drag-and-drop.
5. Save. Registry picks it up; game reflects the change on next scene reload.

---

## Convention: `id == filename`

The filename (without `.tres`) should equal the `id` field. This is convention, not currently enforced — see open question below. When violated, the registry prefers the `id` field.

---

## Dependencies diagram

```mermaid
flowchart LR
  tres[(.tres files)] --> GodotLoader[Godot ResourceLoader]
  GodotLoader --> DR[DataRegistry]
  DR -->|crop| Farm
  DR -->|defender| Combat[CombatArena]
  DR -->|enemy + wave| WD[WaveDirector]
  DR -->|item| Inv[InventoryComponent]
```

---

## Performance notes

Boot-time scan for a project with ~200 resources: well under 100 ms on modern desktops. Not a concern for MVP. If it ever becomes one, an "authored manifest" file (list of all `.tres` paths with their categories) can replace the filesystem scan.

---

## Open questions

> **Open:** Enforce `id == filename` via an `@tool` script / editor plugin, or trust convention? Plugin is nicer but is itself maintenance surface. `#open-question`

> **Open:** Should `WaveData` live under a date/chapter folder hierarchy (`waves/ch1/night3.tres`) or be flat and indexed by `night_index`? Affects authoring clarity vs. registry simplicity. `#open-question`
