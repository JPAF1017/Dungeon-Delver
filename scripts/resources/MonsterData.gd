@tool
class_name MonsterData
extends EncounterData

const MIN_POWER: int = 2
const MAX_POWER: int = 14

enum Faction {
	BEAST,
	UNDEAD,
}

@export var faction: Faction = Faction.BEAST
@export var attack_sfx: AudioStream = null


func _init() -> void:
	encounter_type = EncounterType.MONSTER


func is_valid() -> bool:
	if not super.is_valid():
		return false
	if encounter_type != EncounterType.MONSTER:
		return false
	return power_value >= MIN_POWER and power_value <= MAX_POWER