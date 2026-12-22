class_name CharacterData
extends Resource

## Shared playable-character definition for the top-down courtyard.
## Stats use a 1-10 scale. Movement speed is derived from `speed` so
## characters with different Speed values feel distinct in the same room.

const MOVE_SPEED_PER_POINT := 14.0

@export var character_name: String = ""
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


func get_move_speed() -> float:
	return float(clampi(speed, 1, 10)) * MOVE_SPEED_PER_POINT


func get_hud_label() -> String:
	return "%s — %s" % [character_name, character_class]
