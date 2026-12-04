class_name DefeatScreen
extends ColorRect

signal new_run_requested()
signal replay_seed_requested(seed_value: int)

@onready var _new_best_label: Label = %NewBestLabel
@onready var _killer_icon: TextureRect = %KillerIcon
@onready var _killer_label: Label = %KillerLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _breakdown_label: Label = %BreakdownLabel
@onready var _stats_label: Label = %StatsLabel
@onready var _seed_label: Label = %SeedLabel
@onready var _copy_seed_button: Button = %CopySeedButton
@onready var _replay_seed_button: Button = %ReplaySeedButton
@onready var _new_run_button: Button = %NewRunButton

var _seed_value: int = 0


func _ready() -> void:
	_copy_seed_button.pressed.connect(_on_copy_seed_pressed)
	_replay_seed_button.pressed.connect(_on_replay_seed_pressed)
	_new_run_button.pressed.connect(_on_new_run_pressed)
	visible = false


func show_defeat(
	final_score: int,
	killer: MonsterData,
	remaining_count: int,
	remaining_power_sum: int,
	monsters_slain: int,
	seed_value: int,
	is_new_best: bool
) -> void:
	_seed_value = seed_value
	_new_best_label.visible = is_new_best

	if killer != null and killer.illustration != null:
		_killer_icon.texture = killer.illustration
		_killer_icon.visible = true
	else:
		_killer_icon.texture = null
		_killer_icon.visible = false

	if killer != null:
		_killer_label.text = "Slain by %s (PWR %d)" % [killer.display_name, killer.power_value]
	else:
		_killer_label.text = "Slain in the Dungeon"

	_score_label.text = "Final Score: %d" % final_score
	_breakdown_label.text = "Remaining Monsters: %d (Total Power: %d)\nPenalty: 0 - %d = %d" % [
		remaining_count,
		remaining_power_sum,
		remaining_power_sum,
		final_score,
	]
	_stats_label.text = "Monsters Slain: %d" % monsters_slain
	_seed_label.text = "Seed: %d" % seed_value
	_copy_seed_button.text = "Copy Seed"
	visible = true


func close() -> void:
	visible = false


func _on_copy_seed_pressed() -> void:
	DisplayServer.clipboard_set(str(_seed_value))
	_copy_seed_button.text = "Copied!"


func _on_replay_seed_pressed() -> void:
	var seed_to_replay: int = _seed_value
	close()
	replay_seed_requested.emit(seed_to_replay)


func _on_new_run_pressed() -> void:
	close()
	new_run_requested.emit()