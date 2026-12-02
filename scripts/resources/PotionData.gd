@tool
class_name PotionData
extends EncounterData

const MIN_POWER: int = 2
const MAX_POWER: int = 10

enum PotionTier {
	MINOR,
	STANDARD,
	GREATER,
	GRAND,
}

@export var potion_tier: PotionTier = PotionTier.MINOR
@export var drink_sfx: AudioStream = null


func _init() -> void:
	encounter_type = EncounterType.POTION


func is_valid() -> bool:
	if not super.is_valid():
		return false
	if encounter_type != EncounterType.POTION:
		return false
	return power_value >= MIN_POWER and power_value <= MAX_POWER