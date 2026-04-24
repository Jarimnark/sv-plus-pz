class_name CombatArena
extends Node2D
## Night-combat arena. Visible during DUSK (place defenders) and NIGHT (combat).
## Hosts 3 lanes stacked vertically and the WaveDirector.

const LANE_HEIGHT := 160
const LANE_GAP := 8
const LANE_COUNT := 3
const ARENA_TOP := 80
const SPAWN_COL_W := 90
const CELL_SIZE := 80
const CELL_COUNT := 14

const COLOR_BG := Color(0.165, 0.149, 0.278)
const COLOR_SPAWN := Color(0.122, 0.106, 0.290)
const COLOR_FARM := Color(0.980, 0.780, 0.459)

var _lanes: Array = []
var _wave_director: WaveDirector = null
var _dusk_label: Label = null

func _ready() -> void:
	EventBus.day_phase_changed.connect(_on_phase_changed)
	visible = false
	_build_arena()

func _build_arena() -> void:
	for i in range(LANE_COUNT):
		var lane := Lane.new()
		lane.name = "Lane_%d" % i
		lane.position = Vector2(SPAWN_COL_W, ARENA_TOP + i * (LANE_HEIGHT + LANE_GAP))
		lane.setup(i)
		add_child(lane)
		_lanes.append(lane)

	_add_lane_labels()
	_add_dusk_label()

func _add_lane_labels() -> void:
	var names := ["Sky Lane", "Mid Lane", "Low Lane"]
	for i in range(LANE_COUNT):
		var lbl := Label.new()
		lbl.text = names[i]
		lbl.position = Vector2(SPAWN_COL_W + 4, ARENA_TOP + i * (LANE_HEIGHT + LANE_GAP) + 4)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
		add_child(lbl)

func _add_dusk_label() -> void:
	_dusk_label = Label.new()
	_dusk_label.text = "DUSK — Place defenders before night falls!"
	_dusk_label.position = Vector2(330, 580)
	_dusk_label.add_theme_font_size_override("font_size", 22)
	_dusk_label.add_theme_color_override("font_color", Color(0.98, 0.78, 0.46))
	_dusk_label.visible = false
	add_child(_dusk_label)

func _draw() -> void:
	# Full background
	draw_rect(Rect2(0, 0, 1280, 800), COLOR_BG)

	var lanes_h := LANE_COUNT * LANE_HEIGHT + (LANE_COUNT - 1) * LANE_GAP
	# Spawn column
	draw_rect(Rect2(0, ARENA_TOP, SPAWN_COL_W, lanes_h), COLOR_SPAWN)
	# Farm column
	var farm_x := SPAWN_COL_W + CELL_COUNT * CELL_SIZE
	draw_rect(Rect2(farm_x, ARENA_TOP, 1280 - farm_x, lanes_h), COLOR_FARM)

	# Labels
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(4, ARENA_TOP + 20), "SPAWN", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.8, 0.8, 1.0, 0.7))
	draw_string(font, Vector2(farm_x + 4, ARENA_TOP + 20), "FARM", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.4, 0.25, 0.0))

func _on_phase_changed(phase: String) -> void:
	match phase:
		"DUSK":
			visible = true
			if _dusk_label:
				_dusk_label.visible = true
		"NIGHT":
			visible = true
			if _dusk_label:
				_dusk_label.visible = false
			_start_night()
		"DAWN", "DAY":
			visible = false
			_cleanup_night()

func _start_night() -> void:
	if _wave_director != null:
		_wave_director.queue_free()
	_wave_director = WaveDirector.new()
	_wave_director.name = "WaveDirector"
	add_child(_wave_director)
	_wave_director.setup(_lanes, GameState.night_number)
	_wave_director.start()

func _cleanup_night() -> void:
	if _wave_director != null:
		_wave_director.queue_free()
		_wave_director = null
