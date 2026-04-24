class_name DefenderPlant
extends Node2D
## A plant placed by the player in a combat lane cell.
## Draws itself as a green box. Shooters fire at approaching enemies.

const CELL_SIZE := 80
const BORDER_COLOR := Color(0.15, 0.31, 0.04)

var data: PlantDefenderData = null
var lane_index: int = 0
var cell_index: int = 0

var _health: HealthComponent = null
var _attack_timer: float = 0.0
var _sun_timer: float = 0.0
var _lane_ref: WeakRef = null
var _dead: bool = false

signal died_in_cell(lane_idx: int, cell_idx: int)

func setup(defender_data: PlantDefenderData, lane_idx: int, cell_idx: int, lane_node: Node) -> void:
	data = defender_data
	lane_index = lane_idx
	cell_index = cell_idx
	_lane_ref = weakref(lane_node)

	_health = HealthComponent.new()
	_health.name = "HealthComponent"
	add_child(_health)
	_health.setup(data.hp)
	_health.died.connect(_on_died)
	queue_redraw()

func _process(delta: float) -> void:
	if _dead or data == null:
		return

	if data.role == "shooter":
		_attack_timer += delta
		if _attack_timer >= data.fire_rate_s:
			_attack_timer = 0.0
			_try_fire()

	if data.role == "producer":
		_sun_timer += delta
		if _sun_timer >= data.sun_production_rate_s:
			_sun_timer = 0.0
			GameState.add_sun(data.sun_production)

func _try_fire() -> void:
	var lane_node = _lane_ref.get_ref() if _lane_ref else null
	if lane_node == null:
		return
	var target: Node = lane_node.get_nearest_enemy_ahead_of_cell(cell_index)
	if target == null:
		return
	_spawn_projectile()

func _spawn_projectile() -> void:
	var proj := Projectile.new()
	get_tree().root.add_child(proj)
	# Fire from the LEFT edge of this cell (projectiles go left toward spawn)
	proj.global_position = global_position + Vector2(0, CELL_SIZE / 2.0)
	proj.setup(data.damage, data.range_tiles * CELL_SIZE)

func _on_died() -> void:
	_dead = true
	died_in_cell.emit(lane_index, cell_index)
	queue_free()

func take_damage(amount: int) -> void:
	if _health:
		_health.damage(amount)

func _draw() -> void:
	if data == null:
		return
	var hp_ratio := _health.get_hp_ratio() if _health else 1.0
	var col := data.prototype_color.darkened(1.0 - hp_ratio * 0.7)
	draw_rect(Rect2(2, 2, CELL_SIZE - 4, CELL_SIZE - 4), col)
	draw_rect(Rect2(0, 0, CELL_SIZE, CELL_SIZE), BORDER_COLOR, false, 2.0)

	var font := ThemeDB.fallback_font
	var abbrev := data.display_name.left(3).to_upper()
	draw_string(font, Vector2(CELL_SIZE / 2.0 - 12, CELL_SIZE / 2.0 + 5),
		abbrev, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

	# HP bar
	var bar_w := float(CELL_SIZE - 4)
	draw_rect(Rect2(2, CELL_SIZE - 8, bar_w, 5), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(2, CELL_SIZE - 8, bar_w * hp_ratio, 5), Color(0.2, 0.9, 0.2))
