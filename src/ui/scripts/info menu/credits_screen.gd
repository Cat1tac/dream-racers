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
	body.text = "∘₊✦--- Creator & Team Lead ---✦₊∘
				Wayne Powell
				
				
				✦--- Producer ---✦
				Jason Do
				
				
				</> Programmers </>
				Wayne Powell, Jason Do, Robyn Mwakamui,
				Liam M
				
				
				•┈••✦ Artists ✦••┈•
				Kumar, Clark, Krystal Perez, Steven, Jason Rosen, Vi
				
				
				♫♪* Sound *♪♬
				Gaston, Adam Mesbahi, Hunter,
				Nevin \"Hooded Edge\", Cole, Steve, Emily
				"

func _set_programming_text() -> void:
	header.text = "Programming Team"
	body.text = "Wayne Powell – Lead Programmer
				(Overall)
				
				
				Jason Do – UI Programmer
				(Main Menu, Placement System, Info Menus)
				
				
				Robyn Mwakamui - Systems/CPU Programmer
				(CPUs, Obstacles, Checkpoints)
				
				
				Liam M - Programmer
				(Stats Menu, Additional Speeds)
				
				
				
				
				
				
				If you read this, you are cool :)
				"

func _set_art_text() -> void:
	header.text = "Art Team"
	body.text = "Kumar - 2D Artist & 3D Modeler
				(Character Textures & Models)
				
				
				Clark - 2D Artist
				(Concept Art, Icons, Key Art, Stickers) 
				
				
				Krystal Perez - UI/HUD Designer
				(Logo, HUD, Menu UI, Stickers, Clouds)
				
				
				Vi - 3D Modeler
				
				
				Steven - Background Artist
				(Main Menu Sky Background)
				"

func _set_sound_text() -> void:
	header.text = "Sound Team"
	body.text = "--- Composers ---
				Gaston - Composer
				(Main Menu Theme)
				
				Adam Mesbahi - Composer
				(Dreamy Yggdrasil)
				
				Hunter - Composer
				(Baa Baa Battleship)
				
				--- SFX ---
				Nevin \"Hooded Edge\" - In-Game SFX Designer
				(Kart, Interactables, Techniques)
				
				Cole - UI SFX Designer
				
				Steve - UI SFX Designer
				(UI Navigation)
				
				Emily - Misc. SFX
				(Countdown)
				"
#endregion
