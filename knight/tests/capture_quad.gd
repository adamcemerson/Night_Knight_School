extends SceneTree

## Captures Day and Night screenshots of Hemington's Quad.
## Needs a display: godot --path knight --script res://tests/capture_quad.gd -- <output folder>

const VIEWS := {
	"quad": Vector2(344, 248),
	"main_hall": Vector2(520, 300),
	"main_hall_roofs": Vector2(600, 160),
	"dormitory": Vector2(200, 248),
	"admin_hall": Vector2(322, 462),
	"training_yard": Vector2(664, 320),
}


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder: String = args[0] if not args.is_empty() else "user://quad_captures"
	DirAccess.make_dir_recursive_absolute(folder)
	var courtyard := (load("res://scenes/top_down/courtyard.tscn") as PackedScene).instantiate() as Node2D
	root.add_child(courtyard)
	await create_timer(0.5).timeout
	var player := courtyard.get_node("Entities/Buddy") as Node2D
	var camera := courtyard.get_camera() as Camera2D
	camera.position_smoothing_enabled = false
	camera.limit_smoothed = false

	for phase in ["day", "night"]:
		if phase == "night":
			courtyard._toggle_day_night()
			await create_timer(0.9).timeout
		for view in VIEWS:
			player.global_position = VIEWS[view]
			await create_timer(0.15).timeout
			await _save_view("%s/%s_%s.png" % [folder, view, phase])
		await _save_overview(courtyard, camera, "%s/overview_%s.png" % [folder, phase])
	quit(0)


## Shows the whole map without the HUD, then restores the gameplay camera.
func _save_overview(courtyard: Node2D, camera: Camera2D, path: String) -> void:
	var hud := courtyard.get_node("HUD") as CanvasLayer
	var map_size := QuadMap.map_pixel_size()
	var view_size := root.get_visible_rect().size
	hud.visible = false
	camera.top_level = true
	camera.global_position = map_size / 2.0
	camera.zoom = Vector2.ONE * minf(view_size.x / map_size.x, view_size.y / map_size.y)
	camera.limit_enabled = false
	await create_timer(0.15).timeout
	await _save_view(path)
	camera.limit_enabled = true
	camera.zoom = Vector2.ONE
	camera.top_level = false
	camera.position = Vector2.ZERO
	hud.visible = true


func _save_view(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(path)
	print("Wrote ", path)
