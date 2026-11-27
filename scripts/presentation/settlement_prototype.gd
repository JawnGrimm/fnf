extends Node2D

const TILE_HALF_WIDTH := 48.0
const TILE_HALF_HEIGHT := 24.0
const MAP_MIN := 1.0
const MAP_MAX := 19.0
const MOVE_SPEED := 2.8
const FLOOR_SOURCE_ID := 0
const GRASS_ATLAS := Vector2i(1, 0)
const DIRT_ATLAS := Vector2i(0, 0)

var player_grid := Vector2(10.0, 11.0)
var interact_was_down := false
var dialogue_text := ""

var npcs: Array[Dictionary] = [
	{
		"name": "Mara Venn",
		"grid": Vector2(10.0, 8.0),
		"color": Color("#9a6045"),
		"line": "The road east has gone quiet. Too quiet. If you travel, take water and keep to the old stones."
	},
	{
		"name": "Old Jory",
		"grid": Vector2(6.0, 10.0),
		"color": Color("#777b70"),
		"line": "Used to be a proper watch here. Now we take turns with a lantern and a prayer. Welcome to the frontier."
	},
	{
		"name": "Sister Ansel",
		"grid": Vector2(13.0, 12.0),
		"color": Color("#8a829a"),
		"line": "Faith is easier to keep when the nights are short. Out here, we must choose what we carry."
	}
]

var buildings: Array[Dictionary] = [
	{
		"name": "Wayfarer's Rest",
		"grid": Vector2(7.0, 6.0),
		"size": Vector2(3.0, 2.0),
		"height": 112.0
	}
]

@onready var ground: TileMapLayer = $Ground
@onready var camera: Camera2D = $Camera2D
@onready var hint_label: Label = $HUD/Hint
@onready var dialogue_label: Label = $HUD/Dialogue

func _ready() -> void:
	_add_key_binding("move_up", KEY_W)
	_add_key_binding("move_down", KEY_S)
	_add_key_binding("move_left", KEY_A)
	_add_key_binding("move_right", KEY_D)
	_add_key_binding("move_up", KEY_UP)
	_add_key_binding("move_down", KEY_DOWN)
	_add_key_binding("move_left", KEY_LEFT)
	_add_key_binding("move_right", KEY_RIGHT)
	_build_ground()
	camera.make_current()
	camera.position = _iso_to_screen(player_grid)
	hint_label.text = "WASD / ARROWS  Move     E  Talk     ESC  Close dialogue"
	dialogue_label.visible = false
	queue_redraw()

func _build_ground() -> void:
	# The sampler TileSet uses 96x48 isometric cells and a 96x96 floor atlas.
	# Fill the playable area with the sampler's plain grass tile first.
	for x in range(0, 21):
		for y in range(0, 21):
			ground.set_cell(Vector2i(x, y), FLOOR_SOURCE_ID, GRASS_ATLAS)

	# A few deterministic bare-earth patches break up the uniform grass.
	for x in range(0, 21):
		for y in range(0, 21):
			if (x * 7 + y * 11) % 37 == 0:
				ground.set_cell(Vector2i(x, y), FLOOR_SOURCE_ID, DIRT_ATLAS)

	# The road follows the settlement's long isometric axis. The sampler's
	# terrain metadata selects the correct cobble edge/corner atlas variants.
	var road_cells: Array[Vector2i] = []
	for step in range(0, 21):
		for offset in range(-1, 2):
			var cell := Vector2i(step + offset, step - offset)
			if cell.x >= 0 and cell.x <= 20 and cell.y >= 0 and cell.y <= 20:
				road_cells.append(cell)
	ground.set_cells_terrain_connect(road_cells, 0, 1, true)


func _add_key_binding(action_name: StringName, key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action_name, event)

func _process(delta: float) -> void:
	_update_movement(delta)
	_update_interaction()
	var target := _iso_to_screen(player_grid)
	camera.position = camera.position.lerp(target, 1.0 - exp(-8.0 * delta))
	queue_redraw()

func _update_movement(delta: float) -> void:
	var screen_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if screen_input.length_squared() > 0.0:
		# Convert screen-space cardinal input into the two isometric grid axes.
		var grid_direction := Vector2(
			screen_input.x + screen_input.y,
			screen_input.y - screen_input.x
		).normalized()
		var candidate := player_grid + grid_direction * MOVE_SPEED * delta
		candidate.x = clampf(candidate.x, MAP_MIN, MAP_MAX)
		candidate.y = clampf(candidate.y, MAP_MIN, MAP_MAX)
		if not _is_blocked(candidate):
			player_grid = candidate

func _is_blocked(grid_position: Vector2) -> bool:
	var inn_footprint := Rect2(Vector2(7.05, 5.9), Vector2(2.9, 2.0))
	return inn_footprint.has_point(grid_position)

func _update_interaction() -> void:
	var interact_down := Input.is_key_pressed(KEY_E)
	if interact_down and not interact_was_down:
		_talk_to_nearest_npc()
	interact_was_down = interact_down

	if Input.is_key_pressed(KEY_ESCAPE):
		dialogue_label.visible = false

func _talk_to_nearest_npc() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 999.0
	for npc in npcs:
		var distance: float = player_grid.distance_to(npc["grid"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc

	if nearest_distance <= 1.65:
		dialogue_label.text = str(nearest["name"]) + "\n" + str(nearest["line"]) + "\n\n[Esc to close]"
	else:
		dialogue_label.text = "No one is close enough to hear you.\nMove closer to a settlement resident."
	dialogue_label.visible = true

func _iso_to_screen(grid_position: Vector2) -> Vector2:
	return Vector2(
		(grid_position.x - grid_position.y) * TILE_HALF_WIDTH,
		(grid_position.x + grid_position.y) * TILE_HALF_HEIGHT
	)

func _draw() -> void:
	var draw_queue: Array[Dictionary] = []

	for building in buildings:
		var center: Vector2 = building["grid"] + building["size"] * 0.5
		draw_queue.append({
			"sort_y": _iso_to_screen(center).y,
			"kind": "building",
			"data": building
		})

	for npc in npcs:
		draw_queue.append({
			"sort_y": _iso_to_screen(npc["grid"]).y,
			"kind": "npc",
			"data": npc
		})

	draw_queue.append({
		"sort_y": _iso_to_screen(player_grid).y,
		"kind": "player",
		"data": {}
	})

	draw_queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["sort_y"]) < float(b["sort_y"])
	)

	for item in draw_queue:
		match item["kind"]:
			"building":
				_draw_building(item["data"])
			"npc":
				_draw_actor(item["data"]["grid"], item["data"]["color"], false)
			"player":
				_draw_actor(player_grid, Color("#c5a56a"), true)

func _draw_building(building: Dictionary) -> void:
	var origin: Vector2 = building["grid"]
	var size: Vector2 = building["size"]
	var height: float = building["height"]
	var p0 := _iso_to_screen(origin)
	var p1 := _iso_to_screen(origin + Vector2(size.x, 0.0))
	var p2 := _iso_to_screen(origin + size)
	var p3 := _iso_to_screen(origin + Vector2(0.0, size.y))
	var lift := Vector2(0.0, -height)

	# Two visible walls and a pitched roof, anchored to the ground footprint.
	draw_colored_polygon(PackedVector2Array([p0, p3, p3 + lift, p0 + lift]), Color("#65503c"))
	draw_colored_polygon(PackedVector2Array([p1, p2, p2 + lift, p1 + lift]), Color("#806047"))
	draw_colored_polygon(PackedVector2Array([
		p0 + lift, p1 + lift, p2 + lift, p3 + lift
	]), Color("#493b32"))
	draw_colored_polygon(PackedVector2Array([
		p0 + lift + Vector2(0.0, -8.0),
		(p0 + p1) * 0.5 + lift + Vector2(0.0, -30.0),
		p2 + lift + Vector2(0.0, -8.0),
		p3 + lift + Vector2(0.0, -8.0)
	]), Color("#70503a"))

	# Door on the near-facing wall.
	var door_center := (p2 + p3) * 0.5 + Vector2(0.0, -34.0)
	draw_rect(Rect2(door_center - Vector2(8.0, 15.0), Vector2(16.0, 30.0)), Color("#302820"))
	draw_circle(door_center + Vector2(4.0, 0.0), 1.5, Color("#c4a46a"))

func _draw_actor(grid_position: Vector2, body_color: Color, is_player: bool) -> void:
	var foot := _iso_to_screen(grid_position)
	var shadow := PackedVector2Array([
		foot + Vector2(-15.0, 0.0),
		foot + Vector2(-8.0, -5.0),
		foot + Vector2(8.0, -5.0),
		foot + Vector2(15.0, 0.0),
		foot + Vector2(8.0, 5.0),
		foot + Vector2(-8.0, 5.0)
	])
	draw_colored_polygon(shadow, Color(0.12, 0.11, 0.09, 0.55))
	draw_colored_polygon(PackedVector2Array([
		foot + Vector2(-9.0, -7.0),
		foot + Vector2(-7.0, -34.0),
		foot + Vector2(7.0, -34.0),
		foot + Vector2(9.0, -7.0)
	]), body_color)
	draw_circle(foot + Vector2(0.0, -43.0), 8.0, Color("#c49a75"))
	if is_player:
		draw_line(foot + Vector2(-8.0, -23.0), foot + Vector2(9.0, -18.0), Color("#d6c18c"), 3.0)
		draw_circle(foot + Vector2(0.0, -55.0), 2.0, Color("#d8c28e"))
	else:
		draw_line(foot + Vector2(-6.0, -16.0), foot + Vector2(7.0, -12.0), Color("#3b332d"), 2.0)
