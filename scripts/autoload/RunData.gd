extends Node

var current_seed: int = 0
var turn_count: int = 0
var avoided_last_room: bool = false
var potion_used_this_turn: bool = false
var strict_weapon_degradation: bool = true


func start_new_run(seed_value: int = -1, strict_rule: bool = true) -> void:
	reset()
	strict_weapon_degradation = strict_rule

	if seed_value >= 0:
		current_seed = seed_value
	else:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.randomize()
		current_seed = rng.randi_range(1, 2147483647)

	EventBus.run_started.emit(current_seed)


func advance_turn(did_flee: bool) -> void:
	turn_count += 1
	avoided_last_room = did_flee
	potion_used_this_turn = false


func reset() -> void:
	current_seed = 0
	turn_count = 0
	avoided_last_room = false
	potion_used_this_turn = false
	strict_weapon_degradation = true