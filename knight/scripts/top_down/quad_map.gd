class_name QuadMap
extends RefCounted

## Builds Hemington's Hero Academy Quad on TileMapLayers.
## The map is a scrollable Canal District corner: Supply Inlet Canal and
## South Bridge on the west, Dormitory, Main Hall, training yard, and
## the weathered Administrative Hall around a lantern-lit central Quad.

const MAP_W := 48
const MAP_H := 30
const TILE := 16

const SRC_FIELD := 0
const SRC_FLOOR := 1
const SRC_NATURE := 2
const SRC_HOUSE := 3
const SRC_ELEMENT := 4
const SRC_WATER := 5
const SRC_ABANDONED := 6
const SRC_RELIEF := 7
const SRC_RELIEF_DETAIL := 8
const SRC_TEMPLE := 9

const TEMPLE_ROOF_FILL := Vector2i(15, 1)
const TEMPLE_ROOF_N := Vector2i(1, 6)
const TEMPLE_ROOF_S := Vector2i(1, 8)
const TEMPLE_ROOF_W := Vector2i(0, 7)
const TEMPLE_ROOF_E := Vector2i(2, 7)
const TEMPLE_ROOF_NW := Vector2i(0, 6)
const TEMPLE_ROOF_NE := Vector2i(2, 6)
const TEMPLE_ROOF_SW := Vector2i(0, 8)
const TEMPLE_ROOF_SE := Vector2i(2, 8)
const TEMPLE_WALL := Vector2i(5, 7)
const TEMPLE_WALL_TOP := Vector2i(5, 6)
const TEMPLE_WALL_BASE := Vector2i(5, 8)
const TEMPLE_WINDOW := Vector2i(9, 9)
const TEMPLE_DOOR := Vector2i(5, 10)
const TEMPLE_DOOR_KITCHEN := Vector2i(6, 10)
const TEMPLE_DOOR_ORNATE := Vector2i(7, 10)
const TEMPLE_ARCH_L := Vector2i(8, 10)
const TEMPLE_ARCH_M := Vector2i(9, 10)
const TEMPLE_ARCH_R := Vector2i(10, 10)
const TEMPLE_ARCH_BL := Vector2i(8, 11)
const TEMPLE_ARCH_BM := Vector2i(9, 11)
const TEMPLE_ARCH_BR := Vector2i(10, 11)
const TEMPLE_COLUMN_TOP := Vector2i(0, 0)
const TEMPLE_COLUMN_MID := Vector2i(0, 1)
const TEMPLE_COLUMN_BASE := Vector2i(0, 2)
const TEMPLE_CRACK_ROOF_L := Vector2i(18, 6)
const TEMPLE_CRACK_ROOF_R := Vector2i(19, 6)
const TEMPLE_CRACK_ROOF_BL := Vector2i(18, 7)
const TEMPLE_CRACK_WALL := Vector2i(15, 5)
const TEMPLE_RUBBLE := Vector2i(12, 11)
const TEMPLE_FLAG_A := Vector2i(5, 1)
const TEMPLE_FLAG_B := Vector2i(6, 1)
const TEMPLE_FLAG_C := Vector2i(7, 1)
const TEMPLE_FLAG_D := Vector2i(6, 2)
const PLAZA_X := 27
const PLAZA_Y := 17
const PLAZA_W := 11
const PLAZA_H := 6

const GRASS_A := Vector2i(3, 3)
const GRASS_B := Vector2i(4, 4)

const PATH_FILL := Vector2i(1, 8)
const PATH_N := Vector2i(1, 7)
const PATH_S := Vector2i(1, 9)
const PATH_W := Vector2i(0, 8)
const PATH_E := Vector2i(2, 8)
const PATH_NW := Vector2i(0, 7)
const PATH_NE := Vector2i(2, 7)
const PATH_SW := Vector2i(0, 9)
const PATH_SE := Vector2i(2, 9)

static var _used_tiles: Dictionary = {}
static var _tileset: TileSet


static func map_pixel_size() -> Vector2:
	return Vector2(MAP_W * TILE, MAP_H * TILE)


static func build(host: Node2D) -> TileSet:
	_used_tiles.clear()
	var tileset := _make_tileset()
	_tileset = tileset
	var ground: TileMapLayer = host.get_node("Ground")
	var decor: TileMapLayer = host.get_node("Decor")
	var props: TileMapLayer = host.get_node("Props")
	ground.tile_set = tileset
	decor.tile_set = tileset
	props.tile_set = tileset
	ground.clear()
	decor.clear()
	props.clear()

	var path_cells := _path_cells()
	_paint_ground(ground, path_cells)
	_paint_canal(ground, props)
	_paint_bridge(ground, props)
	_paint_buildings(props)
	_paint_training_yard(props)
	_paint_trees_and_flowers(props, decor)
	_paint_details(props, decor)
	_stamp_used_tiles(tileset)
	_rebuild_layers(ground, decor, props, tileset)
	_add_world_labels(host)
	_add_lanterns(host)
	return tileset


static func _make_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 1)

	var textures := [
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetField.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetFloor.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetNature.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetHouse.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetElement.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetWater.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetVillageAbandoned.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetRelief.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetReliefDetail.png",
		"res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetTemple.png",
	]
	for index in textures.size():
		var source := TileSetAtlasSource.new()
		source.texture = load(textures[index])
		source.texture_region_size = Vector2i(TILE, TILE)
		tileset.add_source(source, index)
	return tileset


static func _stamp_used_tiles(tileset: TileSet) -> void:
	for key in _used_tiles.keys():
		var source_id: int = key[0]
		var atlas: Vector2i = key[1]
		var collide: bool = _used_tiles[key]
		var source := tileset.get_source(source_id) as TileSetAtlasSource
		if source == null:
			continue
		if not source.has_tile(atlas):
			source.create_tile(atlas)
		if collide:
			var data := source.get_tile_data(atlas, 0)
			if data.get_collision_polygons_count(0) == 0:
				data.add_collision_polygon(0)
			data.set_collision_polygon_points(
				0,
				0,
				PackedVector2Array([
					Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
				])
			)


static func _rebuild_layers(ground: TileMapLayer, decor: TileMapLayer, props: TileMapLayer, tileset: TileSet) -> void:
	# Reassign so collision shapes pick up polygons created after the first paint.
	var ground_cells := _snapshot(ground)
	var decor_cells := _snapshot(decor)
	var props_cells := _snapshot(props)
	ground.tile_set = tileset
	decor.tile_set = tileset
	props.tile_set = tileset
	_restore(ground, ground_cells)
	_restore(decor, decor_cells)
	_restore(props, props_cells)


static func _snapshot(layer: TileMapLayer) -> Array:
	var cells: Array = []
	for cell in layer.get_used_cells():
		cells.append([cell, layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell)])
	return cells


static func _restore(layer: TileMapLayer, cells: Array) -> void:
	layer.clear()
	for entry in cells:
		layer.set_cell(entry[0], entry[1], entry[2])


static func _remember(source_id: int, atlas: Vector2i, collide: bool) -> void:
	var key := [source_id, atlas]
	if _used_tiles.has(key):
		_used_tiles[key] = _used_tiles[key] or collide
	else:
		_used_tiles[key] = collide


static func _paint_cell(layer: TileMapLayer, x: int, y: int, source_id: int, atlas: Vector2i, collide := false) -> void:
	if x < 0 or y < 0 or x >= MAP_W or y >= MAP_H:
		return
	_remember(source_id, atlas, collide)
	_ensure_tile(source_id, atlas, collide)
	layer.set_cell(Vector2i(x, y), source_id, atlas)


static func _ensure_tile(source_id: int, atlas: Vector2i, collide: bool) -> void:
	if _tileset == null:
		return
	var source := _tileset.get_source(source_id) as TileSetAtlasSource
	if source == null:
		return
	if not source.has_tile(atlas):
		source.create_tile(atlas)
	if collide:
		var data := source.get_tile_data(atlas, 0)
		if data.get_collision_polygons_count(0) == 0:
			data.add_collision_polygon(0)
		data.set_collision_polygon_points(
			0,
			0,
			PackedVector2Array([
				Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
			])
		)


static func _paint_ground(ground: TileMapLayer, path_cells: Dictionary) -> void:
	for y in MAP_H:
		for x in MAP_W:
			var grass := GRASS_A if (x + y) % 2 == 0 else GRASS_B
			_paint_cell(ground, x, y, SRC_FIELD, grass)
	for cell in path_cells.keys():
		_paint_cell(ground, cell.x, cell.y, SRC_FLOOR, _path_atlas(cell, path_cells))
	_paint_plaza(ground)


static func _path_cells() -> Dictionary:
	var cells := {}
	# South Bridge approach into the Quad.
	_fill_rect(cells, 5, 13, 24, 3)
	# North-south Quad spine.
	_fill_rect(cells, 20, 6, 3, 20)
	# Path to the Dormitory south door.
	_fill_rect(cells, 9, 14, 12, 2)
	# Approaches that meet the Main Hall stone square.
	_fill_rect(cells, 23, 17, 5, 3)
	_fill_rect(cells, 23, 21, 5, 2)
	# Path to the Administrative Hall.
	_fill_rect(cells, 18, 21, 5, 8)
	# Path into the training yard gate.
	_fill_rect(cells, 23, 23, 16, 2)
	_fill_rect(cells, 36, 22, 3, 4)
	_fill_rect(cells, 42, 20, 3, 4)
	return cells


static func _fill_rect(cells: Dictionary, x: int, y: int, w: int, h: int) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and yy >= 0 and xx < MAP_W and yy < MAP_H:
				cells[Vector2i(xx, yy)] = true


static func _path_atlas(cell: Vector2i, path_cells: Dictionary) -> Vector2i:
	var n := path_cells.has(cell + Vector2i(0, -1))
	var s := path_cells.has(cell + Vector2i(0, 1))
	var w := path_cells.has(cell + Vector2i(-1, 0))
	var e := path_cells.has(cell + Vector2i(1, 0))
	if n and s and w and e:
		return PATH_FILL
	if not n and not w:
		return PATH_NW
	if not n and not e:
		return PATH_NE
	if not s and not w:
		return PATH_SW
	if not s and not e:
		return PATH_SE
	if not n:
		return PATH_N
	if not s:
		return PATH_S
	if not w:
		return PATH_W
	if not e:
		return PATH_E
	return PATH_FILL


static func _paint_canal(ground: TileMapLayer, props: TileMapLayer) -> void:
	for y in MAP_H:
		# West stone embankment.
		_paint_cell(props, 0, y, SRC_RELIEF, Vector2i(4, 1 if y % 2 == 0 else 2), true)
		# Canal water with dirt banks.
		_paint_cell(ground, 1, y, SRC_WATER, Vector2i(0, 1 if y % 2 == 0 else 2), true)
		_paint_cell(ground, 2, y, SRC_WATER, Vector2i(1, 1), true)
		_paint_cell(ground, 3, y, SRC_WATER, Vector2i(2, 1), true)
		_paint_cell(ground, 4, y, SRC_WATER, Vector2i(3, 1 if y % 2 == 0 else 2), true)
		# East stone lip beside the Dormitory walk.
		_paint_cell(props, 5, y, SRC_RELIEF, Vector2i(5, 1 if y % 2 == 0 else 2), true)


static func _paint_bridge(ground: TileMapLayer, props: TileMapLayer) -> void:
	# Wooden South Bridge across the canal.
	for y in range(13, 16):
		_paint_cell(ground, 0, y, SRC_WATER, Vector2i(4, 12 + (y - 13)), false)
		_paint_cell(ground, 1, y, SRC_WATER, Vector2i(5, 12 + (y - 13)), false)
		_paint_cell(ground, 2, y, SRC_WATER, Vector2i(6, 12 + (y - 13)), false)
		_paint_cell(ground, 3, y, SRC_WATER, Vector2i(7, 12 + (y - 13)), false)
		_paint_cell(ground, 4, y, SRC_WATER, Vector2i(8, 12 + (y - 13)), false)
		_paint_cell(ground, 5, y, SRC_WATER, Vector2i(9, 12 + (y - 13)), false)
		# Clear bank props so the bridge deck stays walkable.
		props.erase_cell(Vector2i(0, y))
		props.erase_cell(Vector2i(5, y))
	# Far-west barrier: King's Park and the Weaponsmith stay closed for now.
	_paint_cell(props, 0, 12, SRC_HOUSE, Vector2i(8, 4), true)
	_paint_cell(props, 0, 13, SRC_HOUSE, Vector2i(9, 4), true)
	_paint_cell(props, 0, 14, SRC_HOUSE, Vector2i(10, 4), true)
	_paint_cell(props, 0, 15, SRC_HOUSE, Vector2i(8, 5), true)
	_paint_cell(props, 0, 16, SRC_HOUSE, Vector2i(11, 4), true)
	_paint_cell(props, 1, 12, SRC_ELEMENT, Vector2i(6, 4), true)


static func _paint_plaza(ground: TileMapLayer) -> void:
	# Generous flagstone square in front of the Main Hall, with an ornamental medallion.
	for y in range(PLAZA_Y, PLAZA_Y + PLAZA_H):
		for x in range(PLAZA_X, PLAZA_X + PLAZA_W):
			_paint_cell(ground, x, y, SRC_TEMPLE, _plaza_atlas(x, y))
	var medal_x := PLAZA_X + 4
	var medal_y := PLAZA_Y + 1
	for row in 3:
		for col in 3:
			_paint_cell(ground, medal_x + col, medal_y + row, SRC_TEMPLE, Vector2i(5 + col, 3 + row))


static func _plaza_atlas(x: int, y: int) -> Vector2i:
	var flags := [TEMPLE_FLAG_A, TEMPLE_FLAG_B, TEMPLE_FLAG_C, TEMPLE_FLAG_D]
	return flags[(x + y * 3) % flags.size()]


static func _paint_buildings(props: TileMapLayer) -> void:
	# Long stone Dormitory and Kitchens along the east bank of the canal.
	_stamp_dormitory(props)
	# One continuous L-shaped stone Main Hall.
	_stamp_main_hall(props)
	# Compact weathered stone Administrative Hall with an open missing-door entrance.
	_stamp_admin_hall(props, 18, 23)


static func _stamp_dormitory(props: TileMapLayer) -> void:
	var cells := {}
	_fill_rect(cells, 7, 2, 8, 12)
	_paint_stone_mass(props, cells, 4)
	# East facade faces the Quad, with spaced windows and a side door.
	for y in range(6, 13):
		for x in range(12, 15):
			_paint_wall_cell(props, x, y, y == 6, y == 12)
	for y in [6, 8, 10]:
		_paint_cell(props, 13, y, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, 14, 9, SRC_TEMPLE, TEMPLE_DOOR, true)
	# South facade: dormitory and kitchen entrances.
	for x in range(7, 15):
		_paint_wall_cell(props, x, 12, false, true)
		_paint_wall_cell(props, x, 13, false, true)
	for x in [8, 11, 14]:
		_paint_cell(props, x, 12, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, 9, 13, SRC_TEMPLE, TEMPLE_DOOR, true)
	_paint_cell(props, 12, 13, SRC_TEMPLE, TEMPLE_DOOR_KITCHEN, true)


static func _stamp_main_hall(props: TileMapLayer) -> void:
	var cells := {}
	_fill_rect(cells, 30, 2, 8, 9)
	_fill_rect(cells, 30, 11, 13, 6)
	_paint_stone_mass(props, cells, 4)
	# West facade faces the Quad.
	for y in range(6, 11):
		_paint_wall_cell(props, 30, y, y == 6, false)
		_paint_wall_cell(props, 31, y, y == 6, false)
	for y in [6, 8, 10]:
		_paint_cell(props, 31, y, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, 30, 8, SRC_TEMPLE, TEMPLE_DOOR, true)
	# South facade opens onto the paved square and the training yard.
	for y in range(15, 17):
		for x in range(30, 43):
			_paint_wall_cell(props, x, y, y == 15, y == 16)
	for x in [31, 33, 38, 40, 42]:
		_paint_cell(props, x, 15, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, 34, 15, SRC_TEMPLE, TEMPLE_ARCH_L, true)
	_paint_cell(props, 35, 15, SRC_TEMPLE, TEMPLE_ARCH_M, true)
	_paint_cell(props, 36, 15, SRC_TEMPLE, TEMPLE_ARCH_R, true)
	_paint_cell(props, 34, 16, SRC_TEMPLE, TEMPLE_ARCH_BL, true)
	_paint_cell(props, 35, 16, SRC_TEMPLE, TEMPLE_ARCH_BM, true)
	_paint_cell(props, 36, 16, SRC_TEMPLE, TEMPLE_ARCH_BR, true)
	_paint_cell(props, 41, 16, SRC_TEMPLE, TEMPLE_DOOR_ORNATE, true)
	# East opening toward the walled training yard.
	_paint_cell(props, 42, 15, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, 42, 16, SRC_TEMPLE, TEMPLE_DOOR, true)


static func _paint_stone_mass(props: TileMapLayer, cells: Dictionary, roof_rows: int) -> void:
	var column_top := {}
	for cell in cells.keys():
		if not column_top.has(cell.x) or cell.y < column_top[cell.x]:
			column_top[cell.x] = cell.y
	var roof_cells := {}
	for cell in cells.keys():
		if cell.y < int(column_top[cell.x]) + roof_rows:
			roof_cells[cell] = true
	for cell in cells.keys():
		if roof_cells.has(cell):
			_paint_cell(props, cell.x, cell.y, SRC_TEMPLE, _roof_atlas(cell, roof_cells), true)
		else:
			var top := roof_cells.has(cell + Vector2i(0, -1))
			var base := not cells.has(cell + Vector2i(0, 1))
			_paint_wall_cell(props, cell.x, cell.y, top, base)


static func _paint_wall_cell(props: TileMapLayer, x: int, y: int, top: bool, base: bool) -> void:
	var atlas := TEMPLE_WALL
	if top:
		atlas = TEMPLE_WALL_TOP
	elif base:
		atlas = TEMPLE_WALL_BASE
	_paint_cell(props, x, y, SRC_TEMPLE, atlas, true)


static func _roof_atlas(cell: Vector2i, cells: Dictionary) -> Vector2i:
	var n := cells.has(cell + Vector2i(0, -1))
	var s := cells.has(cell + Vector2i(0, 1))
	var w := cells.has(cell + Vector2i(-1, 0))
	var e := cells.has(cell + Vector2i(1, 0))
	if not n and not w:
		return TEMPLE_ROOF_NW
	if not n and not e:
		return TEMPLE_ROOF_NE
	if not s and not w:
		return TEMPLE_ROOF_SW
	if not s and not e:
		return TEMPLE_ROOF_SE
	if not n:
		return TEMPLE_ROOF_N
	if not s:
		return TEMPLE_ROOF_S
	if not w:
		return TEMPLE_ROOF_W
	if not e:
		return TEMPLE_ROOF_E
	return TEMPLE_ROOF_FILL


static func _stamp_admin_hall(props: TileMapLayer, x: int, y: int) -> void:
	# One compact weathered stone hall with cracked Temple brick and an open missing-door arch.
	var cells := {}
	_fill_rect(cells, x, y, 4, 5)
	_paint_stone_mass(props, cells, 2)
	_paint_cell(props, x + 3, y + 2, SRC_TEMPLE, TEMPLE_CRACK_WALL, true)
	_paint_cell(props, x, y + 3, SRC_TEMPLE, TEMPLE_CRACK_WALL, true)
	_paint_cell(props, x + 1, y + 3, SRC_TEMPLE, TEMPLE_WINDOW, true)
	_paint_cell(props, x + 3, y + 3, SRC_ABANDONED, Vector2i(14, 8), true)
	# Missing front door stays open.
	_paint_cell(props, x + 1, y + 4, SRC_TEMPLE, TEMPLE_DOOR, true)
	_paint_cell(props, x + 2, y + 4, SRC_TEMPLE, TEMPLE_ARCH_BM, true)
	_paint_cell(props, x - 1, y + 5, SRC_TEMPLE, TEMPLE_RUBBLE, true)
	_paint_cell(props, x + 4, y + 4, SRC_TEMPLE, Vector2i(13, 11), true)
	_paint_cell(props, x + 4, y + 2, SRC_ABANDONED, Vector2i(4, 5), true)


static func _paint_training_yard(props: TileMapLayer) -> void:
	# Walled outdoor yard attached to the south-east of the Main Hall.
	for x in range(38, 47):
		_paint_cell(props, x, 18, SRC_HOUSE, Vector2i(9, 4), true)
		_paint_cell(props, x, 28, SRC_HOUSE, Vector2i(9, 4), true)
	for y in range(19, 28):
		_paint_cell(props, 46, y, SRC_HOUSE, Vector2i(11, 4), true)
		if y < 22 or y > 24:
			_paint_cell(props, 38, y, SRC_HOUSE, Vector2i(11, 4), true)
	# Open gateway posts.
	_paint_cell(props, 38, 21, SRC_HOUSE, Vector2i(8, 4), true)
	_paint_cell(props, 38, 25, SRC_HOUSE, Vector2i(8, 5), true)
	# Practice dressing: weapon rack, crates, and a magic brazier.
	_paint_cell(props, 40, 22, SRC_ELEMENT, Vector2i(0, 3), true)
	_paint_cell(props, 41, 22, SRC_ELEMENT, Vector2i(1, 3), true)
	_paint_cell(props, 44, 22, SRC_HOUSE, Vector2i(29, 10), true)
	_paint_cell(props, 44, 26, SRC_ELEMENT, Vector2i(4, 0), true)
	_paint_cell(props, 45, 26, SRC_ELEMENT, Vector2i(0, 0), true)


static func _paint_trees_and_flowers(props: TileMapLayer, decor: TileMapLayer) -> void:
	var tree_spots := [
		Vector2i(16, 2), Vector2i(22, 2), Vector2i(27, 3),
		Vector2i(16, 8), Vector2i(26, 8),
		Vector2i(16, 20), Vector2i(24, 25),
		Vector2i(8, 20), Vector2i(13, 21),
		Vector2i(24, 27), Vector2i(44, 14),
		Vector2i(42, 2), Vector2i(44, 8), Vector2i(44, 16),
		Vector2i(7, 27), Vector2i(14, 27),
	]
	for spot in tree_spots:
		_stamp_tree(props, spot.x, spot.y)

	var flowers := [
		Vector2i(17, 6), Vector2i(24, 6), Vector2i(18, 11), Vector2i(25, 12),
		Vector2i(17, 16), Vector2i(26, 16), Vector2i(19, 20), Vector2i(25, 18),
		Vector2i(12, 19), Vector2i(15, 24), Vector2i(26, 22), Vector2i(44, 20),
	]
	var flower_tiles := [
		Vector2i(0, 11), Vector2i(2, 10), Vector2i(3, 11), Vector2i(4, 10),
		Vector2i(5, 10), Vector2i(7, 10), Vector2i(6, 11), Vector2i(1, 11),
	]
	for index in flowers.size():
		var spot: Vector2i = flowers[index]
		_paint_cell(decor, spot.x, spot.y, SRC_NATURE, flower_tiles[index % flower_tiles.size()])

	# Weeds and moss around the dusty Administrative Hall.
	_paint_cell(decor, 17, 23, SRC_ABANDONED, Vector2i(4, 5))
	_paint_cell(decor, 22, 23, SRC_ABANDONED, Vector2i(5, 5))
	_paint_cell(decor, 17, 28, SRC_ABANDONED, Vector2i(1, 5))
	_paint_cell(decor, 22, 28, SRC_ABANDONED, Vector2i(2, 5))


static func _stamp_tree(props: TileMapLayer, x: int, y: int) -> void:
	_paint_cell(props, x, y, SRC_NATURE, Vector2i(4, 2))
	_paint_cell(props, x + 1, y, SRC_NATURE, Vector2i(5, 2))
	_paint_cell(props, x, y + 1, SRC_NATURE, Vector2i(4, 3))
	_paint_cell(props, x + 1, y + 1, SRC_NATURE, Vector2i(5, 3))
	_paint_cell(props, x, y + 2, SRC_NATURE, Vector2i(4, 4), true)
	_paint_cell(props, x + 1, y + 2, SRC_NATURE, Vector2i(5, 4), true)


static func _paint_details(props: TileMapLayer, _decor: TileMapLayer) -> void:
	# Kitchen crates, barrels, and a chimney beside the Dormitory door.
	_paint_cell(props, 8, 14, SRC_ELEMENT, Vector2i(0, 0), true)
	_paint_cell(props, 13, 14, SRC_ELEMENT, Vector2i(1, 0), true)
	_paint_cell(props, 14, 14, SRC_ELEMENT, Vector2i(4, 0), true)
	_paint_cell(props, 7, 1, SRC_HOUSE, Vector2i(31, 8), true)
	_paint_cell(props, 8, 1, SRC_HOUSE, Vector2i(32, 8), true)
	# Main Hall columns and academy crates beside the paved square.
	_paint_cell(props, 33, 17, SRC_TEMPLE, TEMPLE_COLUMN_TOP, true)
	_paint_cell(props, 33, 18, SRC_TEMPLE, TEMPLE_COLUMN_MID, true)
	_paint_cell(props, 33, 19, SRC_TEMPLE, TEMPLE_COLUMN_BASE, true)
	_paint_cell(props, 37, 17, SRC_TEMPLE, TEMPLE_COLUMN_TOP, true)
	_paint_cell(props, 37, 18, SRC_TEMPLE, TEMPLE_COLUMN_MID, true)
	_paint_cell(props, 37, 19, SRC_TEMPLE, TEMPLE_COLUMN_BASE, true)
	_paint_cell(props, 29, 17, SRC_ELEMENT, Vector2i(8, 0), true)
	_paint_cell(props, 43, 17, SRC_ELEMENT, Vector2i(11, 0), true)
	# Administrative Hall: two barrels and a crate for the missing-door desk nod.
	_paint_cell(props, 18, 28, SRC_ELEMENT, Vector2i(0, 0), true)
	_paint_cell(props, 21, 28, SRC_ELEMENT, Vector2i(1, 0), true)
	_paint_cell(props, 17, 28, SRC_ELEMENT, Vector2i(4, 0), true)
	_paint_cell(props, 22, 27, SRC_HOUSE, Vector2i(29, 10), true)
	# North and south tree-line posts so the Quad reads as a closed campus corner.
	for x in range(6, MAP_W):
		if x % 5 == 0:
			_paint_cell(props, x, 0, SRC_NATURE, Vector2i(6, 4), true)
		if x % 6 == 0:
			_paint_cell(props, x, MAP_H - 1, SRC_HOUSE, Vector2i(9, 10), true)


static func _add_world_labels(host: Node2D) -> void:
	var labels := host.get_node_or_null("WorldLabels")
	if labels == null:
		labels = Node2D.new()
		labels.name = "WorldLabels"
		labels.z_index = 8
		host.add_child(labels)
	for child in labels.get_children():
		child.queue_free()
	_make_label(labels, Vector2(18, 176), "South Bridge\nKing's Park & Weaponsmith")
	_make_label(labels, Vector2(112, 16), "Dormitory & Kitchens")
	_make_label(labels, Vector2(500, 16), "Main Hall")
	_make_label(labels, Vector2(292, 352), "Administrative Hall")
	_make_label(labels, Vector2(620, 276), "Training Yard")


static func _make_label(parent: Node2D, at_position: Vector2, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = at_position
	label.z_index = 8
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82, 1.0))
	label.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1, 1.0))
	label.add_theme_constant_override("outline_size", 4)
	var font := load("res://assets/fonts/PixelOperator8.ttf")
	if font:
		label.add_theme_font_override("font", font)
	parent.add_child(label)


static func _add_lanterns(host: Node2D) -> void:
	var lanterns := host.get_node_or_null("Lanterns")
	if lanterns == null:
		lanterns = Node2D.new()
		lanterns.name = "Lanterns"
		host.add_child(lanterns)
	for child in lanterns.get_children():
		child.queue_free()

	var spots := [
		Vector2(168, 120), Vector2(360, 120), Vector2(456, 168),
		Vector2(200, 232), Vector2(360, 248), Vector2(560, 296),
		Vector2(300, 360), Vector2(640, 360), Vector2(96, 216),
		Vector2(680, 328),
	]
	var light_texture := _make_light_texture()
	for spot in spots:
		var lamp := Node2D.new()
		lamp.position = spot
		var sprite := Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.texture = load("res://assets/ninja_adventure/Backgrounds/Tilesets/TilesetElement.png")
		sprite.region_enabled = true
		sprite.region_rect = Rect2(11 * TILE, 0, TILE, TILE)
		sprite.centered = true
		lamp.add_child(sprite)
		var light := PointLight2D.new()
		light.name = "PointLight2D"
		light.texture = light_texture
		light.color = Color(1.0, 0.78, 0.42, 1.0)
		light.energy = 1.15
		light.texture_scale = 1.6
		light.enabled = false
		light.shadow_enabled = false
		lamp.add_child(light)
		lanterns.add_child(lamp)


static func _make_light_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 128
	texture.height = 128
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	return texture


static func set_lanterns_night(host: Node, is_night: bool) -> void:
	var lanterns := host.get_node_or_null("Lanterns")
	if lanterns == null:
		return
	for lamp in lanterns.get_children():
		var light := lamp.get_node_or_null("PointLight2D") as PointLight2D
		if light:
			light.enabled = is_night
