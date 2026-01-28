extends Node2D

@onready var word_container: Node2D = $WordContainer
@onready var speed_meter: ProgressBar = $HUD/SpeedMeter
@onready var score_label: Label = $HUD/ScoreLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel
@onready var input_line: LineEdit = $HUD/InputLineEdit

var active_words: Array = []
var spawn_interval: float = 2.0
var time_since_last_spawn: float = 0.0
var fall_speed: float = 100.0
var speed_increment: float = 10.0
var max_fall_speed: float = 400.0

var word_list := [
	"apple", "banana", "orange", "grape", "lemon", "pear", "plum",
	"peach", "melon", "berry", "kiwi", "mango", "apricot", "cherry"
]

func _ready() -> void:
	Global.reset_score()
	score_label.text = "Score: 0"
	high_score_label.text = "High Score: %d" % Global.high_score
	speed_meter.min_value = 100
	speed_meter.max_value = max_fall_speed
	speed_meter.value = fall_speed
	input_line.text = ""
	input_line.grab_focus()
	input_line.connect("text_submitted", Callable(self, "_on_text_submitted"))
	
	# Mobile keyboard show/hide handled by Godot automatically

func _process(delta: float) -> void:
	time_since_last_spawn += delta
	if time_since_last_spawn >= spawn_interval:
		spawn_word()
		time_since_last_spawn = 0.0
	
	move_words(delta)
	update_speed(delta)
	update_hud()

func spawn_word() -> void:
	var word = word_list[randi() % word_list.size()]
	var word_node = preload("res://scenes/FallingWord.tscn").instantiate()
	word_node.word = word
	word_container.add_child(word_node)
	word_node.position = Vector2(randi_range(40, 760), -20)
	active_words.append(word_node)

func move_words(delta: float) -> void:
	for word_node in active_words.duplicate():
		word_node.position.y += fall_speed * delta
		if word_node.position.y > 620:
			# Word reached bottom, game over
			game_over()
			return

func update_speed(delta: float) -> void:
	# Increase fall speed every 10 seconds until max
	fall_speed = min(fall_speed + speed_increment * delta * 0.1, max_fall_speed)
	speed_meter.value = fall_speed

func update_hud() -> void:
	score_label.text = "Score: %d" % Global.score
	high_score_label.text = "High Score: %d" % Global.high_score

func _on_text_submitted(submitted_text: String) -> void:
	submitted_text = submitted_text.strip_edges()
	if submitted_text == "":
		return
	var found_word = null
	for word_node in active_words:
		if word_node.word == submitted_text:
			found_word = word_node
			break
	if found_word != null:
		# Remove word
		active_words.erase(found_word)
		found_word.queue_free()
		Global.add_score(10)
		input_line.text = ""
		# Speed up slightly with each success
		fall_speed = min(fall_speed + 5.0, max_fall_speed)
	else:
		# Optional: shake input or show error
		pass

func game_over() -> void:
	# Save score and player name
	Global.save_score()
	# Transition to DefeatScreen with final score and high score
	get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")