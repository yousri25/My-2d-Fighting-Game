extends Node2D

# Player scenes and arena image
var player1_scene: String
var player2_scene: String
var arena_image: String

# Positioning controls
@export var player_scale: float = 4.0
@export var arena_scale: float = 1.0
@export var player_spacing: float = 300  # Horizontal distance between players
@export var player_height: float = 350   # Fixed Y position for all arenas

# Pause menu reference
var pause_menu_scene = preload("res://scenes/pause_menu.tscn")
var pause_menu_instance: CanvasLayer

func _ready():
	setup_arena()
	setup_players()
	setup_pause_menu()

func setup_pause_menu():
	# Instantiate the pause menu but keep it hidden initially
	pause_menu_instance = pause_menu_scene.instantiate()
	add_child(pause_menu_instance)
	pause_menu_instance.visible = false

func setup_arena():
	var viewport_size = Vector2(get_viewport().size)
	var bg_texture = load(arena_image)
	
	if bg_texture:
		var bg = Sprite2D.new()
		bg.texture = bg_texture
		bg.position = viewport_size / 2
		
		var texture_size = Vector2(bg_texture.get_size())
		var scale = (viewport_size / texture_size) * arena_scale
		bg.scale = scale
		
		add_child(bg)
		move_child(bg, 0)

func setup_players():
	var viewport_size = Vector2(get_viewport().size)
	var center_x = viewport_size.x / 2
	
	var p1 = load(player1_scene).instantiate() if player1_scene else null
	var p2 = load(player2_scene).instantiate() if player2_scene else null
	
	if p1 and p2:
		# Apply scaling
		p1.scale = Vector2(player_scale, player_scale)
		p2.scale = Vector2(player_scale, player_scale)
		
		# Fixed Y position for all arenas, centered X with spacing
		p1.position = Vector2(center_x - player_spacing, player_height)
		p2.position = Vector2(center_x + player_spacing, player_height)
		
		add_child(p1)
		add_child(p2)
		
		# Bring players to front
		move_child(p1, get_child_count() - 1)
		move_child(p2, get_child_count() - 1)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	var new_pause_state = !get_tree().paused
	get_tree().paused = new_pause_state
	pause_menu_instance.visible = new_pause_state
