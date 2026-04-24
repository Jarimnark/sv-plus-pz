extends Node
## Central signal router. All cross-system communication goes through here.
## Add a signal here before any two systems reference each other.

# --- Phase signals ---
signal day_phase_changed(new_phase: String)
signal minute_ticked(in_game_minute: int)

# --- Farm signals ---
signal crop_planted(crop_id: String, tile_id: String)
signal crop_harvested(crop_id: String, yield_count: int)

# --- Combat signals ---
signal enemy_spawned(enemy: Node)
signal enemy_killed(enemy_data: Resource, killer: Node)
signal wave_started(wave_index: int, night: int)
signal wave_cleared(wave_index: int)
signal all_waves_cleared
signal farm_damaged(amount: int)
signal farm_defeated

# --- Economy signals ---
signal sun_changed(new_amount: int)
signal gold_changed(new_amount: int)
signal farm_hp_changed(new_hp: int, max_hp: int)
signal seeds_changed(crop_id: String, new_count: int)

# --- UI signals ---
signal inventory_changed
signal defender_selected(defender_data: Resource)
signal defender_deselected
signal pause_toggled(is_paused: bool)

# --- Save signals ---
signal save_requested
signal save_loaded
