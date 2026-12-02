extends Node

# Run & App Lifecycle
signal run_started(seed_value: int)
signal run_ended(is_victory: bool, final_score: int)
signal game_state_changed(previous_state: int, new_state: int)

# Room Progression
signal room_dealt(slots: Array)
signal room_fled()
signal slot_resolved(slot_index: int, encounter: EncounterData)
signal room_completed(carryover: EncounterData)

# Player, Combat & Items
signal health_changed(current_hp: int, max_hp: int)
signal player_died()
signal weapon_equipped(weapon: WeaponData)
signal combat_resolved(monster: MonsterData, damage_taken: int, used_weapon: bool)
signal potion_used(potion: PotionData, amount_healed: int, was_wasted: bool)