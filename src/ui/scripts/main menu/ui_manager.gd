class_name UIManager extends Node

var current_state: State = State.NONE
@onready var title_screen: UIState = %TitleScreen
@onready var main_menu: UIState = %MainMenu
@onready var character_select: UIState = %CharacterSelect
@onready var track_select: UIState = %TrackSelect

@onready var race_button: Button = %RaceButton
@onready var track_icon_1: TextureButton = $UILayer/TrackSelect/VBoxContainer/TrackViewMargin/TrackViewHBox/TrackIcon1/TrackButton

var is_transitioning: bool

@onready var main_music: AudioStreamPlayer = $MainMusic
var music_time: float # offset of transisions
var music_stage_start: float = 0.0
var music_stage_end: float = 0.0
var seconds_per_beat:= 60.0/170.0 # used for precise timing calculations

## defined states that the UI can be in
enum State {
	NONE,
	TITLE_SCREEN, 
	MAIN_MENU, 
	CHAR_SELECT, 
	TRACK_SELECT,
	}

	
# TODO set & auto detect what UI state is active based on which is visible
func _ready() -> void:
	_default_music_bus_fx()
	main_music.play()
	switch_music_stage(1)
	if title_screen.visible:
		current_state = State.TITLE_SCREEN
		main_menu.set_initial_focus(race_button)
	

func _input(event: InputEvent) -> void:
	for player : PlayerDefinition in GameManager.player_list:
		if event.is_action_pressed(player.controls.actions["start"]) and current_state == State.TITLE_SCREEN:
			title_screen.transition_to_state(main_menu)
			is_transitioning = true
			await title_screen.transition_finished
			is_transitioning = false 
			
			current_state = State.MAIN_MENU
			main_menu.set_initial_focus(race_button)
			main_menu.show_race_dream()
		
		elif event.is_action_pressed(player.controls.actions["backwards"]) and current_state == State.MAIN_MENU:
			main_menu.transition_to_state(title_screen)
			is_transitioning = true
			await main_menu.transition_finished
			is_transitioning = false 
			
			_validate_ui_state()

#region forward transitions
func _race_button_pressed() -> void:
	main_menu.accept_event()
	main_menu.transition_to_state(character_select)
	is_transitioning = true
	await main_menu.transition_finished
	is_transitioning = false
	
	_validate_ui_state()
	switch_music_stage(2)

func _character_next_button_pressed() -> void:
	character_select.transition_to_state(track_select)
	
	is_transitioning = true
	await character_select.transition_finished
	is_transitioning = false
	switch_music_stage(3)
	
	current_state = State.TRACK_SELECT
	track_select.set_initial_focus(track_icon_1)
	
func _track_next_button_pressed() -> void:
	if GameManager.current_track == GameManager.SelectedCharacter.NONE:
		return
	main_music.stop()
	GameManager.load_into_path("uid://dl7oklus7v6pk", 0)
	GameManager.toggle_in_match()
#endregion

#region back transitions
func _char_back_button_pressed() -> void:
	if is_transitioning:
		return
	character_select.transition_to_state(main_menu)
	
	is_transitioning = true
	await character_select.transition_finished
	is_transitioning = false
	
	current_state = State.MAIN_MENU
	main_menu.set_initial_focus(race_button)
	switch_music_stage(1)

func _track_back_button_pressed() -> void:
	if is_transitioning:
		return
	track_select.transition_to_state(character_select)
	GameManager.reset_selections()
	
	is_transitioning = true
	await track_select.transition_finished
	is_transitioning = false
	
	current_state = State.CHAR_SELECT
	
	switch_music_stage(2)
#endregion

#region music

# tracks time within sections to transition seamlessly
func _process(delta: float) -> void:
	if is_transitioning:
		set_process_input(false)
	else:
		set_process_input(true)
	
	music_time += delta
	if !is_instance_valid(main_music):
		return
	if main_music.get_playback_position() >= music_stage_end:
		print("Audio: Loop End Passed")
		music_time = 0
		main_music.play(music_stage_start)

# transitions to each section of the main theme depending on UI state
func switch_music_stage(state: int) -> void:
	match state:
		1:
			music_stage_start = 0.0 
			music_stage_end = 64 * seconds_per_beat
		2:
			music_stage_start = 64 * seconds_per_beat
			music_stage_end = 128 * seconds_per_beat
		3:
			music_stage_start = 128 * seconds_per_beat
			music_stage_end = 192 * seconds_per_beat
		_:
			print("AudioError: Swapped to an Undefined stage")
	
	main_music.play(music_stage_start + music_time)

#endregion

# fixes multiple inputs when going forward and back on main menu
func _validate_ui_state() -> void:
	if title_screen.visible:
		current_state = State.TITLE_SCREEN
	elif character_select.visible:
		current_state = State.CHAR_SELECT

# supposed to consolidate transition flag logic but doesn't work rn
func transition_flag(state: UIState) -> void:
	is_transitioning = true
	await state.transition_finished
	is_transitioning = false

func _default_music_bus_fx() -> void:
	AudioServer.set_bus_effect_enabled(3, 0, false)
	AudioServer.set_bus_effect_enabled(3, 1, false)
