extends Panel
class_name InventoryUISlot
## One cell in the grid. Shows a slot's icon and count, reports clicks, and
## implements Godot's built-in drag and drop (_get_drag_data, _can_drop_data,
## _drop_data) to move and stack items.

signal slot_clicked(index: int, button: int)
signal slot_dropped(from_index: int, to_index: int)

@export var slot_index: int = 0
@export var drag_preview_size: float = 48.0  # Adjustable drag size

@onready var item_icon: TextureRect = $ItemIcon
@onready var quantity_label: Label = $QuantityLabel
# The Panel root is the slot's background; ItemIcon and QuantityLabel sit on it.

var inventory_slot: InventorySlot
var is_selected: bool = false

# Drag and drop
var can_drop: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS  # Allow both clicking and pass-through
	gui_input.connect(_on_gui_input)
	
	# Setup item icon
	if not item_icon:
		item_icon = TextureRect.new()
		item_icon.name = "ItemIcon"
		item_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Icon ignores mouse
		add_child(item_icon)
		
	# Setup quantity label
	if not quantity_label:
		quantity_label = Label.new()
		quantity_label.name = "QuantityLabel"
		quantity_label.add_theme_font_size_override("font_size", 12)
		quantity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Label ignores mouse
		add_child(quantity_label)
	
	# Ensure children don't block mouse
	if item_icon:
		item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if quantity_label:
		quantity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
	# Style the slot
	add_theme_stylebox_override("panel", create_slot_style())

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_END:
			if not is_selected:
				unhighlight()  # Remove highlight if drag ends without drop
		NOTIFICATION_MOUSE_EXIT_SELF:
			if not is_selected:  # Only remove highlight if not selected
				unhighlight()
	
func create_slot_style() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.2, 0.8)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.4, 0.4, 0.4, 1.0)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	return style
	
func set_slot_data(slot: InventorySlot) -> void:
	if inventory_slot:
		inventory_slot.item_changed.disconnect(update_display)
		
	inventory_slot = slot
	if inventory_slot:
		inventory_slot.item_changed.connect(update_display)
	update_display()
	
func update_display() -> void:
	if not inventory_slot or inventory_slot.is_empty():
		item_icon.texture = null
		quantity_label.text = ""
		modulate = Color.WHITE
	else:
		item_icon.texture = inventory_slot.item.icon
		if inventory_slot.quantity > 1:
			quantity_label.text = str(inventory_slot.quantity)
		else:
			quantity_label.text = ""
		modulate = Color.WHITE
		
	# Position quantity label in bottom right
	if quantity_label:
		quantity_label.position = size - quantity_label.size - Vector2(4, 4)
		
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			slot_clicked.emit(slot_index, MOUSE_BUTTON_LEFT)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			slot_clicked.emit(slot_index, MOUSE_BUTTON_RIGHT)
			
func _can_drop_data(position: Vector2, data) -> bool:
	if not can_drop:
		return false
	if not data is Dictionary:
		return false
	if not data.has("slot_index"):
		return false
	# Allow dropping on the same slot (will do nothing, but prevents issues)
	# if data["slot_index"] == slot_index:
	#	return false
	
	# Visual feedback for valid drop target
	highlight(Color.GREEN)
	
	return true
	
func _drop_data(position: Vector2, data) -> void:
	unhighlight()  # Remove highlight after drop
	
	if data is Dictionary and data.has("slot_index"):
		# Don't process if dropping on same slot
		if data["slot_index"] != slot_index:
			slot_dropped.emit(data["slot_index"], slot_index)
		
func _get_drag_data(position: Vector2):
	if not inventory_slot or inventory_slot.is_empty():
		return null
		
	var data = {}
	data["slot_index"] = slot_index
	data["item"] = inventory_slot.item
	data["quantity"] = inventory_slot.quantity
	
	# Create drag preview that won't block drops
	var preview = Control.new()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Critical: Ignore mouse
	
	var icon = TextureRect.new()
	icon.texture = inventory_slot.item.icon
	icon.custom_minimum_size = Vector2(drag_preview_size, drag_preview_size)
	icon.size = Vector2(drag_preview_size, drag_preview_size)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = Color(1, 1, 1, 0.8)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Also ignore on icon
	preview.add_child(icon)
	
	if inventory_slot.quantity > 1:
		var label = Label.new()
		label.text = str(inventory_slot.quantity)
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		label.position = Vector2(drag_preview_size - 16, drag_preview_size - 16)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Also ignore on label
		preview.add_child(label)
	
	# Offset the preview so it doesn't cover the cursor
	preview.position = Vector2(-drag_preview_size/2, -drag_preview_size/2)
		
	set_drag_preview(preview)
	return data
	
func highlight(color: Color = Color.YELLOW) -> void:
	var style = get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.border_color = color
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	add_theme_stylebox_override("panel", style)
	
func unhighlight() -> void:
	add_theme_stylebox_override("panel", create_slot_style())
