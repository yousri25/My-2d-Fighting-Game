extends Control

@onready var fullscreen_button = $VBoxContainer/FullscreenButton

func _ready():
	# Connect all buttons
	$VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$VBoxContainer/FullscreenButton.pressed.connect(_on_fullscreen_toggled)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)
	
	# Initialize fullscreen button
	_update_fullscreen_button()
	
	# Special handling for mobile/web exports
	if OS.has_feature("mobile") or OS.has_feature("web"):
		fullscreen_button.visible = false

func _update_fullscreen_button():
	var mode = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_MAXIMIZED:
		fullscreen_button.text = "Maximized: ON"
	else:
		fullscreen_button.text = "Maximized: OFF"

func _on_fullscreen_toggled():
	var current_mode = DisplayServer.window_get_mode()
	
	if current_mode == DisplayServer.WINDOW_MODE_MAXIMIZED:
		# Switch to windowed
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		# Set a reasonable window size
		DisplayServer.window_set_size(Vector2i(1152, 648))  # Adjust to your preferred window size
	else:
		# Maximize the window
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	
	_update_fullscreen_button()

func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/playerselect.tscn")

func _on_settings_pressed():
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")

func _on_quit_pressed():
	get_tree().quit()
