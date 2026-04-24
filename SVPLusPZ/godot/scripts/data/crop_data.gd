class_name CropData
extends ItemData

@export var seed_price: int = 10
@export var harvest_price: int = 20
## Game-minutes to stay in each growth stage. Length = number of stages.
@export var stage_duration_minutes: Array = [4, 4, 4]
## Bitflags: Spring=1, Summer=2, Fall=4, Winter=8. 15 = all seasons.
@export var season_flags: int = 15
@export var water_required: bool = false
@export var yield_min: int = 1
@export var yield_max: int = 3
## Optional link to a PlantDefenderData id if crop doubles as a combat plant.
@export var defensive_property_id: String = ""

func total_growth_minutes() -> int:
	var total: int = 0
	for d in stage_duration_minutes:
		total += int(d)
	return total

func stage_count() -> int:
	return stage_duration_minutes.size()
