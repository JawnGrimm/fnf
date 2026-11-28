extends PanelContainer

@onready var inventory: InventoryModel = $Margin/VBox/PlayerInventory
@onready var status_label: Label = $Margin/VBox/Status
@onready var details_label: Label = $Margin/VBox/Details
@onready var close_button: Button = $Margin/VBox/Header/CloseButton
@onready var equipment_panel: Control = get_node("../EquipmentPanel")

func _ready() -> void:
	close_button.pressed.connect(_close)
	inventory.item_used.connect(_on_item_used)
	inventory.item_added.connect(_on_inventory_changed)
	inventory.item_removed.connect(_on_inventory_removed)
	call_deferred("_seed_starter_inventory")
	_refresh_summary()
	visible = false
	equipment_panel.visible = false

func _seed_starter_inventory() -> void:
	# Preserve the prototype currency and healing supplies, but replace test gear
	# with a small, rules-based frontier kit.
	if inventory.items.is_empty():
		inventory.create_item_by_id("gold_coin", 12)
		inventory.create_item_by_id("healing_draught", 2)
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	for legacy_id in ["rusty_knife", "padded_vest", "wool_cap"]:
		inventory.remove_item_by_id(legacy_id, inventory.get_item_count(legacy_id))
		if equipment != null:
			var legacy_slots: Array[ItemBase.SlotType] = []
			for slot_type in equipment.items.keys():
				var equipped_item: Item = equipment.items[slot_type]
				if equipped_item != null and equipped_item.base.id == legacy_id:
					legacy_slots.append(slot_type)
			for slot_type in legacy_slots:
				equipment.remove_item_at(slot_type)
	var starter_gear := {
		"knife_dagger": 1,
		"layered_furs_hide_coat": 1,
		"native_rawhide_shield": 1,
		"tinderbox": 1,
		"medicine_bundle": 1,
		"pemmican_ration": 2
	}
	for item_id in starter_gear:
		if not _has_item_in_pack_or_equipment(item_id):
			inventory.create_item_by_id(item_id, int(starter_gear[item_id]))
	if equipment != null:
		_equip_starter_item("knife_dagger", ItemBase.SlotType.WEAPON)
		_equip_starter_item("layered_furs_hide_coat", ItemBase.SlotType.CHEST)
		_equip_starter_item("native_rawhide_shield", ItemBase.SlotType.SHIELD)
	status_label.text = "Knife, furs, shield, and essential survival supplies."
	_refresh_summary()

func _equip_starter_item(item_id: String, slot_type: ItemBase.SlotType) -> void:
	if equipment_panel == null:
		return
	var equipment := equipment_panel as EquipmentModel
	if equipment == null or equipment.get_item_at(slot_type) != null:
		return
	var item_to_equip: Item = null
	for item in inventory.items.values():
		if item != null and item.base.id == item_id:
			item_to_equip = item
			break
	if item_to_equip != null:
		equipment.equip_item(item_to_equip)


func _has_item_in_pack_or_equipment(item_id: String) -> bool:
	if inventory.get_item_count(item_id) > 0:
		return true
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	if equipment:
		for equipped_item in equipment.items.values():
			if equipped_item and equipped_item.base.id == item_id:
				return true
	return false

func _refresh_summary() -> void:
	var coins := inventory.get_currency_amount()
	var actor := get_tree().current_scene
	var health := int(actor.get("player_health")) if actor.get("player_health") != null else 0
	var max_health := int(actor.get("player_max_health")) if actor.get("player_max_health") != null else 0
	var carried_weight := inventory.get_total_weight()
	var equipment: EquipmentModel = InventorySystem.get_equipment()
	if equipment != null and equipment.has_method("get_total_weight"):
		carried_weight += float(equipment.call("get_total_weight"))
	var character_state := actor.get("player_character_state") as FNFCharacterState
	var carry_limit := 6.0
	if character_state != null:
		carry_limit = float(character_state.effective_attribute("Strength") * 2)
	if inventory.get_item_count("backpack") > 0:
		carry_limit *= 2.0
	status_label.text = "%d gold  •  Health %d/%d  •  Load %.2f/%.2f" % [coins, health, max_health, carried_weight, carry_limit]
	details_label.text = "%d / %d slots used. Left-click to move gear into matching slots; right-click to return equipped gear. Shift-click splits stacks." % [inventory.items.size(), inventory.config.slots]

func _on_inventory_changed(_item: Item, _slot_index: int) -> void:
	_refresh_summary()

func _on_inventory_removed(_slot_index: int) -> void:
	_refresh_summary()

func _on_item_used(inventory_item: InventoryItem) -> void:
	if inventory_item == null or inventory_item.item == null:
		return
	var item := inventory_item.item
	if item.base.on_use == null:
		status_label.text = "%s cannot be used directly." % item.base.name
		return
	var actor := get_tree().current_scene
	if not item.base.on_use.can_use(item, actor):
		status_label.text = "%s cannot be used right now." % item.base.name
		return
	if item.base.on_use.on_use(item, actor):
		status_label.text = "Used %s." % item.base.name
	else:
		status_label.text = "%s had no effect." % item.base.name
	_refresh_summary()

func toggle_panel() -> void:
	if visible:
		_close()
	else:
		visible = true
		equipment_panel.visible = true

func _close() -> void:
	var held_item: Item = InventorySystem.get_held_item()
	if held_item != null:
		if not inventory.add_item(held_item):
			status_label.text = "Make room in the pack before closing."
			return
		InventorySystem.drop_held_item()
	visible = false
	equipment_panel.visible = false
	get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close()
