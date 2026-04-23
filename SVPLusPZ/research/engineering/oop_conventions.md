# OOP conventions

How we use classes, composition, and "interfaces" in GDScript. Child of [[engineering_design]]. See also [[../../CLAUDE]] §5. `#engineering`

---

## Scene-as-class

Every reusable entity is a `.tscn` + root `.gd` pair. The script is the class; the scene is the default configuration.

- File: `godot/scenes/farming/crop.tscn`
- Script: `godot/scripts/farming/crop.gd` — `class_name Crop extends Node2D`
- Instantiation:
  ```gdscript
  var crop = preload("res://scenes/farming/crop.tscn").instantiate()
  crop.data = DataRegistry.crop("tomato")
  tile.add_child(crop)
  ```

**Rule:** if you'd instantiate it more than once, it's a scene. If it's truly one-of-a-kind, it can be inline in a parent scene — but consider promoting it early.

---

## Composition via Component nodes

Deep inheritance is banned for gameplay entities. Behavior comes from **component nodes attached as children**.

### Component vocabulary

| Component | Purpose | Key API |
|---|---|---|
| `HealthComponent` | HP, damage intake, death | `damage(amount)`, signal `died` |
| `HitboxComponent` / `HurtboxComponent` | Area2D-based damage exchange | signal `hit(source, amount)` |
| `GrowthComponent` | Tick-driven stage progression | `advance()`, signal `stage_changed(n)` |
| `AttackComponent` | Targeting, fire rate, projectile spawning | `set_target(node)`, signal `fired` |
| `MovementComponent` | Path following or grid-snapped motion | `move_to(target)`, signal `arrived` |
| `InventoryComponent` | Stack list, capacity | `add(item, n)`, `remove(item, n)` |
| `InteractableComponent` | Exposes `interact()` to the player | signal `interacted(by)` |
| `SaveableComponent` | Declares this node participates in save | `save_to(dict)`, `load_from(dict)` |

### Composition examples

- `DefenderPlant` = `Node2D` + `HealthComponent` + `AttackComponent` + `HurtboxComponent` + `SaveableComponent` + `data: PlantDefenderData`
- `Crop` = `Node2D` + `GrowthComponent` + `InteractableComponent` + `SaveableComponent` + `data: CropData`
- `Enemy` = `Node2D` + `HealthComponent` + `HitboxComponent` + `MovementComponent` + `data: EnemyData`

### Rule

If a feature spans two sibling components, route it through a **signal on the parent**, not a direct sibling reference. This keeps components genuinely reusable.

```gdscript
# BAD — AttackComponent reaches sideways
$HealthComponent.damage(10)

# GOOD — parent observes and dispatches
# In Enemy.gd:
#   $HitboxComponent.hit.connect(func(src, amt): $HealthComponent.damage(amt))
```

---

## "Interfaces" in GDScript

GDScript has no interfaces. We use **duck typing by convention** — contracts are documented and checked by method presence.

### Conventions we commit to

| Contract | Required API | Check |
|---|---|---|
| Interactable | `interact(by: Node) -> void` | `node.has_method("interact")` |
| Damageable | child `HealthComponent` present | `node.get_node_or_null("HealthComponent") != null` |
| Saveable | `save_to(d: Dictionary) -> void`, `load_from(d: Dictionary) -> void` | `node.has_method("save_to")` |
| Plantable target (farm tile) | `can_plant(crop: CropData) -> bool`, `plant(crop: CropData) -> void` | method presence |
| Placeable target (combat lane cell) | `can_place(def: PlantDefenderData) -> bool`, `place(def) -> void` | method presence |

**Rule:** each contract has exactly one definition spot in this doc. If code disagrees with this doc, update this doc in the same change.

---

## Resources hold data, not behavior

See [[data_schema]] for the catalogue.

- Resources **may** hold pure-function helpers over their own fields (`CropData.total_growth_minutes()`).
- Resources **must not** hold runtime state (`hp_current`), node references, or `_process` methods.

Runtime state lives on the node that owns the resource reference.

---

## Naming

(Restated from [[../../CLAUDE]] §5 for local reference.)

- `PascalCase` — classes, scene root nodes, component node names
- `snake_case` — file names, variables, function names, signal names
- Filename mirrors class: `crop_tomato.tscn` + `crop_tomato.gd` + `class_name CropTomato`
- Signals are verbs in past tense: `harvested`, `died`, `wave_cleared` — not `on_harvest` or `harvest_event`

---

## Folder layout inside `godot/`

Group by feature, not by node type:

```
godot/
├── scenes/
│   ├── farming/
│   ├── combat/
│   ├── npcs/
│   └── ui/
├── scripts/
│   ├── components/       ← all reusable component scripts
│   ├── farming/
│   ├── combat/
│   ├── save/
│   │   └── migrations/
│   └── data/             ← Resource class definitions (not .tres data)
├── resources/            ← .tres data files, mirrored by category
└── tests/
```

---

## Anti-patterns

- Reaching up the tree: `get_parent().get_parent().some_method()` — use a signal instead.
- Typing a parameter as a concrete scene class when an interface would do — use the duck-typed contract.
- Autoloads that hold references to gameplay nodes — autoloads hold state and services, not node handles.
- Component-to-component direct calls across siblings — route via parent.
- Inheritance chains deeper than 2 (including `Node`) on gameplay entities — flatten via composition.

---

## Open questions

> **Open:** Should `SaveableComponent` be a mixin pattern (autoregister into `SaveSystem`) or opt-in (nodes call `SaveSystem.register(self)` manually)? Affects test ergonomics. `#open-question`
