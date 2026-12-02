class_name RoomManagerComponent
extends Node

const ROOM_SIZE: int = 4
const RESOLUTIONS_PER_ROOM: int = 3

signal room_dealt(slots: Array[EncounterData])
signal room_fled()
signal slot_resolved(slot_index: int, encounter: EncounterData)
signal room_completed(carryover_encounter: EncounterData)

@export var deck: DungeonDeckComponent = null

var slots: Array[EncounterData] = []
var resolved_this_turn: int = 0
var can_flee: bool = false
var fled_last_turn: bool = false

var _carryover: EncounterData = null
var _room_active: bool = false


func _init() -> void:
	reset()


func reset() -> void:
	slots.clear()
	slots.resize(ROOM_SIZE)
	resolved_this_turn = 0
	can_flee = false
	fled_last_turn = false
	_carryover = null
	_room_active = false


func deal_room() -> void:
	if deck == null or _room_active:
		return

	slots.clear()
	slots.resize(ROOM_SIZE)

	var next_index: int = 0
	if _carryover != null:
		slots[0] = _carryover
		_carryover = null
		next_index = 1

	var needed: int = ROOM_SIZE - next_index
	var drawn: Array[EncounterData] = deck.draw(needed)
	for encounter: EncounterData in drawn:
		slots[next_index] = encounter
		next_index += 1

	resolved_this_turn = 0
	_room_active = _get_active_count() > 0
	can_flee = _room_active and (not fled_last_turn) and (deck.get_remaining_count() > 0)

	if _room_active:
		var dealt_copy: Array[EncounterData] = []
		dealt_copy.assign(slots)
		room_dealt.emit(dealt_copy)


func flee_room() -> bool:
	if not can_flee or not _room_active or deck == null:
		return false

	var fled_encounters: Array[EncounterData] = []
	for encounter: EncounterData in slots:
		if encounter != null:
			fled_encounters.append(encounter)

	slots.clear()
	slots.resize(ROOM_SIZE)
	_carryover = null
	_room_active = false
	fled_last_turn = true
	can_flee = false

	deck.put_on_bottom(fled_encounters, true)
	room_fled.emit()
	return true


func resolve_slot(slot_index: int) -> EncounterData:
	if not _room_active:
		return null
	if slot_index < 0 or slot_index >= ROOM_SIZE:
		return null

	var encounter: EncounterData = slots[slot_index]
	if encounter == null:
		return null

	slots[slot_index] = null
	resolved_this_turn += 1
	can_flee = false
	slot_resolved.emit(slot_index, encounter)

	var remaining_count: int = _get_active_count()
	var is_final_room: bool = (deck == null or deck.get_remaining_count() == 0)
	var finished: bool = (remaining_count == 0) if is_final_room else (remaining_count <= 1)

	if finished:
		_carryover = _find_first_active_encounter()
		_room_active = false
		fled_last_turn = false
		room_completed.emit(_carryover)

	return encounter


func is_room_complete() -> bool:
	return (not _room_active) and resolved_this_turn > 0


func _get_active_count() -> int:
	var count: int = 0
	for encounter: EncounterData in slots:
		if encounter != null:
			count += 1
	return count


func _find_first_active_encounter() -> EncounterData:
	for encounter: EncounterData in slots:
		if encounter != null:
			return encounter
	return null