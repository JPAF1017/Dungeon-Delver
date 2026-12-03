extends RefCounted


func run(runner: TestRunner) -> void:
	runner.begin_suite("PotionLimiterValidation")

	_test_first_heals_second_wasted_and_reset(runner)
	_test_full_hp_first_potion_consumes_turn_slot(runner)
	_test_null_guards(runner)


func _test_first_heals_second_wasted_and_reset(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var limiter: PotionLimiterComponent = PotionLimiterComponent.new()
	var signal_state: Dictionary = {"healed_count": 0, "last_healed": -1, "wasted_count": 0}

	limiter.potion_healed.connect(func(_potion: PotionData, amount: int) -> void:
		signal_state["healed_count"] += 1
		signal_state["last_healed"] = amount
	)
	limiter.potion_wasted.connect(func(_potion: PotionData) -> void:
		signal_state["wasted_count"] += 1
	)

	health.take_damage(10)
	var first_potion: PotionData = _make_potion(6)
	var second_potion: PotionData = _make_potion(5)

	var healed_first: int = limiter.attempt_drink(first_potion, health)
	runner.check_eq(healed_first, 6, "First potion heals 6 HP")
	runner.check_eq(health.current_hp, 16, "HP updates to 16")
	runner.check(limiter.used_potion_this_turn, "used_potion_this_turn flips true")
	runner.check_eq(signal_state["healed_count"], 1, "potion_healed emitted once")
	runner.check_eq(signal_state["last_healed"], 6, "potion_healed reports 6")

	var healed_second: int = limiter.attempt_drink(second_potion, health)
	runner.check_eq(healed_second, 0, "Second potion in same room heals 0")
	runner.check_eq(health.current_hp, 16, "HP unchanged after wasted potion")
	runner.check_eq(signal_state["wasted_count"], 1, "potion_wasted emitted once")

	limiter.reset_turn()
	runner.check(not limiter.used_potion_this_turn, "reset_turn() clears used_potion_this_turn")

	var next_turn_heal: int = limiter.attempt_drink(second_potion, health)
	runner.check_eq(next_turn_heal, 4, "Next room potion heals and clamps at 20 (4 restored)")
	runner.check_eq(health.current_hp, 20, "HP reaches max 20")

	limiter.free()
	health.free()


func _test_full_hp_first_potion_consumes_turn_slot(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var limiter: PotionLimiterComponent = PotionLimiterComponent.new()
	var state: Dictionary = {"healed_events": 0, "wasted_events": 0}

	limiter.potion_healed.connect(func(_potion: PotionData, _amount: int) -> void:
		state["healed_events"] += 1
	)
	limiter.potion_wasted.connect(func(_potion: PotionData) -> void:
		state["wasted_events"] += 1
	)

	var first: PotionData = _make_potion(4)
	var second: PotionData = _make_potion(4)

	runner.check_eq(limiter.attempt_drink(first, health), 0, "First potion at 20/20 HP restores 0")
	runner.check(limiter.used_potion_this_turn, "First potion at full HP still marks turn slot used")
	runner.check_eq(state["healed_events"], 1, "First potion at full HP emits potion_healed(potion, 0)")
	runner.check_eq(state["wasted_events"], 0, "First potion at full HP is not flagged as wasted")

	limiter.attempt_drink(second, health)
	runner.check_eq(state["wasted_events"], 1, "Second potion after full-HP drink emits potion_wasted")

	limiter.free()
	health.free()


func _test_null_guards(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var limiter: PotionLimiterComponent = PotionLimiterComponent.new()
	var potion: PotionData = _make_potion(5)

	runner.check_eq(limiter.attempt_drink(null, health), 0, "Null potion returns 0")
	runner.check_eq(limiter.attempt_drink(potion, null), 0, "Null health returns 0")
	runner.check(not limiter.used_potion_this_turn, "Null calls do not consume turn potion slot")

	limiter.free()
	health.free()


func _make_potion(power: int) -> PotionData:
	var potion: PotionData = PotionData.new()
	potion.id = StringName("test_potion_%d" % power)
	potion.display_name = "Potion %d" % power
	potion.power_value = power
	return potion