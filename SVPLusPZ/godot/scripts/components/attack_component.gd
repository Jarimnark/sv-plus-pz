class_name AttackComponent
extends Node

signal fired(projectile: Node)

@export var fire_rate_s: float = 1.5
@export var damage: int = 20
@export var range_px: float = 960.0
@export var projectile_scene: PackedScene

var _timer: float = 0.0
var _target: Node = null
var _active: bool = true

func _process(delta: float) -> void:
	if not _active or _target == null:
		return
	if not is_instance_valid(_target):
		_target = null
		return

	_timer += delta
	if _timer >= fire_rate_s:
		_timer = 0.0
		_shoot()

func set_target(target: Node) -> void:
	_target = target

func clear_target() -> void:
	_target = null

func set_active(value: bool) -> void:
	_active = value
	if not value:
		_timer = 0.0

func _shoot() -> void:
	if projectile_scene == null:
		return
	var proj: Node = projectile_scene.instantiate()
	get_tree().current_scene.add_child(proj)
	proj.global_position = get_parent().global_position
	if proj.has_method("setup"):
		proj.setup(damage, range_px)
	fired.emit(proj)
