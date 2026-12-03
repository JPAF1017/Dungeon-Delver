extends RefCounted


func run(runner: TestRunner) -> void:
	runner.begin_suite("WeaponDegradationValidation")

	_test_unarmed_and_fresh_weapon(runner)
	_test_strict_descending_degradation(runner)
	_test_relaxed_descending_toggle(runner)
	_test_weapon_swap_discards_old_gear_and_clear(runner)


func _test_unarmed_and_fresh_weapon(runner: TestRunner) -> void:
	var slot: WeaponSlotComponent = WeaponSlotComponent.new()
	var dragon: MonsterData = _make_monster(14)

	runner.check_eq(slot.get_last_slain_power(), 0, "Unarmed last slain power is 0")
	runner.check(not slot.can_attack_monster(dragon), "Unarmed cannot attack monster")
	runner.check(not slot.record_kill(dragon), "Unarmed record_kill returns false")

	var dagger: WeaponData = _make_weapon(3)
	slot.equip(dagger)
	runner.check_eq(slot.get_last_slain_power(), 0, "Fresh weapon has no cap (0)")
	runner.check(slot.can_attack_monster(dragon), "Fresh weapon can attack power 14 monster")

	var stack_state: Dictionary = {"count": 0, "cap": -1}
	slot.monster_stacked.connect(func(_monster: MonsterData, new_cap: int) -> void:
		stack_state["count"] += 1
		stack_state["cap"] = new_cap
	)
	runner.check(slot.record_kill(dragon), "Fresh weapon records power 14 kill")
	runner.check_eq(slot.get_last_slain_power(), 14, "Last slain power updates to 14")
	runner.check_eq(stack_state["count"], 1, "monster_stacked emitted once")
	runner.check_eq(stack_state["cap"], 14, "monster_stacked reports new cap 14")

	slot.free()


func _test_strict_descending_degradation(runner: TestRunner) -> void:
	var slot: WeaponSlotComponent = WeaponSlotComponent.new()
	slot.strict_descending = true
	slot.equip(_make_weapon(7))

	var m10: MonsterData = _make_monster(10)
	var m9a: MonsterData = _make_monster(9)
	var m9b: MonsterData = _make_monster(9)
	var m11: MonsterData = _make_monster(11)

	runner.check(slot.record_kill(m10), "Strict mode stacks initial power 10")
	runner.check(slot.can_attack_monster(m9a), "Strict mode allows 9 < 10")
	runner.check(slot.record_kill(m9a), "Strict mode records power 9")
	runner.check(not slot.can_attack_monster(m9b), "Strict mode blocks equal 9 == 9")
	runner.check(not slot.record_kill(m9b), "Strict mode rejects recording equal power 9")
	runner.check(not slot.can_attack_monster(m11), "Strict mode blocks higher 11 > 9")

	slot.free()


func _test_relaxed_descending_toggle(runner: TestRunner) -> void:
	var slot: WeaponSlotComponent = WeaponSlotComponent.new()
	slot.strict_descending = false
	slot.equip(_make_weapon(6))

	var m9a: MonsterData = _make_monster(9)
	var m9b: MonsterData = _make_monster(9)
	var m5: MonsterData = _make_monster(5)
	var m6: MonsterData = _make_monster(6)

	runner.check(slot.record_kill(m9a), "Relaxed mode stacks initial power 9")
	runner.check(slot.can_attack_monster(m9b), "Relaxed mode allows equal 9 <= 9")
	runner.check(slot.record_kill(m9b), "Relaxed mode records equal power 9")
	runner.check(slot.record_kill(m5), "Relaxed mode records lower power 5")
	runner.check(not slot.can_attack_monster(m6), "Relaxed mode blocks higher 6 > 5")

	slot.free()


func _test_weapon_swap_discards_old_gear_and_clear(runner: TestRunner) -> void:
	var slot: WeaponSlotComponent = WeaponSlotComponent.new()
	var old_weapon: WeaponData = _make_weapon(5)
	var new_weapon: WeaponData = _make_weapon(8)
	var m10: MonsterData = _make_monster(10)
	var m4: MonsterData = _make_monster(4)

	var equip_state: Dictionary = {"discarded": []}
	slot.weapon_equipped.connect(func(_weapon: WeaponData, discarded: Array[EncounterData]) -> void:
		equip_state["discarded"] = discarded
	)

	slot.equip(old_weapon)
	runner.check_eq((equip_state["discarded"] as Array).size(), 0, "First equip discards 0 items")
	slot.record_kill(m10)
	slot.record_kill(m4)

	slot.equip(new_weapon)
	var discarded: Array = equip_state["discarded"]
	runner.check_eq(discarded.size(), 3, "Swapping weapon discards old weapon + 2 stacked monsters")
	runner.check(discarded.has(old_weapon), "Discarded list includes previous weapon")
	runner.check(discarded.has(m10) and discarded.has(m4), "Discarded list includes stacked monsters")
	runner.check_eq(slot.equipped_weapon, new_weapon, "New weapon is equipped")
	runner.check_eq(slot.get_last_slain_power(), 0, "New weapon resets power cap to 0")

	slot.clear()
	runner.check(slot.equipped_weapon == null, "clear() removes equipped weapon")
	runner.check_eq(slot.slain_monsters.size(), 0, "clear() empties trophy stack")

	slot.free()


func _make_weapon(power: int) -> WeaponData:
	var weapon: WeaponData = WeaponData.new()
	weapon.id = StringName("test_weapon_%d" % power)
	weapon.display_name = "Weapon %d" % power
	weapon.power_value = power
	return weapon


func _make_monster(power: int) -> MonsterData:
	var monster: MonsterData = MonsterData.new()
	monster.id = StringName("test_monster_%d" % power)
	monster.display_name = "Monster %d" % power
	monster.power_value = power
	return monster