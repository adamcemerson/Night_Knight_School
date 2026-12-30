extends Node2D

## Hemington's Hero Academy Quad.
## T toggles a smooth lighting change between daytime school and nighttime adventure.
## C or Tab swaps the active playable character in place.
## Night spawns practice slimes; Day keeps the Quad peaceful.

const DAY_COLOR := Color(1.0, 0.95, 0.84, 1.0)
const NIGHT_COLOR := Color(0.36, 0.44, 0.72, 1.0)
const TRANSITION_SECONDS := 0.7
const SLIME_RESPAWN_SECONDS := 4.0
const SLIME_XP := 5
const STARTING_XP_CAP := 15

const BUDDY_DATA := preload("res://resources/characters/buddy.tres")
const BAERUS_DATA := preload("res://resources/characters/baerus_maxus.tres")
const DRACIZARD_DATA := preload("res://resources/characters/dracizard.tres")
const SLIME_SCENE := preload("res://scenes/top_down/slime.tscn")

## Clear Quad spots away from the player start and building doorways.
const SLIME_SPAWNS: Array[Vector2] = [
	Vector2(216, 136),
	Vector2(424, 152),
	Vector2(280, 312),
	Vector2(488, 280),
]

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var phase_label: Label = $HUD/PhaseLabel
@onready var character_label: Label = $HUD/CharacterLabel
@onready var xp_label: Label = $HUD/XpLabel
@onready var controls_label: Label = $HUD/ControlsLabel
@onready var player: CharacterBody2D = $Entities/Buddy
@onready var entities: Node2D = $Entities
@onready var camera: Camera2D = $Camera2D

var is_night := false
var lighting_tween: Tween
var roster: Array[CharacterData] = []
var active_index := 0
var combat_xp := 0
var combat_xp_cap := STARTING_XP_CAP
var active_slimes: Array[CharacterBody2D] = []
var respawn_timers: Array[float] = []


func _ready() -> void:
	QuadMap.build(self)
	_setup_follow_camera()
	canvas_modulate.color = DAY_COLOR
	roster = [BUDDY_DATA, BAERUS_DATA, DRACIZARD_DATA]
	respawn_timers.resize(SLIME_SPAWNS.size())
	respawn_timers.fill(-1.0)
	_apply_active_character()
	_update_hud()
	QuadMap.set_lanterns_night(self, false)


func _setup_follow_camera() -> void:
	var map_size := QuadMap.map_pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(map_size.x)
	camera.limit_bottom = int(map_size.y)
	camera.limit_smoothed = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	if camera.get_parent() != player:
		camera.reparent(player)
	camera.position = Vector2.ZERO
	camera.make_current()


func get_camera() -> Camera2D:
	return camera


func _process(delta: float) -> void:
	if not is_night:
		return
	for index in respawn_timers.size():
		if respawn_timers[index] < 0.0:
			continue
		respawn_timers[index] = maxf(respawn_timers[index] - delta, 0.0)
		if respawn_timers[index] <= 0.0:
			respawn_timers[index] = -1.0
			_spawn_slime_at(index)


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


func get_combat_xp() -> int:
	return combat_xp


func get_combat_xp_cap() -> int:
	return combat_xp_cap


func get_active_slime_count() -> int:
	_prune_slimes()
	return active_slimes.size()


func raise_combat_xp_cap(amount: int) -> void:
	combat_xp_cap = maxi(combat_xp_cap + amount, combat_xp_cap)
	_update_hud()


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
	QuadMap.set_lanterns_night(self, is_night)
	if is_night:
		_spawn_night_slimes()
	else:
		_despawn_slimes()
	_update_hud()


func _spawn_night_slimes() -> void:
	_despawn_slimes()
	for index in SLIME_SPAWNS.size():
		_spawn_slime_at(index)


func _spawn_slime_at(index: int) -> void:
	if not is_night:
		return
	if index < 0 or index >= SLIME_SPAWNS.size():
		return
	var slime := SLIME_SCENE.instantiate() as CharacterBody2D
	entities.add_child(slime)
	slime.global_position = SLIME_SPAWNS[index]
	if slime.has_method("set_player"):
		slime.set_player(player)
	if slime.has_signal("defeated"):
		slime.defeated.connect(_on_slime_defeated.bind(index))
	active_slimes.append(slime)
	respawn_timers[index] = -1.0


func _despawn_slimes() -> void:
	for slime in active_slimes:
		if is_instance_valid(slime):
			slime.queue_free()
	active_slimes.clear()
	respawn_timers.fill(-1.0)


func _on_slime_defeated(slime: CharacterBody2D, spawn_index: int) -> void:
	active_slimes.erase(slime)
	_award_combat_xp(slime.global_position if is_instance_valid(slime) else SLIME_SPAWNS[spawn_index])
	if is_night:
		respawn_timers[spawn_index] = SLIME_RESPAWN_SECONDS
	_update_hud()


func _award_combat_xp(at_position: Vector2) -> void:
	if combat_xp >= combat_xp_cap:
		_spawn_xp_feedback(at_position, "XP CAP", Color(1.0, 0.72, 0.42, 1.0))
		_spawn_xp_feedback(at_position + Vector2(0, 10), "Study by day", Color(1.0, 0.96, 0.82, 1.0))
		return
	var gained := mini(SLIME_XP, combat_xp_cap - combat_xp)
	combat_xp += gained
	_spawn_xp_feedback(at_position, "+%d XP" % gained, Color(0.72, 1.0, 0.62, 1.0))
	if combat_xp >= combat_xp_cap:
		_spawn_xp_feedback(at_position + Vector2(0, 10), "XP CAP", Color(1.0, 0.72, 0.42, 1.0))


func _spawn_xp_feedback(at_position: Vector2, text: String, color: Color) -> void:
	var popup := Label.new()
	popup.text = text
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.z_index = 20
	popup.position = at_position + Vector2(-28, -28)
	popup.add_theme_font_size_override("font_size", 8)
	popup.add_theme_color_override("font_color", color)
	popup.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1, 1.0))
	popup.add_theme_constant_override("outline_size", 4)
	var font: Font = xp_label.get_theme_font("font")
	if font:
		popup.add_theme_font_override("font", font)
	add_child(popup)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position", popup.position + Vector2(0, -14), 0.55)
	tween.tween_property(popup, "modulate:a", 0.0, 0.55)
	tween.chain()
	tween.tween_callback(popup.queue_free)


func _prune_slimes() -> void:
	var living: Array[CharacterBody2D] = []
	for slime in active_slimes:
		if is_instance_valid(slime) and slime.has_method("is_alive") and slime.is_alive():
			living.append(slime)
	active_slimes = living


func _update_hud() -> void:
	if is_night:
		phase_label.text = "Night — Adventure"
	else:
		phase_label.text = "Day — School"
	var data := get_active_character_data()
	if data:
		character_label.text = data.get_hud_label()
	if combat_xp >= combat_xp_cap:
		xp_label.text = "Combat XP %d / %d  CAP" % [combat_xp, combat_xp_cap]
	else:
		xp_label.text = "Combat XP %d / %d" % [combat_xp, combat_xp_cap]
	controls_label.text = "WASD / Arrows: Move\nT: Toggle Day/Night\nSpace / J: Attack\nC: Swap Character"
