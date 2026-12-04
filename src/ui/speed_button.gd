extends "res://src/ui/scripts/menu/next_button.gd"

@onready var press_start_label: Label = $PressStartLabel

@export var slow_color: Color
@export var normal_color: Color
@export var fast_color: Color
const SPEED_BUTTON_STYLE_BOX_FLAT = preload("uid://dwok4ji1eku43")

var selected_speed: GameManager.speeds = GameManager.speeds.Dreamstride

func _ready() -> void:
	display_speed()

func _pressed() -> void:
	_reset_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "offset_transform_scale", Vector2(1.5,1.5), 0.35)
	
	await tween.finished
	exit()

func _input(event: InputEvent) -> void:
	if !has_focus():
		return
	for player : PlayerDefinition in GameManager.player_list:
		if event.is_action_pressed(player.controls.actions["up"]):
			GameManager.current_speed = wrapi(GameManager.current_speed+1,0,GameManager.speeds.size())
			display_speed()
		if event.is_action_pressed(player.controls.actions["down"]):
			GameManager.current_speed = wrapi(GameManager.current_speed-1,0,GameManager.speeds.size())
			display_speed()
	
func display_speed() -> void:
	var new_stylebox := get_theme_stylebox("normal").duplicate()
	match GameManager.current_speed:
		GameManager.speeds.Sleepwalk:
			new_stylebox.bg_color = slow_color
			text = "SleepWalk"
		GameManager.speeds.Dreamstride:
			new_stylebox.bg_color = normal_color
			text = "DreamStride"
		GameManager.speeds.NightChase:
			new_stylebox.bg_color = fast_color
			text = "NightChase"
	add_theme_stylebox_override("normal",new_stylebox)
