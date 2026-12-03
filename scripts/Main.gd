extends Control

const DEFAULT_DECK_PATH: String = "res://data/dungeon_deck_default.tres"
const DUNGEON_RUN_SCENE_PATH: String = "res://scenes/game/dungeon_run.tscn"

var _current_screen: Node = null


func _ready() -> void:
	if _run_phase_0_smoke_check():
		_mount_screen(DUNGEON_RUN_SCENE_PATH)


func _run_phase_0_smoke_check() -> bool:
	var all_passed: bool = true

	if EventBus == null or SaveManager == null or GameState == null or RunData == null:
		push_error("[Phase 0] FAIL: One or more autoloads failed to initialize.")
		all_passed = false
	else:
		print("[Phase 0] PASS: Autoloads initialized (EventBus, SaveManager, GameState, RunData).")

	if not FileAccess.file_exists(SaveManager.SAVE_PATH):
		push_error("[Phase 0] FAIL: Save file was not created at '%s'." % SaveManager.SAVE_PATH)
		all_passed = false
	else:
		var strict_rule: bool = bool(SaveManager.get_setting("strict_weapon_degradation", true))
		print("[Phase 0] PASS: SaveManager loaded '%s' (strict_weapon_degradation=%s)." % [SaveManager.SAVE_PATH, strict_rule])

	if not ResourceLoader.exists(DEFAULT_DECK_PATH):
		push_error("[Phase 0] FAIL: Missing '%s'. Run scripts/tools/GenerateDefaultDeck.gd first." % DEFAULT_DECK_PATH)
		all_passed = false
	else:
		var deck_config: DungeonDeckConfig = load(DEFAULT_DECK_PATH) as DungeonDeckConfig
		if deck_config == null:
			push_error("[Phase 0] FAIL: Could not load '%s' as DungeonDeckConfig." % DEFAULT_DECK_PATH)
			all_passed = false
		else:
			var validation_errors: PackedStringArray = deck_config.validate()
			if validation_errors.is_empty():
				print("[Phase 0] PASS: Loaded '%s' with %d valid encounters." % [DEFAULT_DECK_PATH, deck_config.get_total_count()])
			else:
				push_error("[Phase 0] FAIL: Deck validation errors:\n- " + "\n- ".join(validation_errors))
				all_passed = false

	if all_passed:
		print("[Phase 0] ALL CHECKS PASSED.")

	return all_passed


func _mount_screen(scene_path: String) -> void:
	if not ResourceLoader.exists(scene_path):
		push_error("[Main] Missing scene at '%s'." % scene_path)
		return

	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("[Main] Failed to load PackedScene at '%s'." % scene_path)
		return

	if _current_screen != null:
		_current_screen.queue_free()

	_current_screen = packed.instantiate()
	add_child(_current_screen)