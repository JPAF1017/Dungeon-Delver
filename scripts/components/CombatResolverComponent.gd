class_name CombatResolverComponent
extends Node

signal combat_resolved(monster: MonsterData, damage_taken: int, used_weapon: bool)

@export var weapon_slot: WeaponSlotComponent = null
@export var health: HealthComponent = null


func preview_damage(monster: MonsterData, use_weapon: bool) -> int:
	if monster == null:
		return 0
	if not use_weapon:
		return monster.power_value
	if weapon_slot == null or not weapon_slot.can_attack_monster(monster):
		return -1
	return maxi(0, monster.power_value - weapon_slot.equipped_weapon.power_value)


func fight_barehanded(monster: MonsterData) -> void:
	if monster == null or health == null or health.is_dead():
		return

	var damage: int = preview_damage(monster, false)
	health.take_damage(damage)
	combat_resolved.emit(monster, damage, false)


func fight_with_weapon(monster: MonsterData) -> bool:
	if monster == null or health == null or weapon_slot == null or health.is_dead():
		return false
	if not weapon_slot.can_attack_monster(monster):
		return false

	var damage: int = preview_damage(monster, true)
	health.take_damage(damage)
	if not health.is_dead():
		weapon_slot.record_kill(monster)

	combat_resolved.emit(monster, damage, true)
	return true