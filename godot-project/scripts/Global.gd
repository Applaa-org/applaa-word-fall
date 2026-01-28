extends Node

var score: int = 0
var high_score: int = 0
var player_name: String = ""
var game_progress: Dictionary = {}

func add_score(points: int) -> void:
	score += points
	if score > high_score:
		high_score = score

func reset_score() -> void:
	score = 0

func save_score() -> void:
	var json_str = {
		"type": "applaa-game-save-score",
		"gameId": "word_fall_8g5vnc39",
		"playerName": player_name,
		"score": score
	}
	JavaScriptBridge.eval('window.parent.postMessage(%s, "*");' % [to_json(json_str)])

func load_data() -> void:
	var json_str = {
		"type": "applaa-game-load-data",
		"gameId": "word_fall_8g5vnc39"
	}
	JavaScriptBridge.eval('window.parent.postMessage(%s, "*");' % [to_json(json_str)])