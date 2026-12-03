extends RefCounted


func run(runner: TestRunner) -> void:
	runner.begin_suite("CombatResolverValidation")

	_test_barehanded_combat(runner)
	_test_armed_combat_and_degradation_rejection(runner)
	_test_lethal_armed_combat_and_post_death_guards(runner)


func _test_barehanded_combat(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var weapon_slot: WeaponSlotComponent = WeaponSlotComponent.new()
	var combat: CombatResolverComponent = CombatResolverComponent.new()
	combat.health = health
	combat.weapon_slot = weapon_slot
	weapon_slot.equip(_make_weapon(6))

	var state: Dictionary = {"count": 0, "damage": -1, "used_weapon": true}
	combat.combat_resolved.connect(func(_monster: MonsterData, damage_taken: int, used_weapon: bool) -> void:
		state["count"] += 1
		state["damage"] = damage_taken
		state["used_weapon"] = used_weapon
	)

	var monster: MonsterData = _make_monster(8)
	runner.check_eq(combat.preview_damage(monster, false), 8, "Barehanded preview equals monster power 8")

	combat.fight_barehanded(monster)
	runner.check_eq(health.current_hp, 12, "Barehanded fight deals full 8 damage (20 -> 12)")
	runner.check_eq(weapon_slot.slain_monsters.size(), 0, "Barehanded fight does not stack weapon trophies")
	runner.check_eq(state["count"], 1, "combat_resolved emitted once")
	runner.check_eq(state["damage"], 8, "combat_resolved reports 8 damage")
	runner.check(not state["used_weapon"], "combat_resolved reports used_weapon = false")

	combat.free()
	weapon_slot.free()
	health.free()


func _test_armed_combat_and_degradation_rejection(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var weapon_slot: WeaponSlotComponent = WeaponSlotComponent.new()
	var combat: CombatResolverComponent = CombatResolverComponent.new()
	combat.health = health
	combat.weapon_slot = weapon_slot

	var state: Dictionary = {"count": 0, "damage": -1, "used_weapon": false}
	combat.combat_resolved.connect(func(_monster: MonsterData, damage_taken: int, used_weapon: bool) -> void:
		state["count"] += 1
		state["damage"] = damage_taken
		state["used_weapon"] = used_weapon
	)

	var m10: MonsterData = _make_monster(10)
	var m5: MonsterData = _make_monster(5)
	var m7: MonsterData = _make_monster(7)

	runner.check_eq(combat.preview_damage(m10, true), -1, "Unarmed weapon preview returns -1")
	runner.check(not combat.fight_with_weapon(m10), "Unarmed fight_with_weapon returns false")
	runner.check_eq(state["count"], 0, "Rejected armed fight emits no combat_resolved")

	weapon_slot.equip(_make_weapon(6))
	runner.check_eq(combat.preview_damage(m10, true), 4, "Armed preview: 10 - 6 = 4 damage")
	runner.check(combat.fight_with_weapon(m10), "Valid armed fight succeeds")
	runner.check_eq(health.current_hp, 16, "HP drops by 4 (20 -> 16)")
	runner.check_eq(weapon_slot.get_last_slain_power(), 10, "Weapon stacks power 10 kill")
	runner.check_eq(state["damage"], 4, "combat_resolved reports 4 damage")
	runner.check(state["used_weapon"], "combat_resolved reports used_weapon = true")

	runner.check_eq(combat.preview_damage(m5, true), 0, "Armed preview clamps overkill to 0 (5 - 6 -> 0)")
	runner.check(combat.fight_with_weapon(m5), "Valid descending armed fight (5 < 10) succeeds")
	runner.check_eq(health.current_hp, 16, "0-damage armed fight preserves HP")
	runner.check_eq(weapon_slot.get_last_slain_power(), 5, "Weapon cap updates to 5")

	runner.check_eq(combat.preview_damage(m7, true), -1, "Degradation violation (7 >= 5) preview returns -1")
	runner.check(not combat.fight_with_weapon(m7), "Degradation violation rejects armed fight")
	runner.check_eq(health.current_hp, 16, "Rejected fight deals no damage")
	runner.check_eq(state["count"], 2, "Rejected fight emits no additional combat_resolved")

	combat.free()
	weapon_slot.free()
	health.free()


func _test_lethal_armed_combat_and_post_death_guards(runner: TestRunner) -> void:
	var health: HealthComponent = HealthComponent.new()
	var weapon_slot: WeaponSlotComponent = WeaponSlotComponent.new()
	var combat: CombatResolverComponent = CombatResolverComponent.new()
	combat.health = health
	combat.weapon_slot = weapon_slot
	weapon_slot.equip(_make_weapon(4))
	health.take_damage(17)

	var state: Dictionary = {"died": 0, "resolved": 0, "damage": -1}
	health.died.connect(func() -> void:
		state["died"] += 1
	)
	combat.combat_resolved.connect(func(_monster: MonsterData, damage_taken: int, _used_weapon: bool) -> void:
		state["resolved"] += 1
		state["damage"] = damage_taken
	)

	var boss: MonsterData = _make_monster(12)
	runner.check(combat.fight_with_weapon(boss), "Lethal armed fight executes")
	runner.check(health.is_dead(), "Player dies from 8 damage at 3 HP")
	runner.check_eq(state["died"], 1, "health.died emitted once")
	runner.check_eq(state["resolved"], 1, "combat_resolved emitted on lethal hit")
	runner.check_eq(state["damage"], 8, "combat_resolved reports formula damage 8 (12 - 4)")
	runner.check_eq(weapon_slot.slain_monsters.size(), 0, "Killer monster is not stacked on weapon")

	combat.fight_barehanded(_make_monster(2))
	runner.check(not combat.fight_with_weapon(_make_monster(2)), "Post-death armed fight is rejected")
	runner.check_eq(state["resolved"], 1, "Post-death combat calls emit no signals")

	combat.free()
	weapon_slot.free()
	health.free()


func _make_weapon(power: int) -> WeaponData:
	var weapon: WeaponData = WeaponData.new()
	weapon.id = StringName("combat_weapon_%d" % power)
	weapon.display_name = "Weapon %d" % power
	weapon.power_value = power
	return weapon


func _make_monster(power: int) -> MonsterData:
	var monster: MonsterData = MonsterData.new()
	monster.id = StringName("combat_monster_%d" % power)
	monster.display_name = "Monster %d" % power
	monster.power_value = power
	return monster