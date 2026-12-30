extends CharacterBody2D

## Top-down movement and attacks for the active courtyard character.
## Diagonal input is normalized so walking speed stays even in every direction.
## Facing is locked to four cardinal directions for sword swings, claw slashes, and firebolts.

const SWING_DURATION := 0.16
const SWING_COOLDOWN := 0.28
const HITBOX_START := 0.03
const HITBOX_END := 0.12
const CAST_DURATION := 0.14
const CAST_COOLDOWN := 0.34
const FIREBOLT_SPAWN_DISTANCE := 12.0
const DEFAULT_MOVE_SPEED := 84.0
const SLASH_FRAME_COUNT := 4
const FLAME_FRAME_COUNT := 6
const CLAW_TINT := Color(1.45, 0.62, 0.22, 1.0)
const BUMP_KNOCKBACK_SPEED := 96.0
const BUMP_KNOCKBACK_SECONDS := 0.14
const INVULN_SECONDS := 0.85
const BLINK_INTERVAL := 0.08

const FIREBOLT_SCENE := preload("res://scenes/top_down/firebolt.tscn")

@export var character_data: CharacterData

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_pivot: Node2D = $SwordPivot
@onready var sword_sprite: Sprite2D = $SwordPivot/SwordSprite
@onready var slash_sprite: Sprite2D = $SwordPivot/SlashSprite
@onready var flame_sprite: Sprite2D = $SwordPivot/FlameSprite
@onready var sword_hitbox: Area2D = $SwordPivot/SwordHitbox
@onready var swing_sfx: AudioStreamPlayer = $SwingSfx
@onready var cast_sfx: AudioStreamPlayer = $CastSfx
@onready var hurt_sfx: AudioStreamPlayer = $HurtSfx

var facing := Vector2.DOWN
var move_speed := DEFAULT_MOVE_SPEED
var attack_type := "sword"
var directional_animations := false
var is_swinging := false
var is_casting := false
var swing_elapsed := 0.0
var cast_elapsed := 0.0
var cooldown_remaining := 0.0
var hit_targets: Dictionary = {}
var staff_flash_remaining := 0.0
var bump_remaining := 0.0
var bump_velocity := Vector2.ZERO
var invuln_remaining := 0.0
var blink_elapsed := 0.0


func _ready() -> void:
	add_to_group("player")
	sword_hitbox.monitoring = false
	sword_hitbox.monitorable = false
	sword_sprite.visible = false
	slash_sprite.visible = false
	flame_sprite.visible = false
	slash_sprite.hframes = SLASH_FRAME_COUNT
	flame_sprite.hframes = FLAME_FRAME_COUNT
	sword_hitbox.area_entered.connect(_on_sword_hitbox_area_entered)
	if character_data:
		apply_character_data(character_data)
	_apply_facing()


func apply_character_data(data: CharacterData) -> void:
	if data == null:
		return
	character_data = data
	move_speed = data.get_move_speed()
	attack_type = data.attack_type
	directional_animations = data.directional_animations
	animated_sprite.offset = data.sprite_offset
	if data.sprite_frames:
		animated_sprite.sprite_frames = data.sprite_frames
		_play_locomotion(Vector2.ZERO)
	_cancel_attacks()
	_apply_facing()


func get_character_data() -> CharacterData:
	return character_data


func get_move_speed() -> float:
	return move_speed


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_update_invulnerability(delta)
	if bump_remaining > 0.0:
		bump_remaining = maxf(bump_remaining - delta, 0.0)
		velocity = bump_velocity
		if bump_remaining <= 0.0:
			bump_velocity = Vector2.ZERO
	elif is_swinging or is_casting:
		velocity = Vector2.ZERO
	else:
		velocity = direction * move_speed
	move_and_slide()
	_update_facing(direction)
	_update_animation(direction)
	_update_attack(delta)
	_update_staff_flash(delta)


func receive_bump(from_position: Vector2) -> void:
	if invuln_remaining > 0.0:
		return
	var away := global_position - from_position
	if away == Vector2.ZERO:
		away = -facing
	bump_velocity = away.normalized() * BUMP_KNOCKBACK_SPEED
	bump_remaining = BUMP_KNOCKBACK_SECONDS
	invuln_remaining = INVULN_SECONDS
	blink_elapsed = 0.0
	if hurt_sfx and hurt_sfx.stream:
		hurt_sfx.play()


func is_invulnerable() -> bool:
	return invuln_remaining > 0.0


func _update_invulnerability(delta: float) -> void:
	if invuln_remaining <= 0.0:
		animated_sprite.modulate.a = 1.0
		return
	invuln_remaining = maxf(invuln_remaining - delta, 0.0)
	blink_elapsed += delta
	var blink_on := int(blink_elapsed / BLINK_INTERVAL) % 2 == 0
	animated_sprite.modulate.a = 0.35 if blink_on else 1.0
	if invuln_remaining <= 0.0:
		animated_sprite.modulate.a = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		start_attack()
		get_viewport().set_input_as_handled()


func start_attack() -> void:
	if attack_type == "firebolt":
		start_cast()
	else:
		start_swing()


func start_swing() -> void:
	if is_swinging or is_casting or cooldown_remaining > 0.0:
		return
	is_swinging = true
	swing_elapsed = 0.0
	cooldown_remaining = SWING_COOLDOWN
	hit_targets.clear()
	var is_claw := attack_type == "claw"
	sword_sprite.visible = not is_claw
	slash_sprite.visible = true
	slash_sprite.frame = 0
	slash_sprite.modulate = CLAW_TINT if is_claw else Color.WHITE
	flame_sprite.visible = is_claw
	flame_sprite.frame = 0
	sword_sprite.rotation = -0.85
	if is_claw:
		staff_flash_remaining = SWING_DURATION
		animated_sprite.modulate = Color(1.4, 0.85, 0.45, 1.0)
	_play_attack_animation()
	_set_hitbox_active(false)
	if swing_sfx.stream:
		swing_sfx.play()


func start_cast() -> void:
	if is_swinging or is_casting or cooldown_remaining > 0.0:
		return
	is_casting = true
	cast_elapsed = 0.0
	cooldown_remaining = CAST_COOLDOWN
	staff_flash_remaining = CAST_DURATION
	animated_sprite.modulate = Color(1.35, 1.15, 0.75, 1.0)
	_spawn_firebolt()
	if cast_sfx.stream:
		cast_sfx.play()


func get_facing() -> Vector2:
	return facing


func is_hitbox_active() -> bool:
	return sword_hitbox.monitoring


func is_casting_firebolt() -> bool:
	return is_casting


func _update_facing(direction: Vector2) -> void:
	if is_swinging or is_casting or direction == Vector2.ZERO:
		_apply_facing()
		return
	if absf(direction.x) > absf(direction.y):
		facing = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if direction.y > 0.0 else Vector2.UP
	_apply_facing()


func _apply_facing() -> void:
	if directional_animations:
		animated_sprite.flip_h = false
	elif facing.x > 0.0:
		animated_sprite.flip_h = false
	elif facing.x < 0.0:
		animated_sprite.flip_h = true
	sword_pivot.rotation = facing.angle()


func _update_animation(direction: Vector2) -> void:
	if is_swinging:
		_play_attack_animation()
		return
	if is_casting or direction == Vector2.ZERO:
		_play_locomotion(Vector2.ZERO)
	else:
		_play_locomotion(direction)


func _play_locomotion(direction: Vector2) -> void:
	var moving := direction != Vector2.ZERO
	var prefix := "Walk" if moving else "Idle"
	_play_named_animation(prefix)


func _play_attack_animation() -> void:
	if directional_animations and _has_animation("Attack" + _facing_suffix()):
		animated_sprite.play("Attack" + _facing_suffix())
	else:
		_play_locomotion(Vector2.ZERO)


func _play_named_animation(prefix: String) -> void:
	var animation_name := prefix
	if directional_animations:
		var directed := prefix + _facing_suffix()
		if _has_animation(directed):
			animation_name = directed
	if _has_animation(animation_name):
		animated_sprite.play(animation_name)
	elif _has_animation(prefix):
		animated_sprite.play(prefix)


func _has_animation(animation_name: String) -> bool:
	return animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(animation_name)


func _facing_suffix() -> String:
	if facing == Vector2.UP:
		return "Up"
	if facing == Vector2.LEFT:
		return "Left"
	if facing == Vector2.RIGHT:
		return "Right"
	return "Down"


func _update_attack(delta: float) -> void:
	if cooldown_remaining > 0.0:
		cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if is_casting:
		_update_cast(delta)
		return
	if not is_swinging:
		return

	swing_elapsed += delta
	var progress := clampf(swing_elapsed / SWING_DURATION, 0.0, 1.0)
	sword_sprite.rotation = lerpf(-0.85, 0.95, progress)
	slash_sprite.frame = mini(int(progress * float(SLASH_FRAME_COUNT)), SLASH_FRAME_COUNT - 1)
	if flame_sprite.visible:
		flame_sprite.frame = mini(int(progress * float(FLAME_FRAME_COUNT)), FLAME_FRAME_COUNT - 1)

	var hitbox_should_be_active := swing_elapsed >= HITBOX_START and swing_elapsed <= HITBOX_END
	if hitbox_should_be_active != sword_hitbox.monitoring:
		_set_hitbox_active(hitbox_should_be_active)
	elif hitbox_should_be_active:
		_hit_overlapping_targets()

	if swing_elapsed >= SWING_DURATION:
		_end_swing()


func _update_cast(delta: float) -> void:
	cast_elapsed += delta
	if cast_elapsed >= CAST_DURATION:
		is_casting = false
		cast_elapsed = 0.0


func _update_staff_flash(delta: float) -> void:
	if staff_flash_remaining <= 0.0:
		return
	staff_flash_remaining = maxf(staff_flash_remaining - delta, 0.0)
	if staff_flash_remaining <= 0.0:
		animated_sprite.modulate = Color(1, 1, 1, 1)


func _spawn_firebolt() -> void:
	var firebolt := FIREBOLT_SCENE.instantiate()
	var host := get_parent()
	if host == null:
		host = self
	host.add_child(firebolt)
	firebolt.global_position = global_position + facing * FIREBOLT_SPAWN_DISTANCE
	firebolt.launch(facing, self)


func _end_swing() -> void:
	is_swinging = false
	swing_elapsed = 0.0
	_set_hitbox_active(false)
	sword_sprite.visible = false
	slash_sprite.visible = false
	flame_sprite.visible = false
	slash_sprite.modulate = Color.WHITE
	sword_sprite.rotation = 0.0
	hit_targets.clear()
	if attack_type == "claw":
		staff_flash_remaining = 0.0
		animated_sprite.modulate = Color(1, 1, 1, 1)


func _cancel_attacks() -> void:
	if is_swinging:
		_end_swing()
	is_casting = false
	cast_elapsed = 0.0
	staff_flash_remaining = 0.0
	animated_sprite.modulate = Color(1, 1, 1, 1)
	cooldown_remaining = 0.0


func _set_hitbox_active(active: bool) -> void:
	sword_hitbox.monitoring = active
	if active:
		_hit_overlapping_targets()


func _hit_overlapping_targets() -> void:
	for area in sword_hitbox.get_overlapping_areas():
		_try_hit_area(area)


func _on_sword_hitbox_area_entered(area: Area2D) -> void:
	_try_hit_area(area)


func _try_hit_area(area: Area2D) -> void:
	if not sword_hitbox.monitoring:
		return
	var target := area.get_parent()
	if target == null or not target.has_method("receive_hit"):
		return
	var target_id := target.get_instance_id()
	if hit_targets.has(target_id):
		return
	hit_targets[target_id] = true
	target.receive_hit(facing)
