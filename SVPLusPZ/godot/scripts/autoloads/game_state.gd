extends Node
## Authoritative source of all persistent gameplay state.
## Only this autoload holds gameplay truth. No node holds duplicates.

const CURRENT_SAVE_VERSION := 1

# --- Game progression ---
var day_number: int = 1
var phase: String = "DAY"
var weather: String = "clear"
var slot_id: int = 1

# --- Resources ---
var gold: int = 100
var energy: int = 100
var max_energy: int = 100
var sun: int = 50
var night_number: int = 0

# --- Farm health ---
var farm_hp: int = 100
var max_farm_hp: int = 100

# --- Inventory: {item_id: count} ---
var inventory: Dictionary = {}

# --- Serialisable runtime state (written by nodes, read at load) ---
var crop_states: Array = []
var defender_states: Array = []

# --- DataRegistry: loaded once at boot ---
var crops: Dictionary = {}
var defenders: Dictionary = {}
var enemies: Dictionary = {}
var waves: Array = []

func _ready() -> void:
	EventBus.crop_harvested.connect(_on_crop_harvested)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.day_phase_changed.connect(_on_phase_changed)
	EventBus.farm_damaged.connect(_on_farm_damaged)
	_load_data_registry()
	_init_default_inventory()

func _init_default_inventory() -> void:
	inventory = {"turnip_seed": 12}

func _load_data_registry() -> void:
	_load_dir("res://resources/crops/", crops)
	_load_dir("res://resources/defenders/", defenders)
	_load_dir("res://resources/enemies/", enemies)
	_load_waves()

func _load_dir(path: String, dict: Dictionary) -> void:
	var dir := DirAccess.open(path)
	if not dir:
		push_warning("GameState: cannot open %s" % path)
		return
	dir.list_dir_begin()
	var file := dir.get_next()
	while file != "":
		if file.ends_with(".tres"):
			var res: Resource = ResourceLoader.load(path + file)
			if res and "id" in res:
				dict[res.id] = res
		file = dir.get_next()

func _load_waves() -> void:
	waves.clear()
	var dir := DirAccess.open("res://resources/waves/")
	if not dir:
		return
	dir.list_dir_begin()
	var file := dir.get_next()
	var found: Array = []
	while file != "":
		if file.ends_with(".tres"):
			found.append(ResourceLoader.load("res://resources/waves/" + file))
		file = dir.get_next()
	found.sort_custom(func(a, b):
		if a.night_index != b.night_index:
			return a.night_index < b.night_index
		return a.id < b.id
	)
	waves = found

func _on_phase_changed(new_phase: String) -> void:
	phase = new_phase
	if new_phase == "NIGHT":
		night_number += 1
		sun = 50
		farm_hp = max_farm_hp
		EventBus.sun_changed.emit(sun)
		EventBus.farm_hp_changed.emit(farm_hp, max_farm_hp)
	if new_phase == "DAY":
		day_number += 1

func _on_crop_harvested(crop_id: String, yield_count: int) -> void:
	add_to_inventory(crop_id, yield_count)
	gold += yield_count * 10
	EventBus.gold_changed.emit(gold)

func _on_enemy_killed(enemy_data: Resource, _killer: Node) -> void:
	if enemy_data and "reward_gold" in enemy_data:
		gold += enemy_data.reward_gold
		EventBus.gold_changed.emit(gold)

func _on_farm_damaged(amount: int) -> void:
	farm_hp = max(0, farm_hp - amount)
	EventBus.farm_hp_changed.emit(farm_hp, max_farm_hp)
	if farm_hp <= 0:
		EventBus.farm_defeated.emit()

# --- Inventory helpers ---
func add_to_inventory(item_id: String, count: int) -> void:
	inventory[item_id] = inventory.get(item_id, 0) + count
	EventBus.inventory_changed.emit()

func remove_from_inventory(item_id: String, count: int) -> bool:
	var current: int = inventory.get(item_id, 0)
	if current < count:
		return false
	inventory[item_id] = current - count
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
	EventBus.inventory_changed.emit()
	return true

func get_inventory_count(item_id: String) -> int:
	return inventory.get(item_id, 0)

# --- Sun economy ---
func spend_sun(amount: int) -> bool:
	if sun < amount:
		return false
	sun -= amount
	EventBus.sun_changed.emit(sun)
	return true

func add_sun(amount: int) -> void:
	sun += amount
	EventBus.sun_changed.emit(sun)

# --- Data lookups ---
func get_crop(id: String) -> Resource:
	return crops.get(id, null)

func get_defender(id: String) -> Resource:
	return defenders.get(id, null)

func get_enemy(id: String) -> Resource:
	return enemies.get(id, null)

func get_waves_for_night(_night_idx: int) -> Array:
	# MVP: all 3 waves play every night in authored order. Post-MVP: vary by night.
	return waves.duplicate()
