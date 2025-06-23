extends Control

# Track selections
var player1_selection = ""
var player2_selection = ""

# Character scene paths for each player
var character_scenes = {
	"warior": {
		"p1": "res://players/warior 1.tscn",
		"p2": "res://players/warior 2.tscn"
	},
	"samurai": {
		"p1": "res://players/samurai 1.tscn",
		"p2": "res://players/samurai 2.tscn"
	},
	"huntress": {
		"p1": "res://players/huntress 1.tscn",
		"p2": "res://players/huntress 2.tscn"
	},
	"king": {
		"p1": "res://players/king 1.tscn",
		"p2": "res://players/king 2.tscn"
	}
}

func _ready():
	# Connect Player 1 buttons
	$MarginContainer/VBoxContainer/HBoxContainer/Player1Box/Warior.pressed.connect(_on_player1_pressed.bind("warior"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player1Box/Samurai.pressed.connect(_on_player1_pressed.bind("samurai"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player1Box/Huntress.pressed.connect(_on_player1_pressed.bind("huntress"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player1Box/King.pressed.connect(_on_player1_pressed.bind("king"))
	
	# Connect Player 2 buttons
	$MarginContainer/VBoxContainer/HBoxContainer/Player2Box/Warior.pressed.connect(_on_player2_pressed.bind("warior"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player2Box/Samurai.pressed.connect(_on_player2_pressed.bind("samurai"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player2Box/Huntress.pressed.connect(_on_player2_pressed.bind("huntress"))
	$MarginContainer/VBoxContainer/HBoxContainer/Player2Box/King.pressed.connect(_on_player2_pressed.bind("king"))
	
	# Navigation buttons
	$MarginContainer/VBoxContainer/Navigation/BackButton.pressed.connect(_on_back_pressed)
	$MarginContainer/VBoxContainer/Navigation/NextButton.pressed.connect(_on_next_pressed)

func _on_player1_pressed(character: String):
	player1_selection = character
	_update_button_states(1)
	_check_ready()

func _on_player2_pressed(character: String):
	player2_selection = character
	_update_button_states(2)
	_check_ready()

func _update_button_states(player_num: int):
	var box = $MarginContainer/VBoxContainer/HBoxContainer.get_node("Player%dBox" % player_num)
	var current_selection = player1_selection if player_num == 1 else player2_selection
	
	for button in box.get_children():
		if button is Button:
			var is_selected = (button.name.to_lower() == current_selection)
			button.disabled = is_selected
			button.add_theme_color_override("font_color", 
				Color.GREEN if is_selected else Color.WHITE)
			button.add_theme_stylebox_override("disabled", 
				StyleBoxFlat.new()) # Remove default disabled look

func _check_ready():
	$MarginContainer/VBoxContainer/Navigation/NextButton.disabled = (
		player1_selection == "" or player2_selection == ""
	)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_next_pressed():
	var arena_select = load("res://scenes/arenaselect.tscn").instantiate()
	arena_select.player1_character = character_scenes[player1_selection]["p1"]
	arena_select.player2_character = character_scenes[player2_selection]["p2"]
	get_tree().root.add_child(arena_select)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = arena_select
