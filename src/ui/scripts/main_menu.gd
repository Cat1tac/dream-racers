extends UIState

@onready var race_button: Button = %RaceButton
@onready var info_button: Button = %InfoButton
@onready var exit_button: Button = %ExitButton
@onready var info_menu_uid: String = "uid://dp6d5y1bceddg"
@onready var how_to_play_window: = preload("uid://cr8hhutactn1a")
@onready var sfx: Node = %SFX

@onready var race_dream_panel: Panel = %RaceDreamPanel
@onready var info_dream_panel: Panel = %InfoDreamPanel
@onready var exit_dream_panel: Panel = %ExitDreamPanel

var accept_input : bool = true
var tween : Tween

func _ready() -> void:
	Events.on_how_to_play.connect(_toggle_main_menu_input)
	
	# find every button and assign audio on its focus entered
	for button in find_children("*", "Button"):
		button.focus_entered.connect(sfx.play_ui_up)
		button.pressed.connect(sfx.play_ui_select)
		
		race_dream_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
		info_dream_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
		exit_dream_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _input(event: InputEvent) -> void:
	if ui_root.current_state != ui_root.State.MAIN_MENU:
		return
	
	if !accept_input:
		return
	
	for player : PlayerDefinition in GameManager.player_list:
		if race_button.has_focus():
			show_race_dream()
			if event.is_action_pressed(player.controls.actions["forward"]):
				race_button.pressed.emit()
		
		if info_button.has_focus():
			show_info_dream()
			if event.is_action_pressed(player.controls.actions["forward"]) or event.is_action_pressed("ui_accept"):
				info_button.pressed.emit()
				GameManager.load_into_path(info_menu_uid, 1)
			
		if exit_button.has_focus():
			show_exit_dream()
			if event.is_action_pressed(player.controls.actions["forward"]) or event.is_action_pressed("ui_accept"):
				exit_button.pressed.emit()
				get_tree().quit()
		
		if Input.is_action_just_pressed(player.controls.actions["leave"]):
			GameManager.remove_player(player)

#region Dream Panels
func show_race_dream() -> void:
	_tween_dream(race_dream_panel)
	
	_reset_dream_panel(info_dream_panel)
	_reset_dream_panel(exit_dream_panel)

func show_info_dream() -> void:
	_tween_dream(info_dream_panel)
	
	_reset_dream_panel(race_dream_panel)
	_reset_dream_panel(exit_dream_panel)

func show_exit_dream() -> void:
	_tween_dream(exit_dream_panel)
	
	_reset_dream_panel(race_dream_panel)
	_reset_dream_panel(info_dream_panel)

func _tween_dream(panel : Panel) -> void:
	_reset_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).set_parallel()
	tween.tween_property(panel, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)
	tween.tween_property(panel, "offset_transform_scale", Vector2(1.05, 1.05), 0.2)

func _reset_dream_panel(panel : Panel) -> void:
	panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	panel.offset_transform_scale = Vector2.ONE

#endregion

func _button_focus_tween(button : Button) -> void:
	_reset_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(button, "offset_transform_scale", Vector2(1.1, 1.1), 0.5)

func _toggle_main_menu_input(how_to_play_open : bool) -> void:
	accept_input = how_to_play_open
	race_button.disabled = !how_to_play_open
	info_button.disabled = !how_to_play_open
	exit_button.disabled = !how_to_play_open

func _reset_tween():
	if tween:
		tween.kill()
	tween = create_tween()
