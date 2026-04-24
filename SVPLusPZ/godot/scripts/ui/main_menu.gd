class_name MainMenu
extends Control

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.165, 0.149, 0.278)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "SVPlusPZ"
	title.position = Vector2(440, 180)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.98, 0.78, 0.46))
	add_child(title)

	var sub := Label.new()
	sub.text = "Cozy farming meets lane defense"
	sub.position = Vector2(430, 260)
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.75, 0.87, 0.59))
	add_child(sub)

	var btn_new := _make_button("New Game", Vector2(490, 360))
	btn_new.pressed.connect(_on_new_game)
	add_child(btn_new)

	var btn_load := _make_button("Continue", Vector2(490, 430))
	btn_load.disabled = not SaveSystem.has_save(1)
	btn_load.pressed.connect(_on_load_game)
	add_child(btn_load)

	var btn_quit := _make_button("Quit", Vector2(490, 500))
	btn_quit.pressed.connect(func(): get_tree().quit())
	add_child(btn_quit)

	var hint := Label.new()
	hint.text = "Debug: F1 = skip phase | F2 = give 10 seeds + 100 sun"
	hint.position = Vector2(380, 680)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	add_child(hint)

func _make_button(text: String, pos: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = Vector2(300, 55)
	btn.add_theme_font_size_override("font_size", 22)
	return btn

func _on_new_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_load_game() -> void:
	if SaveSystem.load_slot(1):
		get_tree().change_scene_to_file("res://scenes/main.tscn")
