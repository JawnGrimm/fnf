extends Control
class_name InventoryUI
## The inventory window: a grid of slots, drag to move or stack, left click to
## inspect, right click to use. Point `inventory` at an Inventory node.

## Emitted when the player uses an item from the grid (right click).
signal item_used(item: Item)

@export var inventory: Inventory
@export var slot_scene: PackedScene
@export var columns: int = 5
@export var slot_size: Vector2 = Vector2(80, 80)
@export var slot_spacing: int = 8

@onready var grid_container: GridContainer = null
@onready var item_info_panel: Panel = null
@onready var item_name_label: Label = null
@onready var item_description_label: Label = null

var ui_slots: Array[InventoryUISlot] = []
var selected_slot: InventoryUISlot = null

func _ready() -> void:
	# Find nodes first
	grid_container = find_child("GridContainer", true, false) as GridContainer
	item_info_panel = find_child("ItemInfoPanel", true, false) as Panel
	
	if item_info_panel:
		var vbox = item_info_panel.find_child("VBoxContainer", true, false)
		if vbox:
			item_name_label = vbox.find_child("ItemName", true, false) as Label
			item_description_label = vbox.find_child("ItemDescription", true, false) as Label
	
	setup_ui()
	if inventory:
		connect_inventory()
	hide_item_info()
	
func setup_ui() -> void:
	# Try to find grid container if not already found
	if not grid_container:
		grid_container = find_child("GridContainer", true, false) as GridContainer
		
		# If still not found, create the structure
		if not grid_container:
			var panel = Panel.new()
			panel.name = "Panel"
			add_child(panel)
			
			var scroll = ScrollContainer.new()
			scroll.name = "ScrollContainer"
			panel.add_child(scroll)
			
			grid_container = GridContainer.new()
			grid_container.name = "GridContainer"
			scroll.add_child(grid_container)
		
	# Setup grid container
	if grid_container:
		grid_container.columns = columns
		grid_container.add_theme_constant_override("h_separation", slot_spacing)
		grid_container.add_theme_constant_override("v_separation", slot_spacing)
	else:
		push_error("GridContainer is still null after setup!")
		
	# Create item info panel if not exists
	if not item_info_panel:
		create_item_info_panel()
		
func create_item_info_panel() -> void:
	item_info_panel = Panel.new()
	item_info_panel.name = "ItemInfoPanel"
	item_info_panel.custom_minimum_size = Vector2(200, 150)
	item_info_panel.visible = false
	add_child(item_info_panel)
	
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	item_info_panel.add_child(vbox)
	
	item_name_label = Label.new()
	item_name_label.name = "ItemName"
	item_name_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(item_name_label)
	
	var separator = HSeparator.new()
	vbox.add_child(separator)
	
	item_description_label = Label.new()
	item_description_label.name = "ItemDescription"
	item_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(item_description_label)
	
func connect_inventory() -> void:
	if not inventory:
		push_error("No inventory assigned to InventoryUI")
		return
		
	# connect_inventory() can be reached before _ready() - assigning `inventory` from
	# another node's _ready() gets there first - so resolve the container lazily here
	# the same way setup_ui() already does. Without this the bag silently refuses to
	# build its slots and only prints an error.
	if not grid_container:
		grid_container = find_child("GridContainer", true, false) as GridContainer

	if not grid_container:
		push_error("GridContainer not found - cannot create inventory slots")
		return

	# Idempotent: connect_inventory() legitimately runs twice (once from whoever
	# assigns `inventory`, once from _ready()). Reconnecting the same callable is an
	# error in Godot 4, and the slot rebuild below is already safe to repeat.
	if not inventory.inventory_changed.is_connected(_on_inventory_changed):
		inventory.inventory_changed.connect(_on_inventory_changed)

	# Clear existing slots
	for slot in ui_slots:
		slot.queue_free()
	ui_slots.clear()
	
	# Create UI slots
	for i in inventory.inventory_size:
		var slot_ui = create_slot_ui(i)
		ui_slots.append(slot_ui)
		grid_container.add_child(slot_ui)
		
		# Connect slot to inventory data
		var inv_slot = inventory.get_slot(i)
		if inv_slot:
			slot_ui.set_slot_data(inv_slot)
			
func create_slot_ui(index: int) -> InventoryUISlot:
	var slot_ui: InventoryUISlot
	
	if slot_scene:
		slot_ui = slot_scene.instantiate() as InventoryUISlot
	else:
		slot_ui = InventoryUISlot.new()
		
	slot_ui.slot_index = index
	slot_ui.custom_minimum_size = slot_size
	slot_ui.slot_clicked.connect(_on_slot_clicked)
	slot_ui.slot_dropped.connect(_on_slot_dropped)
	
	return slot_ui
	
func _on_inventory_changed() -> void:
	update_display()
	
func update_display() -> void:
	for i in ui_slots.size():
		var slot_ui = ui_slots[i]
		var inv_slot = inventory.get_slot(i)
		if inv_slot:
			slot_ui.set_slot_data(inv_slot)
			
func _on_slot_clicked(index: int, button: int) -> void:
	if button == MOUSE_BUTTON_LEFT:
		select_slot(index)
	elif button == MOUSE_BUTTON_RIGHT:
		use_item_at_slot(index)
		
func _on_slot_dropped(from_index: int, to_index: int) -> void:
	if not inventory:
		return
		
	var from_slot = inventory.get_slot(from_index)
	var to_slot = inventory.get_slot(to_index)
	
	if not from_slot or not to_slot:
		return
		
	# Handle merging for stackable items
	if to_slot.can_merge_with(from_slot):
		to_slot.merge_with(from_slot)
	else:
		# Swap items
		var temp_item = to_slot.item
		var temp_quantity = to_slot.quantity
		
		to_slot.set_item(from_slot.item, from_slot.quantity)
		
		if temp_item:
			from_slot.set_item(temp_item, temp_quantity)
		else:
			from_slot.clear()
			
	update_display()
	
func select_slot(index: int) -> void:
	# Deselect previous slot
	if selected_slot:
		selected_slot.unhighlight()
		
	# Select new slot
	if index >= 0 and index < ui_slots.size():
		selected_slot = ui_slots[index]
		selected_slot.highlight()
		
		var inv_slot = inventory.get_slot(index)
		if inv_slot and not inv_slot.is_empty():
			show_item_info(inv_slot.item)
		else:
			hide_item_info()
	else:
		selected_slot = null
		hide_item_info()
		
func use_item_at_slot(index: int) -> void:
	if not inventory:
		return
		
	var slot = inventory.get_slot(index)
	if slot and not slot.is_empty():
		var item: Item = slot.item
		item.use()
		item_used.emit(item)

		# Remove one item after use (for consumables)
		if item.item_type == 0: # Consumable
			slot.remove_quantity(1)
			update_display()
			if slot.is_empty():
				hide_item_info()
			
func show_item_info(item: Item) -> void:
	if not item_info_panel:
		return
		
	item_info_panel.visible = true
	item_name_label.text = item.name
	item_name_label.modulate = item.get_rarity_color()
	item_description_label.text = item.description
	
	# Add stats if equipment
	if item.item_type == 1: # Equipment
		var stats_text = "\n\n"
		if item.attack_bonus > 0:
			stats_text += "Attack: +" + str(item.attack_bonus) + "\n"
		if item.defense_bonus > 0:
			stats_text += "Defense: +" + str(item.defense_bonus) + "\n"
		if item.speed_bonus > 0:
			stats_text += "Speed: +" + str(item.speed_bonus) + "\n"
		item_description_label.text += stats_text
		
	# Position info panel next to mouse
	item_info_panel.global_position = get_global_mouse_position() + Vector2(20, 20)
	
	# Keep panel on screen
	var viewport_size = get_viewport().size
	if item_info_panel.global_position.x + item_info_panel.size.x > viewport_size.x:
		item_info_panel.global_position.x = viewport_size.x - item_info_panel.size.x - 10
	if item_info_panel.global_position.y + item_info_panel.size.y > viewport_size.y:
		item_info_panel.global_position.y = viewport_size.y - item_info_panel.size.y - 10
		
func hide_item_info() -> void:
	if item_info_panel:
		item_info_panel.visible = false
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		visible = not visible
		if not visible:
			hide_item_info()
