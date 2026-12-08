## handles how many players, characters of each player, track selected and
## any other logic that "sets up" the game
extends Node

signal all_players_selected_character
signal load_finished
signal pause_game
signal unpause_game

var path_to_load: NodePath

var loading_layer: PackedScene = preload("uid://c5yhmxdsx1p77")


## stores all predefined PlayerControls resources
var keyboardControls : Dictionary[PlayerControls, int] 

## updates whenever a player is added
var players_connected := 0

var cpu_count : int = 0

## an array containing all players and their attributes (id, character, controls, etc)
var player_list: Array[PlayerDefinition] = []

## an array containing all devices that currently have controls in game
var device_id_list : Array[int]


var is_loading := false
var is_in_match := false
var game_paused := false

#region enums
enum SelectedCharacter {
	NONE,
	SERAPHIM,
	NYX,
	CHAMBO,
	MUFFIN,
}

enum SelectedTrack {
	NONE, ## No track is selected
	TREE, ## Dreamy Yggdrasil
	SHIP, ## Baa Baa Battleship
}

enum speeds {
	Sleepwalk,
	NightChase,
}
#endregion

var speed_multipliers := {speeds.Sleepwalk:1.0,
							speeds.NightChase:1.3}

## updates when track is selected from track select
var current_track: SelectedTrack = SelectedTrack.NONE
var current_speed: speeds = speeds.Sleepwalk

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_keyboard_controls()
	
## Will be used to read player input and see if another player has joined the game
func _input(event: InputEvent) -> void:
	if players_connected == 4:
		return
		
	if Input.is_action_just_pressed("controller_start") and !device_id_list.has(event.device):
		add_player(create_new_controls(event.device))
		
	for keyboard in keyboardControls:
		if Input.is_action_just_pressed(keyboard.actions["start"]):
			if keyboardControls[keyboard] == 0:
				add_player(keyboard)
				keyboardControls[keyboard] = 1
	#print(event.device)
		
func _process(_delta: float) -> void:
	if is_loading:
		get_tree().paused = true
		var status: = ResourceLoader.load_threaded_get_status(path_to_load)
		
		# constantly get status on the thread until it is loaded the scene
		match status:
			ResourceLoader.THREAD_LOAD_LOADED:
				_finish_loading()

#region game setup
func load_keyboard_controls() -> void:
	var keys_controls : PlayerControls = preload(ScenePaths.CONTROLS.p1)
	keyboardControls[keys_controls] = 0

func create_new_controls(device : int) -> PlayerControls:
	var new_controls : PlayerControls = PlayerControls.new()
	new_controls.duplicate_controls(device)
	new_controls.device_id = device
	device_id_list.append(device)
	return new_controls

func add_player(controls : PlayerControls) -> void:
	players_connected += 1
	var new_player : PlayerDefinition = PlayerDefinition.new()
	new_player.id = players_connected - 1
	new_player.controls = controls
	new_player.selected_character = SelectedCharacter.NONE
	new_player.character_select_position = 0
	new_player.character_select_pressed = false
	player_list.append(new_player)
	Events.on_player_added.emit(new_player, true)

## Fills the rest of the player list with CPUs
func fill_cpus(max_players: int) -> void:
	# ADJUST THE NUMBER AFTER randi() FOR EACH CHARACTER THAT EXISTS
	# AND MAKE SURE TO GIVE THEM A MATCH CASE 
	for i in range(max_players - players_connected):
		var _char_id : int = randi_range(0,2)
		var new_cpu : PlayerDefinition = PlayerDefinition.new()
		new_cpu.id = player_list.size()
		match _char_id: # Randomize cpu characters
			0:
				new_cpu.selected_character = SelectedCharacter.SERAPHIM
			1:
				new_cpu.selected_character = SelectedCharacter.NYX
			2:
				new_cpu.selected_character = SelectedCharacter.CHAMBO
			_:
				print("ERROR: CPU Character index " + str(_char_id) + " does not exist. Defaulting to Nyx.")
				new_cpu.selected_character = SelectedCharacter.NYX
		new_cpu.is_cpu = true
		player_list.append(new_cpu)
		cpu_count += 1

func remove_all_cpus() -> void:
	cpu_count = 0
	var cpus_array : Array[PlayerDefinition]
	for player : PlayerDefinition in player_list:
		if player.is_cpu:
			cpus_array.append(player)
	
	for cpu in cpus_array:
		player_list.erase(cpu)
			
		
	print(player_list)

func remove_player(removed_player : PlayerDefinition) -> void:
	player_list.erase(removed_player)
	device_id_list.erase(removed_player.controls.device_id)
	players_connected -= 1
	if removed_player.controls.device_id == 16:
		keyboardControls[removed_player.controls] = 0
	else:
		removed_player.controls.remove_controls()
	for player: PlayerDefinition in player_list:
		player.selected_character = SelectedCharacter.NONE
		if player.id > removed_player.id:
			player.id -= 1
		
	

## sets character num and character model scene in player scene
func set_character(character: SelectedCharacter, player : PlayerDefinition) -> void:
	player.selected_character = character

func remove_character(player : PlayerDefinition) -> void:
	player.selected_character = SelectedCharacter.NONE

func set_track(given_track: SelectedTrack) -> void:
	current_track = given_track
	#print(SelectedTrack.keys()[given_track] + " selected!")

## check if all players have selected a character
func validate_character_select() -> bool:
	for player in player_list:
		if player.selected_character == SelectedCharacter.NONE:
			all_players_selected_character.emit(false)
			return false
		
	all_players_selected_character.emit(true)
	return true
	
func reset_selections() -> void:
	for player in player_list:
		player.selected_character = SelectedCharacter.NONE
		player.character_select_pressed = false
		
	current_track = SelectedTrack.NONE

func toggle_in_match() -> void:
	if not is_in_match:
		is_in_match = true
	else:
		is_in_match = false

func reset_scoring() -> void:
	for player in player_list:
		player.score = 0.0
		player.completion_time = 0.0
#endregion

#region loading functions
## loads into the given path with a set loading screen
func load_into_path(path : NodePath, screen_type : int) -> void:
	is_loading = true
	set_path_to_load(path)
	
	var new_loading_layer := loading_layer.instantiate()
	var loading_screen : LoadingScreen = new_loading_layer.get_child(0)
	loading_screen.set_loading_screen_type(screen_type)
	add_child(new_loading_layer)
	
	load_finished.connect(loading_screen.on_loading_finished)
	
	# when loading screen is fully in position, we can start the load request
	await loading_screen.loading_screen_ready
	start_load(path)

func set_path_to_load(path: NodePath) -> void:
	path_to_load = path

func start_load(path: NodePath) -> void:
	ResourceLoader.load_threaded_request(path, "", true)
	reset_scoring()

func _finish_loading() -> void:
	var new_packed_scene: PackedScene = ResourceLoader.load_threaded_get(path_to_load)
	var new_scene := new_packed_scene.instantiate()
	load_finished.emit()
	
	# adds new the new scene and gets rid of old one
	#get_tree().root.add_child(new_scene)
	#_debug_free_children(get_tree().current_scene, get_tree().current_scene)
	get_tree().current_scene.queue_free()
	#get_tree().current_scene = new_scene
	get_tree().change_scene_to_node(new_scene)
#endregion

func change_current_speed(ammount:int) -> void:
	current_speed = wrapi(current_speed + ammount, 0, len(speeds))

func _debug_free_children(node : Node, root : Node) -> void:
	while node.get_child_count() > 0:
		_debug_free_children(node.get_child(node.get_child_count() - 1), root)
	#if root == node:
		#return
	var child_name := node.name
	var before := Performance.get_monitor(Performance.OBJECT_COUNT)
	node.free()
	var after := Performance.get_monitor(Performance.OBJECT_COUNT)
	# Expect count to drop by at least 1; if it stays the same or increases, check this child
	print(child_name, " -> delta: ", after - before)
