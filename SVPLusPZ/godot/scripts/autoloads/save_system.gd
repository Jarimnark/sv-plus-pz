extends Node
## Handles save/load with JSON format, versioned from v1.
## Write path uses atomic tmp→rename to avoid corruption.

const SAVE_DIR := "user://saves/"
const SAVE_VERSION := 1

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	EventBus.save_requested.connect(_on_save_requested)
	EventBus.day_phase_changed.connect(_on_phase_changed)

func _on_save_requested() -> void:
	save_slot(GameState.slot_id)

func _on_phase_changed(phase: String) -> void:
	if phase == "DAWN":
		save_slot(GameState.slot_id)

func save_slot(slot_id: int) -> bool:
	var data := _build_save_data(slot_id)
	var json_str := JSON.stringify(data, "\t")
	var path := SAVE_DIR + "slot_%d.save" % slot_id
	var tmp_path := path + ".tmp"

	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if not file:
		push_error("SaveSystem: cannot write %s" % tmp_path)
		return false
	file.store_string(json_str)
	file.close()

	if FileAccess.file_exists(path):
		var bak := path + ".bak1"
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(path, bak)

	DirAccess.rename_absolute(tmp_path, path)
	return true

func load_slot(slot_id: int) -> bool:
	var path := SAVE_DIR + "slot_%d.save" % slot_id
	if not FileAccess.file_exists(path):
		return false

	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return false
	var json_str := file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_str)
	if not parsed is Dictionary:
		push_error("SaveSystem: corrupt save at %s" % path)
		return false

	_apply_save_data(parsed)
	EventBus.save_loaded.emit()
	return true

func has_save(slot_id: int) -> bool:
	return FileAccess.file_exists(SAVE_DIR + "slot_%d.save" % slot_id)

func _build_save_data(slot_id: int) -> Dictionary:
	return {
		"schema_version": SAVE_VERSION,
		"saved_at_iso": Time.get_datetime_string_from_system(),
		"slot_id": slot_id,
		"game": {
			"day_number": GameState.day_number,
			"phase": "DAY",
			"gold": GameState.gold,
			"energy": GameState.energy,
			"weather": GameState.weather,
		},
		"farm": {
			"crops": GameState.crop_states.duplicate(true),
			"defenders": GameState.defender_states.duplicate(true),
		},
		"inventory": _serialise_inventory(),
		"relationships": {},
		"world_flags": {},
	}

func _serialise_inventory() -> Array:
	var result: Array = []
	for item_id: String in GameState.inventory:
		result.append({"item_id": item_id, "count": GameState.inventory[item_id]})
	return result

func _apply_save_data(data: Dictionary) -> void:
	var game: Dictionary = data.get("game", {})
	GameState.day_number = game.get("day_number", 1)
	GameState.gold = game.get("gold", 100)
	GameState.energy = game.get("energy", 100)
	GameState.weather = game.get("weather", "clear")
	GameState.phase = "DAY"

	GameState.inventory.clear()
	for entry: Dictionary in data.get("inventory", []):
		GameState.inventory[entry["item_id"]] = entry["count"]

	var farm: Dictionary = data.get("farm", {})
	GameState.crop_states = farm.get("crops", [])
	GameState.defender_states = farm.get("defenders", [])
