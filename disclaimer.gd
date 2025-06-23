extends Control

var countdown = 5

func _ready():
	$Timer.start()
	$Timer.timeout.connect(_on_timer_timeout) 
	update_text()

func update_text():
	$VBoxContainer/Label.text = """WARNING: THIS IS A FICTIONAL FIGHTING GAME
	
All content is fictional and not a guide for real behavior.
Misuse of this game's content may result in legal action.

© 2025 Yousri Ben Hariz. All Rights Reserved.

Proceeding in %d seconds...""" % countdown

func _on_timer_timeout():
	countdown -= 1
	if countdown <= 0:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		update_text()
