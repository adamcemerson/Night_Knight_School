extends SceneTree

## Captures Day and Night screenshots of Hemington's Quad.

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/top_down/courtyard.tscn") as PackedScene
	var courtyard := packed.instantiate() as Node2D
	root.add_child(courtyard)
	await process_frame
	await process_frame
	await create_timer(0.5).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_day.png")

	var player := courtyard.get_node("Entities/Buddy") as Node2D
	player.global_position = Vector2(560, 304)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_main_hall_plaza_day.png")

	player.global_position = Vector2(200, 168)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_dormitory_day.png")

	var camera := courtyard.get_camera() as Camera2D
	camera.position_smoothing_enabled = false
	camera.zoom = Vector2(0.4, 0.4)
	camera.limit_left = -1000
	camera.limit_top = -1000
	camera.limit_right = 2000
	camera.limit_bottom = 2000
	camera.position = Vector2(40, 0)
	await process_frame
	await create_timer(0.2).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_overview_day_v2.png")

	camera.zoom = Vector2.ONE
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 768
	camera.limit_bottom = 480
	camera.position = Vector2.ZERO
	player.global_position = Vector2(344, 248)
	await process_frame
	courtyard._toggle_day_night()
	await create_timer(0.9).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_night.png")

	player.global_position = Vector2(560, 304)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_main_hall_plaza_night.png")

	player.global_position = Vector2(680, 400)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_training_yard_night.png")

	player.global_position = Vector2(72, 224)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_south_bridge_night.png")

	player.global_position = Vector2(312, 430)
	await process_frame
	await create_timer(0.35).timeout
	_save_view("/opt/cursor/artifacts/hemington_quad_stone_admin_hall_v2.png")
	quit(0)


func _save_view(path: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png(path)
	print("Wrote ", path)
