extends CharacterBody2D

## Reusable top-down slime for nighttime courtyard practice.
## The sheet is a 4x4 grid of 16x16 frames: columns are Down, Up, Left, Right
## and rows are four bounce frames. Idle and chase both use that bounce cycle.

signal defeated(slime: CharacterBody2D)

const MAX_HP := 3
const WANDER_SPEED := 34.0
const CHASE_SPEED := 46.0
const HOP_SECONDS := 0.26
const REST_SECONDS := 0.38
const AGGRO_RANGE := 92.0
const KNOCKBACK_SPEED := 118.0
const KNOCKBACK_SECONDS := 0.16
const HIT_FLASH_SECONDS := 0.12
const CONTACT_COOLDOWN := 0.45

const CARDINALS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]

@export var aggro_range := AGGRO_RANGE

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $Hurtbox
@onready var hit_sfx: AudioStreamPlayer = $HitSfx

var hp := MAX_HP
var facing := Vector2.DOWN
var hop_direction := Vector2.DOWN
var hop_remaining := 0.0
var rest_remaining := 0.2
var knockback_remaining := 0.0
var knockback_velocity := Vector2.ZERO
var flash_remaining := 0.0
var contact_cooldown := 0.0
var is_defeated := false
var player: Node2D = null


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	hp = MAX_HP
	_play_bounce()
	_find_player()


func set_player(target: Node2D) -> void:
	player = target


func receive_hit(hit_direction: Vector2) -> void:
	if is_defeated:
		return
	hp -= 1
	_flash_hit()
	_apply_knockback(hit_direction)
	_spawn_floating_feedback("HIT!" if hp > 0 else "POP!")
	if hit_sfx.stream:
		hit_sfx.play()
	if hp <= 0:
		_begin_defeat()


func is_alive() -> bool:
	return not is_defeated


func get_hp() -> int:
	return hp


func _physics_process(delta: float) -> void:
	if is_defeated:
		return

	_find_player()
	_update_timers(delta)
	_update_flash()

	if knockback_remaining > 0.0:
		velocity = knockback_velocity
	elif hop_remaining > 0.0:
		velocity = hop_direction * _current_speed()
		hop_remaining = maxf(hop_remaining - delta, 0.0)
		if hop_remaining <= 0.0:
			rest_remaining = REST_SECONDS
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
		rest_remaining = maxf(rest_remaining - delta, 0.0)
		if rest_remaining <= 0.0:
			_begin_hop()

	move_and_slide()
	_check_player_contact()
	_update_facing_from_velocity()
	_play_bounce()


func _find_player() -> void:
	if player != null and is_instance_valid(player):
		return
	var host := get_parent()
	if host:
		player = host.get_node_or_null("Buddy") as Node2D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D


func _update_timers(delta: float) -> void:
	if knockback_remaining > 0.0:
		knockback_remaining = maxf(knockback_remaining - delta, 0.0)
		if knockback_remaining <= 0.0:
			knockback_velocity = Vector2.ZERO
			rest_remaining = REST_SECONDS * 0.5
	if contact_cooldown > 0.0:
		contact_cooldown = maxf(contact_cooldown - delta, 0.0)
	if flash_remaining > 0.0:
		flash_remaining = maxf(flash_remaining - delta, 0.0)


func _current_speed() -> float:
	return CHASE_SPEED if _player_in_aggro() else WANDER_SPEED


func _player_in_aggro() -> bool:
	if player == null or not is_instance_valid(player):
		return false
	return global_position.distance_to(player.global_position) <= aggro_range


func _begin_hop() -> void:
	hop_direction = _choose_hop_direction()
	facing = hop_direction
	hop_remaining = HOP_SECONDS
	velocity = hop_direction * _current_speed()


func _choose_hop_direction() -> Vector2:
	if _player_in_aggro():
		var to_player := player.global_position - global_position
		if absf(to_player.x) > absf(to_player.y):
			return Vector2.RIGHT if to_player.x > 0.0 else Vector2.LEFT
		return Vector2.DOWN if to_player.y > 0.0 else Vector2.UP
	return CARDINALS[randi() % CARDINALS.size()]


func _apply_knockback(hit_direction: Vector2) -> void:
	var direction := hit_direction.normalized()
	if direction == Vector2.ZERO:
		direction = -facing
	knockback_velocity = direction * KNOCKBACK_SPEED
	knockback_remaining = KNOCKBACK_SECONDS
	hop_remaining = 0.0
	facing = -direction if direction != Vector2.ZERO else facing


func _flash_hit() -> void:
	flash_remaining = HIT_FLASH_SECONDS
	animated_sprite.modulate = Color(1.8, 1.8, 1.8, 1.0)


func _update_flash() -> void:
	if flash_remaining <= 0.0:
		if not is_defeated:
			animated_sprite.modulate = Color(1, 1, 1, 1)
		return
	if flash_remaining > HIT_FLASH_SECONDS * 0.45:
		animated_sprite.modulate = Color(1.85, 1.85, 1.85, 1.0)
	else:
		animated_sprite.modulate = Color(1.55, 0.45, 0.45, 1.0)


func _check_player_contact() -> void:
	if contact_cooldown > 0.0 or player == null or not is_instance_valid(player):
		return
	if not player.has_method("receive_bump"):
		return
	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		if collision.get_collider() == player:
			player.receive_bump(global_position)
			contact_cooldown = CONTACT_COOLDOWN
			_apply_knockback((global_position - player.global_position).normalized())
			return
	if global_position.distance_to(player.global_position) <= 12.0:
		player.receive_bump(global_position)
		contact_cooldown = CONTACT_COOLDOWN
		_apply_knockback((global_position - player.global_position).normalized())


func _update_facing_from_velocity() -> void:
	if velocity.length() < 4.0:
		return
	if absf(velocity.x) > absf(velocity.y):
		facing = Vector2.RIGHT if velocity.x > 0.0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if velocity.y > 0.0 else Vector2.UP


func _play_bounce() -> void:
	var animation_name := "Bounce" + _facing_suffix()
	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation(animation_name):
		if animated_sprite.animation != animation_name:
			animated_sprite.play(animation_name)
		elif not animated_sprite.is_playing():
			animated_sprite.play(animation_name)


func _facing_suffix() -> String:
	if facing == Vector2.UP:
		return "Up"
	if facing == Vector2.LEFT:
		return "Left"
	if facing == Vector2.RIGHT:
		return "Right"
	return "Down"


func _begin_defeat() -> void:
	is_defeated = true
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	hurtbox.set_deferred("monitorable", false)
	hurtbox.set_deferred("monitoring", false)
	defeated.emit(self)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(animated_sprite, "scale", Vector2(1.35, 0.55), 0.08)
	tween.tween_property(animated_sprite, "modulate", Color(1.6, 1.6, 1.6, 1.0), 0.08)
	tween.chain()
	tween.set_parallel(true)
	tween.tween_property(animated_sprite, "scale", Vector2(0.2, 0.2), 0.16)
	tween.tween_property(animated_sprite, "modulate:a", 0.0, 0.16)
	tween.chain()
	tween.tween_callback(queue_free)


func _spawn_floating_feedback(text: String) -> void:
	var popup := Label.new()
	popup.text = text
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = Vector2(-16, -26)
	popup.add_theme_font_size_override("font_size", 8)
	popup.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82, 1.0) if text == "HIT!" else Color(1.0, 0.92, 0.45, 1.0))
	popup.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1, 1.0))
	popup.add_theme_constant_override("outline_size", 4)
	add_child(popup)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position", popup.position + Vector2(0, -12), 0.32)
	tween.tween_property(popup, "modulate:a", 0.0, 0.32)
	tween.chain()
	tween.tween_callback(popup.queue_free)
