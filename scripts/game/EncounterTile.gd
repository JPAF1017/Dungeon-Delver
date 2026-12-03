class_name EncounterTile
extends Button

signal tile_pressed(slot_index: int)

const COLOR_MONSTER: Color = Color(0.90, 0.36, 0.36, 1.0)
const COLOR_WEAPON: Color = Color(0.90, 0.74, 0.34, 1.0)
const COLOR_POTION: Color = Color(0.36, 0.82, 0.52, 1.0)
const COLOR_EMPTY: Color = Color(0.35, 0.35, 0.35, 0.60)
const COLOR_POTION_WASTED: Color = Color(0.58, 0.52, 0.36, 0.85)

var slot_index: int = -1
var encounter_data: EncounterData = null
var _warning_text: String = ""

@onready var _type_label: Label = %TypeLabel
@onready var _name_label: Label = %NameLabel
@onready var _power_label: Label = %PowerLabel
@onready var _warning_label: Label = %WarningLabel


func _ready() -> void:
	pressed.connect(_on_pressed)
	_refresh_visuals()


func setup(index: int) -> void:
	slot_index = index


func set_encounter(data: EncounterData) -> void:
	encounter_data = data
	_warning_text = ""
	if is_node_ready():
		_refresh_visuals()


func set_warning(warning_text: String) -> void:
	_warning_text = warning_text
	if is_node_ready():
		_refresh_visuals()


func set_interactable(enabled: bool) -> void:
	disabled = (not enabled) or (encounter_data == null)


func clear_tile() -> void:
	set_encounter(null)


func _refresh_visuals() -> void:
	if encounter_data == null:
		disabled = true
		self_modulate = COLOR_EMPTY
		_type_label.text = "EMPTY"
		_name_label.text = "—"
		_power_label.text = ""
		_warning_label.text = ""
		_warning_label.visible = false
		return
	disabled = false
	_type_label.text = _format_type_label(encounter_data)
	_name_label.text = encounter_data.display_name
	_power_label.text = "PWR %d" % encounter_data.power_value
	var has_warning: bool = not _warning_text.is_empty()
	_warning_label.text = _warning_text
	_warning_label.visible = has_warning
	if has_warning and encounter_data.encounter_type == EncounterData.EncounterType.POTION:
		self_modulate = COLOR_POTION_WASTED
	else:
		self_modulate = _get_type_color(encounter_data.encounter_type)


func _format_type_label(data: EncounterData) -> String:
	if data is MonsterData:
		var monster: MonsterData = data as MonsterData
		var faction_name: String = "BEAST" if monster.faction == MonsterData.Faction.BEAST else "UNDEAD"
		return "MONSTER · %s" % faction_name
	if data.encounter_type == EncounterData.EncounterType.WEAPON:
		return "WEAPON"
	if data.encounter_type == EncounterData.EncounterType.POTION:
		return "POTION"
	return "ENCOUNTER"


func _get_type_color(encounter_type: EncounterData.EncounterType) -> Color:
	match encounter_type:
		EncounterData.EncounterType.MONSTER:
			return COLOR_MONSTER
		EncounterData.EncounterType.WEAPON:
			return COLOR_WEAPON
		EncounterData.EncounterType.POTION:
			return COLOR_POTION
		_:
			return COLOR_EMPTY


func _on_pressed() -> void:
	if encounter_data == null or slot_index < 0:
		return
	tile_pressed.emit(slot_index)