class_name Kart_Sphere extends RigidBody3D
## Handles all movement and phsyics interaction dealing with the kart
@export var player : Player
@export var ground_cast : RayCast3D
@export var snap_cast : RayCast3D
@export var wall_cast : ShapeCast3D
@export var chargeParticles : Array[KartParticlesManager]
@export var boostParticles : Array[KartParticlesManager]
@export var spin_vfx : SpinVFX
@export var hover_vfx : Node3D
@onready var center: Node3D = %Center
@onready var spin_hitbox: SpinHitbox = %SpinHitbox
@onready var spin_hurt_box: SpinHurtBox = %SpinHurtBox
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var trail_spawner: Trail_Spawner = %TrailSpawner
#Sound Setup
@onready var audio_player: Player_SFX = %PlayerSFX

var kart_model : Model

#Inputs
var input_acceleration : float
var input_steering : float
var input_drift : bool
var input_spin : bool

var drift_direction : float

@export_group("Speed")
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var top_speed := 30.0 # Will be stat adjustable
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var reverse_top_speed := 10.0
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s^2") var acceleration := 15.0 # Will be stat adjustable
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var trailing_speed := 10.0
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s^2") var trailing_acceleration := 20.0

@export var brake_resistance := 15 ## How much resistance there is to forward movement when pressing in the opposite direction of the velocity
@export var ground_resistance := 5 ## How mcuh resistance there is to forward movement when coasting
@export var air_resistance := 5.0 ## How fast you lose speed in the air 
var top_speed_gross : float

@export_group("Steering")
@export_custom(PROPERTY_HINT_NONE, "suffix:degrees") var max_steering_angle_slow := 6.5 # will be stat adjustable
@export_custom(PROPERTY_HINT_NONE, "suffix:degrees") var max_steering_angle_fast := 4.5 # will be state adjustable
@export var no_acceleration_input_steering_mulitplier_fast := 1.5  ## controls how much more player can steer if not accelerating
@export var no_acceleration_input_steering_mulitplier_slow := 1.15
@export_custom(PROPERTY_HINT_NONE, "suffix:degrees/s") var air_steering_velocity := 50.0
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var wheel_base := 1.5
@export_range(0, 1) var traction_factor := 0.3 ## The factor by which the car will slide when turning (0 is no traction, 1 is no slide) (Starts to lose speed while drifitng when traction is less then 0.3)  
@export var drift_multiplier_upper := 1.5 ## Mulitplier for how much drifting influences turn angle
@export var drift_multiplier_lower : = 1.4
@export var drift_buffer := 0.5 ## Time player has to input a direction after starting drift
@export var snake_buffer := 0.15 ## Time you have to change drift direction after releasing drift
@export var snake_penalty_amt : float = 0.3 ## penalty for snaking
@export var drift_charge_curve : Curve

@export_group("Spin")
@export var spin_length := 1.0 ## How long the spin will last
@export var spin_curve : Curve
@export var spin_cooldown : float = 1.0 ## Time until player can use spin again
@export var spin_hit_slowdown_amounts : Dictionary = { ## How much the player is slowed when hit by a spin
	0: 0.85,
	1: 0.75,
	2: 0.65,
	3: 0.55,
	4: 0.45,
	5: 0.35,
	6: 0.15
}

@export var knockback : float = 25 ## How much the player is knocked back when hit by a spin

@export var trick_window : float = 0.2 ## How long player has to trick after going into air

@export_group("Boost")
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s^2") var boost_acceleration := 35.0
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var boost_top_speed : = 3.0
@export var dreamcatcher_speed_multiplier := 3
@export var dreamcatcher_time := 1.5
@export var boosts : Dictionary = { ## Dictionary containing divisors for drift boost speed/time and spin boost speed/time
	1:{"dftSpdFactor" : 0.5, "dftTimeFactor" : 0.5, "spinSpdFactor" : 0.4, "spinTimeFactor" : 0.4},
	2:{"dftSpdFactor" : 0.7, "dftTimeFactor" : 0.7, "spinSpdFactor" : 0.5, "spinTimeFactor" : 0.5},
	3:{"dftSpdFactor" : 1, "dftTimeFactor" : 1, "spinSpdFactor" : 0.6, "spinTimeFactor" : 0.6},
	4:{"dftSpdFactor" : 1.2, "dftTimeFactor" : 1.2, "spinSpdFactor" : 0.7, "spinTimeFactor" : 0.7},
	5:{"dftSpdFactor" : 1.5, "dftTimeFactor" : 1.5, "spinSpdFactor" : 0.8, "spinTimeFactor" : 0.8},
	6:{"dftSpdFactor" : 2, "dftTimeFactor" : 2, "spinSpdFactor" : 1.0, "spinTimeFactor" : 1.0}}
var boost_time_adjust : float # will be state adjustable

const FOV_DAMPING = 0.5 #how much speed mode affects fov change when the player boosts
						# 1 = all speed modes uniform, 0 = no damping

@export var boost_level_speed_time : Dictionary[BOOST_LEVEL, Dictionary] = {
	BOOST_LEVEL.ZERO : {
		"spd_multiplier" : 0,
		"timeMax" : 0,
		"uses" : 0
	},
	BOOST_LEVEL.ONE : {
		"spd_multiplier" : 0.8,
		"timeMax" : 1 + boost_time_adjust,
		"uses" : 0
	},
	BOOST_LEVEL.TWO : {
		"spd_multiplier" : 1.13,
		"timeMax" : 2 + boost_time_adjust,
		"uses" : 0
	},
	BOOST_LEVEL.THREE : {
		"spd_multiplier" : 1.46,
		"timeMax" : 3 + boost_time_adjust,
		"uses" : 0
	},
	BOOST_LEVEL.FOUR : {
		"spd_multiplier" : 1.8,
		"timeMax" : 4 + boost_time_adjust,
		"uses" : 0
	},
}
@export var stale_charge_curve : Curve

#region variables
var tween : Tween

#region Drifing and boosting
var drift_just_released : bool ##bool for if the kart just released drift button
var drift_buffer_timer : float ## increment timer for drift
var snake_buffer_timer : float ## increment timer for snaking

var currently_snaking : bool ##checks if player is currently snaking
var just_started_drift : bool ## check whether the kart should start the drift buffer
var drift_stage : int ##level of drift
var drift_timer : float ##increament timer for drift
var new_drift_timer_base : float ##new base timer to start from after snaking
var boost_timer : float ##increament timer for boost
var boost_actual_speed : float ##actual speed of boost
var boost_panels_drifted_over : int = 0
#endregion

#region stored charge
var stored_charge_level : int = 0
var boost_panels_driven_over_store : int = 0
var boost_panels_driven_over_timer : float = 0.2
var boost_panels_driven_over_increment : float
#endregion

var charge_level : int

var is_trailing : bool

#region Spinning and dreamcatcher speed
var spin_timer : float
var spin_timer_decremented : bool
var spin_top_speed_multiplicand : float
var spin_cooldown_timer : float
var speed_right_before_spin : float 
var dreamcatcher_boost : float
var dreamcatcher_boost_timer : float
var dreamcatcher_acceleration : float
#endregion

#region Steering and rotation
var steering : float = 0
var new_kart_rotation : Vector3 = Vector3.ZERO
var base_kart_rotation_y : float = 0.0
var current_model_up := Vector3.UP
var angular_speed : float
var ground_y_rotation : float
var air_y_rotation : float
#endregion

#region tricking
var tricked : bool # tells whether player has tricked yet or not
var trick_window_increment : float # timer that countdown
#endregion

#Start Stop Race Boolean
var isRacing: bool = false

#Simulated Controls
var sim_turn_vector: float = 0.0
var sim_move_vector: float = 0.0
var sim_spinInput: bool = false
var sim_driftInput: bool = false

#Externals
var controls : PlayerControls
var kartStats : Stats
var parent : Player

var kart_scale : Vector3
var spin_vfx_scale : Vector3
var hover_vfx_scale : Vector3
var neutral_basis : Basis

enum BOOST_LEVEL {
	ZERO,
	ONE,
	TWO,
	THREE,
	FOUR
}	
var current_boost_level : BOOST_LEVEL

#region racing states
enum STATES {
	RACE_START, # Used for start boost 
	RACING, # Used for normal racing
	RACE_END, # Used for when race is over
	HIT, # Used for when hit by obstacle
}
var currentState : STATES = STATES.RACE_START
#endregion

#region start boost
enum COUNTDOWN_STATES {
	OPEN,
	LATE,
	LOCKED
}
var currentCountdownState : COUNTDOWN_STATES = COUNTDOWN_STATES.LOCKED
var successful_start_boost_timings : int
var countdown_changed : bool
var previous_countdown_num : int
var start_boost_increase_window : float = 20 #frames
var start_boost_window_increament : float
var late_window : float = 10 #frames
var late_window_increament : float
var locked_out : bool
var pressed_this_window : bool
#endregion

#region hit state
enum HIT_BY {
	NONE,
	BURNER,
	PISTON,
	EXPLOSION,
	NIMBUS
}

var hit_by_time_dict : Dictionary[HIT_BY, float] = {
	HIT_BY.BURNER : 1.0,
	HIT_BY.PISTON : 1.0,
	HIT_BY.EXPLOSION : 1.2,
	HIT_BY.NIMBUS : 1.0
}

var current_hit_by_object : HIT_BY = HIT_BY.NONE
var hit_state_time : float #frames
var hit_state_increament : float
#endregion



#region raycast funcs
func on_ground() -> bool:
	ground_cast.force_raycast_update()
	return true if ground_cast.is_colliding() else false

func body_colliding_with_ground() -> bool:
	for body in get_colliding_bodies():
		if body.get_collision_layer_value(2):
			return true
	return false

func get_floor_normal() -> Vector3:
	if on_ground():
		return ground_cast.get_collision_normal()
	return Vector3.ZERO
	
func on_wall() -> bool:
	if wall_cast.is_colliding():
		return true
	return false
	
func get_wall_normal() -> Vector3:
	if on_wall():
		return wall_cast.get_collision_normal(0)
	return Vector3.ZERO
#endregion

#region kart input control
func _handle_states(delta : float) -> void:
	match currentState:
		STATES.RACE_START:
			if player.playerControlled:
				_handle_start_boost(delta)
			input_acceleration = 0.0
			input_steering = 0.0
			input_drift = false
			drift_just_released = true
		STATES.RACING:
			if player.playerControlled:
				_handle_input(delta)
			elif !player.playerControlled:
				_simulate_input(sim_turn_vector, sim_move_vector)
		STATES.RACE_END:
			input_acceleration = 0.0
			input_steering = 0.0
			input_drift = false
			drift_just_released = true
		STATES.HIT:
			if hit_state_increament > 0:
				player.reset_fov(delta)
				hit_state_increament -= delta
			else:
				spin_hurt_box.invincible = false
				currentState = STATES.RACING

func _handle_start_boost(delta : float) -> void:
	match currentCountdownState:
		COUNTDOWN_STATES.OPEN: # Player can increase start boost if they weren't locked out
			if start_boost_window_increament > 0:
				start_boost_window_increament -= (60 * delta)
			else:
				late_window_increament = late_window
				currentCountdownState = COUNTDOWN_STATES.LATE
				
			if Input.is_action_just_pressed(controls.actions["forward"]) or (controls.device_id == 16 and Input.is_action_just_pressed(controls.actions["up"])):
				if !locked_out:
					if !pressed_this_window:
						pressed_this_window = true
						successful_start_boost_timings += 1
						if successful_start_boost_timings == 1:
							kart_model.do_grow_anim(kart_model.kart_model_scale * 1.1)
						elif successful_start_boost_timings == 2:
							kart_model.do_grow_anim(kart_model.kart_model_scale * 1.15)
						elif successful_start_boost_timings == 3:
							kart_model.do_grow_anim(kart_model.kart_model_scale * 1.2)
						audio_player.bend_pitch(audio_player.SFX.REV, successful_start_boost_timings)
						audio_player.play_audio(audio_player.SFX.REV)
						
						
		COUNTDOWN_STATES.LATE: # Leway given to player if they were too late in getting a start boost
			if late_window_increament > 0:
				late_window_increament -= (60 * delta)
			else: 
				currentCountdownState = COUNTDOWN_STATES.LOCKED
			pressed_this_window = false
			locked_out = false
				
		COUNTDOWN_STATES.LOCKED: # Player will be locked out of the next start boost opportunity if pressed during this state
			if Input.is_action_just_pressed(controls.actions["forward"]) or (controls.device_id == 16 and Input.is_action_just_pressed(controls.actions["up"])):
				locked_out = true
		
func _update_internal_countdown(_num : int, frames : int) -> void:
	start_boost_increase_window = frames * 2
	currentCountdownState = COUNTDOWN_STATES.OPEN
	start_boost_window_increament = start_boost_increase_window

func _handle_input(delta : float) -> void:
	var move_vector : Vector2
	if controls.device_id == 16:
		move_vector = Input.get_vector(controls.actions["left"],controls.actions["right"],controls.actions["down"],controls.actions["up"])
	else:
		move_vector = Input.get_vector(controls.actions["left"],controls.actions["right"],controls.actions["backwards"],controls.actions["forward"])
	input_acceleration = move_vector.y
	input_steering = move_vector.x if abs(move_vector.x) > 0.05 else 0.0
	
	if start_boost_window_increament > 0:
		start_boost_window_increament -= (60 * delta)
		if Input.is_action_just_pressed(controls.actions["forward"]) or (controls.device_id == 16 and Input.is_action_just_pressed(controls.actions["up"])):
			if !locked_out:
				if !pressed_this_window:
					execute_boost(successful_start_boost_timings, true, false)
					pressed_this_window = true
					currently_snaking = false
			
	if Input.is_action_just_pressed(controls.actions["drift"]) && linear_velocity.length() > 0 && input_acceleration >= 0:
		input_drift = true
		drift_direction = 0
		audio_player.play_audio(audio_player.SFX.DRIFT)
		
	if Input.is_action_just_released(controls.actions["drift"]):
		input_drift = false
		drift_just_released = true
		audio_player.stop_audio(audio_player.SFX.DRIFT)
		 
	if Input.is_action_just_pressed(controls.actions["spin"]):
		if !on_ground():
			if trick_window_increment > 0 and !tricked:
				tricked = true
				_do_trick()
			pass
		else:
			if spin_cooldown_timer <= 0:
				# resets spins variables and gets speed right before spinning
				kart_model.do_spin_anim(spin_length)
				spin_timer_decremented = false
				spin_hitbox.hit_dreamcatcher = false
				spin_hurt_box.setIntangiblility(true)
				var forward := -center.global_basis.z
				speed_right_before_spin = forward.dot(linear_velocity) if forward.dot(linear_velocity) < top_speed else top_speed
				#apply_slowdown_force(0.25)
				input_spin = true
				audio_player.play_audio(audio_player.SFX.SPIN)
	
## Handle's evil twin sibling (Simulates real inputs for CPU racers)
func _simulate_input(horizontal: float, vertical: float) -> void:
	var move_vector : Vector2
	move_vector.x = horizontal
	move_vector.y = vertical
	input_acceleration = move_vector.y
	input_steering = move_vector.x
	
	if sim_spinInput:
		sim_spinInput = false
		if !on_ground():
			if trick_window_increment > 0 and !tricked:
				tricked = true
				_do_trick()
			pass
		else:
			if spin_cooldown_timer <= 0:
				# resets spins variables and gets speed right before spinning
				kart_model.do_spin_anim(spin_length)
				spin_timer_decremented = false
				spin_hitbox.hit_dreamcatcher = false
				spin_hurt_box.setIntangiblility(true)
				var forward := -center.global_basis.z
				speed_right_before_spin = forward.dot(linear_velocity) if forward.dot(linear_velocity) < top_speed else top_speed
				#apply_slowdown_force(0.25)
				input_spin = true
				audio_player.play_audio(audio_player.SFX.SPIN)
		
	if !sim_driftInput:
		pass

## Mimics drift start/stop to avoid repeating a "just pressed" input on every frame
func simulate_drift_change(isDrifting: bool) -> void:
	if isDrifting:
		input_drift = true
		drift_direction = 0
		audio_player.play_audio(audio_player.SFX.DRIFT)
	else:
		input_drift = false
		drift_just_released = true
		audio_player.stop_audio(audio_player.SFX.DRIFT)
		
func do_hit_effect(obstacle : HIT_BY) -> void:
	if spin_hurt_box.invincible:
		return
	current_boost_level = BOOST_LEVEL.ZERO
	remove_drift_charge()
	currentState = STATES.HIT
	hit_state_increament = hit_by_time_dict[obstacle]
	spin_hurt_box.invincible = true
	# reset input values
	input_acceleration = 0.0
	input_steering = 0.0
	input_drift = false
	# reset boost
	Events.on_get_stored_charge.emit(current_boost_level, 0, player.playerId, boost_level_speed_time[current_boost_level]["timeMax"], false)
	Events.on_get_boost_lvl.emit(current_boost_level, player.playerId)
	for particles in boostParticles:
			particles.set_particles(current_boost_level - 1)
	reset_stale_charges_uses()
	match obstacle:
		HIT_BY.BURNER :
			apply_slowdown_force(0.8)
			kart_model.do_shake_anim(hit_state_increament)
		HIT_BY.PISTON :
			_apply_stop(get_physics_process_delta_time())
			kart_model.do_squashed_anim(hit_state_increament)
		HIT_BY.EXPLOSION :
			apply_slowdown_force(0.8)
			kart_model.do_explosion_anim(hit_state_increament)
		HIT_BY.NIMBUS :
			pass
		HIT_BY.NONE :
			pass
#endregion

#region Drift / Boost 
func _drift_boost_control(delta : float) -> void:
	if drift_just_released: #Controls Drift Boost release and snaking
		
		if snake_buffer_timer < snake_buffer:
			currently_snaking = true
			if input_drift:
				drift_direction = sign(input_steering)
				
				if drift_direction != 0:
					# Subtracts from drift timer if you change directions while mid-drift
					drift_timer = new_drift_timer_base if drift_timer - 0.3 < new_drift_timer_base else drift_timer - snake_penalty_amt 
					drift_just_released = false 
					snake_buffer_timer = 0.0
					currently_snaking = false
			snake_buffer_timer += delta
		else:
			currently_snaking = false
			execute_boost(drift_stage)
	else: #Controls Initial Drift buffer
		if input_drift and drift_direction == 0: # start drift buffer
			if drift_buffer_timer < drift_buffer:
				drift_direction = sign(input_steering)
				
				if drift_direction != 0: # started drifting in a direction
					_set_drifting_stage(0)
					drift_timer = 0.0
					
				drift_buffer_timer += delta
			else: # exit drift buffer and stop drfiting
				drift_buffer_timer = 0
				input_drift = false
			return
		
	#Controls Drift Charge
	var forward := -center.global_basis.z
	var horizontal_velocity := forward.dot(linear_velocity)
	if input_drift and on_ground() and horizontal_velocity > top_speed * 0.5:
		drift_timer += abs(angular_speed + kartStats.drift_charge_speed) * delta
		
		match current_boost_level:
			BOOST_LEVEL.ZERO:
				_allow_boost_to_2()
			BOOST_LEVEL.ONE:
				_allow_boost_to_2()
			BOOST_LEVEL.TWO:
				_allow_boost_to_3()
			BOOST_LEVEL.THREE:
				_allow_boost_to_4()
			BOOST_LEVEL.FOUR:
				_allow_boost_to_4()
			_:
				drift_timer = drift_timer
		
	#Boost timer Countdown
	if boost_timer > 0:
		if (currently_snaking and boost_timer < 0.2) or dreamcatcher_boost_timer > 0 or kart_model.tricking:
			# allow for potential extra boost
			pass
		else:
			
			boost_timer -= delta
		for particles in boostParticles:
			particles.fade(current_boost_level - 1, boost_timer, boost_level_speed_time[current_boost_level]["timeMax"])
		if on_ground():
			var fov_adjustment_factor:float = 1/(1+((GameManager.speed_multipliers[GameManager.current_speed]-1)*FOV_DAMPING))
			player.increase_fov(player.base_fov + ((player.base_fov * pow(1.12, (boost_actual_speed - kartStats.speed)*fov_adjustment_factor)) / player.base_fov), delta)
		else:
			player.reset_fov(delta)
	else:
		player.reset_fov(delta)
		current_boost_level = BOOST_LEVEL.ZERO
		boost_actual_speed = 0
		reset_stale_charges_uses()
		for particles in boostParticles:
			particles.set_particles(current_boost_level - 1)
		if drift_stage > 2:
			drift_stage = 2
			_set_drifting_stage(2)
	

	if current_boost_level > BOOST_LEVEL.ZERO and boost_timer > 0:
		Events.on_get_stored_charge.emit(current_boost_level, boost_timer, player.playerId, boost_level_speed_time[current_boost_level]["timeMax"], false)
	Events.on_get_boost_lvl.emit(current_boost_level, player.playerId)

#region allow boost to
func _allow_boost_to_2() -> void:
	if drift_timer > drift_charge_curve.get_point_position(1).x and drift_stage < 1:
		new_drift_timer_base = drift_charge_curve.get_point_position(1).x
		_set_drifting_stage(1)
	elif drift_timer > drift_charge_curve.get_point_position(2).x and drift_stage < 2:
		new_drift_timer_base = drift_charge_curve.get_point_position(2).x
		_set_drifting_stage(2)
	drift_timer = min(drift_timer, drift_charge_curve.get_point_position(2).x)
		
func _allow_boost_to_3() -> void:
	if drift_timer > drift_charge_curve.get_point_position(1).x and drift_stage < 1:
		new_drift_timer_base = drift_charge_curve.get_point_position(1).x
		_set_drifting_stage(1)
	elif drift_timer > drift_charge_curve.get_point_position(2).x and drift_stage < 2:
		new_drift_timer_base = drift_charge_curve.get_point_position(2).x
		_set_drifting_stage(2)
	elif drift_timer > drift_charge_curve.get_point_position(3).x and drift_stage < 3 and current_boost_level >= BOOST_LEVEL.TWO:
		new_drift_timer_base = drift_charge_curve.get_point_position(3).x
		_set_drifting_stage(3)
	drift_timer = min(drift_timer, drift_charge_curve.get_point_position(3).x)

func _allow_boost_to_4() -> void:
	if drift_timer > drift_charge_curve.get_point_position(1).x and drift_stage < 1:
		new_drift_timer_base = drift_charge_curve.get_point_position(1).x
		_set_drifting_stage(1)
	elif drift_timer > drift_charge_curve.get_point_position(2).x and drift_stage < 2:
		new_drift_timer_base = drift_charge_curve.get_point_position(2).x
		_set_drifting_stage(2)
	elif drift_timer > drift_charge_curve.get_point_position(3).x and drift_stage < 3 and current_boost_level >= BOOST_LEVEL.TWO:
		new_drift_timer_base = drift_charge_curve.get_point_position(3).x
		_set_drifting_stage(3)
	elif drift_timer > drift_charge_curve.max_value and drift_stage < 4 and current_boost_level >= BOOST_LEVEL.THREE:
		_set_drifting_stage(4)
#endregion
func reset_stale_charges_uses() -> void:
	for boost_level in boost_level_speed_time:
		boost_level_speed_time[boost_level]["uses"] = 0

func _set_drifting_stage(stage : int) -> void:
	for particle in chargeParticles:
		particle.set_particles(stage)
	drift_stage = stage
	if drift_stage > 0:
		audio_player.bend_pitch(audio_player.SFX.CHARGE, drift_stage)
		audio_player.play_audio(audio_player.SFX.CHARGE)
	
func remove_drift_charge() -> void:
	_set_drifting_stage(-1)
	drift_just_released = false
	snake_buffer_timer = 0.0
	drift_timer = 0.0
	new_drift_timer_base = 0.0
	boost_panels_drifted_over = 0
	
## Sets boost level to the charge level and then sets the boost
func execute_boost(charge_lvl : int, remove_drift : bool = true, increase_uses : bool = true, bypass_stale : bool = false, allow_over_charge : bool = false) -> void:
	var boost_lvl_to_use : BOOST_LEVEL
	for level : BOOST_LEVEL in BOOST_LEVEL.values(): # Sets boost to use to charge lvl
		if level == charge_lvl:
			boost_lvl_to_use = level
			break
			
	# If player is in BOOST_STATE lower than current state, put them in new state and erset timer so it won't stack with the new state
	if current_boost_level < boost_lvl_to_use:
		current_boost_level = boost_lvl_to_use
		for particles in boostParticles:
			particles.set_particles(current_boost_level - 1)
		reset_stale_charges_uses()
	else:
		if increase_uses:
			boost_level_speed_time[boost_lvl_to_use]["uses"] = min(boost_level_speed_time[boost_lvl_to_use]["uses"] + 1, stale_charge_curve.max_domain)
	
	#print("Uses of " + str(boost_lvl_to_use) + " :" + str(boost_level_speed_time[boost_lvl_to_use]["uses"]))
	var speedMultiplier : float = boost_level_speed_time[boost_lvl_to_use]["spd_multiplier"]
	var time : float = boost_level_speed_time[boost_lvl_to_use]["timeMax"] * stale_charge_curve.sample(boost_level_speed_time[boost_lvl_to_use]["uses"])
	if bypass_stale:
		time = boost_level_speed_time[boost_lvl_to_use]["timeMax"]
	_set_boost(speedMultiplier, time, allow_over_charge)
	
	if remove_drift:
		remove_drift_charge()

## Applies the boost stat. The more boosts a player gets, the longer they can extend their boost timer and keep their "actual boost" high. The "actual boost" stat won't restart until the timer reaches zero
func _set_boost(speedMultiplier : float, timeAddition : float, allowOverCharge : bool) -> void:
	# checks whether the current "boost_actual_speed" is greater than the next "boost actual speed". If not then it will stay as the higher one
	boost_actual_speed = top_speed + (boost_top_speed * speedMultiplier) if boost_actual_speed < top_speed + (boost_top_speed * speedMultiplier) else boost_actual_speed
	
	if allowOverCharge and current_boost_level < BOOST_LEVEL.FOUR:
		boost_timer = min(boost_timer + timeAddition, boost_level_speed_time[BOOST_LEVEL.FOUR]["timeMax"]) 
	else:
		boost_timer = min(boost_timer + timeAddition, boost_level_speed_time[current_boost_level]["timeMax"]) 
	
	audio_player.play_audio(audio_player.SFX.BOOST)

func _get_charge_level() -> void:
	if drift_stage >= stored_charge_level:
		charge_level = drift_stage
	else:
		charge_level = stored_charge_level
		
	spin_hitbox.charge_level = charge_level
#endregion

#region Spin
## Executes spin and controls spin cooldown
func _do_spin(delta : float) -> void:
	if spin_cooldown_timer > 0:
		spin_cooldown_timer -= delta
	
	if input_spin:
		if spin_timer < spin_length:
			spin_timer += delta
			
			if spin_hitbox.hit_dreamcatcher and !spin_timer_decremented:
				spin_timer_decremented = true
				spin_timer += 0.5
			if spin_hitbox.clashed:
				spin_timer = spin_length
				
			#new_kart_rotation = Vector3.UP * lerp_angle(new_kart_rotation.y, spin_curve.sample(spin_timer), 1 - pow(0.2, 60 * delta))  
			spin_vfx.show()
			spin_vfx.show_spin_effect(spin_timer, spin_length, current_boost_level)
			
		else:
			spin_vfx.hide()
			spin_cooldown_timer = spin_cooldown * 0.5
			spin_timer = 0.0
			input_spin = false
			spin_hurt_box.setIntangiblility(false)
			if !spin_hitbox.hit_dreamcatcher: # if hitbox did not hit dreamcatcher remove all charge
				spin_cooldown_timer = spin_cooldown
				remove_drift_charge()
			if !kart_model.tricking and !spin_hitbox.clashed:
				kart_model.do_spin_stop_anim(spin_cooldown_timer)
			spin_hitbox.clashed = false
		
			
	spin_hitbox.set_active(input_spin)
			
	if dreamcatcher_boost_timer > 0:
		dreamcatcher_boost_timer -= delta
		if on_ground():
			var fov_adjustment_factor:float = 1/(1+((GameManager.speed_multipliers[GameManager.current_speed]-1)*FOV_DAMPING))
			player.increase_fov(player.base_fov + ((player.base_fov * pow(1.2, dreamcatcher_boost*fov_adjustment_factor)) / player.base_fov), delta)
		else:
			player.reset_fov(delta)
	else:
		player.reset_fov(delta)
		dreamcatcher_boost = 0
		dreamcatcher_acceleration = 0
		
func dreamcatcher_spin_boost() -> void:
	#if boost_timer > 0:
		#boost_timer = min(boost_timer + boost_level_speed_time[BOOST_LEVEL.TWO]["timeMax"], boost_level_speed_time[current_boost_level]["timeMax"]) 
	
	_set_dreamcatcher_boost(dreamcatcher_speed_multiplier, dreamcatcher_time)
		
func _set_dreamcatcher_boost(speedMultiplier : float, timeMultiplier : float) -> void:
	dreamcatcher_boost = boost_top_speed * speedMultiplier
	dreamcatcher_boost_timer = (1 + boost_time_adjust) * timeMultiplier
	dreamcatcher_acceleration = boost_acceleration - acceleration
#endregion

#region Trick
func _do_trick() -> void:
	kart_model.do_trick_anim()
	audio_player.play_audio(audio_player.SFX.TRICK)
	
func reset_trick() -> void:
	tricked = false
	trick_window_increment = trick_window

func _on_local_lap_logic_player_respawned(id: int) -> void:
	if id == $"..".playerId:
		reset_trick()
#endregion

func _align_mesh_with_normal(_delta : float, normal : Vector3) -> void:
	var up := normal.normalized() # gets normal of new up
	var forward := -center.global_basis.z # gets forward direction of kart
	forward = (forward - up * forward.dot(up)).normalized()
	
	var right := up.cross(forward).normalized() #get the right
	
	var new_basis := Basis()
	new_basis.x = right
	new_basis.y = up
	new_basis.z = forward
	
	if on_ground():
		snap_cast.global_basis = new_basis.orthonormalized()
		wall_cast.global_basis = new_basis.orthonormalized()
		spin_hitbox.global_basis= new_basis.orthonormalized()
		spin_hurt_box.global_basis = new_basis.orthonormalized()
		trail_spawner.global_basis = new_basis.orthonormalized()
		hover_vfx.global_basis = new_basis.orthonormalized()
		spin_vfx.global_basis = new_basis.orthonormalized()
	else:
		snap_cast.global_basis = neutral_basis.orthonormalized()
		wall_cast.global_basis = neutral_basis.orthonormalized()
		spin_hitbox.global_basis= neutral_basis.orthonormalized()
		spin_hurt_box.global_basis = neutral_basis.orthonormalized()
		trail_spawner.global_basis = neutral_basis.orthonormalized()
		hover_vfx.global_basis = neutral_basis.orthonormalized()
		spin_vfx.global_basis = neutral_basis.orthonormalized()
	
	kart_model.global_basis = new_basis
	kart_model.rotation += new_kart_rotation
	kart_model.scale = kart_scale
	
	hover_vfx.scale = hover_vfx_scale
	spin_vfx.scale = spin_vfx_scale

func set_up_kart_stats() -> void:
	top_speed += kartStats.speed
	acceleration += kartStats.acceleration
	max_steering_angle_fast += kartStats.max_steering_angle_fast
	max_steering_angle_slow += kartStats.max_steering_angle_slow
	traction_factor += kartStats.traction_factor
	drift_multiplier_upper += kartStats.drift_multiplier
	drift_multiplier_lower += kartStats.drift_multiplier
	air_resistance += kartStats.air_resistance
	#speed adjustment stuff
	top_speed_gross = top_speed
	var speed_mode_multiplier:float = GameManager.speed_multipliers[GameManager.current_speed]
	top_speed *= speed_mode_multiplier
	
	boost_top_speed += kartStats.boost_top_speed
	#drift_charge_speed (in the drift_boost_control function)
	boost_time_adjust += kartStats.boost_time
	for boost_state : BOOST_LEVEL in boost_level_speed_time:
		if boost_state != BOOST_LEVEL.ZERO:
			boost_level_speed_time[boost_state]["timeMax"] += kartStats.boost_time

#region imbedded functions
func _ready() -> void:
	await player.ready
	Events.on_get_countdown.connect(_update_internal_countdown)
	controls = player.playerControls
	kart_model = player.kart_model_instance
	kartStats = player.kart_stats
	if kartStats:
		set_up_kart_stats()
	
	#vfx
	hover_vfx_scale = hover_vfx.scale
	spin_vfx_scale = spin_vfx.scale
	
	current_boost_level = BOOST_LEVEL.ZERO
	kart_scale = kart_model.scale
	contact_monitor = true
	max_contacts_reported = 2
	audio_player.update_top_speed(top_speed)
	audio_player.play_audio(audio_player.SFX.DRIVE)
	
	var up := Vector3.UP # gets normal of new up
	var forward := -center.global_basis.z # gets forward direction of kart
	forward = (forward - up * forward.dot(up)).normalized()
	var right := up.cross(forward).normalized()
	neutral_basis.x = right
	neutral_basis.y = up
	neutral_basis.z = forward

func _process(delta: float) -> void:
	#base_kart_rotation_y = kart_model.rotation.y
	var new_up := Vector3.UP
	var t := 0.5
	
	if on_ground():
		new_up = get_floor_normal()
		t = 0.025
	else:
		var lean_strength := -0.2
		var up := Vector3.UP
		var forward : Vector3 = center.global_basis.z
		var side := forward.cross(up)
		var vertical_velocity := linear_velocity.dot(up)
		var lean_angle : float = clamp(vertical_velocity * lean_strength, -0.2, 0.5)
		new_up = up.rotated(side.normalized(), lean_angle)
	
	current_model_up = current_model_up.lerp(new_up, 1 - pow(t, 2 * delta)) #Smoothly transition to new up
	_align_mesh_with_normal(delta, current_model_up)
	
	_handle_states(delta)
	
	_drift_boost_control(delta)
	_get_charge_level()
	
	
func _physics_process(delta: float) -> void: 
	Events.on_get_speed.emit(-center.global_basis.z.dot(linear_velocity), drift_timer, player.playerId)
	audio_player.bend_pitch(audio_player.SFX.DRIVE, -center.global_basis.z.dot(linear_velocity))
	if on_ground():
		hover_vfx.show()
		if tricked:
			execute_boost(2, false, false, true, true)
		reset_trick()
		
		apply_central_force(-get_gravity() * mass) # cancels out gravity
		if !body_colliding_with_ground(): # forces kart to stay "grounded" using raycast
			_apply_grounded_snap_force(delta)
			#print("snapping")
		else:
			pass
			#print("not snapping")
		if !input_acceleration and linear_velocity.length() < 0.5:
			_apply_stop(delta)
		else:
			_apply_forward_force(delta)
	else:
		hover_vfx.hide()
		_apply_air_resistance(delta)
		
		if trick_window_increment > 0:
			trick_window_increment -= delta
		
	wall_cast.force_shapecast_update()
	if on_wall():
		apply_bounce_force(10, get_wall_normal())
		audio_player.play_audio(audio_player.SFX.CRASH)
	
	_apply_traction(delta)
	_apply_steering(delta)
	_do_spin(delta)
	
	if -center.global_basis.z.dot(linear_velocity) > top_speed * 0.5:
		trail_spawner.active = true
	else:
		trail_spawner.active = false
	
#endregion
	
#region forces
## When the player drives into a dreamcatcher without spinning or get hit they will slowdown 
func apply_slowdown_force(slowdown_factor : float) -> void:
	var forward := -center.global_basis.z
	var vel := forward.dot(linear_velocity)
	var force_vector : Vector3 = -forward * (vel * slowdown_factor) * mass
	apply_central_impulse(force_vector)
	
##Bounces car back when hitting a shortcut wall
func apply_bounce_force(bounce : float, direction : Vector3) -> void:
	var forward := -center.global_basis.z
	var angle_between_wall_and_player := forward.dot(direction) 
	var vel := forward.dot(linear_velocity)
	# The more a player is facing the wall the less they get bounced back
	var bounce_magnitude : float = min(10, abs(vel + (bounce * max(1 - abs(angle_between_wall_and_player), 0.7))))
	var force_vector : Vector3 = direction * bounce_magnitude  * mass
	apply_central_impulse(force_vector)
	
func apply_vertical_force(magnitude : float) -> void:
	var up := center.global_basis.y
	var vert_velocity := up.dot(linear_velocity)
	var force_vector : Vector3 = up * (-vert_velocity + magnitude) * mass
	print("Touched")
	apply_central_impulse(force_vector)
	
func apply_target_forward_speed(target_speed : float) -> void:
	var forward := -center.global_basis.z
	var current_forward_speed := forward.dot(linear_velocity)
	
	# Calculates how much more speed is need to reach the point based on current speed
	var needed_speed : float = target_speed - current_forward_speed
	var force_vector : Vector3 = forward * needed_speed * mass
	apply_central_impulse(force_vector)
	
##Calculates how much force should be applied to kart in forward direction to end up at a certain point in ~60 frames
func apply_point_forward_force(endpoint : Vector3, time : float, delta : float) -> void:
	var distance_to_point : float = global_position.distance_to(endpoint)
	var target_speed : float = distance_to_point / ((time * 60 * delta) / 60)
	
	var forward := -center.global_basis.z
	var current_forward_speed := forward.dot(linear_velocity)
	
	# Calculates how much more speed is need to reach the point based on current speed
	var needed_speed : float = target_speed - current_forward_speed
	var force_vector : Vector3 = forward * needed_speed * mass
	apply_central_impulse(force_vector)
	
##Calculates how much force should be applied to kart in the up direction to end up at a certain point in ~60 frames
func apply_point_vertical_force(endpoint : Vector3, time : float,  delta : float) -> void:
	var distance_to_point : float = global_position.distance_to(endpoint)
	var target_speed : float = distance_to_point / ((time * 60 * delta) / 60)
	
	var up := center.global_basis.y
	var current_up_speed := up.dot(linear_velocity)
	
	# Calculates how much more speed is need to reach the point based on current speed
	var needed_speed : float = target_speed - current_up_speed
	var force_vector : Vector3 = up * needed_speed * mass
	apply_central_impulse(force_vector)
	
func apply_clash_force(collision_point : Vector3, pushback : float = 0) ->  void:
	var forward := -center.global_basis.z
	var fwd_vel := forward.dot(linear_velocity)
	
	var side := center.global_basis.x

	if pushback == 0:
		pushback = fwd_vel
		 
	var force_vector : Vector3 = side * min(collision_point.x * pushback, top_speed) * mass
	apply_central_impulse(force_vector)
	
func _apply_forward_force(_delta : float) -> void:
	var forward := -center.global_basis.z
	var up := get_floor_normal().normalized() # gets normal of new up
	forward = (forward - up * forward.dot(up)).normalized()
	var vel := forward.dot(linear_velocity)
	
	apply_central_force(60 * _calculate_force_vector(forward, vel) * _delta)
	#print(force_vector)
	#DebugDraw.draw_line(global_position, global_position + force_vector, Color(0.0, 0.0, 255, 1.0))
	
func _apply_air_resistance(_delta: float) -> void:
	var forward := -center.global_basis.z
	var vel := forward.dot(linear_velocity)
	var force_vector : Vector3
	if vel > top_speed * 0.6:
		force_vector = -forward * air_resistance * mass
	apply_central_force(60 * force_vector * _delta)
	Events.on_get_speed.emit(vel, drift_timer, player.playerId)

func _calculate_force_vector(forward : Vector3, vel : float) -> Vector3:
	var force_vector : Vector3
	var final_top_speed : float = top_speed
	var final_acceleration : float = acceleration
	
	#if current_boost_level == BOOST_LEVEL.ZERO:
	if abs(vel) > 0.05 and input_acceleration == 0: # no input
		#drag
		if input_drift:
			#don't lose as much speed while drifting and not accelerating
			force_vector = -forward * (ground_resistance/2.0) * signf(vel) * mass
		else:
			force_vector = -forward * ground_resistance * signf(vel) * mass
		
		if current_boost_level > BOOST_LEVEL.ZERO and abs(vel) < boost_actual_speed / 5.0:
			pass
		else:
			return force_vector
	
	if sign(input_acceleration) != sign(vel) and input_acceleration != 0 and sign(vel) != 0: # input and vel are opposite signs
		#brake
		force_vector = -forward * brake_resistance * signf(vel) * mass
		return force_vector
		
	if input_spin and !dreamcatcher_boost and boost_timer <= 0: # Spin but did not hit anything
		#spin
		if abs(vel) < speed_right_before_spin * 0.8:
			force_vector = input_acceleration * acceleration * forward * mass
		else:
			force_vector = -forward * ground_resistance * 1.3 * signf(vel) * mass
		return force_vector
			
	
	if input_acceleration > 0: #forward
		if is_trailing:
			final_acceleration += trailing_acceleration
			final_top_speed += trailing_speed
	
	if boost_timer > 0: 
		final_acceleration = boost_acceleration
		final_top_speed = boost_actual_speed
		input_acceleration = 1
		
	if dreamcatcher_boost_timer > 0:
		final_acceleration += dreamcatcher_acceleration
		final_top_speed += dreamcatcher_boost
		input_acceleration = 1
			
	
	if input_acceleration < 0: #backwards
		final_top_speed = reverse_top_speed
	
	if abs(vel) < final_top_speed:
		force_vector = input_acceleration * forward * final_acceleration * mass
		
	return force_vector

func _apply_steering(delta : float) -> void:
	#center.rotate_y(0.1 * input_steering)
	var forward := -center.global_basis.z
	var horizontal_velocity := forward.dot(linear_velocity)
	var speed : float = min(top_speed, horizontal_velocity)
	steering = lerp(steering, input_steering, 1 - pow(0.5, 60 * delta))
	
	angular_speed = deg_to_rad(air_steering_velocity * steering)
	
	#Determines how far you're able to steer in one direction based on your speed
	var max_steering_angle : float = lerp(max_steering_angle_slow, max_steering_angle_fast, clamp(speed / top_speed, 0.0, 1.0))
	var avg_steering_angle : float = lerp(max_steering_angle_slow, max_steering_angle_fast, 1.0)
	
	var drift_multiplier : float = lerp(drift_multiplier_lower, drift_multiplier_upper, clamp(current_boost_level / 4.0, 0.0, 1.0))
	
	var no_acceleration_input_steering_mulitplier : float = lerp(no_acceleration_input_steering_mulitplier_slow, no_acceleration_input_steering_mulitplier_fast, clamp(speed / (top_speed + boost_top_speed * boost_level_speed_time[BOOST_LEVEL.FOUR]["spd_multiplier"]), 0.0, 1.0))
	
	var y_kart_rotation : float
	air_y_rotation = ground_y_rotation
	var steering_angle : float
	if on_ground():
		if input_drift: #drift steering angle
			# Drift_diretion will either be 1 or -1 and steering will be a range from -1 to 1. 
			# Constant for steering shouldn't be greater than constant for drift_direction 
			steering_angle = drift_multiplier * max_steering_angle * (drift_direction * 0.4 + 0.2 * steering)
			y_kart_rotation = (drift_direction * 0.6 + 0.5 * steering) * 10 * deg_to_rad(avg_steering_angle)
			if input_acceleration == 0:
				#drift more sharply if not accelerating
				steering_angle *= no_acceleration_input_steering_mulitplier
		else: #abs(speed) > 1e-2: #Non-drift steering angle
			steering_angle = max_steering_angle * steering
			y_kart_rotation = steering * 2 * deg_to_rad(max_steering_angle) 
		
		var dot_between_wall_and_player := get_wall_normal().dot(forward)
		if on_wall() && dot_between_wall_and_player < 0 && speed < 5: #allow for greater turning while on the wall and at low speed
			var wall_turn_speed := 7 * (1 + dot_between_wall_and_player)
			angular_speed = wall_turn_speed * tan(deg_to_rad(steering_angle)) / wheel_base
		else:
			angular_speed = ((top_speed_gross - kartStats.speed) * tan(deg_to_rad(steering_angle))) / wheel_base
		ground_y_rotation = y_kart_rotation
		
	else: # in air
		air_y_rotation += steering * deg_to_rad(max_steering_angle)
		y_kart_rotation = air_y_rotation
		
	center.rotate_y(-delta * angular_speed)
	
	#Model animations
	if !input_spin:
		var final_kart_rotation := Vector3(0, -y_kart_rotation, steering * 6 * deg_to_rad(avg_steering_angle))
		new_kart_rotation = new_kart_rotation.lerp(final_kart_rotation, 1 - pow(0.8, 60 * delta)) #smoothly transition to new rotation
		kart_model.steer_character(input_steering, input_drift, delta)
	
	#Debug numbers
	Events.on_get_steer.emit(steering_angle, max_steering_angle, angular_speed)

func _apply_traction(delta : float) -> void:
	var side := center.global_basis.x
	var side_speed := side.dot(linear_velocity)
	
	#how much acceleration the kart needs to end up at 0 in one physics step
	var instant_side_accel : float = (0.0 - side_speed) / delta
	
	var side_force := instant_side_accel * mass

	var limited_side_force := side_force * traction_factor
	#DebugDraw.draw_line(global_position, global_position + (side * side_speed), Color(121.386, 2.061, 120.434, 1.0))
	#DebugDraw.draw_line(global_position, global_position + (side * limited_side_force), Color(186.332, 3.187, 184.871, 1.0))
	apply_central_force(side * limited_side_force)

func _apply_stop(delta : float) -> void:
	var forward := -center.global_basis.z
	var forward_speed := forward.dot(linear_velocity)
	
	var side := center.global_basis.x
	var side_speed := side.dot(linear_velocity)
	
	var up := center.global_basis.y
	var up_speed := up.dot(linear_velocity)
	
	var instant_stop_accel : Vector3 = Vector3(0.0 - side_speed, 0.0 - up_speed, 0.0 - forward_speed) / delta
	
	var stop_force := ((side * instant_stop_accel.x) + (up * instant_stop_accel.y) + (forward * instant_stop_accel.z)) * mass
	
	apply_central_force(stop_force)
	
func _apply_grounded_snap_force(delta : float) -> void:
	var up := get_floor_normal()
	var up_speed := up.dot(linear_velocity)
	#get position of raycast subtracted by radius of sphere and it contact point with the ground
	
	snap_cast.force_raycast_update()
	var raypos := snap_cast.global_position 
	var ray_contact_point := snap_cast.get_collision_point()
	var ray_length : float = raypos.distance_to(ray_contact_point) - collision_shape_3d.shape.radius
	
	var instant_down_accel : float = 2 * (ray_length - up_speed * delta) / delta
	var limited_down_accel : float = min(100, instant_down_accel) #300 is how fast it can go before it clips through ground
	var down_force := -(limited_down_accel * mass)
	
	apply_central_force(up * down_force)
#endregion
