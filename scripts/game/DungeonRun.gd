class_name DungeonRun
extends Control

const DEFAULT_DECK_PATH: String = "res://data/dungeon_deck_default.tres"

@export var deck_config: DungeonDeckConfig = null
@export var deck_component: DungeonDeckComponent = null
@export var room_manager: RoomManagerComponent = null
@export var health_component: HealthComponent = null
@export var weapon_slot: WeaponSlotComponent = null
@export var potion_limiter: PotionLimiterComponent = null
@export var combat_resolver: CombatResolverComponent = null
@export var scoring_component: ScoringComponent = null

@onready var _room_label: Label = %RoomLabel
@onready var _deck_label: Label = %DeckLabel
@onready var _seed_label: Label = %SeedLabel
@onready var _hp_label: Label = %HpLabel
@onready var _potion_status_label: Label = %PotionStatusLabel
@onready var _status_label: Label = %StatusLabel
@onready var _room_grid: GridContainer = %RoomGrid
@onready var _weapon_tray: WeaponTray = %WeaponTray
@onready var _flee_button: Button = %FleeButton
@onready var _new_run_button: Button = %NewRunButton
@onready var _combat_prompt: CombatPrompt = %CombatPrompt
@onready var _victory_screen: VictoryScreen = %VictoryScreen
@onready var _defeat_screen: DefeatScreen = %DefeatScreen

var _tiles: Array[EncounterTile] = []
var _run_finished: bool = false
var _last_resolved_encounter: EncounterData = null
var _active_combat_monster: MonsterData = null
var _last_feedback: String = ""
var _monsters_slain: int = 0


func _ready() -> void:
	if deck_config == null and ResourceLoader.exists(DEFAULT_DECK_PATH):
		deck_config = load(DEFAULT_DECK_PATH) as DungeonDeckConfig

	if not _has_required_components():
		push_error("DungeonRun: Assign deck_config and all 7 logic components in the Inspector.")
		return

	if room_manager.deck == null:
		room_manager.deck = deck_component
	if combat_resolver.weapon_slot == null:
		combat_resolver.weapon_slot = weapon_slot
	if combat_resolver.health == null:
		combat_resolver.health = health_component

	for child: Node in _room_grid.get_children():
		if child is EncounterTile:
			var tile: EncounterTile = child as EncounterTile
			tile.setup(_tiles.size())
			tile.tile_pressed.connect(_on_tile_pressed)
			_tiles.append(tile)

	if _tiles.size() != RoomManagerComponent.ROOM_SIZE:
		push_error("DungeonRun: Expected %d EncounterTile children in RoomGrid, found %d." % [RoomManagerComponent.ROOM_SIZE, _tiles.size()])
		return

	room_manager.room_dealt.connect(_on_room_dealt)
	room_manager.room_fled.connect(_on_room_fled)
	room_manager.slot_resolved.connect(_on_slot_resolved)
	room_manager.room_completed.connect(_on_room_completed)

	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_player_died)
	weapon_slot.weapon_equipped.connect(_on_weapon_equipped)
	weapon_slot.monster_stacked.connect(_on_monster_stacked)
	potion_limiter.potion_healed.connect(_on_potion_healed)
	potion_limiter.potion_wasted.connect(_on_potion_wasted)
	combat_resolver.combat_resolved.connect(_on_combat_resolved)

	_combat_prompt.weapon_chosen.connect(_on_combat_weapon_chosen)
	_combat_prompt.barehanded_chosen.connect(_on_combat_barehanded_chosen)
	_victory_screen.new_run_requested.connect(_on_new_run_pressed)
	_victory_screen.replay_seed_requested.connect(_on_replay_seed_requested)
	_defeat_screen.new_run_requested.connect(_on_new_run_pressed)
	_defeat_screen.replay_seed_requested.connect(_on_replay_seed_requested)

	_flee_button.pressed.connect(_on_flee_pressed)
	_new_run_button.pressed.connect(_on_new_run_pressed)

	start_run()


func start_run(seed_value: int = -1) -> void:
	if not _has_required_components():
		return

	_run_finished = false
	_last_resolved_encounter = null
	_active_combat_monster = null
	_last_feedback = ""
	_monsters_slain = 0
	_combat_prompt.close()
	_victory_screen.close()
	_defeat_screen.close()

	var strict_rule: bool = bool(SaveManager.get_setting("strict_weapon_degradation", true))
	RunData.start_new_run(seed_value, strict_rule)
	GameState.transition_to(GameState.State.PLAYING)

	weapon_slot.strict_descending = strict_rule
	weapon_slot.clear()
	health_component.reset()
	potion_limiter.reset_turn()
	room_manager.reset()
	_weapon_tray.update_from_slot(weapon_slot)

	if not deck_component.initialize_deck(deck_config, RunData.current_seed):
		push_error("DungeonRun: Failed to initialize DungeonDeckComponent.")
		return

	RunData.advance_turn(false)
	room_manager.deal_room()


func _has_required_components() -> bool:
	return (
		deck_config != null
		and deck_component != null
		and room_manager != null
		and health_component != null
		and weapon_slot != null
		and potion_limiter != null
		and combat_resolver != null
		and scoring_component != null
	)


func _on_tile_pressed(slot_index: int) -> void:
	if _run_finished:
		return
	if slot_index < 0 or slot_index >= room_manager.slots.size():
		return

	var encounter: EncounterData = room_manager.slots[slot_index]
	if encounter == null:
		return

	if encounter is MonsterData:
		_combat_prompt.open_for_monster(slot_index, encounter as MonsterData, weapon_slot, combat_resolver)
		return

	if encounter is WeaponData:
		weapon_slot.equip(encounter as WeaponData)
		room_manager.resolve_slot(slot_index)
		return

	if encounter is PotionData:
		var potion: PotionData = encounter as PotionData
		potion_limiter.attempt_drink(potion, health_component)
		RunData.potion_used_this_turn = potion_limiter.used_potion_this_turn
		deck_component.discard(potion)
		room_manager.resolve_slot(slot_index)


func _on_combat_weapon_chosen(slot_index: int) -> void:
	_execute_monster_combat(slot_index, true)


func _on_combat_barehanded_chosen(slot_index: int) -> void:
	_execute_monster_combat(slot_index, false)


func _execute_monster_combat(slot_index: int, use_weapon: bool) -> void:
	if _run_finished:
		return
	if slot_index < 0 or slot_index >= room_manager.slots.size():
		return

	var monster: MonsterData = room_manager.slots[slot_index] as MonsterData
	if monster == null:
		return

	_active_combat_monster = monster
	if use_weapon:
		if not combat_resolver.fight_with_weapon(monster):
			_active_combat_monster = null
			return
	else:
		combat_resolver.fight_barehanded(monster)

	if health_component.is_dead():
		return
	_monsters_slain += 1

	_active_combat_monster = null
	if not use_weapon:
		deck_component.discard(monster)

	room_manager.resolve_slot(slot_index)


func _on_flee_pressed() -> void:
	if _run_finished:
		return
	_combat_prompt.close()
	_last_feedback = "Fled room — encounters shuffled to bottom of deck."
	room_manager.flee_room()


func _on_new_run_pressed() -> void:
	start_run()


func _on_replay_seed_requested(seed_value: int) -> void:
	start_run(seed_value)


func _on_room_dealt(slots: Array[EncounterData]) -> void:
	potion_limiter.reset_turn()
	RunData.potion_used_this_turn = false

	for i: int in range(_tiles.size()):
		var encounter: EncounterData = slots[i] if i < slots.size() else null
		_tiles[i].set_encounter(encounter)

	EventBus.room_dealt.emit(slots)
	_refresh_hud()


func _on_slot_resolved(slot_index: int, encounter: EncounterData) -> void:
	_last_resolved_encounter = encounter
	if slot_index >= 0 and slot_index < _tiles.size():
		_tiles[slot_index].clear_tile()

	_refresh_potion_warnings()
	EventBus.slot_resolved.emit(slot_index, encounter)
	_refresh_hud()


func _on_room_fled() -> void:
	EventBus.room_fled.emit()
	RunData.advance_turn(true)
	room_manager.deal_room()


func _on_room_completed(carryover: EncounterData) -> void:
	EventBus.room_completed.emit(carryover)

	if carryover == null:
		_run_finished = true
		var final_score: int = scoring_component.calculate_victory_score(
			health_component.current_hp,
			_last_resolved_encounter
		)
		var is_new_best: bool = _record_run_result(true, final_score)
		if final_score > health_component.max_hp:
			_last_feedback = "VICTORY! Score: %d (Overheal Bonus!)" % final_score
		else:
			_last_feedback = "VICTORY! Score: %d" % final_score

		GameState.transition_to(GameState.State.VICTORY)
		EventBus.run_ended.emit(true, final_score)
		_refresh_hud()
		_victory_screen.show_victory(
			final_score,
			health_component.current_hp,
			health_component.max_hp,
			_last_resolved_encounter as PotionData,
			_monsters_slain,
			RunData.current_seed,
			is_new_best
		)
		return

	RunData.advance_turn(false)
	room_manager.deal_room()


func _on_health_changed(current: int, max_value: int) -> void:
	EventBus.health_changed.emit(current, max_value)
	_refresh_hud()


func _on_player_died() -> void:
	if _run_finished:
		return

	_run_finished = true
	_combat_prompt.close()

	var remaining_monsters: Array[MonsterData] = deck_component.get_remaining_monsters()
	for encounter: EncounterData in room_manager.slots:
		if encounter is MonsterData:
			remaining_monsters.append(encounter as MonsterData)

	var remaining_power_sum: int = 0
	for monster: MonsterData in remaining_monsters:
		if monster != null:
			remaining_power_sum += monster.power_value

	var final_score: int = scoring_component.calculate_defeat_score(
		health_component.current_hp,
		remaining_monsters
	)
	var is_new_best: bool = _record_run_result(false, final_score)

	for tile: EncounterTile in _tiles:
		tile.set_interactable(false)

	var killer_name: String = _active_combat_monster.display_name if _active_combat_monster != null else "Unknown"
	_last_feedback = "DEFEAT! Slain by %s · Score: %d (%d monsters left)" % [
		killer_name,
		final_score,
		remaining_monsters.size(),
	]

	GameState.transition_to(GameState.State.DEFEAT)
	EventBus.player_died.emit()
	EventBus.run_ended.emit(false, final_score)
	_refresh_hud()
	_defeat_screen.show_defeat(
		final_score,
		_active_combat_monster,
		remaining_monsters.size(),
		remaining_power_sum,
		_monsters_slain,
		RunData.current_seed,
		is_new_best
	)


func _record_run_result(is_victory: bool, final_score: int) -> bool:
	var stats: Dictionary = SaveManager.get_stats()
	var previous_best: int = int(stats.get("best_score", -9999))
	var is_new_best: bool = final_score > previous_best

	SaveManager.record_run({
		"score": final_score,
		"victory": is_victory,
		"monsters_slain": _monsters_slain,
		"seed": RunData.current_seed,
		"turns": RunData.turn_count,
		"strict_rule": RunData.strict_weapon_degradation,
		"timestamp": Time.get_datetime_string_from_system(),
	})
	return is_new_best


func _on_weapon_equipped(weapon: WeaponData, discarded_items: Array[EncounterData]) -> void:
	for item: EncounterData in discarded_items:
		deck_component.discard(item)

	_weapon_tray.update_from_slot(weapon_slot)
	_last_feedback = "Equipped %s (PWR %d)" % [weapon.display_name, weapon.power_value]
	EventBus.weapon_equipped.emit(weapon)


func _on_monster_stacked(_monster: MonsterData, _new_power_cap: int) -> void:
	_weapon_tray.update_from_slot(weapon_slot)


func _on_potion_healed(potion: PotionData, amount_healed: int) -> void:
	_last_feedback = "Drank %s (+%d HP)" % [potion.display_name, amount_healed]
	EventBus.potion_used.emit(potion, amount_healed, false)


func _on_potion_wasted(potion: PotionData) -> void:
	_last_feedback = "%s wasted (0 HP) — already healed this room!" % potion.display_name
	EventBus.potion_used.emit(potion, 0, true)


func _on_combat_resolved(monster: MonsterData, damage_taken: int, used_weapon: bool) -> void:
	EventBus.combat_resolved.emit(monster, damage_taken, used_weapon)
	if not _run_finished:
		var mode: String = "with weapon" if used_weapon else "barehanded"
		_last_feedback = "Slain %s %s (-%d HP)" % [monster.display_name, mode, damage_taken]


func _refresh_potion_warnings() -> void:
	var warn_text: String = "WASTED (0 HP)" if potion_limiter.used_potion_this_turn else ""
	for tile: EncounterTile in _tiles:
		if tile.encounter_data is PotionData:
			tile.set_warning(warn_text)


func _refresh_hud() -> void:
	var total_cards: int = deck_config.get_total_count()
	_room_label.text = "Room: %d" % RunData.turn_count
	_deck_label.text = "Deck: %d / %d" % [deck_component.get_remaining_count(), total_cards]
	_seed_label.text = "Seed: %d" % RunData.current_seed
	_hp_label.text = "HP: %d / %d" % [health_component.current_hp, health_component.max_hp]
	_potion_status_label.text = "Potion: Used this room" if potion_limiter.used_potion_this_turn else "Potion: Available"

	if _run_finished:
		_status_label.text = _last_feedback
		_flee_button.disabled = true
		_flee_button.text = "Flee Room"
		return

	var prompt_line: String = ""
	if deck_component.get_remaining_count() == 0:
		prompt_line = "Final Room: Resolve all remaining encounters!"
		_flee_button.disabled = true
		_flee_button.text = "Flee (Final Room)"
	else:
		var needed: int = maxi(0, RoomManagerComponent.RESOLUTIONS_PER_ROOM - room_manager.resolved_this_turn)
		prompt_line = "Resolve %d more encounter(s) or Flee" % needed
		_flee_button.disabled = not room_manager.can_flee
		if room_manager.can_flee:
			_flee_button.text = "Flee Room"
		elif room_manager.fled_last_turn:
			_flee_button.text = "Flee (Used Last Room)"
		else:
			_flee_button.text = "Flee (Room Started)"

	if _last_feedback.is_empty():
		_status_label.text = prompt_line
	else:
		_status_label.text = "%s\n%s" % [_last_feedback, prompt_line]