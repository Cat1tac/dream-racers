extends InfoScreen
# buttons
@onready var button: Button = %Button
@onready var programming_button: Button = %ProgrammingButton
@onready var art_button: Button = %ArtButton
@onready var sound_button: Button = %SoundButton

# text
@onready var header: Label = %DescriptionHeader
@onready var body: Label = %DescriptionBody

func _process(_delta: float) -> void:
	match get_viewport().gui_get_focus_owner():
		button:
			_set_overview_text()
		programming_button:
			_set_programming_text()
		art_button:
			_set_art_text()
		sound_button:
			_set_sound_text()

#region Descriptions
func _set_overview_text() -> void:
	header.text = "The Dream Racers Team!"
	body.text = "∘₊✦--- Team Lead ---✦₊∘
				Wayne Powell\n
				✦--- Producer ---✦
				Jason Do\n
				</> Programmers </>
				Wayne Powell, Jason Do, Robyn, Liam\n
				•┈••✦ Artists ✦••┈•
				Kumar, Clark, Krystal, Steven, Steve, Jason Rosen, Vi\n
				♫♪* Sound *♪♬
				Gaston, Hunter, Emily, Nevin, Cole, Adam
				"

func _set_programming_text() -> void:
	header.text = "Programming Team"
	body.text = "Wayne Powell – Lead Programmer
				
				Jason Do – UI Programmer
				(Main Menu, Placement System, Info Menus)
				"

func _set_art_text() -> void:
	header.text = "Art Team"
	body.text = "Collect this item to instantly gain Gear 3 or gain a lot of Gear Time. 
				"

func _set_sound_text() -> void:
	header.text = "Sound Team"
	body.text = "While in Gear 4, spin into Bigcatchers to access an exclusive shortcut!
				"
#endregion
