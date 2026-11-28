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
var player_attack_cooldown := 0.0
var combat_message := "F: Attack target • R: Reset dummy"
var loot_drops: Array[Dictionary] = []
var tracks_quest: Quest = preload("res://data/quests/tracks_beyond_palisade.tres")
var combat_targets: Array[Dictionary] = [
	{"name": "Training Dummy", "kind": "dummy", "grid": Vector2(12.0, 11.0), "hp": 20, "max_hp": 20, "damage": 0, "cooldown": 0.0, "alive": true},
	{"name": "Frontier Wolf", "kind": "hostile", "grid": Vector2(19.0, 19.0), "hp": 12, "max_hp": 12, "damage": 2, "cooldown": 0.0, "alive": true, "spawned": false, "aggroed": false}
]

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
	_add_key_binding("trade", KEY_T)
	_setup_world_sorting()
	_build_ground()
	_build_buildings()
	_build_props()
	_build_npc_sprites()
	_build_combat_target_sprites()
	_setup_player_ability_system()
	camera.make_current()
	player_sprite.position = _iso_to_screen(player_grid)
	player_sprite.play("idle_S")
	camera.position = _iso_to_screen(player_grid)
	hint_label.text = "WASD / ARROWS Move   E Talk / Loot / Investigate   T Trade with Mara   I Inventory   ESC Pause   F Attack   R Reset dummy"
	dialogue_label.visible = false
	_refresh_combat_status()
	QuestSystem.mark_quest_as_available(tracks_quest)
	_refresh_quest_journal()
	_build_menu_ui()
	queue_redraw()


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
	player_character_state.initialize_derived_tracks()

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


func _apply_gas_health_damage(amount: int) -> void:
	if amount <= 0 or player_ability_system == null:
		return
	var damage_effect := GameplayEffect.new()
	damage_effect.policy = GameplayEffect.DurationPolicy.INSTANT
	var health_modifier := GameplayEffectModifier.new()
	health_modifier.attribute_name = "health"
	health_modifier.operation = GameplayEffectModifier.Operation.ADD
	health_modifier.magnitude = -float(amount)
	damage_effect.modifiers.append(health_modifier)
	player_ability_system.apply_gameplay_effect(damage_effect)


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
	var asset_root := "res://Admurin's Freebies/Enemy_Galore_I/Canines/"
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) != "hostile" or not bool(target.get("spawned", true)):
			continue
		var actor := _create_canine_sprite(target["grid"])
		world_sort.add_child(actor)
		target["sprite"] = actor
		combat_targets[index] = target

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
		world_sort.add_child(sprite)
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
	if Input.is_action_just_pressed("ui_cancel") and not is_instance_valid(active_dialogue_balloon):
		if menu_open:
			_close_pause_menu()
		elif not inventory_panel.visible and not vendor_panel.visible:
			_open_pause_menu()
	if menu_open:
		return
	if not is_instance_valid(active_dialogue_balloon):
		active_dialogue_balloon = null
		if Input.is_action_just_pressed("inventory"):
			inventory_panel.call("toggle_panel")
		if Input.is_action_just_pressed("trade") and not vendor_panel.visible:
			_try_open_vendor()
		if not inventory_panel.visible and not vendor_panel.visible:
			_update_movement(delta)
			_update_interaction()
	_update_npc_facing()
	_update_combat_target_sprites()
	if not inventory_panel.visible and not vendor_panel.visible and not is_instance_valid(active_dialogue_balloon):
		_update_combat(delta)
	var target := _iso_to_screen(player_grid)
	player_sprite.position = target
	camera.position = camera.position.lerp(target, 1.0 - exp(-8.0 * delta))
	queue_redraw()


func _update_combat(delta: float) -> void:
	player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		target["cooldown"] = maxf(0.0, float(target["cooldown"]) - delta)
		if not bool(target["alive"]) or (str(target["kind"]) == "hostile" and not bool(target.get("spawned", true))):
			continue
		if str(target["kind"]) == "hostile":
			_update_hostile_target(index, delta)
	if Input.is_action_just_pressed("reset_dummy"):
		_reset_training_dummy()
	if Input.is_action_just_pressed("attack"):
		_attack_nearest_target()
	_refresh_combat_status()
	queue_redraw()

func _attack_nearest_target() -> void:
	var target_index := _find_nearest_target(1.55)
	if target_index < 0:
		combat_message = "No living target in reach."
		return
	if player_attack_cooldown > 0.0:
		return
	player_attack_cooldown = 0.65
	var target: Dictionary = combat_targets[target_index]
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	var damage_range := Vector2i(1, 2)
	if equipment and equipment.has_method("get_weapon_damage_range"):
		damage_range = equipment.get_weapon_damage_range()
	var damage := randi_range(damage_range.x, damage_range.y)
	var remaining_hp := maxi(0, int(target["hp"]) - damage)
	if target.has("sprite"):
		var target_actor := target["sprite"] as AnimatedSprite2D
		if remaining_hp == 0:
			target_actor.play("death")
		else:
			target_actor.play("hit")
	target["hp"] = remaining_hp
	target["alive"] = remaining_hp > 0
	combat_targets[target_index] = target
	if remaining_hp == 0 and str(target["kind"]) == "hostile":
		_spawn_wolf_loot(target["grid"])
		if QuestSystem.is_quest_active(tracks_quest) and int(tracks_quest.get("stage")) == 1:
			tracks_quest.call("advance_to", 2)
			combat_message += " The road is clear — recover the supplies."
			_refresh_quest_journal()
	combat_message = "Hit %s for %d. %d/%d HP%s" % [
		str(target["name"]), damage, remaining_hp, int(target["max_hp"]),
		" — defeated!" if remaining_hp == 0 else ""
	]
	queue_redraw()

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

func _spawn_quest_wolf() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) != "hostile" or bool(target.get("spawned", false)):
			continue
		target["grid"] = Vector2(19.0, 19.0)
		target["spawned"] = true
		target["aggroed"] = false
		var actor := _create_canine_sprite(target["grid"])
		world_sort.add_child(actor)
		target["sprite"] = actor
		combat_targets[index] = target
		return


func _update_hostile_target(index: int, delta: float) -> void:
	var target: Dictionary = combat_targets[index]
	if not bool(target.get("spawned", true)):
		return
	var enemy_grid: Vector2 = target["grid"]
	var distance := enemy_grid.distance_to(player_grid)
	if not bool(target.get("aggroed", false)):
		if distance > 3.0:
			return
		target["aggroed"] = true
		combat_message = "The frontier wolf catches your scent and charges!"
	if distance > 1.25:
		var direction := (player_grid - enemy_grid).normalized()
		var next_grid := enemy_grid + direction * minf(1.35 * delta, distance - 1.0)
		if not _is_blocked(next_grid):
			target["grid"] = next_grid
			combat_targets[index] = target
		return
	if float(target["cooldown"]) <= 0.0:
		target["cooldown"] = 1.7
		var equipment: EquipmentModel = InventorySystem.get_equipment()
		var armor: int = equipment.get_total_armor() if equipment and equipment.has_method("get_total_armor") else 0
		var damage := maxi(0, int(target["damage"]) - armor)
		if target.has("sprite"):
			var enemy_actor := target["sprite"] as AnimatedSprite2D
			enemy_actor.play("attack")
		_apply_gas_health_damage(damage)
		combat_message = "%s bites for %d (%d armor). HP %d/%d" % [
			str(target["name"]), damage, armor, player_character_state.health_current, player_character_state.health_max
		]
		if player_character_state.health_current <= 0:
			combat_message += " — You are down!"
		target["cooldown"] = 1.7
		combat_targets[index] = target

func _reset_training_dummy() -> void:
	for index in range(combat_targets.size()):
		var target: Dictionary = combat_targets[index]
		if str(target["kind"]) == "dummy":
			target["hp"] = target["max_hp"]
			target["alive"] = true
			combat_targets[index] = target
			combat_message = "Training dummy reset."
			queue_redraw()
			return

func _refresh_combat_status() -> void:
	if is_instance_valid(combat_label):
		combat_label.text = "HP %d/%d  RES %d/%d  •  %s" % [
			player_character_state.health_current,
			player_character_state.health_max,
			player_character_state.resolve_current,
			player_character_state.resolve_max,
			combat_message
		]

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
		tracks_quest.call("advance_to", 1)
		_spawn_quest_wolf()
		combat_message = "You find torn harness straps and deep claw marks. Something large dragged the travelers off the road. A growl answers from the eastern tree line."
		_refresh_quest_journal()
		return true
	if stage == 2 and player_grid.distance_to(Vector2(18.0, 15.0)) <= 1.55:
		tracks_quest.call("advance_to", 3)
		combat_message = "You recover the missing supply crate. Return it to Mara Venn."
		_refresh_quest_journal()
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
	var player_inventory: InventoryModel = InventorySystem.get_player_inventory()
	if player_inventory != null:
		player_inventory.create_item_by_id("gold_coin", 8)
	combat_message = "Quest complete: The Tracks Beyond the Palisade. Reward: 8 gold."
	_refresh_quest_journal()
	_refresh_combat_status()


func _refresh_quest_journal() -> void:
	if not is_instance_valid(quest_journal_label):
		return
	if QuestSystem.is_quest_active(tracks_quest):
		quest_journal_label.text = "QUEST: The Tracks Beyond the Palisade\n" + str(tracks_quest.call("get_objective_text"))
	elif QuestSystem.is_quest_completed(tracks_quest):
		quest_journal_label.text = "QUEST COMPLETE: The Tracks Beyond the Palisade"
	else:
		quest_journal_label.text = "QUEST: No active assignment"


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

func _return_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _quit_game() -> void:
	get_tree().quit()
