extends Node
## Root of the main game scene. Assembles farm, arena, HUD, and starts the clock.

func _ready() -> void:
	_build_scene_tree()
	TimeOfDay.resume()

func _build_scene_tree() -> void:
	# --- Game node (2D gameplay) ---
	var game := Node2D.new()
	game.name = "Game"
	add_child(game)

	var farm := Farm.new()
	farm.name = "Farm"
	# Centre the 8×4 grid (640 px wide) horizontally, leave 80 px for HUD at top
	farm.position = Vector2((1280 - 8 * 80) / 2.0, 90)
	game.add_child(farm)

	var arena := CombatArena.new()
	arena.name = "CombatArena"
	arena.position = Vector2.ZERO
	game.add_child(arena)

	# --- UI root (CanvasLayer so it sits above 2D world) ---
	var ui_root := CanvasLayer.new()
	ui_root.name = "UIRoot"
	add_child(ui_root)

	var hud := HUD.new()
	hud.name = "HUD"
	ui_root.add_child(hud)

	var pause_menu := PauseMenu.new()
	pause_menu.name = "PauseMenu"
	ui_root.add_child(pause_menu)
