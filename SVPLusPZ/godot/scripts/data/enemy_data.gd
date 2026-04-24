class_name EnemyData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var hp: int = 100
@export var damage: int = 10
@export var move_speed: float = 60.0  # pixels per second
@export var armor: int = 0
@export var special_ability_id: String = ""
@export var reward_gold: int = 5
@export var reward_xp: int = 10
## Bitflags: Ground=1, Sky=4. Determines which lanes it can appear in.
@export var lane_mask: int = 1
@export var prototype_color: Color = Color(0.85, 0.35, 0.19)
