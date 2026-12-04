class_name PlacementSystem extends Node

var player_scores : Dictionary[int, float]
var scores_array: Array[float]

func _ready() -> void:
	var number_of_players : int = GameManager.player_list.size()
	Events.on_race_over.connect(_sort_by_time)

## for dynamic placement
func _process(_delta: float) -> void:
	var players_finished : int
	if not GameManager.is_in_match:
		return
	
	for player in GameManager.player_list:
		if GameManager.player_list[player.id].finished_race == true:
			players_finished += 1
			continue
		player_scores[player.id] = player.score
		scores_array.append(player.score)
	# sorts in descending order, greater score -> higher placement
	scores_array.sort()
	scores_array.reverse()
	
	# get placement via scores and emit with id and index
	for player in GameManager.player_list:
		var score : float = player_scores[player.id]
		var placement_index : int = scores_array.find(score) + players_finished
		Events.on_placement_update.emit(player.id, placement_index)
	scores_array.clear()
	#print("live placement")

## on race completion, players will be sorted by completion time
func _sort_by_time() -> void:
	print("sorting by time!")
	set_process(false)
	scores_array.clear()
	
	for player in GameManager.player_list:
		player.finished_race = false
		var chosen_rands := []
		if scores_array.has(player.completion_time):
			var rand_float := randf_range(0.001, 0.01)
			while chosen_rands.has(rand_float):
				rand_float = randf_range(0.001, 0.01)
			player.completion_time += rand_float
		player_scores[player.id] = player.completion_time
		scores_array.append(player.completion_time)
	
	scores_array.sort()
	
	var final_placement : Array[PlayerDefinition]
	final_placement.resize(scores_array.size())
	
	for player in GameManager.player_list:
		var time : float = player_scores[player.id]
		var placement_index : int = scores_array.find(time)
		
		final_placement[placement_index] = player
		
		print("player_id: " + str(player.id) + " at placement_index: " + str(placement_index))
	Events.on_final_placement.emit(final_placement)
	
	scores_array.clear()
