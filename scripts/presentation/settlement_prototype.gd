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
var player_character_state: FNFCharacterState
var player_ability_system: AbilitySystemComponent
var combat_message := "F: Attack target • R: Reset dummy"
var combat_encounter: FNFCombatEncounter
var combat_dice_pool: FNFDicePool
var combat_ai_delay := 0.0
var gm_doom_points := 0
var pending_player_roll: Dictionary = {}
var pending_push_result: Dictionary = {}
var pending_push_actor_id := ""
var pending_damage_resolution: Dictionary = {}
var pending_enemy_attack: Dictionary = {}
var push_dialog: AcceptDialog
var push_condition_option: OptionButton
var push_resilient_checkbox: CheckBox
var damage_condition_dialog: AcceptDialog
var damage_condition_option: OptionButton
var combat_tracker_label: Label
var combat_tracker_panel: PanelContainer
var willpower_option: OptionButton
var loot_drops: Array[Dictionary] = []
var settlement_clock := 80.0
const SETTLEMENT_DAY_LENGTH := 240.0
var npc_relationships: Dictionary = {"Mara Venn": 0, "Old Jory": 0, "Sister Ansel": 0}
var npc_relationship_events: Dictionary = {"jory_warning": false, "ansel_offer": false}
var hollowing_clues: Dictionary = {"well": false, "cart": false, "pine": false}
var tracks_quest: Quest = preload("res://data/quests/tracks_beyond_palisade.tres")
var combat_targets: Array[Dictionary] = [
	{"name": "Training Dummy", "kind": "dummy", "grid": Vector2(12.0, 11.0), "hp": 20, "max_hp": 20, "damage": 0, "alive": true},
	{"name": "Frontier Wolf", "kind": "hostile", "grid": Vector2(19.0, 19.0), "hp": 4, "max_hp": 4, "damage": 1, "alive": true, "spawned": false, "aggroed": false, "is_animal": true}
]

var npcs: Array[Dictionary] = [
	{
		"name": "Mara Venn",
		"grid": Vector2(10.0, 8.0),
		"character": "innkeeper",
		"facing": "S",
		"dialogue": "res://data/dialogue/mara_venn.dialogue",
		"schedule": {"morning": Vector2(10.0, 8.0), "day": Vector2(10.0, 8.0), "evening": Vector2(10.0, 8.0), "night": Vector2(9.0, 8.0)}
	},
	{
		"name": "Old Jory",
		"grid": Vector2(6.0, 10.0),
		"character": "guard",
		"facing": "W",
		"dialogue": "res://data/dialogue/old_jory.dialogue",
		"schedule": {"morning": Vector2(5.0, 11.0), "day": Vector2(6.0, 10.0), "evening": Vector2(5.0, 11.0), "night": Vector2(6.0, 8.0)}
	},
	{
		"name": "Sister Ansel",
		"grid": Vector2(13.0, 12.0),
		"character": "farmer",
		"facing": "N",
		"dialogue": "res://data/dialogue/sister_ansel.dialogue",
		"schedule": {"morning": Vector2(14.0, 12.0), "day": Vector2(14.0, 12.0), "evening": Vector2(12.0, 12.0), "night": Vector2(10.0, 8.0)}
	}
]

@onready var ground: TileMapLayer = $Ground
@onready var building_layer: TileMapLayer = $Buildings
@onready var props_layer: TileMapLayer = $Props
@onready var player_sprite: AnimatedSprite2D = $PlayerSprite
var world_sort: Node2D
@onready var camera: Camera2D = $Camera2D
@onready var hint_label: Label = $HUD/Hint
@onready var dialogue_label: Label = $HUD/Dialogue
@onready var inventory_panel: Control = $HUD/InventoryPanel
@onready var combat_label: Label = $HUD/CombatStatus
@onready var vendor_panel: VendorInventory = $HUD/VendorPanel
@onready var mara_vendor: VendorComponent = $MaraVendor
@onready var quest_journal_label: Label = $HUD/QuestJournal

var menu_open := false
var menu_root: Control
var menu_panel: PanelContainer
var pause_page: VBoxContainer
var character_page: VBoxContainer
var character_sheet_label: Label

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
	_add_key_binding("reset_dummy", KEY_R)
	_add_key_binding("combat_end_turn", KEY_SPACE)
	_add_key_binding("combat_push", KEY_P)
	_add_key_binding("combat_block", KEY_B)
	_add_key_binding("combat_confirm", KEY_ENTER)
	_add_key_binding("trade", KEY_T)
	_setup_world_sorting()
	_build_ground()
	_build_buildings()
	_build_props()
	_build_npc_sprites()
	_build_combat_target_sprites()
	_setup_player_ability_system()
	_setup_combatant_states()
	_setup_combat_encounter()
	_build_combat_dialogs()
	camera.make_current()
	player_sprite.position = _iso_to_screen(player_grid)
	player_sprite.play("idle_S")
	camera.position = _iso_to_screen(player_grid)
	hint_label.text = "WASD / ARROWS Move   E Talk / Loot / Investigate   T Trade with Mara   I Inventory   ESC Pause   F Attack   R Reset dummy"
	dialogue_label.visible = false
	_refresh_combat_status()
	QuestSystem.mark_quest_as_available(tracks_quest)
	_restore_campaign_state()
	_refresh_quest_journal()
	_build_menu_ui()
	queue_redraw()


func _exit_tree() -> void:
	if player_character_state != null and not _is_combat_active():
		_save_campaign(false)


func _setup_world_sorting() -> void:
	# Only actors and individual prop tiles participate in Y-sorting.
	# Ground/building layers remain behind the world and are never sorted
	# against the player as whole TileMapLayer nodes.
	world_sort = Node2D.new()
	world_sort.name = "WorldSort"
	world_sort.y_sort_enabled = true
	add_child(world_sort)
	props_layer.reparent(world_sort)
	props_layer.y_sort_enabled = true
	props_layer.show_behind_parent = false
	player_sprite.reparent(world_sort)


func _setup_player_ability_system() -> void:
	player_character_state = FNFCharacterState.new()
	player_character_state.character_name = "Frontier Survivor"
	player_character_state.attributes = {
		"Strength": 3,
		"Agility": 3,
		"Wits": 3,
		"Empathy": 3
	}
	player_character_state.skills["Melee"] = 1
	player_character_state.skills["Mobility"] = 1
	player_character_state.skills["Stamina"] = 1
	player_character_state.skills["Marksmanship"] = 1
	player_character_state.initialize_derived_tracks()
	player_character_state.critical_injury_required.connect(_on_player_critical_injury_required)
	player_character_state.state_changed.connect(_refresh_combat_status)

	var fnf_attributes := FNFAttributeSet.new()
	fnf_attributes.max_health.base_value = float(player_character_state.health_max)
	fnf_attributes.max_resolve.base_value = float(player_character_state.resolve_max)
	fnf_attributes.health.base_value = float(player_character_state.health_current)
	fnf_attributes.resolve.base_value = float(player_character_state.resolve_current)
	fnf_attributes.strength.base_value = float(player_character_state.effective_attribute("Strength"))
	fnf_attributes.agility.base_value = float(player_character_state.effective_attribute("Agility"))
	fnf_attributes.wits.base_value = float(player_character_state.effective_attribute("Wits"))
	fnf_attributes.empathy.base_value = float(player_character_state.effective_attribute("Empathy"))

	player_ability_system = AbilitySystemComponent.new()
	player_ability_system.name = "AbilitySystemComponent"
	player_ability_system.attribute_sets.append(fnf_attributes)
	player_sprite.add_child(player_ability_system)

	var bridge := FNFAbilityBridge.new()
	bridge.name = "FNFAbilityBridge"
	bridge.configure(player_character_state, player_ability_system)
	player_sprite.add_child(bridge)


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


func _build_combat_target_sprites() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) != "hostile" or not bool(target.get("spawned", true)):
			continue
		var actor := _create_canine_sprite(target["grid"])
		world_sort.add_child(actor)
		target["sprite"] = actor
		combat_targets[index] = target

func _spawn_quest_wolf() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) != "hostile":
			continue
		if bool(target.get("spawned", false)):
			return
		target["grid"] = Vector2(19.0, 19.0)
		if _all_hollowing_clues_found():
			target["name"] = "Hollowed Stalker"
			var hostile_state := target.get("state") as FNFCharacterState
			if hostile_state != null:
				hostile_state.character_name = "Hollowed Stalker"
		target["spawned"] = true
		target["aggroed"] = false
		var actor := _create_canine_sprite(target["grid"])
		world_sort.add_child(actor)
		target["sprite"] = actor
		combat_targets[index] = target
		_update_combat_target_sprites()
		queue_redraw()
		return


func _refresh_combat_target_sprites() -> void:
	_update_combat_target_sprites()


func _create_canine_sprite(grid_position: Vector2) -> AnimatedSprite2D:
	var asset_root := "res://Admurin's Freebies/Enemy_Galore_I/Canines/"
	var actor := AnimatedSprite2D.new()
	actor.name = "FrontierCanine"
	actor.centered = true
	actor.position = _iso_to_screen(grid_position)
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor.scale = Vector2(1.35, 1.35)
	actor.sprite_frames = _make_canine_frames(asset_root)
	# Keep the sprite origin at its feet so Y-sorting follows ground contact.
	var first_frame := actor.sprite_frames.get_frame_texture("idle", 0)
	if first_frame != null:
		actor.offset = Vector2(0.0, -first_frame.get_size().y * actor.scale.y * 0.5)
	actor.play("idle")
	actor.animation_finished.connect(_on_canine_animation_finished.bind(actor))
	return actor


func _make_canine_frames(asset_root: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var animations := {
		"idle": "Canine_Black_Idle.png",
		"run": "Canine_Black_Run.png",
		"attack": "Canine_Black_Attack.png",
		"hit": "Canine_Black_Hit.png",
		"death": "Canine_Black_Death.png"
	}
	for animation_name in animations:
		var animation_key: String = str(animation_name)
		frames.add_animation(animation_key)
		frames.set_animation_speed(animation_key, 9.0 if animation_key != "idle" else 5.0)
		frames.set_animation_loop(animation_key, animation_key != "death" and animation_key != "hit" and animation_key != "attack")
		var sheet := load(asset_root + str(animations[animation_key])) as Texture2D
		if sheet == null:
			push_warning("Missing canine animation sheet: " + asset_root + str(animations[animation_key]))
			continue
		# The source sheets use a regular six-column by two-row grid.
		var frame_width := int(float(sheet.get_width()) / 6.0)
		var frame_height := int(float(sheet.get_height()) / 2.0)
		for row in range(2):
			for column in range(6):
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(column * frame_width, row * frame_height, frame_width, frame_height)
				frames.add_frame(animation_key, atlas)
	return frames


func _update_combat_target_sprites() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if not target.has("sprite"):
			continue
		var actor := target["sprite"] as AnimatedSprite2D
		if not is_instance_valid(actor):
			continue
		if not bool(target.get("spawned", true)):
			actor.visible = false
			continue
		actor.position = _iso_to_screen(target["grid"])
		if not bool(target["alive"]):
			actor.visible = actor.animation == &"death" and actor.is_playing()
			continue
		actor.visible = true
		if actor.animation in [&"attack", &"hit"] and actor.is_playing():
			continue
		var desired_animation := "run" if player_grid.distance_to(target["grid"]) > 1.25 else "idle"
		if actor.animation != StringName(desired_animation):
			actor.play(desired_animation)


func _on_canine_animation_finished(actor: AnimatedSprite2D) -> void:
	if not is_instance_valid(actor):
		return
	if actor.animation == &"death":
		actor.visible = false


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
			var direction_key: String = str(direction).to_upper()
			var idle_name := "idle_" + direction_key
			var walk_name := "walk_" + direction_key
			frames.add_animation(idle_name)
			frames.set_animation_speed(idle_name, 6.0)
			frames.set_animation_loop(idle_name, true)
			frames.add_animation(walk_name)
			frames.set_animation_speed(walk_name, 9.0)
			frames.set_animation_loop(walk_name, true)
			for frame_index in range(1, 5):
				var idle_path := "%s/%s/idle/%s_idle_%s_%02d.png" % [
					asset_root, character, character, direction, frame_index
				]
				var idle_texture := load(idle_path) as Texture2D
				if idle_texture != null:
					frames.add_frame(idle_name, idle_texture)
			for frame_index in range(1, 9):
				var walk_path := "%s/%s/walk/%s_walk_%s_%02d.png" % [
					asset_root, character, character, direction, frame_index
				]
				var walk_texture := load(walk_path) as Texture2D
				if walk_texture != null:
					frames.add_frame(walk_name, walk_texture)
		sprite.sprite_frames = frames
		sprite.position = _iso_to_screen(npc["grid"])
		sprite.play("idle_" + str(npc["facing"]))
		world_sort.add_child(sprite)
		npc["sprite"] = sprite
		npc["routine_target"] = npc["grid"]
		npc["is_walking"] = false


func _settlement_phase() -> String:
	var phase_time := fposmod(settlement_clock, SETTLEMENT_DAY_LENGTH)
	if phase_time < 60.0:
		return "morning"
	if phase_time < 150.0:
		return "day"
	if phase_time < 210.0:
		return "evening"
	return "night"


func _update_npc_schedules(delta: float) -> void:
	settlement_clock = fposmod(settlement_clock + delta, SETTLEMENT_DAY_LENGTH)
	var phase := _settlement_phase()
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		var schedule: Dictionary = npc.get("schedule", {})
		var destination: Vector2 = schedule.get(phase, npc["grid"])
		npc["routine_target"] = destination
		var current: Vector2 = npc["grid"]
		var offset: Vector2 = destination - current
		var walking := offset.length() > 0.055
		if walking:
			var step := offset.normalized() * minf(offset.length(), 0.72 * delta)
			var candidate := current + step
			if _npc_can_move_to(candidate, index):
				npc["grid"] = candidate
				npc["is_walking"] = true
				var screen_direction := Vector2(step.x - step.y, step.x + step.y)
				npc["facing"] = _direction_from_input(screen_direction)
				var sprite := npc.get("sprite") as AnimatedSprite2D
				if sprite != null:
					var walk_animation := "walk_" + str(npc["facing"])
					if sprite.sprite_frames.has_animation(walk_animation) and sprite.sprite_frames.get_frame_count(walk_animation) > 0:
						if sprite.animation != StringName(walk_animation):
							sprite.play(walk_animation)
			else:
				npc["is_walking"] = false
		else:
			npc["is_walking"] = false
		var actor := npc.get("sprite") as AnimatedSprite2D
		if actor != null:
			actor.position = _iso_to_screen(npc["grid"])
			if not bool(npc.get("is_walking", false)):
				var idle_animation := "idle_" + str(npc["facing"])
				if actor.animation != StringName(idle_animation):
					actor.play(idle_animation)
		npcs[index] = npc


func _npc_can_move_to(candidate: Vector2, npc_index: int) -> bool:
	if candidate.x < MAP_MIN or candidate.x > MAP_MAX or candidate.y < MAP_MIN or candidate.y > MAP_MAX:
		return false
	if Rect2(Vector2(7.05, 5.9), Vector2(2.9, 2.0)).has_point(candidate):
		return false
	if Rect2(Vector2(14.05, 4.9), Vector2(2.9, 2.0)).has_point(candidate):
		return false
	var obstacles: Array[Dictionary] = [
		{"grid": Vector2(5.0, 10.0), "radius": 0.48},
		{"grid": Vector2(8.0, 10.0), "radius": 0.42},
		{"grid": Vector2(4.0, 12.0), "radius": 0.32},
		{"grid": Vector2(11.0, 9.0), "radius": 0.34},
		{"grid": Vector2(16.0, 10.0), "radius": 0.34},
		{"grid": Vector2(11.0, 6.0), "radius": 0.55},
		{"grid": Vector2(18.0, 4.0), "radius": 0.62}
	]
	for obstacle in obstacles:
		if candidate.distance_to(obstacle["grid"]) < float(obstacle["radius"]):
			return false
	if Rect2(Vector2(16.45, 11.55), Vector2(1.1, 0.9)).has_point(candidate):
		return false
	if candidate.distance_to(player_grid) < 0.58:
		return false
	for other_index in range(npcs.size()):
		if other_index == npc_index:
			continue
		if candidate.distance_to(npcs[other_index]["grid"]) < 0.48:
			return false
	return true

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
	if Input.is_action_just_pressed("ui_cancel") and not is_instance_valid(active_dialogue_balloon):
		if menu_open:
			_close_pause_menu()
		elif not inventory_panel.visible and not vendor_panel.visible:
			_open_pause_menu()
	if menu_open:
		return
	if not is_instance_valid(active_dialogue_balloon):
		active_dialogue_balloon = null
		if Input.is_action_just_pressed("inventory") and not _is_combat_active():
			inventory_panel.call("toggle_panel")
		if Input.is_action_just_pressed("trade") and not vendor_panel.visible and not _is_combat_active():
			_try_open_vendor()
		if not inventory_panel.visible and not vendor_panel.visible:
			if _is_combat_active():
				_update_turn_based_combat(delta)
			elif player_character_state != null and player_character_state.is_broken:
				# Broken characters are out of action; inventory remains available for healing.
				pass
			else:
				_update_movement(delta)
				_update_interaction()
				if Input.is_action_just_pressed("attack"):
					var nearby_target := _find_nearest_target(1.55)
					if nearby_target >= 0:
						_begin_combat_with_target(nearby_target)
				if Input.is_action_just_pressed("reset_dummy"):
					_reset_training_dummy()
				_check_hostility()
	if not _is_combat_active() and not is_instance_valid(active_dialogue_balloon) and not menu_open:
		_update_npc_schedules(delta)
	_update_npc_facing()
	_update_combat_target_sprites()
	var target := _iso_to_screen(player_grid)
	player_sprite.position = target
	camera.position = camera.position.lerp(target, 1.0 - exp(-8.0 * delta))
	queue_redraw()


func _is_combat_active() -> bool:
	return combat_encounter != null and combat_encounter.active


func _setup_combatant_states() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		var state := FNFCharacterState.new()
		state.character_name = str(target["name"])
		if str(target["kind"]) == "hostile":
			state.attributes = {"Strength": 2, "Agility": 2, "Wits": 1, "Empathy": 1}
			state.skills["Melee"] = 1
			state.skills["Mobility"] = 1
		else:
			state.attributes = {"Strength": 1, "Agility": 1, "Wits": 1, "Empathy": 1}
		state.initialize_derived_tracks()
		state.health_max = int(target["max_hp"])
		state.health_current = int(target["hp"])
		target["state"] = state
		combat_targets[index] = target


func _setup_combat_encounter() -> void:
	combat_encounter = FNFCombatEncounter.new()
	combat_dice_pool = FNFDicePool.new()
	combat_encounter.state_changed.connect(_refresh_combat_status)
	combat_encounter.turn_started.connect(_on_combat_turn_started)
	combat_encounter.encounter_ended.connect(_on_combat_encounter_ended)


func _on_player_critical_injury_required(category: String) -> void:
	combat_message = "Critical injury required: %s." % category
	_refresh_combat_status()


func _build_combat_dialogs() -> void:
	combat_tracker_panel = PanelContainer.new()
	combat_tracker_panel.name = "CombatTrackerPanel"
	combat_tracker_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	combat_tracker_panel.offset_left = -410.0
	combat_tracker_panel.offset_right = -18.0
	combat_tracker_panel.offset_top = 72.0
	combat_tracker_panel.offset_bottom = 275.0
	var tracker_style := StyleBoxFlat.new()
	tracker_style.bg_color = Color(0.035, 0.045, 0.055, 0.94)
	tracker_style.border_color = Color(0.72, 0.57, 0.31, 0.95)
	tracker_style.set_border_width_all(2)
	tracker_style.set_corner_radius_all(7)
	tracker_style.content_margin_left = 12.0
	tracker_style.content_margin_right = 12.0
	tracker_style.content_margin_top = 9.0
	tracker_style.content_margin_bottom = 9.0
	combat_tracker_panel.add_theme_stylebox_override("panel", tracker_style)
	combat_tracker_panel.visible = false
	$HUD.add_child(combat_tracker_panel)

	combat_tracker_label = Label.new()
	combat_tracker_label.name = "CombatTracker"
	combat_tracker_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	combat_tracker_label.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76, 1))
	combat_tracker_label.add_theme_font_size_override("font_size", 15)
	combat_tracker_panel.add_child(combat_tracker_label)

	willpower_option = OptionButton.new()
	willpower_option.name = "CombatWillpowerSpend"
	willpower_option.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	willpower_option.offset_left = -220.0
	willpower_option.offset_right = -20.0
	willpower_option.offset_top = 285.0
	willpower_option.offset_bottom = 315.0
	willpower_option.visible = false
	$HUD.add_child(willpower_option)

	push_dialog = AcceptDialog.new()
	push_dialog.title = "Push Consequences"
	push_dialog.dialog_text = "Choose the Condition caused by pushing."
	push_dialog.confirmed.connect(_on_push_dialog_confirmed)
	push_condition_option = OptionButton.new()
	for condition_name in FNFCharacterState.PHYSICAL_CONDITIONS:
		push_condition_option.add_item(condition_name)
	push_dialog.add_child(push_condition_option)
	push_resilient_checkbox = CheckBox.new()
	push_resilient_checkbox.text = "Use Resilient Mind (Colonist)"
	push_resilient_checkbox.visible = player_character_state.origin == "Colonist"
	push_dialog.add_child(push_resilient_checkbox)
	add_child(push_dialog)

	damage_condition_dialog = AcceptDialog.new()
	damage_condition_dialog.title = "Choose Wound"
	damage_condition_dialog.dialog_text = "Choose one physical Condition to apply for each point of damage."
	damage_condition_dialog.confirmed.connect(_on_damage_condition_confirmed)
	damage_condition_option = OptionButton.new()
	for condition_name in FNFCharacterState.PHYSICAL_CONDITIONS:
		damage_condition_option.add_item(condition_name)
	damage_condition_option.select(0)
	damage_condition_dialog.add_child(damage_condition_option)
	add_child(damage_condition_dialog)


func _on_combat_turn_started(combatant_id: String) -> void:
	if combatant_id == "player":
		combat_message = "Your turn — one Slow + one Fast, or two Fast actions."
		# FNFCharacterState is authoritative for Conditions and recovery.
		# Do not tick GodotGAS turn-based effects here until a specific F&F
		# effect is deliberately wired into the combat rules.
	else:
		var entry := combat_encounter.get_combatant(combatant_id)
		combat_message = "%s is acting." % str(entry.get("name", "Enemy"))
		combat_ai_delay = 0.45
	_refresh_combat_status()


func _on_combat_encounter_ended(reason: String) -> void:
	pending_player_roll.clear()
	pending_push_result.clear()
	pending_enemy_attack.clear()
	pending_damage_resolution.clear()
	if is_instance_valid(push_dialog):
		push_dialog.hide()
	if is_instance_valid(damage_condition_dialog):
		damage_condition_dialog.hide()
	combat_message = reason
	if player_character_state != null and player_character_state.is_broken:
		combat_message = "BROKEN — You are out of action. Open Inventory (I) and use a healing draught, or get help from someone with Healing."
		hint_label.text = "BROKEN — I Inventory   ESC Pause"
	if is_instance_valid(combat_tracker_panel):
		combat_tracker_panel.visible = false
	if is_instance_valid(willpower_option):
		willpower_option.visible = false
	if player_character_state == null or not player_character_state.is_broken:
		hint_label.text = "WASD / ARROWS Move   E Talk / Loot   T Trade   I Inventory   F Engage   R Reset dummy   ESC Pause"
	_refresh_combat_status()
	_update_combat_target_sprites()


func _check_hostility() -> void:
	if _is_combat_active():
		return
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) != "hostile" or not bool(target["alive"]) or not bool(target.get("spawned", true)):
			continue
		if not bool(target.get("aggroed", false)) and player_grid.distance_to(target["grid"]) <= 3.0:
			target["aggroed"] = true
			combat_targets[index] = target
		if bool(target.get("aggroed", false)) and player_grid.distance_to(target["grid"]) <= 4.5:
			_begin_combat_with_target(index)
			return


func _begin_combat_with_target(target_index: int) -> void:
	if _is_combat_active() or target_index < 0 or target_index >= combat_targets.size():
		return
	var selected: Dictionary = combat_targets[target_index]
	if not bool(selected["alive"]):
		return
	player_grid = player_grid.round()
	var entries: Array[Dictionary] = [{
		"id": "player",
		"name": player_character_state.character_name,
		"side": "player",
		"is_player": true,
		"state": player_character_state,
		"grid": player_grid
	}]
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if not bool(target["alive"]):
			continue
		var include_target := index == target_index
		if str(target["kind"]) == "hostile":
			var hostile_radius := 8.0 if str(selected["kind"]) == "hostile" else 4.5
			include_target = include_target or player_grid.distance_to(target["grid"]) <= hostile_radius
		if not include_target:
			continue
		entries.append({
			"id": "target_%d" % index,
			"name": str(target["name"]),
			"side": "enemy",
			"is_player": false,
			"state": target["state"],
			"grid": target["grid"],
			"target_index": index,
			"kind": str(target["kind"]),
			"damage": int(target.get("damage", 1))
		})
	if not combat_encounter.start_encounter(entries):
		combat_message = "Could not begin encounter (initiative supports up to ten combatants)."
		_refresh_combat_status()
		return
	combat_tracker_panel.visible = true
	willpower_option.visible = true
	_refresh_combat_status()
	hint_label.text = "Combat: WASD Move   F Attack   B Block   P Push   ENTER Keep / End Turn   SPACE End Turn"
	combat_message = "Hostility! Initiative is set for this encounter."
	_refresh_combat_status()


func _update_turn_based_combat(delta: float) -> void:
	if not _is_combat_active():
		return
	if not pending_push_result.is_empty() or not pending_damage_resolution.is_empty():
		return
	if not pending_enemy_attack.is_empty():
		if Input.is_action_just_pressed("combat_block"):
			_resolve_pending_enemy_attack(true)
		elif Input.is_action_just_pressed("combat_confirm") or Input.is_action_just_pressed("combat_end_turn"):
			_resolve_pending_enemy_attack(false)
		return
	if not pending_player_roll.is_empty():
		if Input.is_action_just_pressed("combat_push"):
			_push_pending_player_roll()
		elif Input.is_action_just_pressed("combat_confirm") or Input.is_action_just_pressed("combat_end_turn"):
			_finalize_pending_player_roll()
		return

	var current_id := combat_encounter.get_current_combatant_id()
	if current_id == "player":
		_handle_player_combat_input()
	else:
		combat_ai_delay = maxf(0.0, combat_ai_delay - delta)
		if combat_ai_delay <= 0.0:
			_perform_enemy_turn(current_id)
	_refresh_combat_status()


func _handle_player_combat_input() -> void:
	if Input.is_action_just_pressed("attack"):
		_start_player_melee_attack()
		return
	if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down") or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		_move_player_in_combat()
		return
	if Input.is_action_just_pressed("combat_end_turn") or Input.is_action_just_pressed("combat_confirm"):
		combat_encounter.finish_turn()


func _move_player_in_combat() -> void:
	if not combat_encounter.can_spend_action("player", FNFCombatEncounter.FAST):
		combat_message = "No Fast Action remaining."
		return
	var screen_direction := Vector2.ZERO
	if Input.is_action_just_pressed("move_left"):
		screen_direction.x -= 1.0
	if Input.is_action_just_pressed("move_right"):
		screen_direction.x += 1.0
	if Input.is_action_just_pressed("move_up"):
		screen_direction.y -= 1.0
	if Input.is_action_just_pressed("move_down"):
		screen_direction.y += 1.0
	var grid_direction := Vector2(
		screen_direction.x + screen_direction.y,
		screen_direction.y - screen_direction.x
	).normalized()
	var step := Vector2(signf(grid_direction.x), signf(grid_direction.y))
	if step == Vector2.ZERO:
		return

	var engaged_enemy := _find_engaged_enemy()
	if not combat_encounter.spend_action("player", FNFCombatEncounter.FAST):
		return

	if not engaged_enemy.is_empty():
		var retreat_result := combat_dice_pool.roll_skill(player_character_state, "Mobility")
		var engaged_entry := combat_encounter.get_combatant(engaged_enemy)
		var engaged_grid: Vector2 = engaged_entry.get("grid", player_grid)
		var retreat_step := Vector2(signf(player_grid.x - engaged_grid.x), signf(player_grid.y - engaged_grid.y))
		if retreat_step == Vector2.ZERO:
			retreat_step = step
		var retreat_grid := (player_grid + retreat_step).round()
		if not _is_blocked(retreat_grid) and not _is_combatant_cell_occupied(retreat_grid, "player"):
			player_grid = retreat_grid
			combat_encounter.set_position("player", player_grid)
			player_sprite.position = _iso_to_screen(player_grid)
			combat_message = "You retreat from Engaged range."
			if int(retreat_result.get("successes", 0)) <= 0:
				_resolve_free_retreat_attack(engaged_enemy)
			else:
				combat_message += " Mobility succeeds; no free attack."
		else:
			combat_message = "The retreat path is blocked; your Fast Action is spent."
	else:
		var next_grid := (player_grid + step).round()
		if not _is_blocked(next_grid) and not _is_combatant_cell_occupied(next_grid, "player"):
			player_grid = next_grid
			combat_encounter.set_position("player", player_grid)
			player_sprite.position = _iso_to_screen(player_grid)
			combat_message = "Moved one zone (Fast Action)."
		else:
			combat_message = "The way is blocked; the movement action is spent."
	_finish_player_turn_if_spent()


func _resolve_free_retreat_attack(attacker_id: String) -> void:
	var attacker_entry := combat_encounter.get_combatant(attacker_id)
	var attacker_state := attacker_entry.get("state") as FNFCharacterState
	if attacker_state == null:
		return
	var attack_result := combat_dice_pool.roll_skill(attacker_state, "Melee")
	var successes := int(attack_result.get("successes", 0))
	if successes <= 0:
		combat_message += " The enemy's free attack misses."
		return
	var incoming_damage := int(attacker_entry.get("damage", 1)) + maxi(0, successes - 1)
	var armor_rating := 0
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	if equipment != null and equipment.has_method("get_total_armor"):
		armor_rating = int(equipment.call("get_total_armor"))
	var armor_result := combat_dice_pool.roll_pool(armor_rating, 0, 0, {"active": false})
	_apply_combat_damage("player", incoming_damage, successes, armor_result, bool(attacker_entry.get("is_animal", false)))
	combat_message += " Failed retreat: the free attack is unblockable and deals %d damage." % maxi(0, incoming_damage - int(armor_result.get("successes", 0)))


func _start_player_melee_attack() -> void:
	if not combat_encounter.can_spend_action("player", FNFCombatEncounter.SLOW):
		combat_message = "No Slow Action remaining."
		return
	var target_id := _find_engaged_enemy()
	if target_id.is_empty():
		combat_message = "No enemy at Engaged range. Move closer first."
		return
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	var gear_bonus := int(equipment.call("get_weapon_bonus")) if equipment != null and equipment.has_method("get_weapon_bonus") else 0
	var wp_spent := willpower_option.get_item_id(willpower_option.selected) if willpower_option.item_count > 0 else 0
	if wp_spent > player_character_state.willpower:
		combat_message = "Not enough Willpower."
		_refresh_combat_status()
		return
	var result := combat_dice_pool.roll_skill(player_character_state, "Melee", {
		"gear_bonus": gear_bonus,
		"willpower_spent": wp_spent
	})
	if not bool(result.get("ok", false)):
		combat_message = str(result.get("error", "Attack roll failed."))
		return
	if not combat_encounter.spend_action("player", FNFCombatEncounter.SLOW):
		return
	willpower_option.select(0)
	pending_player_roll = {"result": result, "target_id": target_id}
	combat_message = "Melee: %d success(es), spent %d WP. Press P to push, or ENTER to keep this roll." % [
		int(result["successes"]), wp_spent
	]
	_refresh_combat_status()


func _find_engaged_enemy() -> String:
	for combatant_id in combat_encounter.initiative_order:
		if combatant_id == "player":
			continue
		var entry := combat_encounter.get_combatant(combatant_id)
		var state := entry.get("state") as FNFCharacterState
		if not bool(entry.get("alive", true)) or (state != null and state.is_broken):
			continue
		if _is_engaged_grid_distance(player_grid, entry.get("grid", player_grid)):
			return combatant_id
	return ""


func _is_engaged_grid_distance(first: Vector2, second: Vector2) -> bool:
	# Isometric screen-cardinal neighbors differ on both logical grid axes.
	# Chebyshev distance therefore represents one adjacent tile correctly.
	var difference := first - second
	return maxf(absf(difference.x), absf(difference.y)) <= 1.0


func _push_pending_player_roll() -> void:
	var previous: Dictionary = pending_player_roll.get("result", {})
	var pushed := combat_dice_pool.push_result(previous)
	if not bool(pushed.get("ok", false)):
		combat_message = str(pushed.get("error", "Could not push this roll."))
		return
	pending_player_roll["result"] = pushed
	_finalize_pending_player_roll()


func _finalize_pending_player_roll() -> void:
	if pending_player_roll.is_empty():
		return
	var result: Dictionary = pending_player_roll["result"]
	var target_id := str(pending_player_roll["target_id"])
	pending_player_roll.clear()
	_resolve_melee_result(target_id, result)
	if bool(result.get("pushed", false)):
		pending_push_result = result
		pending_push_actor_id = "player"
		push_condition_option.clear()
		for condition_name in FNFCharacterState.PHYSICAL_CONDITIONS:
			push_condition_option.add_item(condition_name)
		push_condition_option.select(_least_used_physical_condition_index())
		push_resilient_checkbox.visible = player_character_state.origin == "Colonist"
		push_resilient_checkbox.button_pressed = false
		push_dialog.popup_centered(Vector2i(380, 210))
	else:
		_finish_player_turn_if_spent()


func _resolve_melee_result(target_id: String, result: Dictionary) -> void:
	var successes := int(result.get("successes", 0))
	if successes <= 0:
		combat_message = "Your attack misses."
		return
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	var damage_range: Vector2i = equipment.call("get_weapon_damage_range") if equipment != null and equipment.has_method("get_weapon_damage_range") else Vector2i(1, 1)
	var base_damage := damage_range.y
	var damage := base_damage + maxi(0, successes - 1)
	var target_entry := combat_encounter.get_combatant(target_id)
	var target_state := target_entry.get("state") as FNFCharacterState
	if target_state == null:
		return
	var armor_result := combat_dice_pool.roll_pool(0, 0, 0, {"active": false})
	var target_index := int(target_entry.get("target_index", -1))
	if target_index >= 0:
		var target: Dictionary = combat_targets[target_index]
		var armor_rating := int(target.get("armor", 0))
		if armor_rating > 0:
			armor_result = combat_dice_pool.roll_pool(armor_rating, 0, 0, {"active": false})
	_apply_combat_damage(target_id, damage, successes, armor_result)
	combat_message = "Hit %s for %d base damage (%d success(es))." % [str(target_entry.get("name", "target")), damage, successes]


func _apply_combat_damage(target_id: String, incoming_damage: int, attack_successes: int, armor_result: Dictionary, source_is_animal: bool = false) -> void:
	var entry := combat_encounter.get_combatant(target_id)
	var state := entry.get("state") as FNFCharacterState
	if state == null:
		return
	var armor_successes := int(armor_result.get("successes", 0))
	var penetrating_damage := maxi(0, incoming_damage - armor_successes)
	var critical_required := attack_successes >= 2
	if target_id == "player":
		if penetrating_damage > 0:
			state.apply_health_damage(penetrating_damage, true)
			var equipment: EquipmentModel = InventorySystem.get_equipment()
			if equipment != null and equipment.has_method("degrade_armor"):
				equipment.call("degrade_armor", _count_ones(armor_result.get("final_dice", {}).get("attribute", [])), false, source_is_animal)
		pending_damage_resolution = {
			"target_id": target_id,
			"condition_count": penetrating_damage,
			"attack_successes": attack_successes,
			"critical_required": critical_required
		}
		if penetrating_damage > 0:
			damage_condition_option.select(_least_used_physical_condition_index())
			damage_condition_dialog.dialog_text = "Choose a physical Condition to apply %d time(s). Each physical Condition penalizes Strength/Agility rolls." % penetrating_damage
			damage_condition_dialog.popup_centered(Vector2i(360, 180))
		else:
			_complete_player_damage_conditions(FNFCharacterState.PHYSICAL_CONDITIONS[0])
	else:
		if penetrating_damage > 0:
			state.apply_health_damage(penetrating_damage, true)
			for _point in range(penetrating_damage):
				state.add_condition("physical", "Wounded", true)
		if state.health_current <= 0 or state.get_active_condition_count("physical") > 3 or critical_required:
			state.critical_injury_required.emit("physical")
			combat_message = "%s suffers a critical injury!" % str(entry.get("name", "Target"))
		_sync_combat_target_state(target_id)


func _count_ones(dice: Array) -> int:
	var count := 0
	for die in dice:
		if int(die) == 1:
			count += 1
	return count


func _on_damage_condition_confirmed() -> void:
	if pending_damage_resolution.is_empty():
		return
	_complete_player_damage_conditions(damage_condition_option.get_item_text(damage_condition_option.selected))


func _least_used_physical_condition_index() -> int:
	var conditions := FNFCharacterState.PHYSICAL_CONDITIONS
	var least_used_index := 0
	var least_used_count := 2147483647
	for index in range(conditions.size()):
		var count := int(player_character_state.physical_conditions.get(conditions[index], 0))
		if count < least_used_count:
			least_used_count = count
			least_used_index = index
	return least_used_index


func _complete_player_damage_conditions(condition_name: String) -> void:
	if pending_damage_resolution.is_empty():
		return
	var count := int(pending_damage_resolution.get("condition_count", 0))
	for _point in range(count):
		player_character_state.add_condition("physical", condition_name, true)
		# A fourth physical Condition breaks the character. Do not keep
		# stacking consequences or allow another initiative turn afterward.
		if player_character_state.is_broken:
			break
	var critical_required := bool(pending_damage_resolution.get("critical_required", false))
	if player_character_state.health_current <= 0 or player_character_state.get_active_condition_count("physical") > 3 or critical_required:
		player_character_state.critical_injury_required.emit("physical")
	pending_damage_resolution.clear()
	if _is_combat_active():
		combat_encounter.set_alive("player", not player_character_state.is_broken)
		if _is_combat_active() and combat_encounter.get_current_combatant_id() != "player":
			combat_encounter.finish_turn()
		else:
			_finish_player_turn_if_spent()
	_refresh_combat_status()


func _on_push_dialog_confirmed() -> void:
	if pending_push_result.is_empty() or pending_push_actor_id != "player":
		return
	var condition_name := push_condition_option.get_item_text(push_condition_option.selected)
	var use_resilient_mind := push_resilient_checkbox.button_pressed
	var applied := combat_dice_pool.apply_push_consequences(player_character_state, pending_push_result, condition_name, use_resilient_mind)
	if bool(applied.get("ok", false)):
		gm_doom_points += int(applied.get("doom_points_generated", 0))
		var equipment: EquipmentModel = InventorySystem.get_equipment()
		if equipment != null and equipment.has_method("degrade_weapon_bonus"):
			equipment.call("degrade_weapon_bonus", int(applied.get("gear_bonus_loss", 0)))
		combat_message = "Push costs: %d Health/Resolve, %d trauma, %d WP gained. Doom +%d." % [
			int(applied.get("track_damage", 0)),
			int(applied.get("attribute_trauma", 0)),
			int(applied.get("willpower_gained", 0)),
			int(applied.get("doom_points_generated", 0))
		]
	pending_push_result.clear()
	pending_push_actor_id = ""
	if _is_combat_active():
		combat_encounter.set_alive("player", not player_character_state.is_broken)
	_finish_player_turn_if_spent()
	_refresh_combat_status()


func _finish_player_turn_if_spent() -> void:
	if not _is_combat_active() or combat_encounter.get_current_combatant_id() != "player":
		return
	if int(combat_encounter.get_remaining_actions("player").get("total", 0)) <= 0:
		combat_encounter.finish_turn()


func _perform_enemy_turn(combatant_id: String) -> void:
	if not _is_combat_active() or combat_encounter.get_current_combatant_id() != combatant_id:
		return
	var entry := combat_encounter.get_combatant(combatant_id)
	if str(entry.get("kind", "")) == "dummy":
		combat_encounter.finish_turn()
		return
	var enemy_grid: Vector2 = entry.get("grid", Vector2.ZERO)
	for _action_index in range(2):
		if _is_engaged_grid_distance(enemy_grid, player_grid):
			if combat_encounter.can_spend_action(combatant_id, FNFCombatEncounter.SLOW):
				combat_encounter.spend_action(combatant_id, FNFCombatEncounter.SLOW)
				pending_enemy_attack = {"attacker_id": combatant_id, "defender_id": "player"}
				combat_message = "%s attacks! Press B to block or ENTER to take the hit." % str(entry.get("name", "Enemy"))
				if not combat_encounter.can_spend_action("player", FNFCombatEncounter.FAST, true):
					_resolve_pending_enemy_attack(false)
				return
			break
		if not combat_encounter.can_spend_action(combatant_id, FNFCombatEncounter.FAST):
			break
		if not combat_encounter.spend_action(combatant_id, FNFCombatEncounter.FAST):
			break
		var step := _grid_step_toward(enemy_grid, player_grid)
		var next_grid := (enemy_grid + step).round()
		if next_grid.distance_to(player_grid) < 0.25:
			var difference := player_grid - enemy_grid
			step = Vector2(signf(difference.x), 0.0) if absf(difference.x) >= absf(difference.y) else Vector2(0.0, signf(difference.y))
			next_grid = (enemy_grid + step).round()
		if not _is_blocked(next_grid) and not _is_combatant_cell_occupied(next_grid, combatant_id):
			enemy_grid = next_grid
			entry["grid"] = enemy_grid
			combat_encounter.set_position(combatant_id, enemy_grid)
			var target_index := int(entry.get("target_index", -1))
			if target_index >= 0:
				var target: Dictionary = combat_targets[target_index]
				target["grid"] = enemy_grid
				combat_targets[target_index] = target
	_refresh_combat_target_sprites()
	combat_encounter.finish_turn()


func _is_combatant_cell_occupied(grid_position: Vector2, ignored_combatant_id: String) -> bool:
	if not _is_combat_active():
		return false
	for combatant_id in combat_encounter.initiative_order:
		if combatant_id == ignored_combatant_id:
			continue
		var entry := combat_encounter.get_combatant(combatant_id)
		var state := entry.get("state") as FNFCharacterState
		if not bool(entry.get("alive", true)) or (state != null and state.is_broken):
			continue
		var occupied_grid: Vector2 = entry.get("grid", grid_position)
		if grid_position == occupied_grid:
			return true
	return false


func _grid_step_toward(from_grid: Vector2, to_grid: Vector2) -> Vector2:
	var difference := to_grid - from_grid
	return Vector2(signf(difference.x), signf(difference.y))


func _resolve_pending_enemy_attack(try_block: bool) -> void:
	if pending_enemy_attack.is_empty():
		return
	var attacker_id := str(pending_enemy_attack["attacker_id"])
	var attacker_entry := combat_encounter.get_combatant(attacker_id)
	var attacker_state := attacker_entry.get("state") as FNFCharacterState
	var block_successes := 0
	if try_block:
		var equipment: EquipmentModel = InventorySystem.get_equipment()
		var equipped_weapon: Item = equipment.get_item_at(ItemBase.SlotType.WEAPON) if equipment != null else null
		var equipped_shield: Item = equipment.get_item_at(ItemBase.SlotType.SHIELD) if equipment != null else null
		var has_sturdy_weapon := (equipped_weapon != null and not equipped_weapon.is_broken) or (equipped_shield != null and not equipped_shield.is_broken)
		if not has_sturdy_weapon:
			combat_message = "You need a sturdy weapon or tool to block an animal's attack."
			return
		if not combat_encounter.spend_action("player", FNFCombatEncounter.FAST, true):
			combat_message = "No Fast Action remains to block."
			return
		var block_gear_bonus := int(equipment.call("get_weapon_bonus")) if equipment != null and equipment.has_method("get_weapon_bonus") else 0
		if equipment != null and equipment.has_method("get_block_armor_bonus"):
			block_gear_bonus += int(equipment.call("get_block_armor_bonus"))
		var block_result := combat_dice_pool.roll_skill(player_character_state, "Melee", {"gear_bonus": block_gear_bonus})
		block_successes = int(block_result.get("successes", 0))
	var attack_result := combat_dice_pool.roll_skill(attacker_state, "Melee")
	var attack_successes := maxi(0, int(attack_result.get("successes", 0)) - block_successes)
	if attack_successes > 0:
		var incoming_damage := int(attacker_entry.get("damage", 2)) + maxi(0, attack_successes - 1)
		var armor_rating := 0
		var equipment: EquipmentModel = InventorySystem.get_equipment()
		if equipment != null and equipment.has_method("get_total_armor"):
			armor_rating = int(equipment.call("get_total_armor"))
		var armor_result := combat_dice_pool.roll_pool(armor_rating, 0, 0, {"active": false})
		_apply_combat_damage("player", incoming_damage, attack_successes, armor_result, bool(attacker_entry.get("is_animal", false)))
		combat_message = "%s hits for %d damage after blocking." % [str(attacker_entry.get("name", "Enemy")), maxi(0, incoming_damage - int(armor_result.get("successes", 0)))]
	else:
		combat_message = "You block %s's attack." % str(attacker_entry.get("name", "Enemy"))
	pending_enemy_attack.clear()
	if pending_damage_resolution.is_empty() and _is_combat_active() and combat_encounter.get_current_combatant_id() == attacker_id:
		combat_encounter.finish_turn()


func _sync_combat_target_state(combatant_id: String) -> void:
	var entry := combat_encounter.get_combatant(combatant_id)
	var target_index := int(entry.get("target_index", -1))
	if target_index < 0:
		return
	var target: Dictionary = combat_targets[target_index]
	var state := entry.get("state") as FNFCharacterState
	target["hp"] = state.health_current
	target["alive"] = state.health_current > 0
	combat_targets[target_index] = target
	if not bool(target["alive"]):
		var actor := target.get("sprite") as AnimatedSprite2D
		if actor != null:
			actor.play("death")
		if str(target["kind"]) == "hostile":
			_spawn_wolf_loot(target["grid"])
			if QuestSystem.is_quest_active(tracks_quest) and int(tracks_quest.get("stage")) == 1:
				tracks_quest.call("advance_to", 2)
				_refresh_quest_journal()
	combat_encounter.set_alive(combatant_id, bool(target["alive"]))


func _refresh_combat_status() -> void:
	var status := "HP %d/%d  RES %d/%d  •  %s" % [
		player_character_state.health_current,
		player_character_state.health_max,
		player_character_state.resolve_current,
		player_character_state.resolve_max,
		combat_message
	]
	if is_instance_valid(willpower_option):
		willpower_option.clear()
		var max_wp_spend := mini(3, player_character_state.willpower)
		for wp in range(max_wp_spend + 1):
			willpower_option.add_item("Spend %d WP" % wp, wp)
		willpower_option.select(0)
	if _is_combat_active():
		var current := combat_encounter.get_current_combatant()
		var player_actions := combat_encounter.get_remaining_actions("player")
		var current_actions := combat_encounter.get_remaining_actions(combat_encounter.get_current_combatant_id())
		var player_turn_text := "YOUR ACTIONS %d left (Slow %s / Fast %s)" % [
			int(player_actions.get("total", 0)),
			"ready" if bool(player_actions.get("slow", false)) else "spent",
			"ready" if bool(player_actions.get("fast", false)) else "spent"
		]
		if combat_encounter.get_current_combatant_id() != "player":
			player_turn_text = "ENEMY TURN • Your actions refresh on your turn"
		status = "ROUND %d  •  %s  •  %s  •  %s" % [
			combat_encounter.round_number,
			str(current.get("name", "Combat")),
			"Actions %d left" % int(current_actions.get("total", 0)),
			player_turn_text + "  •  " + status
		]
		if is_instance_valid(combat_tracker_panel):
			combat_tracker_panel.visible = true
			var tracker_text := "INITIATIVE\n"
			for row in combat_encounter.get_order_snapshot():
				var marker := "▶ " if bool(row["is_current"]) else "  "
				var slow_state := "ready" if bool(row["slow_available"]) else "used"
				var fast_state := "ready" if bool(row["fast_available"]) else "spent"
				tracker_text += "%s#%d %s — %d actions; Slow %s; Fast %s (%d used)\n" % [
					marker,
					int(row["initiative"]),
					str(row["name"]),
					int(row["actions_remaining"]),
					slow_state,
					fast_state,
					int(row["fast_spent"])
				]
			combat_tracker_label.text = tracker_text
	else:
		if is_instance_valid(combat_tracker_panel):
			combat_tracker_panel.visible = false
	status += "  •  DOOM %d" % gm_doom_points
	if is_instance_valid(combat_label):
		combat_label.text = status


func _reset_training_dummy() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) == "dummy":
			target["hp"] = target["max_hp"]
			target["alive"] = true
			var state := target.get("state") as FNFCharacterState
			if state != null:
				state.health_current = state.health_max
				state.physical_conditions = {"Exhausted": 0, "Battered": 0, "Wounded": 0}
				state.is_broken = false
				state.break_reason = ""
			combat_targets[index] = target
			combat_message = "Training dummy reset."
			_refresh_combat_status()
			queue_redraw()
			return


func _spawn_wolf_loot(grid_position: Vector2) -> void:
	# A defeated frontier wolf leaves a small coin pouch for the player.
	loot_drops.append({
		"grid": grid_position,
		"item_id": "gold_coin",
		"quantity": randi_range(3, 5),
		"label": "Wolf's coin pouch"
	})
	combat_message += " Loot dropped — press E nearby."
	queue_redraw()

func _try_pick_up_nearby_loot() -> bool:
	var nearest_index := -1
	var nearest_distance := 1.45
	for index in range(loot_drops.size()):
		var candidate_drop: Dictionary = loot_drops[index]
		var distance: float = player_grid.distance_to(candidate_drop["grid"])
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_index = index
	if nearest_index < 0:
		return false

	var selected_drop: Dictionary = loot_drops[nearest_index]
	var player_inventory: InventoryModel = InventorySystem.get_player_inventory()
	if player_inventory == null:
		combat_message = "Your pack is unavailable."
		return true
	var item_id := str(selected_drop["item_id"])
	var quantity := int(selected_drop["quantity"])
	if not player_inventory.can_create_item_by_id(item_id, quantity):
		combat_message = "Pack is full — make room to collect the loot."
		return true
	if player_inventory.create_item_by_id(item_id, quantity):
		combat_message = "Collected %d gold from the wolf." % quantity
		loot_drops.remove_at(nearest_index)
	else:
		combat_message = "Could not collect the loot."
	queue_redraw()
	return true

func _find_nearest_target(max_distance: float) -> int:
	var best_index := -1
	var best_distance := max_distance
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if not bool(target["alive"]) or (str(target["kind"]) == "hostile" and not bool(target.get("spawned", true))):
			continue
		var distance: float = player_grid.distance_to(target["grid"])
		if distance <= best_distance:
			best_distance = distance
			best_index = index
	return best_index

func _draw() -> void:
	if QuestSystem.is_quest_active(tracks_quest):
		var quest_stage := int(tracks_quest.get("stage"))
		if quest_stage == 0 or quest_stage == 1:
			var cart_center := _iso_to_screen(Vector2(17.0, 15.0))
			draw_rect(Rect2(cart_center + Vector2(-17, -22), Vector2(34, 18)), Color(0.35, 0.22, 0.12), true)
			draw_line(cart_center + Vector2(-20, -2), cart_center + Vector2(20, -2), Color(0.16, 0.12, 0.09), 3.0)
		if quest_stage == 2:
			var crate_center := _iso_to_screen(Vector2(18.0, 15.0))
			draw_rect(Rect2(crate_center + Vector2(-13, -23), Vector2(26, 22)), Color(0.48, 0.30, 0.15), true)
			draw_line(crate_center + Vector2(0, -23), crate_center + Vector2(0, -1), Color(0.78, 0.61, 0.35), 2.0)
	if QuestSystem.is_quest_active(tracks_quest):
		for clue_id in hollowing_clues:
			if bool(hollowing_clues[clue_id]):
				continue
			var clue_grid: Vector2 = _hollowing_clue_position(str(clue_id))
			var clue_screen := _iso_to_screen(clue_grid) + Vector2(0, -18)
			draw_circle(clue_screen, 7.0, Color(0.12, 0.10, 0.08, 0.85))
			draw_circle(clue_screen, 3.5, Color(0.82, 0.68, 0.38, 0.95))
	for drop in loot_drops:
		var loot_center := _iso_to_screen(drop["grid"]) + Vector2(0, -5)
		# Simple bright coin pouch marker; inventory uses the actual coin icon.
		draw_circle(loot_center, 9.0, Color(0.88, 0.67, 0.20))
		draw_circle(loot_center, 5.0, Color(0.55, 0.36, 0.10))
		draw_circle(loot_center, 2.5, Color(0.96, 0.83, 0.43))
	for target in combat_targets:
		if str(target["kind"]) == "hostile" and not bool(target.get("spawned", true)):
			continue
		var center := _iso_to_screen(target["grid"])
		var hp_ratio := float(target["hp"]) / float(target["max_hp"])
		if str(target["kind"]) == "dummy":
			draw_rect(Rect2(center + Vector2(-15, -34), Vector2(30, 34)), Color(0.30, 0.19, 0.12), true)
			draw_circle(center + Vector2(0, -37), 13.0, Color(0.56, 0.38, 0.22))
		else:
			# Animated canine actor is drawn by its AnimatedSprite2D child.
			pass
		if bool(target["alive"]):
			draw_rect(Rect2(center + Vector2(-20, -60), Vector2(40, 5)), Color(0.12, 0.08, 0.07), true)
			draw_rect(Rect2(center + Vector2(-19, -59), Vector2(38.0 * hp_ratio, 3)), Color(0.72, 0.20, 0.16), true)
		else:
			draw_line(center + Vector2(-16, -6), center + Vector2(16, -22), Color(0.16, 0.13, 0.12), 4.0)
			draw_line(center + Vector2(-16, -22), center + Vector2(16, -6), Color(0.16, 0.13, 0.12), 4.0)

func _draw_ellipse_shape(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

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
		if _try_interact_hollowing_clue():
			return
		if _try_interact_quest_site():
			return
		if _try_pick_up_nearby_loot():
			return
		_talk_to_nearest_npc()


func _try_open_vendor() -> void:
	var nearest_distance := 999.0
	for npc in npcs:
		if str(npc["name"]) == "Mara Venn":
			nearest_distance = player_grid.distance_to(npc["grid"])
			break
	if nearest_distance > 1.65:
		combat_message = "Get closer to Mara Venn to trade."
		return
	vendor_panel.set_vendor(mara_vendor)
	vendor_panel.visible = true
	if not inventory_panel.visible:
		inventory_panel.toggle_panel()
	combat_message = "Trading with Mara Venn."
	_refresh_combat_status()


func _try_interact_quest_site() -> bool:
	if not QuestSystem.is_quest_active(tracks_quest):
		return false
	var stage := int(tracks_quest.get("stage"))
	if stage == 0 and player_grid.distance_to(Vector2(17.0, 15.0)) <= 1.55:
		hollowing_clues["cart"] = true
		tracks_quest.call("advance_to", 1)
		_spawn_quest_wolf()
		if _all_hollowing_clues_found():
			combat_message = "The signs fit together: the well, the trees, and the cart. This was no ordinary animal. A shape moves between the trunks, watching you."
		else:
			combat_message = "You find torn harness straps and deep claw marks. Something large dragged the travelers off the road. A growl answers from the eastern tree line."
		_refresh_quest_journal()
		_refresh_combat_status()
		return true
	if stage == 2 and player_grid.distance_to(Vector2(18.0, 15.0)) <= 1.55:
		tracks_quest.call("advance_to", 3)
		combat_message = "You recover the missing supply crate. Return it to Mara Venn."
		_refresh_quest_journal()
		_refresh_combat_status()
		return true
	return false


func _hollowing_clue_position(clue_id: String) -> Vector2:
	match clue_id:
		"well":
			return Vector2(11.0, 6.0)
		"pine":
			return Vector2(18.0, 4.0)
		"cart":
			return Vector2(17.0, 15.0)
	return Vector2.ZERO


func _all_hollowing_clues_found() -> bool:
	return bool(hollowing_clues["well"]) and bool(hollowing_clues["cart"]) and bool(hollowing_clues["pine"])


func _try_interact_hollowing_clue() -> bool:
	if not QuestSystem.is_quest_active(tracks_quest):
		return false
	for clue_id in ["well", "pine"]:
		if bool(hollowing_clues[clue_id]):
			continue
		if player_grid.distance_to(_hollowing_clue_position(clue_id)) > 1.55:
			continue
		hollowing_clues[clue_id] = true
		if clue_id == "well":
			combat_message = "The well water is unnaturally cold. A thin grey film clings to the stones, and the bucket smells faintly of wet earth. Someone has been drawing water after the well was sealed."
		else:
			combat_message = "The pine's lower branches are bent inward. Beneath them, footprints circle the trunk but do not lead away. Whatever stood here did not arrive on two ordinary feet."
		_refresh_quest_journal()
		_refresh_combat_status()
		queue_redraw()
		return true
	return false


func can_accept_tracks_quest() -> bool:
	return QuestSystem.is_quest_available(tracks_quest) and not QuestSystem.is_quest_active(tracks_quest) and not QuestSystem.is_quest_completed(tracks_quest)


func start_tracks_quest() -> void:
	if can_accept_tracks_quest():
		QuestSystem.start_quest(tracks_quest)
		combat_message = "Quest started: The Tracks Beyond the Palisade."
		_refresh_quest_journal()


func can_turn_in_tracks_quest() -> bool:
	return QuestSystem.is_quest_active(tracks_quest) and int(tracks_quest.get("stage")) == 3 and bool(tracks_quest.get("objective_completed"))


func turn_in_tracks_quest() -> void:
	if not can_turn_in_tracks_quest():
		return
	QuestSystem.complete_quest(tracks_quest)
	improve_npc_relationship("Mara Venn", 2)
	var player_inventory: InventoryModel = InventorySystem.get_player_inventory()
	if player_inventory != null:
		player_inventory.create_item_by_id("gold_coin", 8)
	combat_message = "Quest complete: The Tracks Beyond the Palisade. Reward: 8 gold."
	_refresh_quest_journal()
	_refresh_combat_status()


func _refresh_quest_journal() -> void:
	if not is_instance_valid(quest_journal_label):
		return
	var lines := PackedStringArray()
	lines.append("SETTLEMENT — Trust: Mara %d/5 • Jory %d/5 • Ansel %d/5" % [int(npc_relationships["Mara Venn"]), int(npc_relationships["Old Jory"]), int(npc_relationships["Sister Ansel"])])
	if QuestSystem.is_quest_active(tracks_quest):
		lines.append("QUEST: The Tracks Beyond the Palisade")
		lines.append(str(tracks_quest.call("get_objective_text")))
		lines.append("THE HOLLOWING — Clues %d / 3" % [
			int(hollowing_clues["well"]) + int(hollowing_clues["cart"]) + int(hollowing_clues["pine"])
		])
		for clue_id in ["well", "cart", "pine"]:
			if bool(hollowing_clues[clue_id]):
				var clue_title: String = str({"well": "The cold well", "cart": "The abandoned cart", "pine": "The silent pine"}[clue_id])
				lines.append("  • " + clue_title)
	elif QuestSystem.is_quest_completed(tracks_quest):
		lines.append("QUEST COMPLETE: The Tracks Beyond the Palisade")
	else:
		lines.append("QUEST: No active assignment")
	quest_journal_label.text = "\n".join(lines)


func improve_npc_relationship(npc_name: String, amount: int = 1) -> void:
	if not npc_relationships.has(npc_name):
		return
	npc_relationships[npc_name] = clampi(int(npc_relationships[npc_name]) + amount, 0, 5)
	_refresh_quest_journal()


func improve_npc_relationship_once(event_id: String, npc_name: String, amount: int = 1) -> void:
	if bool(npc_relationship_events.get(event_id, false)):
		return
	npc_relationship_events[event_id] = true
	improve_npc_relationship(npc_name, amount)


func npc_relationship_at_least(npc_name: String, threshold: int) -> bool:
	return npc_relationships.has(npc_name) and int(npc_relationships[npc_name]) >= threshold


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
		if sprite == null or bool(npc.get("is_walking", false)):
			continue
		var grid_delta: Vector2 = player_grid - npc["grid"]
		if grid_delta.length() > 2.2:
			continue
		if grid_delta.length_squared() < 0.0001:
			continue
		var screen_delta := Vector2(
			grid_delta.x - grid_delta.y,
			grid_delta.x + grid_delta.y
		)
		var direction := _direction_from_input(screen_delta)
		npc["facing"] = direction
		var animation_name: String = "idle_" + direction
		if sprite.animation != StringName(animation_name):
			sprite.play(animation_name)


func apply_healing(amount: int) -> int:
	if player_character_state == null:
		return 0
	return player_character_state.heal_health(amount)


func _build_menu_ui() -> void:
	var menu_layer := CanvasLayer.new()
	menu_layer.name = "GameMenuLayer"
	menu_layer.layer = 20
	add_child(menu_layer)

	menu_root = Control.new()
	menu_root.name = "MenuRoot"
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.visible = false
	menu_layer.add_child(menu_root)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.015, 0.012, 0.01, 0.82)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_root.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(center)

	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(420, 360)
	center.add_child(menu_panel)

	var page_stack := VBoxContainer.new()
	page_stack.add_theme_constant_override("separation", 12)
	menu_panel.add_child(page_stack)

	pause_page = VBoxContainer.new()
	pause_page.add_theme_constant_override("separation", 10)
	page_stack.add_child(pause_page)

	var pause_title := Label.new()
	pause_title.text = "PAUSED"
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title.add_theme_font_size_override("font_size", 26)
	pause_page.add_child(pause_title)

	_add_menu_button(pause_page, "Resume", _close_pause_menu)
	_add_menu_button(pause_page, "Save Game", _save_campaign_from_menu)
	_add_menu_button(pause_page, "Character Sheet", _show_character_sheet)
	_add_menu_button(pause_page, "Inventory & Equipment", _open_inventory_from_menu)
	_add_menu_button(pause_page, "Return to Main Menu", _return_to_main_menu)
	_add_menu_button(pause_page, "Quit Game", _quit_game)

	character_page = VBoxContainer.new()
	character_page.add_theme_constant_override("separation", 10)
	character_page.visible = false
	page_stack.add_child(character_page)

	var character_title := Label.new()
	character_title.text = "CHARACTER"
	character_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	character_title.add_theme_font_size_override("font_size", 24)
	character_page.add_child(character_title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(580, 410)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	character_page.add_child(scroll)

	character_sheet_label = Label.new()
	character_sheet_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	character_sheet_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	character_sheet_label.add_theme_font_size_override("font_size", 15)
	scroll.add_child(character_sheet_label)

	_add_menu_button(character_page, "Back", _show_pause_page)

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(280, 40)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(action)
	parent.add_child(button)

func _open_pause_menu() -> void:
	if menu_root == null:
		return
	menu_open = true
	menu_root.visible = true
	_show_pause_page()

func _close_pause_menu() -> void:
	menu_open = false
	if menu_root != null:
		menu_root.visible = false

func _show_pause_page() -> void:
	pause_page.visible = true
	character_page.visible = false
	menu_panel.custom_minimum_size = Vector2(420, 360)

func _show_character_sheet() -> void:
	_refresh_character_sheet()
	pause_page.visible = false
	character_page.visible = true
	menu_panel.custom_minimum_size = Vector2(620, 540)

func _refresh_character_sheet() -> void:
	if character_sheet_label == null or player_character_state == null:
		return
	var state := player_character_state
	var lines := PackedStringArray()
	lines.append("%s  |  %s %s" % [state.character_name, state.origin, state.character_class])
	if not state.player_name.is_empty():
		lines.append("Player: " + state.player_name)
	if not state.faction.is_empty():
		lines.append("Faction: " + state.faction)
	lines.append("")
	lines.append("HEALTH  %d / %d       RESOLVE  %d / %d       WILLPOWER  %d / %d" % [
		state.health_current, state.health_max, state.resolve_current, state.resolve_max,
		state.willpower, state.get_willpower_max()
	])
	lines.append("")
	lines.append("ATTRIBUTES")
	for attribute_name in FNFCharacterState.ATTRIBUTES:
		lines.append("  %s  %d effective  (%d base, %d trauma)" % [
			attribute_name, state.effective_attribute(attribute_name),
			int(state.attributes.get(attribute_name, 0)),
			int(state.attribute_trauma.get(attribute_name, 0))
		])
	lines.append("")
	lines.append("SKILLS")
	for skill_name in FNFCharacterState.SKILLS:
		var rank := int(state.skills.get(skill_name, 0))
		if rank > 0:
			lines.append("  %s  %d" % [skill_name, rank])
	lines.append("")
	lines.append("CONDITIONS")
	lines.append("  Physical: " + _format_conditions(state.physical_conditions))
	lines.append("  Mental: " + _format_conditions(state.mental_conditions))
	lines.append("  Environmental: " + _format_conditions(state.environmental_conditions))
	if not state.critical_injuries.is_empty():
		lines.append("")
		lines.append("CRITICAL INJURIES")
		for injury in state.critical_injuries:
			lines.append("  " + str(injury))
	if not state.talents.is_empty():
		lines.append("")
		lines.append("TALENTS: " + ", ".join(state.talents))
	if not state.pride.is_empty():
		lines.append("PRIDE: " + state.pride)
	if not state.weakness.is_empty():
		lines.append("WEAKNESS: " + state.weakness)
	if not state.dark_secret.is_empty():
		lines.append("DARK SECRET: " + state.dark_secret)
	if not state.big_dream.is_empty():
		lines.append("BIG DREAM: " + state.big_dream)
	if state.is_broken:
		lines.append("")
		lines.append("BROKEN: " + state.break_reason)
	character_sheet_label.text = "\n".join(lines)

func _format_conditions(conditions: Dictionary) -> String:
	var active: Array[String] = []
	for condition_name in conditions:
		var count := int(conditions[condition_name])
		if count > 0:
			active.append("%s x%d" % [str(condition_name), count])
	return ", ".join(active) if not active.is_empty() else "None"

func _open_inventory_from_menu() -> void:
	_close_pause_menu()
	inventory_panel.call("toggle_panel")

func _save_campaign_from_menu() -> void:
	_save_campaign(true)


func _save_campaign(show_feedback: bool = true) -> bool:
	if player_character_state == null:
		return false
	if _is_combat_active():
		if show_feedback:
			combat_message = "Finish the current combat before saving."
			_refresh_combat_status()
		return false

	var saved_targets: Array[Dictionary] = []
	for target in combat_targets:
		var target_data: Dictionary = {}
		for key in target:
			if key == "sprite":
				continue
			if key == "state" and target[key] is FNFCharacterState:
				target_data[key] = (target[key] as FNFCharacterState).duplicate(true)
			else:
				target_data[key] = target[key]
		saved_targets.append(target_data)

	var saved_npcs: Array[Dictionary] = []
	for npc in npcs:
		saved_npcs.append({
			"name": str(npc["name"]),
			"grid": npc["grid"],
			"facing": str(npc["facing"])
		})

	var campaign_data := {
		"schema_version": 1,
		"player_grid": player_grid,
		"player_character_state": player_character_state.duplicate(true),
		"settlement_clock": settlement_clock,
		"npc_relationships": npc_relationships.duplicate(true),
		"npc_relationship_events": npc_relationship_events.duplicate(true),
		"hollowing_clues": hollowing_clues.duplicate(true),
		"npcs": saved_npcs,
		"combat_targets": saved_targets,
		"loot_drops": loot_drops.duplicate(true),
		"gm_doom_points": gm_doom_points,
		"quest_pools": QuestSystem.pool_state_as_dict(),
		"quest_data": QuestSystem.serialize_quests()
	}
	GameState.save_campaign(campaign_data)

	# Let the installed inventory addon write its own established save files.
	var player_inventory := InventorySystem.get_player_inventory() as InventoryModel
	if is_instance_valid(player_inventory):
		player_inventory.call("_save")
	var equipment := InventorySystem.get_equipment() as EquipmentModel
	if is_instance_valid(equipment):
		equipment.call("_save")

	if show_feedback:
		combat_message = "Campaign saved."
		_refresh_combat_status()
	return true


func _restore_campaign_state() -> void:
	if not GameState.has_campaign_save():
		return
	var campaign_data := GameState.load_campaign()
	if int(campaign_data.get("schema_version", 0)) != 1:
		push_warning("F&F campaign save has an unsupported version; starting a fresh settlement state.")
		return

	var saved_character := campaign_data.get("player_character_state") as FNFCharacterState
	if saved_character != null:
		if player_character_state.state_changed.is_connected(_refresh_combat_status):
			player_character_state.state_changed.disconnect(_refresh_combat_status)
		if player_character_state.critical_injury_required.is_connected(_on_player_critical_injury_required):
			player_character_state.critical_injury_required.disconnect(_on_player_critical_injury_required)
		player_character_state = saved_character.duplicate(true)
		player_character_state.state_changed.connect(_refresh_combat_status)
		player_character_state.critical_injury_required.connect(_on_player_critical_injury_required)
		var bridge := player_sprite.get_node_or_null("FNFAbilityBridge") as FNFAbilityBridge
		if bridge != null:
			bridge.configure(player_character_state, player_ability_system)

	var saved_grid: Variant = campaign_data.get("player_grid", player_grid)
	if saved_grid is Vector2:
		player_grid = saved_grid
	settlement_clock = float(campaign_data.get("settlement_clock", settlement_clock))
	npc_relationships = campaign_data.get("npc_relationships", npc_relationships).duplicate(true)
	npc_relationship_events = campaign_data.get("npc_relationship_events", npc_relationship_events).duplicate(true)
	hollowing_clues = campaign_data.get("hollowing_clues", hollowing_clues).duplicate(true)
	loot_drops = campaign_data.get("loot_drops", loot_drops).duplicate(true)
	gm_doom_points = int(campaign_data.get("gm_doom_points", gm_doom_points))

	var saved_npcs: Array = campaign_data.get("npcs", [])
	for saved_npc in saved_npcs:
		for index in range(npcs.size()):
			var npc: Dictionary = npcs[index]
			if str(npc["name"]) != str(saved_npc.get("name", "")):
				continue
			var saved_npc_grid: Variant = saved_npc.get("grid", npc["grid"])
			if saved_npc_grid is Vector2:
				npc["grid"] = saved_npc_grid
				npc["routine_target"] = saved_npc_grid
			npc["facing"] = str(saved_npc.get("facing", npc["facing"]))
			var npc_sprite := npc.get("sprite") as AnimatedSprite2D
			if is_instance_valid(npc_sprite):
				npc_sprite.position = _iso_to_screen(npc["grid"])
				npc_sprite.play("idle_" + str(npc["facing"]))
			npcs[index] = npc
			break

	var saved_targets: Array = campaign_data.get("combat_targets", [])
	for index in range(mini(combat_targets.size(), saved_targets.size())):
		var target: Dictionary = combat_targets[index]
		var saved_target: Dictionary = saved_targets[index]
		var existing_sprite: AnimatedSprite2D = target.get("sprite") as AnimatedSprite2D
		for key in saved_target:
			if key == "state" and saved_target[key] is FNFCharacterState:
				target[key] = (saved_target[key] as FNFCharacterState).duplicate(true)
			else:
				target[key] = saved_target[key]
		if is_instance_valid(existing_sprite):
			target["sprite"] = existing_sprite
		elif str(target.get("kind", "")) == "hostile" and bool(target.get("spawned", false)) and bool(target.get("alive", false)):
			var restored_actor := _create_canine_sprite(target["grid"])
			world_sort.add_child(restored_actor)
			target["sprite"] = restored_actor
		combat_targets[index] = target

	if campaign_data.has("quest_pools"):
		QuestSystem.reset_pool()
		var saved_quests: Array[Quest] = [tracks_quest]
		QuestSystem.restore_pool_state_from_dict(campaign_data.get("quest_pools", {}), saved_quests)
		QuestSystem.deserialize_quests(campaign_data.get("quest_data", {}))

	player_sprite.position = _iso_to_screen(player_grid)
	camera.position = player_sprite.position
	_refresh_combat_status()
	_refresh_quest_journal()
	_update_combat_target_sprites()
	queue_redraw()


func _return_to_main_menu() -> void:
	if not _save_campaign(true):
		return
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _quit_game() -> void:
	if not _save_campaign(true):
		return
	get_tree().quit()
