extends CharacterBody2D

## Top-down movement for Buddy the Knight.
## Diagonal input is normalized so walking speed stays even in every direction.

const SPEED := 84.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	_update_facing(direction)
	_update_animation(direction)


func _update_facing(direction: Vector2) -> void:
	if direction.x > 0.0:
		animated_sprite.flip_h = false
	elif direction.x < 0.0:
		animated_sprite.flip_h = true


func _update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		animated_sprite.play("Idle")
	else:
		animated_sprite.play("Walk")
