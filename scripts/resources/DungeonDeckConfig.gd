@tool
class_name DungeonDeckConfig
extends Resource

const EXPECTED_MONSTERS: int = 26
const EXPECTED_PER_FACTION: int = 13
const EXPECTED_WEAPONS: int = 9
const EXPECTED_POTIONS: int = 9

@export var monsters: Array[MonsterData] = []
@export var weapons: Array[WeaponData] = []
@export var potions: Array[PotionData] = []


func get_total_count() -> int:
	return monsters.size() + weapons.size() + potions.size()


func get_all_encounters() -> Array[EncounterData]:
	var all_encounters: Array[EncounterData] = []
	for monster: MonsterData in monsters:
		all_encounters.append(monster)
	for weapon: WeaponData in weapons:
		all_encounters.append(weapon)
	for potion: PotionData in potions:
		all_encounters.append(potion)
	return all_encounters


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []

	if monsters.size() != EXPECTED_MONSTERS:
		errors.append("Expected %d monsters, found %d." % [EXPECTED_MONSTERS, monsters.size()])
	if weapons.size() != EXPECTED_WEAPONS:
		errors.append("Expected %d weapons, found %d." % [EXPECTED_WEAPONS, weapons.size()])
	if potions.size() != EXPECTED_POTIONS:
		errors.append("Expected %d potions, found %d." % [EXPECTED_POTIONS, potions.size()])

	var seen_ids: Dictionary = {}
	var beast_count: int = 0
	var undead_count: int = 0

	for i: int in range(monsters.size()):
		var monster: MonsterData = monsters[i]
		if monster == null:
			errors.append("Monster at index %d is null." % i)
			continue
		if not monster.is_valid():
			errors.append("Monster '%s' at index %d failed validation." % [monster.id, i])
		if seen_ids.has(monster.id):
			errors.append("Duplicate encounter id '%s'." % monster.id)
		seen_ids[monster.id] = true

		if monster.faction == MonsterData.Faction.BEAST:
			beast_count += 1
		elif monster.faction == MonsterData.Faction.UNDEAD:
			undead_count += 1

	if beast_count != EXPECTED_PER_FACTION or undead_count != EXPECTED_PER_FACTION:
		errors.append(
			"Expected %d BEAST and %d UNDEAD monsters, found %d and %d."
			% [EXPECTED_PER_FACTION, EXPECTED_PER_FACTION, beast_count, undead_count]
		)

	_validate_encounter_list(weapons, "Weapon", seen_ids, errors)
	_validate_encounter_list(potions, "Potion", seen_ids, errors)

	return errors


func _validate_encounter_list(
	list: Array,
	label: String,
	seen_ids: Dictionary,
	errors: PackedStringArray
) -> void:
	for i: int in range(list.size()):
		var item: EncounterData = list[i]
		if item == null:
			errors.append("%s at index %d is null." % [label, i])
			continue
		if not item.is_valid():
			errors.append("%s '%s' at index %d failed validation." % [label, item.id, i])
		if seen_ids.has(item.id):
			errors.append("Duplicate encounter id '%s'." % item.id)
		seen_ids[item.id] = true