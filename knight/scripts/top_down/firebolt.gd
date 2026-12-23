extends Area2D

## Straight firebolt launched by a firebolt staff attack.
## The bolt travels in one cardinal direction, hits the same receive_hit()
## interface used by the sword, and despawns on impact or timeout.

const SPEED := 132.0
const LIFETIME := 1.15
const BOLT_FRAME_TIME := 0.06
const BOLT_FRAME_COUNT := 4
const PUFF_FRAME_TIME := 0.05
const PUFF_FRAME_COUNT := 6
## Fireball art points up-left; rotate so the flame trails behind travel.
const FIREBALL_ART_ANGLE := -3.0 * PI / 4.0

@onready var bolt_sprite: Sprite2D = $BoltSprite
@onready var puff_sprite: Sprite2D = $PuffSprite
@onready var impact_sfx: AudioStreamPlayer = $ImpactSfx

var direction := Vector2.RIGHT
var caster: Node = null
var lifetime_remaining := LIFETIME
var has_impacted := false
var puff_elapsed := 0.0
var bolt_elapsed := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	bolt_sprite.hframes = BOLT_FRAME_COUNT
	puff_sprite.visible = false
	puff_sprite.hframes = PUFF_FRAME_COUNT
	_apply_bolt_rotation()


func launch(launch_direction: Vector2, launch_caster: Node) -> void:
	direction = launch_direction.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	caster = launch_caster
	_apply_bolt_rotation()


func _physics_process(delta: float) -> void:
	if has_impacted:
		_update_puff(delta)
		return

	bolt_elapsed += delta
	bolt_sprite.frame = int(bolt_elapsed / BOLT_FRAME_TIME) % BOLT_FRAME_COUNT

	var from := global_position
	var to := from + direction * SPEED * delta
	if _collide_along_path(from, to):
		return

	global_position = to
	lifetime_remaining -= delta
	if lifetime_remaining <= 0.0:
		_begin_impact(false)


func _apply_bolt_rotation() -> void:
	bolt_sprite.rotation = direction.angle() - FIREBALL_ART_ANGLE
	puff_sprite.rotation = 0.0


func _collide_along_path(from: Vector2, to: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(from, to)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	if caster is CollisionObject2D:
		query.exclude = [caster.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false

	global_position = hit.position
	var collider: Object = hit.collider
	if collider and collider.has_method("receive_hit"):
		collider.receive_hit(direction)
	_begin_impact(true)
	return true


func _on_body_entered(body: Node) -> void:
	if has_impacted or body == caster:
		return
	if body.has_method("receive_hit"):
		body.receive_hit(direction)
	_begin_impact(true)


func _on_area_entered(area: Area2D) -> void:
	if has_impacted:
		return
	var target := area.get_parent()
	if target == null or target == caster:
		return
	if target.has_method("receive_hit"):
		target.receive_hit(direction)
		_begin_impact(true)


func _begin_impact(play_sound: bool) -> void:
	if has_impacted:
		return
	has_impacted = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	bolt_sprite.visible = false
	puff_sprite.visible = true
	puff_sprite.frame = 0
	puff_elapsed = 0.0
	if play_sound and impact_sfx.stream:
		impact_sfx.play()


func _update_puff(delta: float) -> void:
	puff_elapsed += delta
	puff_sprite.frame = mini(int(puff_elapsed / PUFF_FRAME_TIME), PUFF_FRAME_COUNT - 1)
	if puff_elapsed >= PUFF_FRAME_TIME * float(PUFF_FRAME_COUNT):
		queue_free()
