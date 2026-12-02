extends Node

const SAVE_PATH: String = "user://save_data.json"
const SAVE_VERSION: int = 1
const MAX_HIGH_SCORES: int = 10
const MAX_RUN_HISTORY: int = 50

var _data: Dictionary = {}


func _ready() -> void:
	load_data()


func load_data() -> void:
	_data = _create_default_data()

	if not FileAccess.file_exists(SAVE_PATH):
		save_data()
		return

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open '%s' for reading. Using defaults." % SAVE_PATH)
		return

	var raw_text: String = file.get_as_text()
	file.close()

	if raw_text.strip_edges().is_empty():
		return

	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: Corrupted save file at '%s'. Reverting to defaults." % SAVE_PATH)
		return

	_merge_loaded_data(parsed as Dictionary)


func save_data() -> Error:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		var err: Error = FileAccess.get_open_error()
		push_error("SaveManager: Failed to open '%s' for writing (error %d)." % [SAVE_PATH, err])
		return err

	file.store_string(JSON.stringify(_data, "\t"))
	file.close()
	return OK


func get_setting(key: String, default_value: Variant = null) -> Variant:
	var settings: Dictionary = _data.get("settings", {})
	return settings.get(key, default_value)


func set_setting(key: String, value: Variant) -> void:
	var settings: Dictionary = _data["settings"]
	settings[key] = value
	save_data()


func record_run(entry: Dictionary) -> void:
	var score: int = int(entry.get("score", 0))
	var is_victory: bool = bool(entry.get("victory", false))
	var monsters_slain: int = int(entry.get("monsters_slain", 0))

	var stats: Dictionary = _data["stats"]
	stats["runs_played"] = int(stats.get("runs_played", 0)) + 1
	if is_victory:
		stats["runs_won"] = int(stats.get("runs_won", 0)) + 1
	stats["monsters_slain"] = int(stats.get("monsters_slain", 0)) + monsters_slain
	if score > int(stats.get("best_score", -9999)):
		stats["best_score"] = score

	var history: Array = _data["run_history"]
	history.push_front(entry.duplicate(true))
	if history.size() > MAX_RUN_HISTORY:
		history.resize(MAX_RUN_HISTORY)

	var high_scores: Array = _data["high_scores"]
	high_scores.append(entry.duplicate(true))
	high_scores.sort_custom(_sort_scores_descending)
	if high_scores.size() > MAX_HIGH_SCORES:
		high_scores.resize(MAX_HIGH_SCORES)

	save_data()


func get_high_scores() -> Array:
	return (_data.get("high_scores", []) as Array).duplicate(true)


func get_stats() -> Dictionary:
	return (_data.get("stats", {}) as Dictionary).duplicate(true)


func reset_save() -> void:
	_data = _create_default_data()
	save_data()


func _create_default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"settings": {
			"sfx_enabled": true,
			"music_enabled": true,
			"haptics_enabled": true,
			"strict_weapon_degradation": true,
		},
		"stats": {
			"runs_played": 0,
			"runs_won": 0,
			"best_score": -9999,
			"monsters_slain": 0,
		},
		"high_scores": [],
		"run_history": [],
	}


func _merge_loaded_data(loaded: Dictionary) -> void:
	_data["version"] = int(loaded.get("version", SAVE_VERSION))

	if loaded.get("settings") is Dictionary:
		var loaded_settings: Dictionary = loaded["settings"]
		for key: Variant in loaded_settings.keys():
			_data["settings"][key] = loaded_settings[key]

	if loaded.get("stats") is Dictionary:
		var loaded_stats: Dictionary = loaded["stats"]
		for key: Variant in loaded_stats.keys():
			_data["stats"][key] = loaded_stats[key]

	if loaded.get("high_scores") is Array:
		_data["high_scores"] = (loaded["high_scores"] as Array).duplicate(true)

	if loaded.get("run_history") is Array:
		_data["run_history"] = (loaded["run_history"] as Array).duplicate(true)


func _sort_scores_descending(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("score", 0)) > int(b.get("score", 0))