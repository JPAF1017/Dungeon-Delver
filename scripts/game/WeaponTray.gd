class_name WeaponTray
extends PanelContainer

@onready var _weapon_label: Label = %WeaponLabel
@onready var _cap_label: Label = %CapLabel
@onready var _trophy_label: Label = %TrophyLabel

var _pending_slot: WeaponSlotComponent = null


func _ready() -> void:
	if _pending_slot != null:
		update_from_slot(_pending_slot)
	else:
		_show_unarmed()


func update_from_slot(slot: WeaponSlotComponent) -> void:
	_pending_slot = slot
	if not is_node_ready():
		return

	if slot == null or slot.equipped_weapon == null:
		_show_unarmed()
		return

	var weapon: WeaponData = slot.equipped_weapon
	_weapon_label.text = "Weapon: %s (PWR %d)" % [weapon.display_name, weapon.power_value]

	var cap: int = slot.get_last_slain_power()
	if cap == 0:
		_cap_label.text = "Target Cap: Any Monster (Fresh)"
	else:
		var op: String = "<" if slot.strict_descending else "<="
		_cap_label.text = "Target Cap: %s %d" % [op, cap]

	if slot.slain_monsters.is_empty():
		_trophy_label.text = "Trophies: None"
		return

	var powers: PackedStringArray = []
	for monster: MonsterData in slot.slain_monsters:
		powers.append(str(monster.power_value))
	_trophy_label.text = "Trophies (%d): %s" % [slot.slain_monsters.size(), " → ".join(powers)]


func _show_unarmed() -> void:
	_weapon_label.text = "Weapon: None (Unarmed)"
	_cap_label.text = "Target Cap: —"
	_trophy_label.text = "Trophies: None"