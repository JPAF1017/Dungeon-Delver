class_name CombatPrompt
extends ColorRect

signal weapon_chosen(slot_index: int)
signal barehanded_chosen(slot_index: int)
signal cancelled()

@onready var _title_label: Label = %TitleLabel
@onready var _detail_label: Label = %DetailLabel
@onready var _weapon_button: Button = %WeaponButton
@onready var _barehanded_button: Button = %BarehandedButton
@onready var _cancel_button: Button = %CancelButton

var _pending_slot_index: int = -1


func _ready() -> void:
	_weapon_button.pressed.connect(_on_weapon_pressed)
	_barehanded_button.pressed.connect(_on_barehanded_pressed)
	_cancel_button.pressed.connect(_on_cancel_pressed)
	visible = false


func open_for_monster(
	slot_index: int,
	monster: MonsterData,
	weapon_slot: WeaponSlotComponent,
	combat: CombatResolverComponent
) -> void:
	if monster == null or combat == null:
		return

	_pending_slot_index = slot_index
	_title_label.text = "%s (PWR %d)" % [monster.display_name, monster.power_value]

	var bare_damage: int = combat.preview_damage(monster, false)
	_barehanded_button.text = "Fight Barehanded (-%d HP)" % bare_damage

	var armed_damage: int = combat.preview_damage(monster, true)
	if armed_damage >= 0 and weapon_slot != null and weapon_slot.equipped_weapon != null:
		var weapon: WeaponData = weapon_slot.equipped_weapon
		_weapon_button.disabled = false
		_weapon_button.text = "Fight with %s (-%d HP)" % [weapon.display_name, armed_damage]
		_detail_label.text = "Equipped PWR %d · Choose how to engage:" % weapon.power_value
	else:
		_weapon_button.disabled = true
		if weapon_slot == null or weapon_slot.equipped_weapon == null:
			_weapon_button.text = "Fight with Weapon (No Weapon)"
			_detail_label.text = "No weapon equipped. Fight barehanded or cancel."
		else:
			var op: String = "<" if weapon_slot.strict_descending else "<="
			var cap: int = weapon_slot.get_last_slain_power()
			_weapon_button.text = "Fight with %s (Locked)" % weapon_slot.equipped_weapon.display_name
			_detail_label.text = "Weapon degraded: target power must be %s %d (monster is %d)." % [
				op,
				cap,
				monster.power_value,
			]

	visible = true


func close() -> void:
	_pending_slot_index = -1
	visible = false


func _on_weapon_pressed() -> void:
	var slot_index: int = _pending_slot_index
	close()
	if slot_index >= 0:
		weapon_chosen.emit(slot_index)


func _on_barehanded_pressed() -> void:
	var slot_index: int = _pending_slot_index
	close()
	if slot_index >= 0:
		barehanded_chosen.emit(slot_index)


func _on_cancel_pressed() -> void:
	close()
	cancelled.emit()