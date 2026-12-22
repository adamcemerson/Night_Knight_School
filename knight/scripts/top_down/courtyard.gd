extends Node2D

## School courtyard starter room.
## T toggles a smooth lighting change between daytime school and nighttime adventure.
## C or Tab swaps the active playable character in place.

const DAY_COLOR := Color(1.0, 0.95, 0.84, 1.0)
const NIGHT_COLOR := Color(0.36, 0.44, 0.72, 1.0)
const TRANSITION_SECONDS := 0.7

const BUDDY_DATA := preload("res://resources/characters/buddy.tres")
const BAERUS_DATA := preload("res://resources/characters/baerus_maxus.tres")

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var phase_label: Label = $HUD/PhaseLabel
@onready var character_label: Label = $HUD/CharacterLabel
@onready var controls_label: Label = $HUD/ControlsLabel
@onready var player: CharacterBody2D = $Entities/Buddy

var is_night := false
var lighting_tween: Tween
var roster: Array[CharacterData] = []
var active_index := 0


func _ready() -> void:
	canvas_modulate.color = DAY_COLOR
	roster = [BUDDY_DATA, BAERUS_DATA]
	_apply_active_character()
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_day_night"):
		_toggle_day_night()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("swap_character"):
		swap_character()
		get_viewport().set_input_as_handled()


func swap_character() -> void:
	if roster.is_empty():
		return
	active_index = (active_index + 1) % roster.size()
	_apply_active_character()
	_update_hud()


func get_active_character_data() -> CharacterData:
	if roster.is_empty():
		return null
	return roster[active_index]


func _apply_active_character() -> void:
	var data := get_active_character_data()
	if data and player.has_method("apply_character_data"):
		player.apply_character_data(data)


func _toggle_day_night() -> void:
	is_night = not is_night
	var target_color := NIGHT_COLOR if is_night else DAY_COLOR
	if lighting_tween:
		lighting_tween.kill()
	lighting_tween = create_tween()
	lighting_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lighting_tween.tween_property(canvas_modulate, "color", target_color, TRANSITION_SECONDS)
	_update_hud()


func _update_hud() -> void:
	if is_night:
		phase_label.text = "Night — Adventure"
	else:
		phase_label.text = "Day — School"
	var data := get_active_character_data()
	if data:
		character_label.text = data.get_hud_label()
	controls_label.text = "WASD / Arrows: Move\nT: Toggle Day/Night\nSpace / J: Attack\nC: Swap Character"
