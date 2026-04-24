class_name WaveDirector
extends Node
## Reads WaveData resources and spawns enemies on the correct lanes at the right time.
## Emits all_waves_cleared when every wave is done and no enemies remain alive.

var _lanes: Array = []
var _wave_queue: Array = []
var _current_wave: WaveData = null
var _wave_index: int = 0
var _wave_timer: float = 0.0
var _pending_spawns: Array = []
var _running: bool = false
var _night: int = 1
var _waiting_for_next: bool = false

func setup(lanes: Array, night_number: int) -> void:
	_lanes = lanes
	_night = night_number
	var all_waves := GameState.get_waves_for_night(night_number)
	_wave_queue = all_waves.duplicate()
	EventBus.enemy_killed.connect(_on_enemy_killed)

func start() -> void:
	if _wave_queue.is_empty():
		EventBus.all_waves_cleared.emit()
		return
	_running = true
	_start_next_wave()

func _start_next_wave() -> void:
	_waiting_for_next = false
	if _wave_queue.is_empty():
		_current_wave = null
		_check_all_cleared()
		return

	_current_wave = _wave_queue.pop_front()
	_wave_timer = 0.0
	_pending_spawns = _current_wave.spawns.duplicate()
	_wave_index += 1
	EventBus.wave_started.emit(_wave_index, _night)

func _process(delta: float) -> void:
	if not _running or _current_wave == null:
		return

	_wave_timer += delta

	var remaining: Array = []
	for entry in _pending_spawns:
		if _wave_timer >= entry.at_second:
			_do_spawn(entry)
		else:
			remaining.append(entry)
	_pending_spawns = remaining

	# Move to the next wave once all scheduled spawns for this wave have fired
	if _pending_spawns.is_empty() and not _waiting_for_next:
		_waiting_for_next = true
		_current_wave = null
		get_tree().create_timer(3.5).timeout.connect(_start_next_wave)

func _do_spawn(entry: WaveSpawnEntry) -> void:
	var lane_idx: int = clamp(entry.lane, 0, _lanes.size() - 1)
	var lane: Lane = _lanes[lane_idx]
	var enemy_data: EnemyData = GameState.get_enemy(entry.enemy_id) as EnemyData
	if enemy_data == null:
		push_warning("WaveDirector: unknown enemy id '%s'" % entry.enemy_id)
		return
	for _i in range(entry.count):
		lane.spawn_enemy(enemy_data)

func _on_enemy_killed(_data: Resource, _killer: Node) -> void:
	_check_all_cleared()

func _check_all_cleared() -> void:
	if _running and _wave_queue.is_empty() and _current_wave == null and _pending_spawns.is_empty():
		var alive := 0
		for lane: Lane in _lanes:
			if is_instance_valid(lane):
				alive += lane.get_alive_enemy_count()
		if alive == 0:
			_running = false
			EventBus.all_waves_cleared.emit()
