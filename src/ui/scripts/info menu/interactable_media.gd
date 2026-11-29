extends PanelContainer

@onready var parent : InfoScreen = $"../.."
@onready var item_root : Node3D = %ItemRoot

@onready var dreamcatcher: Node3D = %dreamcatcher
@onready var mini_energy: Item = %"Mini Energy"
@onready var big_energy: Item = %"Big Energy"
@onready var bigcatcher: Node3D = %Shortcutblock


func _ready() -> void:
	parent.dreamcatcher_selected.connect(show_dreamcatcher)
	parent.small_energy_selected.connect(show_small_energy)
	parent.big_energy_selected.connect(show_big_energy)
	parent.bigcatcher_selected.connect(show_bigcatcher)

func show_dreamcatcher() -> void:
	get_tree().call_group("interactables", "hide")
	hide_small_energy()
	hide_big_energy()
	dreamcatcher.show()

func show_small_energy() -> void:
	get_tree().call_group("interactables", "hide")
	hide_big_energy()
	mini_energy.show()
	for child in mini_energy.get_children():
		child.show()

func show_big_energy() -> void:
	get_tree().call_group("interactables", "hide")
	hide_small_energy()
	big_energy.show()
	for child in big_energy.get_children():
		child.show()

func show_bigcatcher() -> void:
	get_tree().call_group("interactables", "hide")
	hide_small_energy()
	hide_big_energy()
	bigcatcher.show()

func hide_small_energy() -> void:
	mini_energy.hide()
	for child in mini_energy.get_children():
		child.hide()

func hide_big_energy() -> void:
	big_energy.hide()
	for child in big_energy.get_children():
		child.hide()
