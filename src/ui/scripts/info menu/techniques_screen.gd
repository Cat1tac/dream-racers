extends InfoScreen
# videos
@export var technique_videos : Array[VideoStream]
@onready var video_stream_player: VideoStreamPlayer = %VideoStreamPlayer

# buttons
@onready var button: Button = %Button
@onready var gear_button: Button = %GearButton
@onready var drift_button: Button = %DriftButton
@onready var spin_button: Button = %SpinButton
@onready var trick_button: Button = %TrickButton

# text
@onready var header: Label = %DescriptionHeader
@onready var body: Label = %DescriptionBody
var last_hover


func _process(_delta: float) -> void:
	# exit early if same button hovered, only changes when hover changes
	if last_hover == get_viewport().gui_get_focus_owner():
		return
	
	match get_viewport().gui_get_focus_owner():
		button:
			_display_start_boost()
		drift_button:
			_display_drift()
		gear_button:
			_display_gear()
		spin_button:
			_display_spin()
		trick_button:
			_display_trick()
	video_stream_player.play()

#region Setters
func _display_start_boost() -> void:
	video_stream_player.stream = technique_videos[0]
	last_hover = button
	
	header.text = "Start Boost"
	body.text = "At the start of a race, press accelerate in time with the flashing countdown numbers and GO to build and initiate a Start Boost.\n
				Missed timing on numbers will lock you out from building Start Boost from that number. Timing is key!
				"

func _display_drift() -> void:
	video_stream_player.stream = technique_videos[1]
	last_hover = drift_button
	
	header.text = "Drift"
	body.text = "While accelerating, hold the drift button and steer in a given direction to drift!\n
				The longer you hold a drift and the sharper the angle, the more drift charge will build. Release the drift button to use your drift charge!\n
				Snaking: Quickly releasing and pressing the drift button while holding in the opposite direction, will retain the drift charge and allow you to swap directions.\n
				Rolling Drift: Releasing acceleration while drifting, will allow you to make sharper drifts but also deccelerates you.\n
				Brake Drift: Braking during a drift will slow you down.
				"

func _display_gear() -> void:
	video_stream_player.stream = technique_videos[2]
	last_hover = gear_button
	
	header.text = "Gear"
	body.text = "There are 4 Gear Levels, as represented by the number in the speedometer (watch its bar & level increase!)\n
				Higher Gear → Top Speed UP!\n
				Gear duration will decrease over time. Perform techniques such as drift charges, tricking, spinning & collecting items to extend its duration. Play stylishly to keep your Gear Level!\n
				Gear Level can be increased by drift charging. Your Gear Level is equal to the highest drift charge performed during your gear's duration.\n
				Gear 0-1 → up to drift charge 2
				Gear 2 → up to drift charge 3
				Gear 3 → up to drift charge 4
				"

func _display_spin() -> void:
	video_stream_player.stream = technique_videos[3]
	last_hover = spin_button
	
	header.text = "Spin"
	body.text = "Press the spin button to spin! Weeee! :D\n
				Spin on Dreamcatchers to gain a boost that increases based on Gear Level and briefly pauses your Gear Time.
				Spin on Opponents to knock them back and remove their drift charge, alongside gaining the boost.
				"

func _display_trick() -> void:
	video_stream_player.stream = technique_videos[4]
	last_hover = trick_button
	
	header.text = "Trick"
	body.text = "Press the spin button after quickly leaving a surface or bouncing off a cloud to perform a trick!\n
				A trick will briefly pause your Gear Time and will put you in Gear 2 if below, otherwise, it will increase your Gear Time.
				"
#endregion
