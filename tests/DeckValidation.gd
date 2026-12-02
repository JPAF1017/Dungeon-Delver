extends RefCounted

const DEFAULT_DECK_PATH: String = "res://data/dungeon_deck_default.tres"


func run(runner: TestRunner) -> void:
	runner.begin_suite("DeckValidation")

	var config: DungeonDeckConfig = load(DEFAULT_DECK_PATH) as DungeonDeckConfig
	runner.check(config != null, "Default DungeonDeckConfig loads cleanly")
	if config == null:
		return

	_test_initialization_and_invalid_configs(runner, config)
	_test_seeded_determinism(runner, config)
	_test_draw_clamping_and_empty_signal(runner, config)
	_test_put_on_bottom_ordered_and_shuffled(runner, config)
	_test_discard_and_remaining_monsters(runner, config)


func _test_initialization_and_invalid_configs(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var signal_state: Dictionary = {"count": -1}
	deck.deck_initialized.connect(func(total_count: int) -> void:
		signal_state["count"] = total_count
	)

	runner.check(not deck.initialize_deck(null, 42), "Null config is rejected")
	var empty_config: DungeonDeckConfig = DungeonDeckConfig.new()
	runner.check(not deck.initialize_deck(empty_config, 42), "Empty invalid config is rejected")

	runner.check(deck.initialize_deck(config, 42), "Valid 44-encounter config initializes")
	runner.check_eq(deck.get_remaining_count(), 44, "Initialized deck has 44 encounters")
	runner.check_eq(signal_state["count"], 44, "deck_initialized emits 44")
	deck.free()


func _test_seeded_determinism(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck_a: DungeonDeckComponent = DungeonDeckComponent.new()
	var deck_b: DungeonDeckComponent = DungeonDeckComponent.new()
	var deck_c: DungeonDeckComponent = DungeonDeckComponent.new()

	deck_a.initialize_deck(config, 1337)
	deck_b.initialize_deck(config, 1337)
	deck_c.initialize_deck(config, 9001)

	var order_a: PackedStringArray = _extract_ids(deck_a.draw(44))
	var order_b: PackedStringArray = _extract_ids(deck_b.draw(44))
	var order_c: PackedStringArray = _extract_ids(deck_c.draw(44))

	runner.check_eq(order_a, order_b, "Identical seeds produce identical 44-card order")
	runner.check(order_a != order_c, "Different seeds produce different 44-card order")

	deck_a.free()
	deck_b.free()
	deck_c.free()


func _test_draw_clamping_and_empty_signal(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var signal_state: Dictionary = {"drawn_events": 0, "emptied_events": 0}
	deck.cards_drawn.connect(func(_encounters: Array[EncounterData]) -> void:
		signal_state["drawn_events"] += 1
	)
	deck.deck_emptied.connect(func() -> void:
		signal_state["emptied_events"] += 1
	)

	deck.initialize_deck(config, 77)
	runner.check_eq(deck.draw(0).size(), 0, "draw(0) returns empty array")
	runner.check_eq(deck.draw(40).size(), 40, "draw(40) draws 40 encounters")
	runner.check_eq(deck.get_remaining_count(), 4, "4 encounters remain after drawing 40")
	runner.check_eq(signal_state["emptied_events"], 0, "deck_emptied not emitted before empty")

	var final_draw: Array[EncounterData] = deck.draw(10)
	runner.check_eq(final_draw.size(), 4, "draw(10) clamps to remaining 4 encounters")
	runner.check_eq(deck.get_remaining_count(), 0, "Deck is empty after final draw")
	runner.check_eq(signal_state["emptied_events"], 1, "deck_emptied emitted once on depletion")
	runner.check_eq(signal_state["drawn_events"], 2, "cards_drawn emitted for each non-empty draw")
	deck.free()


func _test_put_on_bottom_ordered_and_shuffled(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	deck.initialize_deck(config, 2026)

	var top_four: Array[EncounterData] = deck.draw(4)
	var expected_ids: PackedStringArray = _extract_ids(top_four)
	deck.put_on_bottom(top_four, false)
	runner.check_eq(deck.get_remaining_count(), 44, "put_on_bottom restores count to 44")

	deck.draw(40)
	var bottom_four: Array[EncounterData] = deck.draw(4)
	runner.check_eq(_extract_ids(bottom_four), expected_ids, "Ordered put_on_bottom preserves sequence")
	deck.free()

	var deck_s1: DungeonDeckComponent = DungeonDeckComponent.new()
	var deck_s2: DungeonDeckComponent = DungeonDeckComponent.new()
	deck_s1.initialize_deck(config, 555)
	deck_s2.initialize_deck(config, 555)

	var batch_1: Array[EncounterData] = deck_s1.draw(4)
	var batch_2: Array[EncounterData] = deck_s2.draw(4)
	deck_s1.put_on_bottom(batch_1, true)
	deck_s2.put_on_bottom(batch_2, true)

	deck_s1.draw(40)
	deck_s2.draw(40)
	runner.check_eq(
		_extract_ids(deck_s1.draw(4)),
		_extract_ids(deck_s2.draw(4)),
		"Shuffled put_on_bottom is deterministic for identical seeds"
	)

	deck_s1.free()
	deck_s2.free()


func _test_discard_and_remaining_monsters(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	deck.initialize_deck(config, 101)

	runner.check_eq(deck.get_remaining_monsters().size(), 26, "Fresh deck contains 26 remaining monsters")

	var drawn: Array[EncounterData] = deck.draw(10)
	var drawn_monsters: int = 0
	for encounter: EncounterData in drawn:
		if encounter is MonsterData:
			drawn_monsters += 1
		deck.discard(encounter)

	deck.discard(null)
	runner.check_eq(deck.get_discard_count(), 10, "discard tracks 10 items and ignores null")
	runner.check_eq(
		deck.get_remaining_monsters().size(),
		26 - drawn_monsters,
		"get_remaining_monsters decreases by drawn monster count"
	)
	deck.free()


func _extract_ids(encounters: Array[EncounterData]) -> PackedStringArray:
	var ids: PackedStringArray = []
	for encounter: EncounterData in encounters:
		ids.append(String(encounter.id))
	return ids