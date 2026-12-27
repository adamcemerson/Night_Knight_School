class_name CharacterData
extends Resource

## Shared playable-character definition for the top-down courtyard.
## Stats use a 1-10 scale. Movement speed is derived from `speed` so
## characters with different Speed values feel distinct in the same room.

const MOVE_SPEED_PER_POINT := 14.0

@export var character_name: String = ""
@export var nickname: String = ""
@export var character_class: String = ""
@export var attack_type: String = "sword"

@export_range(1, 10) var strength: int = 5
@export_range(1, 10) var toughness: int = 5
@export_range(1, 10) var speed: int = 5
@export_range(1, 10) var brains: int = 5
@export_range(1, 10) var sneakiness: int = 5
@export_range(1, 10) var charm: int = 5
@export_range(1, 10) var night_vision: int = 5

@export var sprite_frames: SpriteFrames
## Pixel offset applied to AnimatedSprite2D so planted feet share a common origin.
@export var sprite_offset: Vector2 = Vector2.ZERO
## When true, Idle/Walk/Attack clips are named with Down/Up/Left/Right suffixes.
@export var directional_animations: bool = false


func get_move_speed() -> float:
	return float(clampi(speed, 1, 10)) * MOVE_SPEED_PER_POINT


func get_hud_label() -> String:
	return "%s — %s" % [character_name, character_class]
