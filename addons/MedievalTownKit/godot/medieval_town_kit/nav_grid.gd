class_name TownNavGrid
extends RefCounted
## Walkable grid for characters on a Medieval Town Kit map.
## A cell is blocked when any object layer has a tile with a collision polygon in it (buildings, props, walls,
## closed gates); buildings block their whole 2x2 footprint (custom data "footprint"). Floors, pickups, open
## gates, bridges and decals are walkable. Edge walls block the whole cell they stand in: use the physics
## polygons instead if you need movement up to the wall. Call refresh(cell) after you swap a tile.
##
##   var nav := TownNavGrid.new([$Objects], Vector2i(16, 16))
##   var cells := nav.path(from_cell, to_cell)      # Array[Vector2i], empty when unreachable

var astar := AStarGrid2D.new()
var layers: Array
var covered := {}


func _init(object_layers: Array, size: Vector2i) -> void:
	layers = object_layers
	astar.region = Rect2i(Vector2i.ZERO, size)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for l in layers:
		for cell in l.get_used_cells():
			var td: TileData = l.get_cell_tile_data(cell)
			var fp := int(td.get_custom_data("footprint")) if td else 1
			for di in range(fp):
				for dj in range(fp):
					if di > 0 or dj > 0:
						covered[cell + Vector2i(di, dj)] = true
	for i in size.x:
		for j in size.y:
			refresh(Vector2i(i, j))


func refresh(cell: Vector2i) -> void:
	if not astar.is_in_boundsv(cell):
		return
	var solid := covered.has(cell)
	for l in layers:
		var td: TileData = l.get_cell_tile_data(cell)
		if td != null and td.get_collision_polygons_count(0) > 0 and not String(td.get_custom_data("tags")).contains("wall:"):
			solid = true
	astar.set_point_solid(cell, solid)


func is_walkable(cell: Vector2i) -> bool:
	return astar.is_in_boundsv(cell) and not astar.is_point_solid(cell)


func path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if not is_walkable(to) or not astar.is_in_boundsv(from):
		return []
	return astar.get_id_path(from, to)
