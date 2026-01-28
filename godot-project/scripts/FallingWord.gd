extends Label

var word: String setget set_word

func set_word(new_word: String) -> void:
	word = new_word
	text = word