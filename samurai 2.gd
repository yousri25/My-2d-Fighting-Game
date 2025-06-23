extends CharacterBody2D

### Movement Properties ###
@export var speed := 700
@export var jump_force := 1000
@export var gravity := 1500
@export var dash_speed := 1600
@export var dash_duration := 0.5
@export var dash_cooldown := 2.0
@export var ghost_count := 15
@export var ghost_fade_time := 0.6
@export var air_control := 0.7
@export var hit_invincibility_time := 0.5

### Attack Properties ###
@export var heavy_attack_cooldown := 1.0
@export var special_attack_cooldown := 2.0
@export var teleport_distance := 80  # Distance from enemy when teleporting

### Health Properties ###
@export var max_health := 10
var current_health: int = max_health
@onready var health_bar_fill = $HealthBar/HealthBarFill
@onready var health_bar_bg = $HealthBar/HealthBarBackground

### Cooldown Display ###
@onready var dash_cooldown_label = $HealthBar/DashCooldownLabel
@onready var heavy_cooldown_label = $HealthBar/HeavyCooldownLabel
@onready var special_cooldown_label = $HealthBar/SpecialCooldownLabel

### Nodes ###
@onready var anim_sprite = $AnimatedSprite2D
@onready var hitbox = $hitbox
@onready var collision_shape = $CollisionShape2D
var ghost_scene = preload("res://scenes/ghost_effect.tscn")

### States ###
var sound_player: AudioStreamPlayer2D
var is_attacking := false
var is_hit := false
var can_move := true
var attack_connected := false
var can_dash := true
var is_dashing := false
var gravity_enabled := true
var was_on_floor := true
var can_be_hit := true
var can_heavy_attack := true
var heavy_attack_timer := 0.0
var can_special_attack := true
var special_attack_timer := 0.0
var is_dead := false

func _ready():
	sound_player = AudioStreamPlayer2D.new()
	add_child(sound_player)
	sound_player.stream = load("res://assets/K.O Sound Effect.ogg")
	current_health = max_health
	
	# Initialize health bar
	health_bar_bg.size = Vector2(100, 10)
	health_bar_bg.color = Color(0.2, 0, 0)
	health_bar_fill.size = Vector2(100, 10)
	health_bar_fill.color = Color(1, 0, 0)
	update_health_bar()
	
	# Configure label fonts for crisp text
	var font_size = 14
	
	# Apply font settings to all labels
	for label in [dash_cooldown_label, heavy_cooldown_label, special_cooldown_label]:
		label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
	
	# Initialize label text
	dash_cooldown_label.text = "Dash: Ready"
	heavy_cooldown_label.text = "Heavy: Ready"
	special_cooldown_label.text = "Special: Ready"
	
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta):
	if is_hit or is_dead:
		move_and_slide()
		return
		
	# Handle cooldowns
	if not can_heavy_attack:
		heavy_attack_timer -= delta
		heavy_cooldown_label.text = "Heavy: %.1fs" % heavy_attack_timer
		if heavy_attack_timer <= 0:
			can_heavy_attack = true
			heavy_cooldown_label.text = "Heavy: Ready"
	
	if not can_special_attack:
		special_attack_timer -= delta
		special_cooldown_label.text = "Special: %.1fs" % special_attack_timer
		if special_attack_timer <= 0:
			can_special_attack = true
			special_cooldown_label.text = "Special: Ready"
		
	# Gravity
	var is_on_floor_now = is_on_floor()
	if gravity_enabled and not is_on_floor_now:
		velocity.y += gravity * delta
	elif is_on_floor_now:
		velocity.y = 0
	
	# Dashing
	if is_dashing:
		move_and_slide()
		if not was_on_floor and is_on_floor_now:
			_create_land_effect()
		was_on_floor = is_on_floor_now
		return
	
	# Movement
	if can_move and not is_attacking and not is_hit:
		var direction = Input.get_axis("p2left", "p2right")
		
		if is_on_floor():
			velocity.x = direction * speed
		else:
			if direction != 0:
				var air_speed = speed * air_control
				if sign(direction) != sign(velocity.x):
					velocity.x = direction * air_speed
				else:
					velocity.x = lerp(velocity.x, direction * air_speed, 0.1)
		
		if Input.is_action_just_pressed("p2dash") and can_dash:
			_perform_dash()
			return
			
		if Input.is_action_just_pressed("p2jump") and is_on_floor_now:
			velocity.y = -jump_force
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	
	# Attacking
	if Input.is_action_just_pressed("p2attack1") and not is_attacking and not is_hit:
		_perform_attack("attack1")
	elif Input.is_action_just_pressed("p2attack2") and can_heavy_attack and not is_attacking and not is_hit:
		_perform_attack("attack2")
		can_heavy_attack = false
		heavy_attack_timer = heavy_attack_cooldown
		heavy_cooldown_label.text = "Heavy: %.1fs" % heavy_attack_timer
	elif Input.is_action_just_pressed("p2special") and can_special_attack and not is_attacking:
		_perform_special_attack()
	
	move_and_slide()
	_update_animations()
	was_on_floor = is_on_floor_now

func _perform_special_attack():
	if not can_special_attack or is_attacking:
		return
	
	can_special_attack = false
	special_attack_timer = special_attack_cooldown
	special_cooldown_label.text = "Special: Teleporting"
	
	# Create big ghost at current position
	_create_big_ghost()
	
	# Find and teleport to nearest enemy
	var nearest_enemy = _find_nearest_enemy()
	if nearest_enemy:
		var teleport_offset = Vector2(teleport_distance, 0)
		if anim_sprite.flip_h:
			teleport_offset.x *= -1
		
		# Teleport to enemy position with offset
		global_position = nearest_enemy.global_position + teleport_offset
		
		# Face the enemy after teleport
		anim_sprite.flip_h = nearest_enemy.global_position.x < global_position.x
		hitbox.scale.x = -1 if anim_sprite.flip_h else 1
		
		# Immediately perform attack after teleport
		_perform_attack("attack1")
	else:
		# If no enemies found, just do normal attack
		_perform_attack("attack1")
	
	# Update cooldown label after teleport
	await get_tree().create_timer(0.5).timeout  # Brief delay before showing cooldown
	special_cooldown_label.text = "Special: %.1fs" % special_attack_cooldown

func _find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("players")
	var nearest_enemy = null
	var min_distance = INF
	
	for enemy in enemies:
		if enemy != self and enemy.has_method("take_damage"):
			var distance = global_position.distance_to(enemy.global_position)
			if distance < min_distance:
				min_distance = distance
				nearest_enemy = enemy
	return nearest_enemy

func _create_big_ghost():
	var ghost = ghost_scene.instantiate()
	get_parent().add_child(ghost)
	ghost.global_position = global_position
	var ghost_sprite = ghost.get_node("Sprite2D")
	ghost_sprite.texture = anim_sprite.sprite_frames.get_frame_texture(
		anim_sprite.animation, 
		anim_sprite.frame
	)
	ghost_sprite.flip_h = anim_sprite.flip_h
	ghost_sprite.scale *= 1.8
	ghost_sprite.modulate = Color(0.5, 0.7, 1.0, 0.9)
	
	var tween = ghost.create_tween()
	tween.tween_property(ghost_sprite, "modulate:a", 0.0, ghost_fade_time * 1.2)
	tween.parallel().tween_property(ghost_sprite, "scale", Vector2(2.5, 2.5), ghost_fade_time * 1.2)
	tween.tween_callback(ghost.queue_free)

func _update_animations():
	if is_dead:
		return
		
	if is_hit:
		anim_sprite.play("hit")
		return
		
	if is_attacking:
		return
		
	if not is_on_floor():
		anim_sprite.play("jump")
		var direction = Input.get_axis("p2left", "p2right")
		if direction != 0:
			anim_sprite.flip_h = direction < 0
			hitbox.scale.x = -1 if direction < 0 else 1
	elif abs(velocity.x) > 10:
		anim_sprite.play("walk")
		anim_sprite.flip_h = velocity.x < 0
		hitbox.scale.x = -1 if velocity.x < 0 else 1
	else:
		anim_sprite.play("idle")

func _perform_attack(attack_type: String):
	is_attacking = true
	can_move = false
	attack_connected = false
	velocity = Vector2.ZERO
	
	hitbox.scale.x = -1 if anim_sprite.flip_h else 1
	hitbox.monitoring = true
	
	anim_sprite.play(attack_type)
	await anim_sprite.animation_finished
	
	hitbox.monitoring = false
	is_attacking = false
	can_move = true

func take_damage(amount: int):
	if not can_be_hit or is_hit or is_dead:
		return
		
	current_health -= amount
	current_health = max(0, current_health)
	update_health_bar()
	
	if current_health <= 0:
		die()
	else:
		take_hit()

func take_hit():
	if is_hit or not can_be_hit or is_dead:
		return
	
	is_hit = true
	can_be_hit = false
	
	anim_sprite.play("hit")
	await anim_sprite.animation_finished
	
	is_hit = false
	
	await get_tree().create_timer(hit_invincibility_time).timeout
	can_be_hit = true

func update_health_bar():
	if health_bar_fill:
		var health_percent = float(current_health) / max_health
		health_bar_fill.scale.x = health_percent
		
		if health_percent > 0.6:
			health_bar_fill.color = Color(0, 1, 0)  # Green
		elif health_percent > 0.3:
			health_bar_fill.color = Color(1, 1, 0)  # Yellow
		else:
			health_bar_fill.color = Color(1, 0, 0)  # Red

func die():
	if is_dead:
		return
		
	is_dead = true
	can_move = false
	is_attacking = false
	can_be_hit = false
	set_physics_process(false)
	sound_player.play()
	anim_sprite.play("die")
	await anim_sprite.animation_finished
	queue_free()
	get_tree().change_scene_to_file("res://scenes/results_screen.tscn")

func _perform_dash():
	can_dash = false
	is_dashing = true
	can_move = false
	gravity_enabled = false
	
	var dash_direction = -1 if anim_sprite.flip_h else 1
	velocity = Vector2(dash_speed * dash_direction, velocity.y)
	
	# Update dash cooldown label
	dash_cooldown_label.text = "Dash: Active"
	
	for i in range(ghost_count):
		_create_ghost()
		await get_tree().create_timer(dash_duration/ghost_count).timeout
	
	is_dashing = false
	can_move = true
	gravity_enabled = true
	
	# Update dash cooldown in real-time
	var remaining_cooldown = dash_cooldown
	while remaining_cooldown > 0:
		dash_cooldown_label.text = "Dash: %.1fs" % remaining_cooldown
		await get_tree().create_timer(0.1).timeout
		remaining_cooldown -= 0.1
	
	can_dash = true
	dash_cooldown_label.text = "Dash: Ready"

func _create_ghost():
	var ghost = ghost_scene.instantiate()
	get_parent().add_child(ghost)
	ghost.global_position = global_position
	
	var ghost_sprite = ghost.get_node("Sprite2D")
	ghost_sprite.texture = anim_sprite.sprite_frames.get_frame_texture(
		anim_sprite.animation, 
		anim_sprite.frame
	)
	ghost_sprite.flip_h = anim_sprite.flip_h
	ghost_sprite.modulate = Color(0.8, 0.9, 1, 0.7)
	
	var tween = ghost.create_tween()
	tween.tween_property(ghost_sprite, "modulate:a", 0.0, ghost_fade_time)
	tween.tween_callback(ghost.queue_free)

func _create_land_effect():
	var land_ghost = ghost_scene.instantiate()
	get_parent().add_child(land_ghost)
	land_ghost.global_position = global_position
	var land_sprite = land_ghost.get_node("Sprite2D")
	land_sprite.texture = anim_sprite.sprite_frames.get_frame_texture(
		anim_sprite.animation, 
		anim_sprite.frame
	)
	land_sprite.flip_h = anim_sprite.flip_h
	land_sprite.scale *= 1.5
	land_sprite.modulate = Color(1, 0.8, 0.8, 0.8)
	
	var land_tween = land_ghost.create_tween()
	land_tween.tween_property(land_sprite, "modulate:a", 0.0, ghost_fade_time * 1.5)
	land_tween.parallel().tween_property(land_sprite, "scale", Vector2(2, 2), ghost_fade_time * 1.5)
	land_tween.tween_callback(land_ghost.queue_free)

func _on_hitbox_body_entered(body):
	if body != self and body.has_method("take_damage") and not attack_connected:
		attack_connected = true
		var damage = 1 if anim_sprite.animation == "attack1" else 2
		body.take_damage(damage)
