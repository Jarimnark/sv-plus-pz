class_name PauseMenu
extends Control

func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	visible = false
	EventBus.pause_toggled.connect(_on_pause_toggled)
	_build_ui()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := ColorRect.new()
	panel.color = Color(0.12, 0.10, 0.24)
	panel.position = Vector2(440, 250)
	panel.size = Vector2(400, 300)
	add_child(panel)

	var title := Label.new()
	title.text = "PAUSED"
	title.position = Vector2(555, 270)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color.WHITE)
	add_child(title)

	var btn_resume := _make_button("Resume", Vector2(490, 340))
	btn_resume.pressed.connect(_resume)
	add_child(btn_resume)

	var btn_save := _make_button("Save Game", Vector2(490, 400))
	btn_save.pressed.connect(func(): EventBus.save_requested.emit(); _resume())
	add_child(btn_save)

	var btn_menu := _make_button("Main Menu", Vector2(490, 460))
	btn_menu.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	add_child(btn_menu)

func _make_button(text: String, pos: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = Vector2(300, 48)
	btn.add_theme_font_size_override("font_size", 18)
	return btn

func _on_pause_toggled(currently_paused: bool) -> void:
	if currently_paused:
		get_tree().paused = false
		visible = false
	else:
		get_tree().paused = true
		visible = true

func _resume() -> void:
	get_tree().paused = false
	visible = false
