class_name PausePanel extends PanelContainer

var main_menu_uid: String = "uid://dt5xamoe48268"

var tween: Tween
var hide_vec2: Vector2 = Vector2(1.0, 0.0)

@onready var resume_button: Button = $MarginContainer/VBoxContainer/ResumeButton
@onready var return_button: Button = $MarginContainer/VBoxContainer/ReturnButton
@onready var sfx: Node = $SFX

@onready var seraphim_sticker: TextureRect = $StickerMargin/SeraphimSticker
@onready var nyx_sticker: TextureRect = $StickerMargin/NyxSticker
@onready var chambo_sticker: TextureRect = $StickerMargin/ChamboSticker

func _init() -> void:
	GameManager.pause_game.emit()
	offset_transform_enabled = true
	offset_transform_scale = hide_vec2

func _ready() -> void:
	get_tree().call_group("stickers", "hide")
	show_pause_panel()
	
	resume_button.grab_focus()
	for button in find_children("*", "Button"):
		button.focus_entered.connect(sfx.play_ui_up)

# handles unpausing
func _input(event: InputEvent) -> void:
	for player : PlayerDefinition in GameManager.player_list:
		if player.is_cpu:
			return
		if event.is_action_pressed(player.controls.actions["start"]) and GameManager.game_paused:
			#get_viewport().set_input_as_handled()
			print("UNPAUSE")
			hide_pause_panel()
		elif event.is_action_pressed(player.controls.actions["forward"]):
			sfx.play_ui_select()
			match get_viewport().gui_get_focus_owner():
				resume_button:
					resume_button.pressed.emit()
				return_button:
					return_button.pressed.emit()

func _resume_button_pressed() -> void:
	hide_pause_panel()
	GameManager.unpause_game.emit()

func _return_button_pressed() -> void:
	GameManager.load_into_path(main_menu_uid, 0)
	# set booleans to reset state
	GameManager.reset_selections()
	GameManager.game_paused = false
	GameManager.remove_all_cpus()
	GameManager.toggle_in_match()

#region Tweens
func show_pause_panel() -> void:
	GameManager.game_paused = true
	show()
	var random_sticker : int = randi_range(0,2)
	match random_sticker:
		0:
			seraphim_sticker.show()
		1:
			nyx_sticker.show()
		2:
			chambo_sticker.show()
	_reset_tween()
	tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(self, "offset_transform_scale", Vector2.ONE, 0.3)

func hide_pause_panel() -> void:
	_reset_tween()
	tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(self, "offset_transform_scale", hide_vec2, 0.3)
	await tween.finished
	GameManager.unpause_game.emit()
	GameManager.game_paused = false
	queue_free()

func _reset_tween() -> void:
	if tween:
		tween.kill()
	tween = create_tween()
#endregion
