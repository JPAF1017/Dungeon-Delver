extends Node

enum State {
	MENU,
	PLAYING,
	PAUSED,
	VICTORY,
	DEFEAT,
}

var current_state: State = State.MENU


func is_state(state: State) -> bool:
	return current_state == state


func transition_to(new_state: State) -> void:
	if new_state == current_state:
		return
	var previous_state: State = current_state
	current_state = new_state
	EventBus.game_state_changed.emit(previous_state, current_state)