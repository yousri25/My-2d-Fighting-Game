extends CharacterBody2D

@onready var anim_sprite = $AnimatedSprite2D

func setup_clone(frames, current_anim, is_flipped):
	anim_sprite.sprite_frames = frames
	anim_sprite.animation = current_anim
	anim_sprite.flip_h = is_flipped
	anim_sprite.modulate.a = 0.7

func mirror_animation(anim_name, flip):
	anim_sprite.animation = anim_name
	anim_sprite.flip_h = flip

func _process(delta):
	anim_sprite.modulate.a = 0.6 + sin(Time.get_ticks_msec() * 0.005) * 0.1
