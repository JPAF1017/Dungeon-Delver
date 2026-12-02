extends RefCounted

const DEFAULT_DECK_PATH: String = "res://data/dungeon_deck_default.tres"


func run(runner: TestRunner) -> void:
	runner.begin_suite("RoomValidation")

	var config: DungeonDeckConfig = load(DEFAULT_DECK_PATH) as DungeonDeckConfig
	runner.check(config != null, "Default DungeonDeckConfig loads cleanly")
	if config == null:
		return

	_test_deal_and_three_of_four_carryover(runner, config)
	_test_flee_and_consecutive_flee_lock(runner, config)
	_test_flee_blocked_after_resolution(runner, config)
	_test_four_slot_final_room_requires_all_four(runner, config)
	_test_full_44_encounter_run(runner, config)


func _test_deal_and_three_of_four_carryover(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var room: RoomManagerComponent = RoomManagerComponent.new()
	room.deck = deck
	deck.initialize_deck(config, 1001)

	var signal_state: Dictionary = {"dealt": 0, "resolved": 0, "completed": 0, "carryover": null}
	room.room_dealt.connect(func(_slots: Array[EncounterData]) -> void:
		signal_state["dealt"] += 1
	)
	room.slot_resolved.connect(func(_slot_index: int, _encounter: EncounterData) -> void:
		signal_state["resolved"] += 1
	)
	room.room_completed.connect(func(carryover: EncounterData) -> void:
		signal_state["completed"] += 1
		signal_state["carryover"] = carryover
	)

	room.deal_room()
	runner.check_eq(signal_state["dealt"], 1, "Initial deal emits room_dealt")
	runner.check(room.can_flee, "Fresh turn-1 room allows fleeing")
	runner.check(not room.is_room_complete(), "Fresh room is not complete")

	var expected_carryover: EncounterData = room.slots[3]
	runner.check(room.resolve_slot(0) != null, "Slot 0 resolves")
	runner.check(not room.can_flee, "Resolving 1 slot disables flee")
	runner.check(room.resolve_slot(1) != null, "Slot 1 resolves")
	runner.check(not room.is_room_complete(), "Room is not complete after 2 resolutions")
	runner.check(room.resolve_slot(2) != null, "Slot 2 resolves")

	runner.check(room.is_room_complete(), "Room completes after 3 of 4 resolutions")
	runner.check_eq(signal_state["resolved"], 3, "slot_resolved emitted 3 times")
	runner.check_eq(signal_state["completed"], 1, "room_completed emitted once")
	runner.check_eq(signal_state["carryover"], expected_carryover, "4th slot carried over")
	runner.check(room.resolve_slot(3) == null, "4th carryover slot cannot be resolved before next deal")

	room.deal_room()
	runner.check_eq(room.slots[0], expected_carryover, "Carryover encounter placed in slots[0]")
	runner.check(room.slots[1] != null and room.slots[2] != null and room.slots[3] != null, "3 new encounters fill slots[1..3]")
	runner.check_eq(deck.get_remaining_count(), 37, "Deck has 37 encounters left after 4 + 3 draws")

	room.free()
	deck.free()


func _test_flee_and_consecutive_flee_lock(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var room: RoomManagerComponent = RoomManagerComponent.new()
	room.deck = deck
	deck.initialize_deck(config, 2002)

	var flee_state: Dictionary = {"count": 0}
	room.room_fled.connect(func() -> void:
		flee_state["count"] += 1
	)

	room.deal_room()
	runner.check(room.flee_room(), "First room flee succeeds")
	runner.check_eq(flee_state["count"], 1, "room_fled emitted once")
	runner.check_eq(deck.get_remaining_count(), 44, "Fleeing returns all 4 encounters to deck")
	runner.check(room.fled_last_turn, "fled_last_turn is true after fleeing")

	room.deal_room()
	runner.check(not room.can_flee, "Consecutive room disables flee")
	runner.check(not room.flee_room(), "Consecutive flee_room() returns false")

	room.resolve_slot(0)
	room.resolve_slot(1)
	room.resolve_slot(2)
	runner.check(not room.fled_last_turn, "Completing a room resets fled_last_turn")

	room.deal_room()
	runner.check(room.can_flee, "Flee is re-enabled on room after completing one")

	room.free()
	deck.free()


func _test_flee_blocked_after_resolution(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var room: RoomManagerComponent = RoomManagerComponent.new()
	room.deck = deck
	deck.initialize_deck(config, 3003)

	room.deal_room()
	room.resolve_slot(0)
	runner.check(not room.can_flee, "can_flee is false after resolving a slot")
	runner.check(not room.flee_room(), "flee_room() returns false mid-room")

	room.free()
	deck.free()


func _test_four_slot_final_room_requires_all_four(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var room: RoomManagerComponent = RoomManagerComponent.new()
	room.deck = deck
	deck.initialize_deck(config, 4004)

	deck.draw(40)
	room.deal_room()
	runner.check_eq(deck.get_remaining_count(), 0, "Deck hits 0 when dealing final 4 encounters")
	runner.check(not room.can_flee, "Flee is disabled on final empty-deck room")

	var final_state: Dictionary = {"completed": false, "carryover": "unset"}
	room.room_completed.connect(func(carryover: EncounterData) -> void:
		final_state["completed"] = true
		final_state["carryover"] = carryover
	)

	room.resolve_slot(0)
	room.resolve_slot(1)
	room.resolve_slot(2)
	runner.check(not room.is_room_complete(), "Final 4-slot room does not complete after 3 resolutions")

	room.resolve_slot(3)
	runner.check(room.is_room_complete(), "Final 4-slot room completes after all 4 resolutions")
	runner.check(final_state["completed"], "room_completed fired on final room")
	runner.check_eq(final_state["carryover"], null, "Final room emits null carryover")

	room.free()
	deck.free()


func _test_full_44_encounter_run(runner: TestRunner, config: DungeonDeckConfig) -> void:
	var deck: DungeonDeckComponent = DungeonDeckComponent.new()
	var room: RoomManagerComponent = RoomManagerComponent.new()
	room.deck = deck
	deck.initialize_deck(config, 5005)

	var run_state: Dictionary = {"dungeon_cleared": false, "resolved_total": 0}
	room.room_completed.connect(func(carryover: EncounterData) -> void:
		if carryover == null:
			run_state["dungeon_cleared"] = true
	)

	var safety_turns: int = 0
	while not run_state["dungeon_cleared"] and safety_turns < 50:
		safety_turns += 1
		room.deal_room()
		for i: int in range(RoomManagerComponent.ROOM_SIZE):
			if room.is_room_complete():
				break
			if room.slots[i] != null:
				var resolved: EncounterData = room.resolve_slot(i)
				if resolved != null:
					run_state["resolved_total"] += 1
					deck.discard(resolved)

	runner.check(run_state["dungeon_cleared"], "Full 44-encounter run reaches final room_completed(null)")
	runner.check_eq(run_state["resolved_total"], 44, "All 44 encounters resolved with zero soft-locks")
	runner.check_eq(deck.get_remaining_count(), 0, "Draw pile is empty at end of run")
	runner.check_eq(deck.get_discard_count(), 44, "Discard pile contains all 44 encounters")

	room.free()
	deck.free()