extends VendorInventory

@onready var close_button: Button = $Margin/VBox/Header/CloseButton

func _ready() -> void:
	super._ready()
	close_button.pressed.connect(close_vendor)

func close_vendor() -> void:
	var held_item: Item = InventorySystem.get_held_item()
	if held_item != null:
		if held_item.vendor_item:
			InventorySystem.drop_held_item()
		else:
			var player_inventory := InventorySystem.get_player_inventory()
			if not player_inventory.add_item(held_item):
				return
			InventorySystem.drop_held_item()
	visible = false
	get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close_vendor()
