class_name MovementComponent
extends Node

signal arrived_at_target
signal blocked

@export var speed: float = 60.0  # pixels per second

var target_x: float = 0.0
var moving: bool = false
var _blocked: bool = false

func _physics_process(delta: float) -> void:
	if not moving or _blocked:
		return
	var parent := get_parent() as Node2D
	if parent == null:
		return

	var dir := sign(target_x - parent.position.x)
	parent.position.x += dir * speed * delta

	if dir > 0 and parent.position.x >= target_x:
		parent.position.x = target_x
		moving = false
		arrived_at_target.emit()
	elif dir < 0 and parent.position.x <= target_x:
		parent.position.x = target_x
		moving = false
		arrived_at_target.emit()

func move_to_x(x: float) -> void:
	target_x = x
	moving = true
	_blocked = false

func set_blocked(value: bool) -> void:
	_blocked = value
	if value:
		blocked.emit()
