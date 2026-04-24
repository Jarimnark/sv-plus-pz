extends Node
## Stub audio director for MVP. Reacts to phase signals, no actual audio yet.

var current_phase: String = ""

func _ready() -> void:
	EventBus.day_phase_changed.connect(_on_phase_changed)

func _on_phase_changed(phase: String) -> void:
	current_phase = phase
