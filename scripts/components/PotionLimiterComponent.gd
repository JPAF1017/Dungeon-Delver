class_name PotionLimiterComponent
extends Node

signal potion_healed(potion: PotionData, amount_healed: int)
signal potion_wasted(potion: PotionData)

var used_potion_this_turn: bool = false


func attempt_drink(potion: PotionData, health: HealthComponent) -> int:
	if potion == null or health == null:
		return 0

	if used_potion_this_turn:
		potion_wasted.emit(potion)
		return 0

	used_potion_this_turn = true
	var amount_healed: int = health.heal(potion.power_value)
	potion_healed.emit(potion, amount_healed)
	return amount_healed


func reset_turn() -> void:
	used_potion_this_turn = false