class_name Projectile
extends Node2D
## Projectile fired leftward by shooter defenders toward approaching enemies.
## Enemies spawn left and walk right; projectiles fire left into the oncoming horde.

const SIZE := Vector2(12, 8)
const COLOR := Color(0.59, 0.77, 0.35)

var _damage: int = 20
var _speed: float = 420.0
var _min_x: float = -200.0    # discard if projectile leaves the play area

func _ready() -> void:
	var area := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	shape.shape = rect
	area.add_child(shape)
	area.input_pickable = false
	area.area_entered.connect(_on_area_entered)
	add_child(area)

func setup(damage: int, range_px: float) -> void:
	_damage = damage
	_min_x = global_position.x - range_px

func _physics_process(delta: float) -> void:
	position.x -= _speed * delta   # fire LEFT toward spawn
	if position.x < _min_x:
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(-SIZE.x / 2.0, -SIZE.y / 2.0, SIZE.x, SIZE.y), COLOR)

func _on_area_entered(area: Area2D) -> void:
	var parent := area.get_parent()
	if parent == null or not parent.is_in_group("enemies"):
		return
	var health: HealthComponent = parent.get_node_or_null("HealthComponent")
	if health:
		health.damage(_damage)
	queue_free()
