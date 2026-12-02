@tool
class_name WeaponData
extends EncounterData

const MIN_POWER: int = 2
const MAX_POWER: int = 10

enum WeaponClass {
	DAGGER,
	SWORD,
	AXE,
	MACE,
	SPEAR,
	GREATSWORD,
}

@export var weapon_class: WeaponClass = WeaponClass.DAGGER
@export var equip_sfx: AudioStream = null
@export var slash_sfx: AudioStream = null


func _init() -> void:
	encounter_type = EncounterType.WEAPON


func is_valid() -> bool:
	if not super.is_valid():
		return false
	if encounter_type != EncounterType.WEAPON:
		return false
	return power_value >= MIN_POWER and power_value <= MAX_POWER