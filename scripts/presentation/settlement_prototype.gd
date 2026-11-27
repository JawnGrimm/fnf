extends Node2D

const TILE_HALF_WIDTH := 48.0
const TILE_HALF_HEIGHT := 24.0
const MAP_MIN := 1.0
const MAP_MAX := 19.0
const MOVE_SPEED := 2.8
const FLOOR_SOURCE_ID := 0
const BUILDING_SOURCE_ID := 1
const INN_ATLAS := Vector2i(6, 0)
const GOBLIN_HUT_ATLAS := Vector2i(0, 0)
const PROPS_SOURCE_ID := 3
# Atlas coordinates verified against the sampler TileSet:
# (0, 0) cobble, (1, 0) dirt, (2, 0) grass.
const GRASS_ATLAS := Vector2i(2, 0)
const DIRT_ATLAS := Vector2i(1, 0)

var player_grid := Vector2(10.0, 11.0)
var active_dialogue_balloon: Node
var player_health := 6
var player_max_health := 10
var dummy_grid := Vector2(12.0, 11.0)
var dummy_health := 20
var dummy_max_health := 20
var player_attack_cooldown := 0.0
var dummy_attack_cooldown := 0.0
var combat_message := "F: Attack training dummy"

var npcs: Array[Dictionary] = [
	{
		"name": "Mara Venn",
		"grid": Vector2(10.0, 8.0),
		"character": "innkeeper",
		"facing": "S",
		"dialogue": "res://data/dialogue/mara_venn.dialogue"
	},
	{
		"name": "Old Jory",
		"grid": Vector2(6.0, 10.0),
		"character": "guard",
		"facing": "W",
		"dialogue": "res://data/dialogue/old_jory.dialogue"
	},
	{
		"name": "Sister Ansel",
		"grid": Vector2(13.0, 12.0),
		"character": "farmer",
		"facing": "N",
		"dialogue": "res://data/dialogue/sister_ansel.dialogue"
	}
]

@onready var ground: TileMapLayer = $Ground
@onready var building_layer: TileMapLayer = $Buildings
@onready var props_layer: TileMapLayer = $Props
@onready var player_sprite: AnimatedSprite2D = $PlayerSprite
@onready var camera: Camera2D = $Camera2D
@onready var hint_label: Label = $HUD/Hint
@onready var dialogue_label: Label = $HUD/Dialogue
@onready var inventory_panel: Control = $HUD/InventoryPanel
@onready var combat_label: Label = $HUD/CombatStatus

func _ready() -> void:
	_add_key_binding("move_up", KEY_W)
	_add_key_binding("move_down", KEY_S)
	_add_key_binding("move_left", KEY_A)
	_add_key_binding("move_right", KEY_D)
	_add_key_binding("move_up", KEY_UP)
	_add_key_binding("move_down", KEY_DOWN)
	_add_key_binding("move_left", KEY_LEFT)
	_add_key_binding("move_right", KEY_RIGHT)
	_add_key_binding("interact", KEY_E)
	_add_key_binding("inventory", KEY_I)
	_add_key_binding("attack", KEY_F)
	_build_ground()
	_build_buildings()
	_build_props()
	_build_npc_sprites()
	camera.make_current()
	player_sprite.position = _iso_to_screen(player_grid)
	player_sprite.play("idle_S")
	camera.position = _iso_to_screen(player_grid)
	hint_label.text = "WASD / ARROWS  Move     E  Talk     I  Inventory     ENTER / CLICK  Continue"
	dialogue_label.visible = false
	_refresh_combat_status()
	queue_redraw()


func _build_ground() -> void:
	# Fill the 21x21 test area with the actual sampler grass tile.
	for x in range(0, 21):
		for y in range(0, 21):
			ground.set_cell(Vector2i(x, y), FLOOR_SOURCE_ID, GRASS_ATLAS)

	# Sparse bare-earth patches; these are deliberately placed before the road.
	for x in range(0, 21):
		for y in range(0, 21):
			if (x * 7 + y * 11) % 37 == 0:
				ground.set_cell(Vector2i(x, y), FLOOR_SOURCE_ID, DIRT_ATLAS)

	# A two-cell-wide road follows one isometric grid axis, below the inn.
	# Terrain metadata chooses the cobblestone edge and corner variants.
	var road_cells: Array[Vector2i] = []
	for x in range(0, 21):
		road_cells.append(Vector2i(x, 13))
		road_cells.append(Vector2i(x, 14))
	ground.set_cells_terrain_connect(road_cells, 0, 1, true)

func _build_buildings() -> void:
	# Building atlas source 1: timber house at (6, 0), goblin hut at (0, 0).
	# Both carry the sampler's 2-cell footprint and collision metadata.
	building_layer.set_cell(Vector2i(7, 6), BUILDING_SOURCE_ID, INN_ATLAS)
	building_layer.set_cell(Vector2i(14, 5), BUILDING_SOURCE_ID, GOBLIN_HUT_ATLAS)

func _build_props() -> void:
	# Props atlas source 3. These are the exact piece coordinates in the sampler.
	props_layer.set_cell(Vector2i(5, 10), PROPS_SOURCE_ID, Vector2i(0, 0)) # barrels
	props_layer.set_cell(Vector2i(8, 10), PROPS_SOURCE_ID, Vector2i(13, 0)) # crate
	props_layer.set_cell(Vector2i(4, 12), PROPS_SOURCE_ID, Vector2i(21, 1)) # signpost
	props_layer.set_cell(Vector2i(11, 9), PROPS_SOURCE_ID, Vector2i(16, 1)) # lamp post
	props_layer.set_cell(Vector2i(16, 10), PROPS_SOURCE_ID, Vector2i(22, 1)) # torch post
	props_layer.set_cell(Vector2i(17, 12), PROPS_SOURCE_ID, Vector2i(1, 0)) # barricade
	props_layer.set_cell(Vector2i(11, 6), PROPS_SOURCE_ID, Vector2i(28, 1)) # well
	props_layer.set_cell(Vector2i(18, 4), PROPS_SOURCE_ID, Vector2i(27, 1)) # pine tree


func _build_npc_sprites() -> void:
	# Gridwright 1x frames are 64x64 with a documented feet anchor at (32, 46).
	var asset_root := "res://assets/Gridwright Isometric Fantasy Villagers - Free Sample/PNG/1x"
	for npc in npcs:
		var character: String = str(npc["character"])
		var sprite := AnimatedSprite2D.new()
		sprite.name = str(npc["name"]).replace(" ", "") + "Sprite"
		sprite.centered = true
		sprite.offset = Vector2(0.0, -14.0)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var frames := SpriteFrames.new()
		frames.remove_animation("default")
		for direction in ["s", "sw", "w", "nw", "n", "ne", "e", "se"]:
			var animation_name: String = "idle_" + direction.to_upper()
			frames.add_animation(animation_name)
			frames.set_animation_speed(animation_name, 6.0)
			frames.set_animation_loop(animation_name, true)
			for frame_index in range(1, 5):
				var frame_path := "%s/%s/idle/%s_idle_%s_%02d.png" % [
					asset_root, character, character, direction, frame_index
				]
				var texture := load(frame_path) as Texture2D
				if texture != null:
					frames.add_frame(animation_name, texture)
		sprite.sprite_frames = frames
		sprite.position = _iso_to_screen(npc["grid"])
		sprite.play("idle_" + str(npc["facing"]))
		add_child(sprite)
		npc["sprite"] = sprite

func _add_key_binding(action_name: StringName, key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing_event in InputMap.action_get_events(action_name):
		if existing_event is InputEventKey and existing_event.physical_keycode == key:
			return
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action_name, event)

func _process(delta: float) -> void:
	if not is_instance_valid(active_dialogue_balloon):
		active_dialogue_balloon = null
		if Input.is_action_just_pressed("inventory"):
			inventory_panel.call("toggle_panel")
		if not inventory_panel.visible:
			_update_movement(delta)
			_update_interaction()
	_update_npc_facing()
	if not inventory_panel.visible and not is_instance_valid(active_dialogue_balloon):
		_update_combat(delta)
	var target := _iso_to_screen(player_grid)
	player_sprite.position = target
	camera.position = camera.position.lerp(target, 1.0 - exp(-8.0 * delta))
	queue_redraw()


func _update_combat(delta: float) -> void:
	player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
	dummy_attack_cooldown = maxf(0.0, dummy_attack_cooldown - delta)
	var distance := player_grid.distance_to(dummy_grid)
	if Input.is_action_just_pressed("attack"):
		if dummy_health <= 0:
			combat_message = "Training dummy defeated!"
		elif distance > 1.55:
			combat_message = "Move closer to attack."
		elif player_attack_cooldown <= 0.0:
			_attack_dummy()
	if dummy_health > 0 and distance <= 1.65 and dummy_attack_cooldown <= 0.0:
		_dummy_strikes_player()
	_refresh_combat_status()

func _attack_dummy() -> void:
	player_attack_cooldown = 0.65
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	var damage_range := Vector2i(1, 2)
	if equipment and equipment.has_method("get_weapon_damage_range"):
		damage_range = equipment.get_weapon_damage_range()
	var damage := randi_range(damage_range.x, damage_range.y)
	dummy_health = maxi(0, dummy_health - damage)
	combat_message = "You hit the dummy for %d damage. Dummy: %d/%d" % [damage, dummy_health, dummy_max_health]
	queue_redraw()

func _dummy_strikes_player() -> void:
	dummy_attack_cooldown = 1.8
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	var armor: int = equipment.get_total_armor() if equipment and equipment.has_method("get_total_armor") else 0
	var damage := maxi(0, 2 - armor)
	player_health = maxi(0, player_health - damage)
	combat_message = "Dummy hits for %d (%d armor). Health: %d/%d" % [damage, armor, player_health, player_max_health]
	if player_health <= 0:
		combat_message += " — You are down!"

func _refresh_combat_status() -> void:
	if is_instance_valid(combat_label):
		combat_label.text = "HP %d/%d  •  %s" % [player_health, player_max_health, combat_message]

func _draw() -> void:
	var center := _iso_to_screen(dummy_grid)
	draw_rect(Rect2(center + Vector2(-15, -34), Vector2(30, 34)), Color(0.30, 0.19, 0.12), true)
	draw_circle(center + Vector2(0, -37), 13.0, Color(0.56, 0.38, 0.22))
	draw_rect(Rect2(center + Vector2(-20, -60), Vector2(40, 5)), Color(0.12, 0.08, 0.07), true)
	var ratio := float(dummy_health) / float(dummy_max_health)
	draw_rect(Rect2(center + Vector2(-19, -59), Vector2(38.0 * ratio, 3)), Color(0.72, 0.20, 0.16), true)

func _update_movement(delta: float) -> void:
	var screen_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if screen_input.length_squared() > 0.0:
		# Convert screen-space cardinal input into the two isometric grid axes.
		var grid_direction := Vector2(
			screen_input.x + screen_input.y,
			screen_input.y - screen_input.x
		).normalized()
		var movement := grid_direction * MOVE_SPEED * delta
		var moved := false

		# Resolve each grid axis independently so the player can slide along
		# walls and props instead of getting stuck on a diagonal corner.
		var next_x := Vector2(
			clampf(player_grid.x + movement.x, MAP_MIN, MAP_MAX),
			player_grid.y
		)
		if not _is_blocked(next_x):
			player_grid.x = next_x.x
			moved = true

		var next_y := Vector2(
			player_grid.x,
			clampf(player_grid.y + movement.y, MAP_MIN, MAP_MAX)
		)
		if not _is_blocked(next_y):
			player_grid.y = next_y.y
			moved = true

		if moved:
			_set_player_animation("walk_" + _direction_from_input(screen_input))
		else:
			_set_player_animation("idle_" + facing_direction)
	else:
		_set_player_animation("idle_" + facing_direction)

var facing_direction := "S"

func _direction_from_input(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y) * 2.0:
		return "E" if direction.x > 0.0 else "W"
	if absf(direction.y) > absf(direction.x) * 2.0:
		return "S" if direction.y > 0.0 else "N"
	if direction.y < 0.0:
		return "NE" if direction.x > 0.0 else "NW"
	return "SE" if direction.x > 0.0 else "SW"

func _set_player_animation(animation_name: String) -> void:
	if animation_name.begins_with("walk_"):
		facing_direction = animation_name.trim_prefix("walk_")
	elif animation_name.begins_with("idle_"):
		facing_direction = animation_name.trim_prefix("idle_")
	if player_sprite.animation != StringName(animation_name):
		player_sprite.play(animation_name)

func _is_blocked(grid_position: Vector2) -> bool:
	var inn_footprint := Rect2(Vector2(7.05, 5.9), Vector2(2.9, 2.0))
	var goblin_hut_footprint := Rect2(Vector2(14.05, 4.9), Vector2(2.9, 2.0))
	if inn_footprint.has_point(grid_position) or goblin_hut_footprint.has_point(grid_position):
		return true

	# Props use hand-authored logical-grid collision footprints.
	# Each radius is measured from the prop's TileMap cell center.
	var round_obstacles: Array[Dictionary] = [
		{"grid": Vector2(5.0, 10.0), "radius": 0.48}, # barrels
		{"grid": Vector2(8.0, 10.0), "radius": 0.42}, # crate
		{"grid": Vector2(4.0, 12.0), "radius": 0.32}, # signpost
		{"grid": Vector2(11.0, 9.0), "radius": 0.34}, # lamp post
		{"grid": Vector2(16.0, 10.0), "radius": 0.34}, # torch post
		{"grid": Vector2(11.0, 6.0), "radius": 0.55}, # well
		{"grid": Vector2(18.0, 4.0), "radius": 0.62} # pine tree
	]
	for obstacle in round_obstacles:
		if grid_position.distance_to(obstacle["grid"]) < float(obstacle["radius"]):
			return true

	# Keep a little personal space around residents as well as scenery.
	for npc in npcs:
		if grid_position.distance_to(npc["grid"]) < 0.42:
			return true

	# The barricade is long and low, so give it a wider rectangular footprint.
	var barricade_footprint := Rect2(Vector2(16.45, 11.55), Vector2(1.1, 0.9))
	return barricade_footprint.has_point(grid_position)

func _update_interaction() -> void:
	if Input.is_action_just_pressed("interact"):
		_talk_to_nearest_npc()


func _talk_to_nearest_npc() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 999.0
	for npc in npcs:
		var distance: float = player_grid.distance_to(npc["grid"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc

	if nearest_distance > 1.65:
		return

	var dialogue_path := str(nearest["dialogue"])
	var dialogue_resource := load(dialogue_path) as DialogueResource
	if dialogue_resource == null:
		push_error("Could not load NPC dialogue: " + dialogue_path)
		return

	active_dialogue_balloon = DialogueManager.show_dialogue_balloon_scene("res://scenes/ui/dialogue_balloon.tscn", dialogue_resource, "", [self])


func _iso_to_screen(grid_position: Vector2) -> Vector2:
	return Vector2(
		(grid_position.x - grid_position.y) * TILE_HALF_WIDTH,
		(grid_position.x + grid_position.y) * TILE_HALF_HEIGHT
	)


func _update_npc_facing() -> void:
	for npc in npcs:
		var sprite := npc.get("sprite") as AnimatedSprite2D
		if sprite == null:
			continue
		var grid_delta: Vector2 = player_grid - npc["grid"]
		if grid_delta.length_squared() < 0.0001:
			continue
		var screen_delta := Vector2(
			grid_delta.x - grid_delta.y,
			grid_delta.x + grid_delta.y
		)
		var direction := _direction_from_input(screen_delta)
		var animation_name: String = "idle_" + direction
		if sprite.animation != StringName(animation_name):
			sprite.play(animation_name)


func apply_healing(amount: int) -> int:
	var previous_health := player_health
	player_health = mini(player_max_health, player_health + max(0, amount))
	return player_health - previous_health
