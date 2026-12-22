extends Node2D

## School courtyard starter room.
## T toggles a smooth lighting change between daytime school and nighttime adventure.

const DAY_COLOR := Color(1.0, 0.95, 0.84, 1.0)
const NIGHT_COLOR := Color(0.36, 0.44, 0.72, 1.0)
const TRANSITION_SECONDS := 0.7

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var phase_label: Label = $HUD/PhaseLabel

var is_night := false
var lighting_tween: Tween


func _ready() -> void:
	canvas_modulate.color = DAY_COLOR
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_day_night"):
		_toggle_day_night()
		get_viewport().set_input_as_handled()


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
