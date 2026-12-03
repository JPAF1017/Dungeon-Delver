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

var _tiles: Array[EncounterTile] = []
var _run_finished: bool = false
var _last_resolved_encounter: EncounterData = null
var _active_combat_monster: MonsterData = null
var _last_feedback: String = ""


func _ready() -> void:
	if deck_config == null and ResourceLoader.exists(DEFAULT_DECK_PATH):
		deck_config = load(DEFAULT_DECK_PATH) as DungeonDeckConfig

	if deck_config == null or deck_component == null or room_manager == null:
		push_error("DungeonRun: Assign deck_config, deck_component, and room_manager in the Inspector.")
		return

	if room_manager.deck == null:
		room_manager.deck = deck_component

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

	_flee_button.pressed.connect(_on_flee_pressed)
	_new_run_button.pressed.connect(_on_new_run_pressed)

	start_run()


func start_run(seed_value: int = -1) -> void:
	if deck_config == null or deck_component == null or room_manager == null:
		return

	_run_finished = false
	var strict_rule: bool = bool(SaveManager.get_setting("strict_weapon_degradation", true))
	RunData.start_new_run(seed_value, strict_rule)
	GameState.transition_to(GameState.State.PLAYING)

	room_manager.reset()
	if not deck_component.initialize_deck(deck_config, RunData.current_seed):
		push_error("DungeonRun: Failed to initialize DungeonDeckComponent.")
		return

	RunData.advance_turn(false)
	room_manager.deal_room()


func _on_tile_pressed(slot_index: int) -> void:
	if _run_finished:
		return
	room_manager.resolve_slot(slot_index)


func _on_flee_pressed() -> void:
	if _run_finished:
		return
	room_manager.flee_room()


func _on_new_run_pressed() -> void:
	start_run()


func _on_room_dealt(slots: Array[EncounterData]) -> void:
	for i: int in range(_tiles.size()):
		var encounter: EncounterData = slots[i] if i < slots.size() else null
		_tiles[i].set_encounter(encounter)

	EventBus.room_dealt.emit(slots)
	_refresh_hud()


func _on_slot_resolved(slot_index: int, encounter: EncounterData) -> void:
	deck_component.discard(encounter)
	if slot_index >= 0 and slot_index < _tiles.size():
		_tiles[slot_index].clear_tile()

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
		GameState.transition_to(GameState.State.VICTORY)
		EventBus.run_ended.emit(true, 0)
		_refresh_hud()
		return

	RunData.advance_turn(false)
	room_manager.deal_room()


func _refresh_hud() -> void:
	var total_cards: int = deck_config.get_total_count()
	_room_label.text = "Room: %d" % RunData.turn_count
	_deck_label.text = "Deck: %d / %d" % [deck_component.get_remaining_count(), total_cards]
	_seed_label.text = "Seed: %d" % RunData.current_seed

	if _run_finished:
		_status_label.text = "Dungeon Cleared! (%d / %d resolved)" % [deck_component.get_discard_count(), total_cards]
		_flee_button.disabled = true
		_flee_button.text = "Flee Room"
		return

	if deck_component.get_remaining_count() == 0:
		_status_label.text = "Final Room: Resolve all remaining encounters!"
		_flee_button.disabled = true
		_flee_button.text = "Flee (Final Room)"
		return

	var needed: int = maxi(0, RoomManagerComponent.RESOLUTIONS_PER_ROOM - room_manager.resolved_this_turn)
	_status_label.text = "Resolve %d more encounter(s) or Flee" % needed
	_flee_button.disabled = not room_manager.can_flee

	if room_manager.can_flee:
		_flee_button.text = "Flee Room"
	elif room_manager.fled_last_turn:
		_flee_button.text = "Flee (Used Last Room)"
	else:
		_flee_button.text = "Flee (Room Started)"