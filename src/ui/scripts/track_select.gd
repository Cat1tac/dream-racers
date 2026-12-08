extends UIState

@onready var back_button: NavButton = $BackButtonMargin/BackButton
@onready var next_button: NavButton = $NextButtonMargin/NextButton
@onready var track_nametag: Label = $VBoxContainer/SelectedTrackView/VBoxContainer/Track_Nametag
@onready var track_screenshot: TextureRect = $VBoxContainer/SelectedTrackView/Track_screenshot
@export var track_names: Array[String]
@export var track_images: Array[Texture]

# buttons
@onready var track_button_1: TextureButton = $VBoxContainer/TrackViewMargin/TrackViewHBox/TrackIcon1/TrackButton
@onready var track_button_2: TextureButton = $VBoxContainer/TrackViewMargin/TrackViewHBox/TrackIcon2/TrackButton
@onready var track_button_3: TextureButton = $VBoxContainer/TrackViewMargin/TrackViewHBox/TrackIcon3/TrackButton
@onready var track_button_4: TextureButton = $VBoxContainer/TrackViewMargin/TrackViewHBox/TrackIcon4/TrackButton

#speed selection
@onready var speed_nametag: Label = $VBoxContainer/SelectedTrackView/VBoxContainer/Speed_Nametag
@export var speed_names: Array[String]
@export var speed_colors: Array[Color]

@onready var sfx: Node = %SFX

func _ready() -> void:
	track_nametag.text = track_names[0]
	track_screenshot.texture = track_images[0]
	
	self.visibility_changed.connect(_show_back_button)
	
	if GameManager.current_track == GameManager.SelectedTrack.NONE:
		pass
		#next_button.exit()
	
	for button in find_children("TrackButton", "Button"):
		button.focus_entered.connect(sfx.play_ui_up)
		
	#set up speed nametag
	speed_nametag.text = speed_names[GameManager.current_speed]
	speed_nametag.add_theme_color_override("font_color",speed_colors[GameManager.current_speed])
	
	get_viewport().gui_focus_changed.connect(update_track_display)


func _input(event: InputEvent) -> void:
	if ui_root.current_state != ui_root.State.TRACK_SELECT:
		return
	
	# custom control handling with PlayerDefintion 
	# emit the button pressed with ui_select
	for player : PlayerDefinition in GameManager.player_list:
		if event.is_action_pressed(player.controls.actions["right"]):
			sfx.play_ui_up()
			#update_track_display(1)
			
		elif event.is_action_pressed(player.controls.actions["left"]):
			sfx.play_ui_down()
			#update_track_display(-1)
		
		elif event.is_action_pressed(player.controls.actions["forward"]):
			sfx.play_ui_select()
			match get_viewport().gui_get_focus_owner():
				track_button_1:
					track_button_1.pressed.emit()
				track_button_2:
					track_button_2.pressed.emit()
				next_button:
					next_button.pressed.emit()
					
		#speed contols
		if event.is_action_pressed(player.controls.actions["up"]):
			GameManager.change_current_speed(1)
			speed_nametag.text = speed_names[GameManager.current_speed]
			speed_nametag.add_theme_color_override("font_color",speed_colors[GameManager.current_speed])
		if event.is_action_pressed((player.controls.actions["down"])):
			GameManager.change_current_speed(-1)
			speed_nametag.text = speed_names[GameManager.current_speed]
			speed_nametag.add_theme_color_override("font_color",speed_colors[GameManager.current_speed])
		
		# next button pressed
		elif event.is_action_pressed(player.controls.actions["start"]):
			
			next_button.pressed.emit()
		
		# deselect goes back
		elif event.is_action_pressed(player.controls.actions["backwards"]):
			sfx.play_ui_back()
			back_button.pressed.emit()
			back_button.hide()
			next_button.exit()

func _process(_delta: float) -> void:
	pass

func _track_1_button_pressed() -> void:
	GameManager.set_track(GameManager.SelectedTrack.TREE)
	_show_next_button()

func _track_2_button_pressed() -> void:
	GameManager.set_track(GameManager.SelectedTrack.SHIP)
	_show_next_button()

func _track_3_button_pressed() -> void:
	pass # Replace with function body.

func _track_4_button_pressed() -> void:
	pass # Replace with function body.
	
#region transitions
func _back_button_pressed() -> void:
	GameManager.set_track(GameManager.SelectedTrack.NONE)
	
func _next_button_pressed() -> void:
	next_button._pressed()

#endregion
func _show_back_button() -> void:
	back_button.set_onscreen()
	
func _show_next_button() -> void:
		next_button.enter()
		next_button.grab_focus()
		
func update_track_display(focused_node:Node) -> void:
	match focused_node:
		track_button_1:
			track_nametag.text = track_names[0]
			track_screenshot.texture = track_images[0]
		track_button_2:
			track_nametag.text = track_names[1]
			track_screenshot.texture = track_images[1]
		track_button_3:
			track_nametag.text = track_names[2]
			track_screenshot.texture = track_images[2]
		track_button_4:
			track_nametag.text = track_names[3]
			track_screenshot.texture = track_images[3]
	
