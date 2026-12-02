class_name DungeonDeckComponent
extends Node

signal deck_initialized(total_count: int)
signal cards_drawn(encounters: Array[EncounterData])
signal deck_emptied()

var _draw_pile: Array[EncounterData] = []
var _discard_pile: Array[EncounterData] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func initialize_deck(config: DungeonDeckConfig, rng_seed: int) -> bool:
	if config == null:
		return false

	var validation_errors: PackedStringArray = config.validate()
	if not validation_errors.is_empty():
		return false

	_rng.seed = rng_seed
	_discard_pile.clear()
	_draw_pile = config.get_all_encounters()
	_shuffle_encounters(_draw_pile)

	deck_initialized.emit(_draw_pile.size())
	return true


func draw(count: int) -> Array[EncounterData]:
	var drawn: Array[EncounterData] = []
	if count <= 0 or _draw_pile.is_empty():
		return drawn

	var draw_count: int = mini(count, _draw_pile.size())
	for _i: int in range(draw_count):
		drawn.append(_draw_pile.pop_front())

	var emitted_copy: Array[EncounterData] = []
	emitted_copy.assign(drawn)
	cards_drawn.emit(emitted_copy)

	if _draw_pile.is_empty():
		deck_emptied.emit()

	return drawn


func put_on_bottom(encounters: Array[EncounterData], should_shuffle: bool = false) -> void:
	var valid_encounters: Array[EncounterData] = []
	for encounter: EncounterData in encounters:
		if encounter != null:
			valid_encounters.append(encounter)

	if valid_encounters.is_empty():
		return

	if should_shuffle:
		_shuffle_encounters(valid_encounters)

	for encounter: EncounterData in valid_encounters:
		_draw_pile.append(encounter)


func discard(encounter: EncounterData) -> void:
	if encounter == null:
		return
	_discard_pile.append(encounter)


func get_remaining_count() -> int:
	return _draw_pile.size()


func get_discard_count() -> int:
	return _discard_pile.size()


func get_remaining_monsters() -> Array[MonsterData]:
	var remaining: Array[MonsterData] = []
	for encounter: EncounterData in _draw_pile:
		if encounter is MonsterData:
			remaining.append(encounter as MonsterData)
	return remaining


func _shuffle_encounters(items: Array[EncounterData]) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var swap_index: int = _rng.randi_range(0, i)
		var temp: EncounterData = items[i]
		items[i] = items[swap_index]
		items[swap_index] = temp