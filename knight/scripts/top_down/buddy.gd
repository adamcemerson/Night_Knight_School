extends CharacterBody2D

## Top-down movement and sword swing for Buddy the Knight.
## Diagonal input is normalized so walking speed stays even in every direction.
## Facing is locked to four cardinal directions for a Zelda-style swing.

const SPEED := 84.0
const SWING_DURATION := 0.16
const SWING_COOLDOWN := 0.28
const HITBOX_START := 0.03
const HITBOX_END := 0.12

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_pivot: Node2D = $SwordPivot
@onready var sword_sprite: Sprite2D = $SwordPivot/SwordSprite
@onready var slash_sprite: Sprite2D = $SwordPivot/SlashSprite
@onready var sword_hitbox: Area2D = $SwordPivot/SwordHitbox
@onready var swing_sfx: AudioStreamPlayer = $SwingSfx

var facing := Vector2.DOWN
var is_swinging := false
var swing_elapsed := 0.0
var cooldown_remaining := 0.0
var hit_targets: Dictionary = {}


func _ready() -> void:
	sword_hitbox.monitoring = false
	sword_hitbox.monitorable = false
	sword_sprite.visible = false
	slash_sprite.visible = false
	sword_hitbox.area_entered.connect(_on_sword_hitbox_area_entered)
	_apply_facing()


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_swinging:
		velocity = Vector2.ZERO
	else:
		velocity = direction * SPEED
	move_and_slide()
	_update_facing(direction)
	_update_animation(direction)
	_update_attack(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		start_swing()
		get_viewport().set_input_as_handled()


func start_swing() -> void:
	if is_swinging or cooldown_remaining > 0.0:
		return
	is_swinging = true
	swing_elapsed = 0.0
	cooldown_remaining = SWING_COOLDOWN
	hit_targets.clear()
	sword_sprite.visible = true
	slash_sprite.visible = true
	slash_sprite.frame = 0
	sword_sprite.rotation = -0.85
	_set_hitbox_active(false)
	if swing_sfx.stream:
		swing_sfx.play()


func get_facing() -> Vector2:
	return facing


func is_hitbox_active() -> bool:
	return sword_hitbox.monitoring


func _update_facing(direction: Vector2) -> void:
	if is_swinging or direction == Vector2.ZERO:
		_apply_facing()
		return
	if absf(direction.x) > absf(direction.y):
		facing = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if direction.y > 0.0 else Vector2.UP
	_apply_facing()


func _apply_facing() -> void:
	if facing.x > 0.0:
		animated_sprite.flip_h = false
	elif facing.x < 0.0:
		animated_sprite.flip_h = true
	sword_pivot.rotation = facing.angle()


func _update_animation(direction: Vector2) -> void:
	if is_swinging or direction == Vector2.ZERO:
		animated_sprite.play("Idle")
	else:
		animated_sprite.play("Walk")


func _update_attack(delta: float) -> void:
	if cooldown_remaining > 0.0:
		cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if not is_swinging:
		return

	swing_elapsed += delta
	var progress := clampf(swing_elapsed / SWING_DURATION, 0.0, 1.0)
	sword_sprite.rotation = lerpf(-0.85, 0.95, progress)
	slash_sprite.frame = mini(int(progress * 3.0), 2)

	var hitbox_should_be_active := swing_elapsed >= HITBOX_START and swing_elapsed <= HITBOX_END
	if hitbox_should_be_active != sword_hitbox.monitoring:
		_set_hitbox_active(hitbox_should_be_active)
	elif hitbox_should_be_active:
		_hit_overlapping_targets()

	if swing_elapsed >= SWING_DURATION:
		_end_swing()


func _end_swing() -> void:
	is_swinging = false
	swing_elapsed = 0.0
	_set_hitbox_active(false)
	sword_sprite.visible = false
	slash_sprite.visible = false
	sword_sprite.rotation = 0.0
	hit_targets.clear()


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
