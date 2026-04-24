class_name PlantDefenderData
extends ItemData

@export var cost_to_place: int = 100
@export var cooldown_after_place_s: float = 7.5
@export var hp: int = 100
@export var damage: int = 20
@export var fire_rate_s: float = 1.5
@export var range_tiles: int = 12
## "shooter" | "wall" | "producer"
@export var role: String = "shooter"
## Bitflags: Ground=1, Sky=4
@export var placement_mask: int = 1
## Sun produced per tick (for role=="producer")
@export var sun_production: int = 0
@export var sun_production_rate_s: float = 8.0
## Colour shown in prototype boxes
@export var prototype_color: Color = Color(0.75, 0.87, 0.59)
