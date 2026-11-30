extends UIState

@onready var sfx: Node = %SFX

func _input(event: InputEvent) -> void:
	if ui_root.current_state != ui_root.State.TITLE_SCREEN:
		return
	
	for player : PlayerDefinition in GameManager.player_list:
		if event.is_action_pressed(player.controls.actions["start"]):
			sfx.play_ui_select()
