class_name GrowthComponent
extends Node

signal stage_changed(new_stage: int)
signal fully_grown

var current_stage: int = 0
var minutes_in_stage: int = 0
var _data: CropData = null
var _planted_at_min: int = 0

func setup(crop_data: CropData, planted_at_min: int, starting_stage: int = 0) -> void:
	_data = crop_data
	_planted_at_min = planted_at_min
	current_stage = starting_stage
	EventBus.minute_ticked.connect(_on_minute_ticked)

func _on_minute_ticked(in_game_minute: int) -> void:
	if _data == null:
		return
	if is_fully_grown():
		return

	var elapsed: int = in_game_minute - _planted_at_min
	var cumulative: int = 0
	for i in range(_data.stage_count()):
		cumulative += int(_data.stage_duration_minutes[i])
		if elapsed < cumulative:
			var new_stage := i
			if new_stage != current_stage:
				current_stage = new_stage
				stage_changed.emit(current_stage)
			return

	if not is_fully_grown():
		current_stage = _data.stage_count()
		stage_changed.emit(current_stage)
		fully_grown.emit()

func is_fully_grown() -> bool:
	if _data == null:
		return false
	return current_stage >= _data.stage_count()

func get_stage_label() -> String:
	if _data == null:
		return "?"
	if is_fully_grown():
		return "READY"
	return "Stage %d/%d" % [current_stage + 1, _data.stage_count()]
