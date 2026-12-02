class_name WeaponSlotComponent
extends Node

signal weapon_equipped(weapon: WeaponData, discarded_items: Array[EncounterData])
signal monster_stacked(monster: MonsterData, new_power_cap: int)

@export var strict_descending: bool = true

var equipped_weapon: WeaponData = null
var slain_monsters: Array[MonsterData] = []


func equip(weapon: WeaponData) -> void:
	if weapon == null:
		return

	var discarded_items: Array[EncounterData] = []
	if equipped_weapon != null:
		discarded_items.append(equipped_weapon)
	for monster: MonsterData in slain_monsters:
		discarded_items.append(monster)

	equipped_weapon = weapon
	slain_monsters.clear()
	weapon_equipped.emit(equipped_weapon, discarded_items)


func get_last_slain_power() -> int:
	if slain_monsters.is_empty():
		return 0
	return slain_monsters[slain_monsters.size() - 1].power_value


func can_attack_monster(monster: MonsterData) -> bool:
	if equipped_weapon == null or monster == null:
		return false
	if slain_monsters.is_empty():
		return true

	var last_power: int = get_last_slain_power()
	if strict_descending:
		return monster.power_value < last_power
	return monster.power_value <= last_power


func record_kill(monster: MonsterData) -> bool:
	if not can_attack_monster(monster):
		return false

	slain_monsters.append(monster)
	monster_stacked.emit(monster, monster.power_value)
	return true


func clear() -> void:
	equipped_weapon = null
	slain_monsters.clear()