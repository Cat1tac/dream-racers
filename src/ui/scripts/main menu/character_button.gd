class_name CharacterButton extends TextureRect
#TODO fix memoey leak in here
@export var indicators : Array[TextureRect]
@export var character_uid : String
@export var character_enum : GameManager.SelectedCharacter
@export var nametag_name : String

var character_model : PackedScene

var player_ids_on_box : Array[int]

func _ready() -> void:
	character_model = load(character_uid)
	
	for indicator in indicators:
		indicator.visible = false

func unhide_indicator(id : int) -> void:
	indicators[id].visible = true

func hide_indicator(id : int) -> void:
	indicators[id].visible = false
	
func selected(id : int) -> void:
	indicators[id].material.set_shader_parameter("selected", true)
	
func unselect(id : int) -> void:
	indicators[id].material.set_shader_parameter("selected", false)
