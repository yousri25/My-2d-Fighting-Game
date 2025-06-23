extends CanvasLayer

func _ready():
	# Hide the menu initially
	visible = false

func _input(event):
	if event.is_action_pressed("ui_cancel"):  # ESC key by default
		set_pause(!get_tree().paused)

func set_pause(paused: bool):
	get_tree().paused = paused
	visible = paused

func _on_Resume_pressed():
	set_pause(false)

func _on_Restart_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/playerselect.tscn")

func _on_MainMenu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
