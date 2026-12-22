extends StaticBody2D

## Practice dummy for sword swings.
## Hits flash, shake in the swing direction, and update a visible counter.
## Every fifth hit plays a larger reset burst, then the dummy stays ready.

const RESET_BURST_EVERY := 5
const REST_SPRITE_POSITION := Vector2(0, -12)

@onready var sprite: Sprite2D = $Sprite2D
@onready var hit_label: Label = $HitLabel
@onready var hit_sfx: AudioStreamPlayer = $HitSfx

var hits := 0
var rest_position := Vector2.ZERO
var feedback_tween: Tween


func _ready() -> void:
	rest_position = position
	hit_label.text = "Hits: 0"
	sprite.position = REST_SPRITE_POSITION


func receive_hit(hit_direction: Vector2) -> void:
	hits += 1
	hit_label.text = "Hits: %d" % hits
	_spawn_floating_feedback(hit_direction)
	_play_hit_feedback(hit_direction)
	if hit_sfx.stream:
		hit_sfx.play()


func get_hits() -> int:
	return hits


func is_feedback_playing() -> bool:
	return feedback_tween != null and feedback_tween.is_running()


func _play_hit_feedback(hit_direction: Vector2) -> void:
	if feedback_tween:
		feedback_tween.kill()
	position = rest_position
	sprite.position = REST_SPRITE_POSITION
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE

	var knockback := hit_direction.normalized() * 3.0
	var burst := hits % RESET_BURST_EVERY == 0
	if burst:
		knockback *= 1.8

	feedback_tween = create_tween()
	feedback_tween.set_parallel(true)
	feedback_tween.tween_property(sprite, "modulate", Color(1.8, 1.8, 1.8, 1.0), 0.04)
	feedback_tween.tween_property(sprite, "position", REST_SPRITE_POSITION + knockback, 0.05)
	feedback_tween.tween_property(sprite, "rotation", hit_direction.x * 0.18 + hit_direction.y * 0.08, 0.05)
	if burst:
		feedback_tween.tween_property(sprite, "scale", Vector2(1.18, 0.86), 0.06)
	feedback_tween.chain()
	feedback_tween.set_parallel(true)
	feedback_tween.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.12)
	feedback_tween.tween_property(sprite, "position", REST_SPRITE_POSITION, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	feedback_tween.tween_property(sprite, "rotation", 0.0, 0.14)
	feedback_tween.tween_property(sprite, "scale", Vector2.ONE, 0.14)
	feedback_tween.chain()
	feedback_tween.tween_callback(_settle_after_feedback)


func _settle_after_feedback() -> void:
	position = rest_position
	sprite.position = REST_SPRITE_POSITION
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE


func _spawn_floating_feedback(hit_direction: Vector2) -> void:
	var popup := Label.new()
	popup.text = "POW!" if hits % RESET_BURST_EVERY == 0 else "HIT!"
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = Vector2(-16, -30)
	popup.add_theme_font_size_override("font_size", 8)
	popup.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45, 1.0) if popup.text == "POW!" else Color(1.0, 0.96, 0.82, 1.0))
	popup.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1, 1.0))
	popup.add_theme_constant_override("outline_size", 4)
	var font: Font = hit_label.get_theme_font("font")
	if font:
		popup.add_theme_font_override("font", font)
	add_child(popup)

	var drift := Vector2(hit_direction.x * 4.0, -12.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position", popup.position + drift, 0.35)
	tween.tween_property(popup, "modulate:a", 0.0, 0.35)
	tween.chain()
	tween.tween_callback(popup.queue_free)
