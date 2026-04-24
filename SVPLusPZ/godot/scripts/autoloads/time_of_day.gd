extends Node
## Drives the day/night clock and phase transitions.
## Emits day_phase_changed on EventBus whenever the phase changes.

const PHASE_DURATIONS: Dictionary = {
	"DAY": 90.0,
	"DUSK": 12.0,
	"NIGHT": -1.0,  # ends via signal, not timer
	"DAWN": 6.0,
}

const MINUTES_PER_SECOND := 3.0

var current_phase: String = "DAY"
var phase_timer: float = 0.0
var in_game_minute: int = 0
var running: bool = false

var _minute_accumulator: float = 0.0
var _night_ended: bool = false

func _ready() -> void:
	EventBus.all_waves_cleared.connect(_on_all_waves_cleared)
	EventBus.farm_defeated.connect(_on_farm_defeated)

func resume() -> void:
	running = true
	_night_ended = false
	EventBus.day_phase_changed.emit(current_phase)

func stop() -> void:
	running = false

func _process(delta: float) -> void:
	if not running:
		return

	if current_phase == "DAY":
		_minute_accumulator += delta * MINUTES_PER_SECOND
		while _minute_accumulator >= 1.0:
			_minute_accumulator -= 1.0
			in_game_minute += 1
			EventBus.minute_ticked.emit(in_game_minute)

	var duration: float = PHASE_DURATIONS.get(current_phase, -1.0)
	if duration > 0.0:
		phase_timer += delta
		if phase_timer >= duration:
			_advance_phase()

func _advance_phase() -> void:
	phase_timer = 0.0
	match current_phase:
		"DAY":
			_set_phase("DUSK")
		"DUSK":
			_set_phase("NIGHT")
		"DAWN":
			in_game_minute = 0
			_minute_accumulator = 0.0
			_night_ended = false
			_set_phase("DAY")

func _set_phase(new_phase: String) -> void:
	current_phase = new_phase
	EventBus.day_phase_changed.emit(new_phase)

func _on_all_waves_cleared() -> void:
	if current_phase == "NIGHT" and not _night_ended:
		_night_ended = true
		get_tree().create_timer(2.0).timeout.connect(func(): _set_phase("DAWN"))

func _on_farm_defeated() -> void:
	if current_phase == "NIGHT" and not _night_ended:
		_night_ended = true
		get_tree().create_timer(1.5).timeout.connect(func(): _set_phase("DAWN"))

func get_day_progress() -> float:
	var duration: float = PHASE_DURATIONS.get(current_phase, 1.0)
	if duration <= 0.0:
		return 0.0
	return clampf(phase_timer / duration, 0.0, 1.0)
