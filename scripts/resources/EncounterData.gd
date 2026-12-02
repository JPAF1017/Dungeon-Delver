@tool
class_name EncounterData
extends Resource

enum EncounterType {
    MONSTER,
    WEAPON,
    POTION
}

@export var id: StringName = &""
@export var display_name: String = ""
@export var encounter_type: EncounterType = EncounterType.MONSTER
@export var power_value: int = 2
@export var illustration: Texture2D = null
@export_multiline var flavor_text: String = ""


func is_valid() -> bool:
	if id.is_empty():
		return false
	if display_name.strip_edges().is_empty():
		return false
	if power_value <= 0:
		return false
	return true