extends SceneTree

## Headless checks for Hemington's Hero Academy Quad.

const WALK_STEP := 4

var _failures: PackedStringArray = []
var _reachable := {}


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/top_down/courtyard.tscn") as PackedScene
	_expect(packed != null, "courtyard.tscn loads")
	if packed == null:
		_finish()
		return

	var courtyard := packed.instantiate() as Node2D
	root.add_child(courtyard)
	await process_frame
	await process_frame
	await physics_frame

	_expect(courtyard.get_node_or_null("Ground") is TileMapLayer, "Ground TileMapLayer exists")
	_expect(courtyard.get_node_or_null("Props") is TileMapLayer, "Props TileMapLayer exists")
	var ground := courtyard.get_node("Ground") as TileMapLayer
	var props := courtyard.get_node("Props") as TileMapLayer
	_expect(ground.get_used_cells().size() > 400, "expanded Ground map is painted")
	_expect(props.get_used_cells().size() > 80, "buildings and props are painted")

	var player := courtyard.get_node("Entities/Buddy") as CharacterBody2D
	var dummy := courtyard.get_node("Entities/TrainingDummy")
	var camera := courtyard.get_camera() as Camera2D
	_expect(player != null, "player exists")
	_expect(dummy != null, "training dummy exists")
	_expect(camera != null, "camera exists")
	_expect(camera.get_parent() == player, "camera follows the active hero")
	_expect(camera.limit_left == 0 and camera.limit_top == 0, "camera limits start at map origin")
	_expect(camera.limit_right == 768 and camera.limit_bottom == 480, "camera limits match Quad bounds")

	var hud := courtyard.get_node("HUD") as CanvasLayer
	_expect(hud != null, "HUD stays on a CanvasLayer")
	_expect(hud.get_node("XpLabel") != null, "Combat XP HUD is present")

	var names: Array[String] = []
	for _i in 3:
		names.append(courtyard.get_active_character_data().character_name)
		courtyard.swap_character()
	_expect(names.has("Buddy"), "Buddy is on the roster")
	_expect(names.has("Baerus Maxus"), "Baerus Maxus is on the roster")
	_expect(names.has("Dracizard"), "Dracizard is on the roster")
	_expect(courtyard.get_active_character_data().character_name == "Buddy", "roster cycles back to Buddy")

	dummy.receive_hit(Vector2.RIGHT)
	_expect(dummy.get_hits() == 1, "training dummy registers a hit")

	_expect(courtyard.get_active_slime_count() == 0, "Day starts with no slimes")
	courtyard._toggle_day_night()
	await process_frame
	_expect(courtyard.is_night, "Night toggle works")
	_expect(courtyard.get_active_slime_count() == 4, "Night spawns slimes across the Quad")
	var lanterns := courtyard.get_node_or_null("Lanterns")
	_expect(lanterns != null and lanterns.get_child_count() > 0, "Quad lanterns exist")
	if lanterns and lanterns.get_child_count() > 0:
		var light: PointLight2D = null
		for child in lanterns.get_child(0).get_children():
			if child is PointLight2D:
				light = child
				break
		_expect(light != null and light.enabled, "lanterns glow at Night")

	courtyard._toggle_day_night()
	await process_frame
	await process_frame
	_expect(not courtyard.is_night, "Day toggle works")
	_expect(courtyard.get_active_slime_count() == 0, "Day despawns slimes")

	_expect(_point_hits_world(courtyard, Vector2(40, 80)), "canal water is solid")
	_expect(_point_hits_world(courtyard, Vector2(168, 80)), "Dormitory collision is solid")
	_expect(_point_hits_world(courtyard, Vector2(520, 80)), "Main Hall collision is solid")
	_expect(_point_hits_world(courtyard, Vector2(312, 400)), "Administrative Hall collision is solid")
	_expect(not _point_hits_world(courtyard, Vector2(344, 248)), "Quad spawn point is walkable")
	_expect(not _point_hits_world(courtyard, Vector2(560, 304)), "Main Hall stone square is walkable")
	for building in ["Dormitory", "DormitoryWing", "MainHall", "MainHallPorch", "AdministrativeHall"]:
		var sprite := courtyard.get_node_or_null("Entities/%s/Sprite2D" % building) as Sprite2D
		_expect(sprite != null and sprite.texture != null, "%s is one drawn building" % building)
	var doors := {
		"Main Hall gate": Vector2(520, 278),
		"Main Hall Quad porch": Vector2(446, 208),
		"Main Hall yard door": Vector2(680, 277),
		"Dormitory door": Vector2(144, 224),
		"Kitchen door": Vector2(185, 224),
		"Dormitory wing door": Vector2(229, 160),
		"Administrative Hall doorway": Vector2(322, 448),
	}
	for door in doors:
		_expect(_point_hits_world(courtyard, doors[door] + Vector2(0, -4)), "%s wall is solid" % door)
		_expect(_hero_can_walk(courtyard, player, doors[door] + Vector2(0, 8)), "%s is reachable from the Quad" % door)
	for spawn in courtyard.SLIME_SPAWNS:
		_expect(not _point_hits_world(courtyard, spawn), "slime spawn %s is clear" % spawn)
	_expect(ground.get_cell_source_id(Vector2i(35, 19)) == 9, "Main Hall square uses Temple paving")
	_expect(not _point_hits_world(courtyard, Vector2(56, 224)), "South Bridge deck is walkable")
	_expect(_point_hits_world(courtyard, Vector2(8, 224)), "South Bridge far edge is blocked")

	_finish()


func _point_hits_world(courtyard: Node2D, point: Vector2) -> bool:
	var space := courtyard.get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return not space.intersect_point(query, 8).is_empty()


## Flood-fills the Quad with the hero's feet to prove a spot connects to the start point.
func _hero_can_walk(courtyard: Node2D, player: CharacterBody2D, target: Vector2) -> bool:
	if _reachable.is_empty():
		var space := courtyard.get_world_2d().direct_space_state
		var feet := RectangleShape2D.new()
		feet.size = Vector2(10, 6)
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = feet
		query.collision_mask = 1
		query.exclude = [player.get_rid()]
		var start := Vector2i(344, 248) / WALK_STEP
		var open: Array[Vector2i] = [start]
		_reachable[start] = true
		while not open.is_empty():
			var cell: Vector2i = open.pop_back()
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := cell + step
				if _reachable.has(next):
					continue
				query.transform = Transform2D(0.0, Vector2(next * WALK_STEP) + Vector2(0, -3))
				if space.intersect_shape(query, 1).is_empty():
					_reachable[next] = true
					open.append(next)
	return _reachable.has(Vector2i((target / WALK_STEP).round()))


func _expect(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		_failures.append(message)
		print("FAIL: ", message)


func _finish() -> void:
	if _failures.is_empty():
		print("All Hemington Quad checks passed.")
		quit(0)
	else:
		print("Failed checks: ", ", ".join(_failures))
		quit(1)
