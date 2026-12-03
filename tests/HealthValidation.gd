extends RefCounted


func run(runner: TestRunner) -> void:
	runner.begin_suite("HealthValidation")

	_test_damage_and_healing_clamping(runner)
	_test_lethal_damage_and_post_death_guards(runner)
	_test_non_positive_inputs_and_reset(runner)


func _test_damage_and_healing_clamping(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var signal_state: Dictionary = {"damaged": 0, "healed": 0, "changes": 0, "last_hp": -1}
	health.damaged.connect(func(amount: int) -> void:
		signal_state["damaged"] = amount
	)
	health.healed.connect(func(amount: int) -> void:
		signal_state["healed"] = amount
	)
	health.health_changed.connect(func(current: int, _max_val: int) -> void:
		signal_state["changes"] += 1
		signal_state["last_hp"] = current
	)

	runner.check_eq(health.current_hp, 20, "Initial HP is 20")
	runner.check(not health.is_dead(), "Initial state is alive")

	health.take_damage(7)
	runner.check_eq(health.current_hp, 13, "HP drops to 13 after 7 damage")
	runner.check_eq(signal_state["damaged"], 7, "damaged emits actual damage 7")
	runner.check_eq(signal_state["last_hp"], 13, "health_changed emits 13")

	var restored: int = health.heal(10)
	runner.check_eq(restored, 7, "heal(10) from 13 clamps to 7 restored")
	runner.check_eq(health.current_hp, 20, "HP clamps at max_hp 20")
	runner.check_eq(signal_state["healed"], 7, "healed emits actual restored amount 7")

	var changes_before: int = signal_state["changes"]
	var full_restore: int = health.heal(5)
	runner.check_eq(full_restore, 0, "heal(5) at full HP restores 0")
	runner.check_eq(signal_state["changes"], changes_before, "No health_changed emitted when already full")

	health.free()


func _test_lethal_damage_and_post_death_guards(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var state: Dictionary = {"died_count": 0, "last_damage": 0}
	health.died.connect(func() -> void:
		state["died_count"] += 1
	)
	health.damaged.connect(func(amount: int) -> void:
		state["last_damage"] = amount
	)

	health.take_damage(15)
	health.take_damage(12)
	runner.check_eq(health.current_hp, 0, "Lethal damage clamps HP to 0")
	runner.check(health.is_dead(), "is_dead() is true at 0 HP")
	runner.check_eq(state["last_damage"], 5, "damaged emits clamped actual HP lost (5)")
	runner.check_eq(state["died_count"], 1, "died emits once on reaching 0 HP")

	health.take_damage(4)
	runner.check_eq(state["died_count"], 1, "Additional damage after death does not re-emit died")
	runner.check_eq(health.heal(10), 0, "Cannot heal while dead")
	runner.check_eq(health.current_hp, 0, "HP remains 0 after post-death heal attempt")

	health.free()


func _test_non_positive_inputs_and_reset(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var state: Dictionary = {"changes": 0}
	health.health_changed.connect(func(_current: int, _max_val: int) -> void:
		state["changes"] += 1
	)

	health.take_damage(0)
	health.take_damage(-5)
	runner.check_eq(health.heal(0), 0, "heal(0) returns 0")
	runner.check_eq(health.heal(-3), 0, "heal(-3) returns 0")
	runner.check_eq(state["changes"], 0, "Non-positive inputs emit no health_changed")

	health.take_damage(12)
	health.reset()
	runner.check_eq(health.current_hp, 20, "reset() restores HP to max_hp")
	runner.check(not health.is_dead(), "reset() restores alive state")

	health.free()