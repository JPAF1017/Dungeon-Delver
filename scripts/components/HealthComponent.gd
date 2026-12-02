class_name HealthComponent
extends Node

signal health_changed(current: int, max_value: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died()

@export var max_hp: int = 20
@export var current_hp: int = 20


func is_dead() -> bool:
	return current_hp <= 0


func take_damage(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return

	var previous_hp: int = current_hp
	current_hp = maxi(0, current_hp - amount)
	var actual_damage: int = previous_hp - current_hp

	damaged.emit(actual_damage)
	health_changed.emit(current_hp, max_hp)

	if current_hp == 0:
		died.emit()


func heal(amount: int) -> int:
	if amount <= 0 or current_hp <= 0:
		return 0

	var previous_hp: int = current_hp
	current_hp = mini(max_hp, current_hp + amount)
	var actual_healed: int = current_hp - previous_hp

	if actual_healed > 0:
		healed.emit(actual_healed)
		health_changed.emit(current_hp, max_hp)

	return actual_healed


func reset() -> void:
	current_hp = max_hp
	health_changed.emit(current_hp, max_hp)