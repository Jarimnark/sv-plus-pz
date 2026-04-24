class_name Enemy
extends Node2D
## An enemy walking rightward along a combat lane.
## Enemies spawn left (x=-90) and walk right toward the farm (x=FARM_X).
## They stop when they encounter a defender and attack it.

const CELL_SIZE := 80
const ATTACK_INTERVAL := 1.2

var data: EnemyData = null
var lane_index: int = 0

var _health: HealthComponent = null
var _move: MovementComponent = null
var _current_blocker: DefenderPlant = null
var _attack_timer: float = 0.0
var _alive: bool = true
var _lane_ref: WeakRef = null
var _farm_x: float = 1120.0

func _ready() -> void:
	add_to_group("enemies")

func setup(enemy_data: EnemyData, lane_idx: int, spawn_x: float, farm_x: float, lane_node: Node) -> void:
	data = enemy_data
	lane_index = lane_idx
	_farm_x = farm_x
	_lane_ref = weakref(lane_node)

	position.x = spawn_x

	_health = HealthComponent.new()
	_health.name = "HealthComponent"
	add_child(_health)
	_health.setup(data.hp)
	_health.died.connect(_on_died)

	_move = MovementComponent.new()
	_move.name = "MovementComponent"
	_move.speed = data.move_speed
	add_child(_move)
	_move.move_to_x(farm_x)

func _process(delta: float) -> void:
	if not _alive:
		return

	if _current_blocker != null:
		if not is_instance_valid(_current_blocker):
			_current_blocker = null
			_resume_walking()
			return
		# Attack the blocking defender
		_attack_timer += delta
		if _attack_timer >= ATTACK_INTERVAL:
			_attack_timer = 0.0
			_current_blocker.take_damage(data.damage)
	else:
		# Only check for blockers once we've entered the lane cell grid (x >= 0)
		if position.x >= 0.0:
			var lane_node = _lane_ref.get_ref() if _lane_ref else null
			if lane_node:
				# Defender to our RIGHT that we're about to walk into
				var blocker: DefenderPlant = lane_node.get_first_defender_right_of_x(position.x) as DefenderPlant
				if blocker != null and blocker.position.x <= position.x + CELL_SIZE:
					_current_blocker = blocker
					_move.set_blocked(true)
					_attack_timer = 0.0

		# Reached the farm
		if position.x >= _farm_x:
			EventBus.farm_damaged.emit(data.damage * 5)
			_die_silently()

	queue_redraw()

func _resume_walking() -> void:
	if _move:
		_move.set_blocked(false)
		_move.move_to_x(_farm_x)

func is_alive() -> bool:
	return _alive

func clear_blocker() -> void:
	_current_blocker = null
	_resume_walking()

func _on_died() -> void:
	if not _alive:
		return
	_alive = false
	EventBus.enemy_killed.emit(data, self)
	queue_free()

func _die_silently() -> void:
	_alive = false
	queue_free()

func _draw() -> void:
	if data == null:
		return
	var hp_ratio := _health.get_hp_ratio() if _health else 1.0
	var col := data.prototype_color.darkened(1.0 - hp_ratio * 0.8)
	draw_rect(Rect2(0, 0, CELL_SIZE - 4, CELL_SIZE - 4), col)
	draw_rect(Rect2(0, 0, CELL_SIZE - 4, CELL_SIZE - 4), Color.BLACK, false, 1.5)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(4, CELL_SIZE / 2.0 + 4), data.display_name.left(3).to_upper(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	var bar_w := float(CELL_SIZE - 8)
	draw_rect(Rect2(2, CELL_SIZE - 10, bar_w, 5), Color(0.25, 0.0, 0.0))
	draw_rect(Rect2(2, CELL_SIZE - 10, bar_w * hp_ratio, 5), Color(0.9, 0.1, 0.1))
