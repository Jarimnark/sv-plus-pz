class_name HUD
extends Control
## HUD v0 — text-only prototype HUD as per Phase 1 spec.
## Shows: phase, day, time progress, energy, gold, sun, farm HP, wave info, tray.

const TRAY_SLOTS: Array = ["pea_shooter", "turnip_wall", "sunflower"]
const COLOR_HP_OK := Color(0.59, 0.77, 0.22)
const COLOR_HP_WARN := Color(0.94, 0.62, 0.15)
const COLOR_HP_DANGER := Color(0.85, 0.35, 0.19)
const COLOR_NIGHT_BG := Color(0.165, 0.149, 0.278)

var _day_label: Label
var _phase_label: Label
var _gold_label: Label
var _energy_label: Label
var _sun_label: Label
var _farm_hp_bar: ColorRect
var _farm_hp_fill: ColorRect
var _wave_label: Label
var _wave_bar_fill: ColorRect
var _tray_buttons: Array = []
var _selected_slot: int = -1

func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	_build_top_bar()
	_build_tray()
	_connect_signals()

func _build_top_bar() -> void:
	var bar := ColorRect.new()
	bar.color = Color(0.08, 0.06, 0.15, 0.92)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.size.y = 76
	add_child(bar)

	_phase_label = _make_label("DAY", Vector2(8, 8), 18)
	add_child(_phase_label)

	_day_label = _make_label("Day 1", Vector2(8, 34), 13)
	add_child(_day_label)

	_sun_label = _make_label("☀ 50", Vector2(200, 8), 16)
	_sun_label.add_theme_color_override("font_color", Color(0.98, 0.78, 0.46))
	add_child(_sun_label)

	_gold_label = _make_label("G: 100", Vector2(200, 36), 13)
	add_child(_gold_label)

	_energy_label = _make_label("Energy: 100", Vector2(320, 36), 13)
	add_child(_energy_label)

	# Farm HP bar (top right)
	var hp_bg := ColorRect.new()
	hp_bg.color = Color(0.2, 0.0, 0.0)
	hp_bg.position = Vector2(1080, 8)
	hp_bg.size = Vector2(192, 24)
	add_child(hp_bg)

	_farm_hp_fill = ColorRect.new()
	_farm_hp_fill.color = COLOR_HP_OK
	_farm_hp_fill.position = Vector2(1080, 8)
	_farm_hp_fill.size = Vector2(192, 24)
	add_child(_farm_hp_fill)

	var hp_label := _make_label("Farm HP", Vector2(1082, 10), 12)
	hp_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	add_child(hp_label)

	# Wave progress bar (center top)
	var wave_bg := ColorRect.new()
	wave_bg.color = Color(0.2, 0.2, 0.2)
	wave_bg.position = Vector2(480, 8)
	wave_bg.size = Vector2(320, 20)
	add_child(wave_bg)

	_wave_bar_fill = ColorRect.new()
	_wave_bar_fill.color = Color(0.4, 0.6, 0.9)
	_wave_bar_fill.position = Vector2(480, 8)
	_wave_bar_fill.size = Vector2(0, 20)
	add_child(_wave_bar_fill)

	_wave_label = _make_label("", Vector2(480, 32), 12)
	add_child(_wave_label)

func _build_tray() -> void:
	var tray_bg := ColorRect.new()
	tray_bg.color = Color(0.08, 0.06, 0.15, 0.95)
	tray_bg.anchor_top = 1.0
	tray_bg.anchor_bottom = 1.0
	tray_bg.anchor_right = 1.0
	tray_bg.offset_top = -160
	tray_bg.offset_bottom = 0
	add_child(tray_bg)

	var tray_title := _make_label("DEFENDERS (click to select, then click a lane cell)", Vector2(8, 648), 12)
	tray_title.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	add_child(tray_title)

	for i in range(TRAY_SLOTS.size()):
		var def_id: String = TRAY_SLOTS[i]
		var def_data: PlantDefenderData = GameState.get_defender(def_id) as PlantDefenderData
		var btn := _build_tray_slot(i, def_data)
		add_child(btn)
		_tray_buttons.append(btn)

	# Seed count label
	var seed_lbl := _make_label("Seeds: 12", Vector2(820, 660), 13)
	seed_lbl.name = "SeedLabel"
	add_child(seed_lbl)

func _build_tray_slot(idx: int, def_data: PlantDefenderData) -> Button:
	var btn := Button.new()
	btn.position = Vector2(8 + idx * 210, 668)
	btn.size = Vector2(200, 110)
	var cost := "?" if def_data == null else str(def_data.cost_to_place)
	var name_str := "???" if def_data == null else def_data.display_name
	var role := "" if def_data == null else def_data.role
	btn.text = "%s\nCost: %s Sun\n[%s]\nHotkey: %d" % [name_str, cost, role, idx + 1]
	btn.add_theme_font_size_override("font_size", 12)
	btn.pressed.connect(_on_tray_pressed.bind(idx))
	return btn

func _on_tray_pressed(idx: int) -> void:
	if _selected_slot == idx:
		_selected_slot = -1
		EventBus.defender_deselected.emit()
		_refresh_tray_visuals()
		return

	var def_id: String = TRAY_SLOTS[idx]
	var def_data: PlantDefenderData = GameState.get_defender(def_id) as PlantDefenderData
	if def_data == null:
		return
	if GameState.sun < def_data.cost_to_place:
		return

	_selected_slot = idx
	EventBus.defender_selected.emit(def_data)
	_refresh_tray_visuals()

func _refresh_tray_visuals() -> void:
	for i in range(_tray_buttons.size()):
		var btn: Button = _tray_buttons[i]
		if i == _selected_slot:
			btn.modulate = Color(1.5, 1.5, 0.5)
		else:
			btn.modulate = Color.WHITE

func _connect_signals() -> void:
	EventBus.day_phase_changed.connect(_on_phase_changed)
	EventBus.sun_changed.connect(_on_sun_changed)
	EventBus.gold_changed.connect(_on_gold_changed)
	EventBus.farm_hp_changed.connect(_on_farm_hp_changed)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.inventory_changed.connect(_on_inventory_changed)
	EventBus.defender_deselected.connect(func(): _selected_slot = -1; _refresh_tray_visuals())

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		EventBus.pause_toggled.emit(get_tree().paused)
	for i in range(TRAY_SLOTS.size()):
		if event is InputEventKey and event.pressed and event.keycode == KEY_1 + i:
			_on_tray_pressed(i)
	if event.is_action_pressed("debug_skip_day"):
		TimeOfDay._advance_phase()
	if event.is_action_pressed("debug_give_items"):
		GameState.add_to_inventory("turnip_seed", 10)
		GameState.add_sun(100)

func _on_phase_changed(phase: String) -> void:
	_phase_label.text = phase
	_wave_label.text = ""
	_wave_bar_fill.size.x = 0
	_selected_slot = -1
	EventBus.defender_deselected.emit()
	_day_label.text = "Day %d" % GameState.day_number

func _on_sun_changed(amount: int) -> void:
	_sun_label.text = "☀ %d" % amount

func _on_gold_changed(amount: int) -> void:
	_gold_label.text = "G: %d" % amount

func _on_farm_hp_changed(hp: int, max_hp: int) -> void:
	var ratio := float(hp) / float(max_hp) if max_hp > 0 else 0.0
	_farm_hp_fill.size.x = 192.0 * ratio
	if ratio > 0.5:
		_farm_hp_fill.color = COLOR_HP_OK
	elif ratio > 0.2:
		_farm_hp_fill.color = COLOR_HP_WARN
	else:
		_farm_hp_fill.color = COLOR_HP_DANGER

func _on_wave_started(wave_idx: int, night: int) -> void:
	_wave_label.text = "Night %d · Wave %d" % [night, wave_idx]

func _on_inventory_changed() -> void:
	var seed_lbl := get_node_or_null("SeedLabel") as Label
	if seed_lbl:
		seed_lbl.text = "Seeds: %d" % GameState.get_inventory_count("turnip_seed")

func _make_label(text: String, pos: Vector2, font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.add_theme_font_size_override("font_size", font_size)
	return lbl
