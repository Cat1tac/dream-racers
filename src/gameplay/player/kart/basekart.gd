class_name Model extends Node3D

@onready var kart: Node3D = %kart
@export var charge_markers : Array[Marker3D]
@export var boost_markers : Array[Marker3D]
@export var stats : Stats
@export var container : Node3D
# Controls animation for player
@export var animation_tree : AnimationTree

@export var skeleton : Skeleton3D

enum STATE {
	IN_RACE,
	IN_CHARACTER_SELECT,
	HIT
} 

@export var current_state : STATE

#region in-race
var tween : Tween
var air_num_spins : int = 2
var ground_num_spins : int = 5
var spinning : bool = false
var kart_scale : Vector3
var kart_model_scale : Vector3
var _turning_position : float = 0.0 #For turning the character
var center : Node3D
@export var tricking : bool #for determinin if character is tricking 
#endregion

#region character select
var selected : bool
#endregion

func _ready() -> void:
	kart_scale = scale
	kart_model_scale = kart.scale
	
	_duplicate_shader()
	
func _process(_delta: float) -> void:
	match current_state:
		STATE.IN_CHARACTER_SELECT: 
			_handle_in_character_select_logic()
		STATE.IN_RACE:
			_handle_in_race_logic(_delta)
			
func _reset_tween() -> void:
	if tween:
		tween.kill()
	tween = create_tween()

func _duplicate_shader() -> void:
	for child : MeshInstance3D in skeleton.get_children():
		for i in child.get_surface_override_material_count():
			var duplicated_material = child.get_surface_override_material(i).duplicate_deep()
			child.set_surface_override_material(i, duplicated_material)

#region In Character Select
func _handle_in_character_select_logic() -> void:
	pass
#endregion

#region In Race
func _handle_in_race_logic(_delta : float) -> void:
	pass
	#
func do_trick_anim() -> void:
	if current_state == STATE.HIT:
		return
	_reset_tween()
	if spinning:
		var num_spins : float = container.rotation.y / TAU
		var one_spin : float = num_spins - floor(num_spins)
		container.rotation.y = one_spin * TAU
	
	spinning = false
	tween.tween_property(kart, "rotation", Vector3(kart.rotation.x + (TAU * air_num_spins), kart.rotation.y, kart.rotation.z + (TAU * (air_num_spins - 1))) , 0.8)
	tween.set_parallel()
	tween.tween_property(container, "rotation", Vector3.ZERO, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tricking = true
	await tween.finished
	_reset_tween()
	tween.tween_property(kart, "rotation", Vector3.ZERO, 0)
	tricking = false
	
func do_spin_anim(duration : float) -> void:
	if spinning or current_state == STATE.HIT:
		return
	spinning = true
	_reset_tween()
	tween.tween_property(container, "rotation", container.rotation + (Vector3.UP * TAU * ground_num_spins),duration)#.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	spinning = false
	container.rotation = Vector3.ZERO
	
func do_spin_stop_anim(duration : float) -> void:
	if current_state == STATE.HIT:
		return
	spinning = false
	_reset_tween()
	var num_spins : float = container.rotation.y / TAU
	var one_spin : float = num_spins - floor(num_spins)
	container.rotation.y = one_spin * TAU
	
	if container.rotation == Vector3.ZERO:
		tween.tween_property(container, "rotation", container.rotation + (Vector3.UP * TAU), duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await tween.finished
		container.rotation = Vector3.ZERO
	else:
		tween.tween_property(container, "rotation", Vector3.ZERO, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	print("playing")
	
func do_grow_anim(end_scale : Vector3) -> void:
	_reset_tween()
	tween.tween_property(kart, "scale", end_scale, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(kart, "scale", kart_model_scale, 0.3)
	
func do_spin_hit_anim(direction : float) -> void:
	current_state = STATE.HIT
	spinning = false
	tricking = false
	container.rotation = Vector3.ZERO
	_reset_tween()
	tween.tween_method(func(current_rotation : Vector3) -> void:
		container.rotation = current_rotation, 
		container.rotation, 
		container.rotation + (Vector3.FORWARD * direction * (PI/4)), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) 
	tween.tween_property(container, "rotation", Vector3.ZERO, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT) 
	current_state = STATE.IN_RACE
	
func do_squashed_anim(_duration : float) -> void:
	current_state = STATE.HIT
	spinning = false
	tricking = false
	_reset_tween()
	tween.tween_property(container, "scale", Vector3(1, 0.1, 1), 0.05)
	await get_tree().create_timer(0.5).timeout
	_reset_tween()
	tween.set_loops(5)
	tween.tween_property(container, "scale", Vector3(1, 0.1, 1), 0.1)
	tween.tween_property(container, "scale", Vector3(1, 0.4, 1), 0.1)
	await tween.finished
	_reset_tween()
	tween.tween_property(container, "scale", Vector3(1, 1, 1), 0.1)
	current_state = STATE.IN_RACE

func do_shake_anim(duration : float) -> void:
	current_state = STATE.HIT
	spinning = false
	tricking = false
	container.rotation = Vector3.ZERO
	_reset_tween()
	tween.tween_property(container, "rotation", container.rotation + Vector3.UP * (PI/3), duration * 0.2)
	tween.tween_property(container, "rotation", container.rotation + Vector3.UP * -(PI/3), duration * 0.2)
	tween.tween_property(container, "rotation", container.rotation + Vector3.UP * (PI/5), duration * 0.2)
	tween.tween_property(container, "rotation", container.rotation + Vector3.UP * -(PI/5), duration * 0.2)
	tween.tween_property(container, "rotation", Vector3.ZERO, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	current_state = STATE.IN_RACE

func do_explosion_anim(_duration : float) -> void:
	current_state = STATE.HIT
	spinning = false
	tricking = false
	container.rotation = Vector3.ZERO
	_reset_tween()
	# Sends it up
	tween.tween_property(container, "position", Vector3.UP * 4, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.set_parallel()
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * (TAU * 3), 0.8)
	tween.chain()
	#send it down
	tween.tween_property(container, "position", Vector3.ZERO, 0.4)
	tween.set_parallel()
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * (TAU * 5), 0.4)
	tween.chain()
	tween.tween_property(container, "rotation", Vector3.ZERO, 0)
	await tween.finished
	#Shakes it upon landing
	_reset_tween()
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * (PI/8), 0.15)
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * -(PI/9), 0.15)
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * (PI/10), 0.15)
	tween.tween_property(container, "rotation", container.rotation + Vector3.RIGHT * -(PI/11), 0.15)
	tween.tween_property(container, "rotation", Vector3.ZERO, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	print("rnu")
	current_state = STATE.IN_RACE
	
func set_kart_rotation(current_rotation : Vector3) -> void:
	kart.rotation = current_rotation

func set_model_rotation(current_rotation : Vector3) -> void:
	container.rotation = current_rotation
	
func steer_character(direction : float, drifting : bool, delta : float) -> void:
	var drifting_amt := 0.0 if !drifting else 0.5
	var max_steer := direction * (0.5 + drifting_amt)
	_turning_position = lerp(_turning_position, max_steer, 1 - pow(0.5, 60 * delta)) 
	animation_tree["parameters/In Race/Driving/Turning/blend_position"] = _turning_position
	
#endregion
