extends RefCounted


func run(runner: TestRunner) -> void:
	runner.begin_suite("ScoringValidation")

	_test_defeat_scoring(runner)
	_test_standard_victory_scoring(runner)
	_test_overheal_victory_bonus(runner)


func _test_defeat_scoring(runner: TestRunner) -> void:
	var scoring: ScoringComponent = ScoringComponent.new()

	var empty_monsters: Array[MonsterData] = []
	runner.check_eq(scoring.calculate_defeat_score(0, empty_monsters), 0, "Defeat with 0 remaining monsters scores 0")

	var remaining: Array[MonsterData] = [
		_make_monster(4),
		null,
		_make_monster(10),
		_make_monster(14),
	]
	runner.check_eq(
		scoring.calculate_defeat_score(0, remaining),
		-28,
		"Defeat score subtracts sum of non-null remaining monsters (0 - 28 = -28)"
	)

	scoring.free()


func _test_standard_victory_scoring(runner: TestRunner) -> void:
	var scoring: ScoringComponent = ScoringComponent.new()

	runner.check_eq(
		scoring.calculate_victory_score(12, _make_monster(7)),
		12,
		"Standard victory with Monster returns final_hp (12)"
	)
	runner.check_eq(
		scoring.calculate_victory_score(20, _make_weapon(9)),
		20,
		"Full-HP victory ending on Weapon returns 20 (no overheal bonus)"
	)
	runner.check_eq(
		scoring.calculate_victory_score(19, _make_potion(8)),
		19,
		"Victory at 19 HP ending on Potion returns 19 (overheal requires 20 HP)"
	)
	runner.check_eq(
		scoring.calculate_victory_score(15, null),
		15,
		"Victory with null last_resolved safely returns final_hp (15)"
	)

	scoring.free()


func _test_overheal_victory_bonus(runner: TestRunner) -> void:
	var scoring: ScoringComponent = ScoringComponent.new()

	runner.check_eq(
		scoring.calculate_victory_score(20, _make_potion(6)),
		26,
		"20 HP + Potion(6) awards overheal bonus score 26"
	)
	runner.check_eq(
		scoring.calculate_victory_score(20, _make_potion(10)),
		30,
		"20 HP + Potion(10) awards maximum Scoundrel score 30"
	)

	scoring.free()


func _make_monster(power: int) -> MonsterData:
	var monster: MonsterData = MonsterData.new()
	monster.id = StringName("score_monster_%d" % power)
	monster.display_name = "Monster %d" % power
	monster.power_value = power
	return monster


func _make_weapon(power: int) -> WeaponData:
	var weapon: WeaponData = WeaponData.new()
	weapon.id = StringName("score_weapon_%d" % power)
	weapon.display_name = "Weapon %d" % power
	weapon.power_value = power
	return weapon


func _make_potion(power: int) -> PotionData:
	var potion: PotionData = PotionData.new()
	potion.id = StringName("score_potion_%d" % power)
	potion.display_name = "Potion %d" % power
	potion.power_value = power
	return potion