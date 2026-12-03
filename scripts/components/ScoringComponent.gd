class_name ScoringComponent
extends Node

@export var max_hp: int = 20


func calculate_defeat_score(final_hp: int, remaining_monsters: Array[MonsterData]) -> int:
	var total_monster_power: int = 0
	for monster: MonsterData in remaining_monsters:
		if monster != null:
			total_monster_power += monster.power_value
	return final_hp - total_monster_power


func calculate_victory_score(final_hp: int, last_resolved: EncounterData) -> int:
	if final_hp == max_hp and last_resolved is PotionData:
		return final_hp + last_resolved.power_value
	return final_hp