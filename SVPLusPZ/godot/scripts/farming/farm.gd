class_name Farm
extends Node2D
## The daytime farm grid. Visible during DAY and DUSK phases.

const COLS := 8
const ROWS := 4
const TILE_SIZE := 80
const PADDING := Vector2(40, 100)

var _tiles: Array = []

func _ready() -> void:
	EventBus.day_phase_changed.connect(_on_phase_changed)
	_build_grid()
	_restore_from_state()

func _build_grid() -> void:
	var label := Label.new()
	label.text = "FARM — click dirt to plant, click yellow to harvest"
	label.position = Vector2(0, -30)
	label.add_theme_font_size_override("font_size", 14)
	add_child(label)

	for row in range(ROWS):
		for col in range(COLS):
			var tile := CropTile.new()
			tile.tile_id = "%d,%d" % [col, row]
			tile.position = Vector2(col * TILE_SIZE, row * TILE_SIZE)
			add_child(tile)
			_tiles.append(tile)

func _restore_from_state() -> void:
	for record: Dictionary in GameState.crop_states:
		var tile := _get_tile(record.get("tile_id", ""))
		if tile == null:
			continue
		var data: CropData = GameState.get_crop(record.get("crop_id", ""))
		if data == null:
			continue
		tile.plant(data, record.get("planted_at_min", 0))
		if tile.growth:
			tile.growth.current_stage = record.get("current_stage", 0)
			tile.growth.stage_changed.emit(tile.growth.current_stage)

func _get_tile(tile_id: String) -> CropTile:
	for t: CropTile in _tiles:
		if t.tile_id == tile_id:
			return t
	return null

func _on_phase_changed(phase: String) -> void:
	match phase:
		"DAY", "DUSK":
			visible = true
		"NIGHT", "DAWN":
			visible = false
