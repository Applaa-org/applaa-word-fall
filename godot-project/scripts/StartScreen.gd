extends Control

@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var player_name_input: LineEdit = $VBoxContainer/PlayerNameInput
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var close_button: Button = $VBoxContainer/CloseButton

func _ready() -> void:
	# Initialize high score display to 0 before loading
	high_score_label.text = "High Score: 0"
	high_score_label.visible = true
	start_button.pressed.connect(_on_start_pressed)
	close_button.pressed.connect(_on_close_pressed)
	
	# Request game data from localStorage
	Global.load_data()
	
	# Setup message listener for Applaa game data
	JavaScriptBridge.eval("""
	window.addEventListener('message', (event) => {
		if(event.data.type === 'applaa-game-data-loaded') {
			if(event.data.data && event.data.data.gameId === 'word_fall_8g5vnc39') {
				var gameData = event.data.data;
				var highScore = gameData.highScore || 0;
				var lastPlayerName = gameData.lastPlayerName || "";
				window.godot.global_call('on_applaa_data_loaded', JSON.stringify({highScore: highScore, lastPlayerName: lastPlayerName}));
			}
		}
	});
	""")
	
	# Register callable for data loaded
	@GDScript.function
	func on_applaa_data_loaded(json_data: String) -> void:
		var data = parse_json(json_data)
		if typeof(data) == TYPE_DICTIONARY:
			high_score_label.text = "High Score: %d" % data.get("highScore", 0)
			player_name_input.text = data.get("lastPlayerName", "")

func _on_start_pressed() -> void:
	# Save player name in Global
	Global.player_name = player_name_input.text.strip()
	if Global.player_name == "":
		Global.player_name = "Player"
	Global.reset_score()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_close_pressed() -> void:
	get_tree().quit()