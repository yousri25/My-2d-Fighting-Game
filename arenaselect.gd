extends Control

# Arena image paths
var arena_images = [
	"res://assets/vampire background/1/terrace.png",
	"res://assets/vampire background/2/throne room.png",
	"res://assets/vampire background/3/castle.png",
	"res://assets/vampire background/4/dead forest.png"
]

var selected_arena_idx = -1

# These will be set when coming from player select
var player1_character: String
var player2_character: String

func _ready():
	# Connect arena buttons
	for i in range(4):  # Connect all 4 arena buttons
		var btn = $MarginContainer/VBoxContainer/ArenaGrid.get_node("Arena" + str(i+1) + "Button")
		btn.pressed.connect(_on_arena_button_pressed.bind(i))
	
	# Connect navigation buttons
	$MarginContainer/VBoxContainer/Navigation/BackButton.pressed.connect(_on_back_pressed)
	$MarginContainer/VBoxContainer/Navigation/FightButton.pressed.connect(_on_fight_pressed)

func _on_arena_button_pressed(arena_idx: int):
	selected_arena_idx = arena_idx
	_update_arena_buttons()
	_check_ready()

func _update_arena_buttons():
	for i in range(4):
		var btn = $MarginContainer/VBoxContainer/ArenaGrid.get_node("Arena" + str(i+1) + "Button")
		btn.disabled = (i == selected_arena_idx)
		btn.add_theme_color_override("font_color", 
			Color.GREEN if i == selected_arena_idx else Color.WHITE)

func _check_ready():
	$MarginContainer/VBoxContainer/Navigation/FightButton.disabled = (selected_arena_idx == -1)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/playerselect.tscn")

func _on_fight_pressed():
	var game_scene = load("res://scenes/game.tscn").instantiate()
	
	# Pass all selections to the game scene
	game_scene.player1_scene = player1_character
	game_scene.player2_scene = player2_character
	game_scene.arena_image = arena_images[selected_arena_idx]  # Changed to arena_image
	
	get_tree().root.add_child(game_scene)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = game_scene
