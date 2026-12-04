class_name VictoryScreen
extends ColorRect

signal new_run_requested()
signal replay_seed_requested(seed_value: int)

@onready var _new_best_label: Label = %NewBestLabel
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


func show_victory(
	final_score: int,
	final_hp: int,
	max_hp: int,
	overheal_potion: PotionData,
	monsters_slain: int,
	seed_value: int,
	is_new_best: bool
) -> void:
	_seed_value = seed_value
	_new_best_label.visible = is_new_best
	_score_label.text = "Final Score: %d" % final_score

	if final_hp == max_hp and overheal_potion != null:
		_breakdown_label.text = "Final HP: %d / %d\nOverheal Bonus (%s): +%d" % [
			final_hp,
			max_hp,
			overheal_potion.display_name,
			overheal_potion.power_value,
		]
	else:
		_breakdown_label.text = "Final HP: %d / %d\nOverheal Bonus: None" % [final_hp, max_hp]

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