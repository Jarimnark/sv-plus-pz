class_name Lane
extends Node2D
## One combat lane. Holds placed defenders and live enemies.
## Local coords: x=0 is the first cell, x=CELL_COUNT*CELL_SIZE is the farm edge.
## The arena positions lanes at x=SPAWN_COL_W, so spawn (x=-SPAWN_COL_W) maps to screen x=0.

const CELL_SIZE := 80
const CELL_COUNT := 14
const LANE_HEIGHT := 160          # Visual height of the lane strip
const CELL_Y := (LANE_HEIGHT - CELL_SIZE) / 2  # = 40 — cells centred vertically
const SPAWN_X := -90.0
const FARM_X := float(CELL_COUNT * CELL_SIZE)   # = 1120 (right edge, local coords)
const SKY_LANE_INDEX := 0

const LANE_COLORS := [
	Color(0.24, 0.21, 0.52),
	Color(0.21, 0.18, 0.47),
	Color(0.18, 0.16, 0.42),
]

var lane_index: int = 0
var _defenders: Dictionary = {}
var _enemies: Array = []
var _selected_defender_data: PlantDefenderData = null

func setup(idx: int) -> void:
	lane_index = idx
	EventBus.defender_selected.connect(_on_defender_selected)
	EventBus.defender_deselected.connect(_on_defender_deselected)
	_build_cell_areas()

func _build_cell_areas() -> void:
	for col in range(CELL_COUNT):
		var cell := Area2D.new()
		cell.name = "Cell_%d" % col
		cell.input_pickable = true
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(CELL_SIZE, CELL_SIZE)
		shape.shape = rect
		# Centre the collision box within the lane height
		shape.position = Vector2(col * CELL_SIZE + CELL_SIZE / 2.0, CELL_Y + CELL_SIZE / 2.0)
		cell.add_child(shape)
		cell.input_event.connect(_on_cell_input.bind(col))
		add_child(cell)

func spawn_enemy(enemy_data: EnemyData) -> void:
	var e := Enemy.new()
	add_child(e)
	e.position = Vector2(SPAWN_X, float(CELL_Y))
	e.setup(enemy_data, lane_index, SPAWN_X, FARM_X, self)
	e.tree_exiting.connect(_on_enemy_removed.bind(e))
	_enemies.append(e)
	EventBus.enemy_spawned.emit(e)

## Returns the rightmost (closest) enemy approaching from the left of this cell.
func get_nearest_enemy_ahead_of_cell(cell_idx: int) -> Node:
	var cell_x := float(cell_idx * CELL_SIZE)
	var nearest: Node = null
	var nearest_x := -INF
	for e: Enemy in _enemies:
		if not is_instance_valid(e):
			continue
		# Enemies come from the left; we want the one closest to (and left of) this cell
		if e.position.x <= cell_x and e.position.x > nearest_x:
			nearest_x = e.position.x
			nearest = e
	return nearest

## Returns the leftmost defender whose cell_x >= x (i.e. a defender to our right that we'll hit).
func get_first_defender_right_of_x(x: float) -> Node:
	var best: Node = null
	var best_x := INF
	for cell_idx: int in _defenders:
		var d: DefenderPlant = _defenders[cell_idx]
		if not is_instance_valid(d):
			continue
		var dx := float(cell_idx * CELL_SIZE)
		if dx >= x and dx < best_x:
			best_x = dx
			best = d
	return best

func get_alive_enemy_count() -> int:
	var count := 0
	for e in _enemies:
		# Use is_alive() to exclude enemies already in queue_free but not yet freed.
		if is_instance_valid(e) and e.is_alive():
			count += 1
	return count

func _on_cell_input(_viewport: Node, event: InputEvent, _shape_idx: int, cell_idx: int) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if _selected_defender_data != null:
		_try_place_defender(cell_idx)

func _try_place_defender(cell_idx: int) -> void:
	if _defenders.has(cell_idx):
		return
	if not _can_place_in_lane(_selected_defender_data):
		return
	if not GameState.spend_sun(_selected_defender_data.cost_to_place):
		return

	var d := DefenderPlant.new()
	add_child(d)
	d.position = Vector2(cell_idx * CELL_SIZE, float(CELL_Y))
	d.setup(_selected_defender_data, lane_index, cell_idx, self)
	d.died_in_cell.connect(_on_defender_died)
	_defenders[cell_idx] = d
	queue_redraw()
	EventBus.defender_deselected.emit()

func _can_place_in_lane(def_data: PlantDefenderData) -> bool:
	if lane_index == SKY_LANE_INDEX:
		return (def_data.placement_mask & 4) != 0
	return (def_data.placement_mask & 1) != 0

func _on_defender_died(_lane_idx: int, cell_idx: int) -> void:
	_defenders.erase(cell_idx)
	queue_redraw()

func _on_enemy_removed(e: Enemy) -> void:
	_enemies.erase(e)

func _on_defender_selected(def_data: PlantDefenderData) -> void:
	_selected_defender_data = def_data

func _on_defender_deselected() -> void:
	_selected_defender_data = null

func _draw() -> void:
	var col := LANE_COLORS[clamp(lane_index, 0, LANE_COLORS.size() - 1)]
	draw_rect(Rect2(0, 0, CELL_COUNT * CELL_SIZE, LANE_HEIGHT), col)
	for c in range(CELL_COUNT):
		draw_rect(Rect2(float(c * CELL_SIZE), float(CELL_Y), CELL_SIZE, CELL_SIZE),
			Color(0, 0, 0, 0.18), false, 1.0)
	# Spawn zone indicator
	draw_rect(Rect2(SPAWN_X, 0.0, 90.0, LANE_HEIGHT), Color(0.12, 0.11, 0.29, 0.75))
	# Farm zone indicator
	draw_rect(Rect2(FARM_X, 0.0, 90.0, LANE_HEIGHT), Color(0.98, 0.78, 0.46, 0.30))
