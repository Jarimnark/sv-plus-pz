class_name CropTile
extends Node2D
## A single plantable tile on the farm grid.
## Draws itself as a coloured box; no art assets required.

const TILE_SIZE := 80
const COLOR_EMPTY := Color(0.40, 0.28, 0.18)
const COLOR_PLANTED := Color(0.25, 0.50, 0.20)
const COLOR_GROWING := Color(0.45, 0.72, 0.30)
const COLOR_READY := Color(0.75, 0.87, 0.20)
const COLOR_HOVER := Color(0.60, 0.45, 0.25)

var tile_id: String = ""
var crop_data: CropData = null
var growth: GrowthComponent = null

var _hovered: bool = false
var _current_color: Color = COLOR_EMPTY
var _stage_label: String = ""

func _ready() -> void:
	# Area2D for click + hover detection
	var area := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(TILE_SIZE, TILE_SIZE)
	shape.shape = rect
	shape.position = Vector2(TILE_SIZE / 2.0, TILE_SIZE / 2.0)
	area.add_child(shape)
	area.input_pickable = true
	# Area2D in Godot 4: input_event(viewport, event, shape_idx)
	area.input_event.connect(_on_area_input)
	area.mouse_entered.connect(func(): _hovered = true; queue_redraw())
	area.mouse_exited.connect(func(): _hovered = false; queue_redraw())
	add_child(area)
	_refresh_visuals()

func plant(data: CropData, planted_at_min: int) -> void:
	crop_data = data
	growth = GrowthComponent.new()
	growth.name = "GrowthComponent"
	add_child(growth)
	growth.setup(data, planted_at_min)
	growth.stage_changed.connect(func(_s): _refresh_visuals())
	growth.fully_grown.connect(_refresh_visuals)
	_refresh_visuals()

func harvest() -> void:
	if crop_data == null or growth == null:
		return
	var yield_count := randi_range(crop_data.yield_min, crop_data.yield_max)
	EventBus.crop_harvested.emit(crop_data.id, yield_count)

	# Remove from persisted crop state
	for i in range(GameState.crop_states.size() - 1, -1, -1):
		if GameState.crop_states[i].get("tile_id", "") == tile_id:
			GameState.crop_states.remove_at(i)
			break

	growth.queue_free()
	growth = null
	crop_data = null
	_refresh_visuals()

func is_empty() -> bool:
	return crop_data == null

func is_harvestable() -> bool:
	return growth != null and growth.is_fully_grown()

func _refresh_visuals() -> void:
	if crop_data == null:
		_current_color = COLOR_EMPTY
		_stage_label = ""
	elif growth == null:
		_current_color = COLOR_EMPTY
		_stage_label = ""
	elif growth.is_fully_grown():
		_current_color = COLOR_READY
		_stage_label = "READY"
	elif growth.current_stage == 0:
		_current_color = COLOR_PLANTED
		_stage_label = "1/" + str(crop_data.stage_count())
	else:
		_current_color = COLOR_GROWING
		_stage_label = str(growth.current_stage + 1) + "/" + str(crop_data.stage_count())
	queue_redraw()

func _draw() -> void:
	var base := COLOR_HOVER if _hovered else _current_color
	draw_rect(Rect2(1, 1, TILE_SIZE - 2, TILE_SIZE - 2), base)
	draw_rect(Rect2(0, 0, TILE_SIZE, TILE_SIZE), Color.BLACK, false, 1.5)

	if crop_data != null:
		draw_rect(Rect2(20, 20, 40, 40), _current_color.lightened(0.25))

	if _stage_label != "":
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(4, TILE_SIZE - 6), _stage_label,
			HORIZONTAL_ALIGNMENT_LEFT, TILE_SIZE - 8, 10, Color.WHITE)

# Area2D.input_event signature in Godot 4: (viewport: Node, event: InputEvent, shape_idx: int)
func _on_area_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_handle_click()

func _handle_click() -> void:
	if is_harvestable():
		harvest()
	elif is_empty():
		_try_plant()

func _try_plant() -> void:
	var seed_id := "turnip_seed"
	if GameState.get_inventory_count(seed_id) <= 0:
		return
	var data: CropData = GameState.get_crop("turnip") as CropData
	if data == null:
		return
	GameState.remove_from_inventory(seed_id, 1)
	plant(data, TimeOfDay.in_game_minute)
	_record_crop_state()
	EventBus.crop_planted.emit("turnip", tile_id)

func _record_crop_state() -> void:
	GameState.crop_states.append({
		"tile_id": tile_id,
		"crop_id": "turnip",
		"planted_at_min": TimeOfDay.in_game_minute,
		"current_stage": 0,
		"watered_today": false,
	})
