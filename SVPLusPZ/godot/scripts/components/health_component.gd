class_name HealthComponent
extends Node

signal died
signal damaged(amount: int)

@export var max_hp: int = 100

var hp: int = 0

func _ready() -> void:
	hp = max_hp

func setup(max_hp_value: int) -> void:
	max_hp = max_hp_value
	hp = max_hp

func damage(amount: int) -> void:
	var effective := max(0, amount - _get_armor())
	hp = max(0, hp - effective)
	damaged.emit(effective)
	if hp <= 0:
		died.emit()

func heal(amount: int) -> void:
	hp = min(max_hp, hp + amount)

func is_alive() -> bool:
	return hp > 0

func get_hp_ratio() -> float:
	if max_hp <= 0:
		return 0.0
	return float(hp) / float(max_hp)

func _get_armor() -> int:
	# Armour can be exposed via parent if needed; default 0 here
	return 0
