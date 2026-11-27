# The demo: an Inventory node, the InventoryUI window, and keys to add loot.
# Everything in this script is demo scaffolding. The inventory itself is
# inventory/Inventory.gd, InventorySlot.gd, Item.gd and the GUI folder.
extends Node

## The items the demo hands out. Drop your own Item .tres files in here.
@export var loot: Array[Item] = []

@onready var inventory: Inventory = $Inventory
@onready var inventory_ui: InventoryUI = $UI/InventoryUI
@onready var message: Label = $UI/Message

var _save: Dictionary = {}


func _ready() -> void:
	inventory_ui.item_used.connect(_on_item_used)
	inventory.item_added.connect(func(item: Item, amount: int):
		_say("+%d %s" % [amount, item.name]))
	# A starting kit. The bag has 20 slots; potions stack, gear does not.
	for entry in [[0, 5], [1, 3], [2, 1], [3, 1]]:
		if entry[0] < loot.size():
			inventory.add_item(loot[entry[0]], entry[1])
	_say("Press I to open or close the bag.")


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_1:
			_add_random_loot()
		KEY_2:
			inventory.clear()
			inventory_ui.hide_item_info()
			_say("Emptied the bag.")
		KEY_S:
			_save = inventory.save_data()
			_say("Saved the bag's contents.")
		KEY_L:
			if _save.is_empty():
				_say("Nothing saved yet. Press S first.")
			else:
				inventory.load_data(_save)
				_say("Loaded the saved contents.")


func _add_random_loot() -> void:
	if loot.is_empty():
		return
	var item: Item = loot.pick_random()
	var amount := randi_range(1, 4) if item.stackable else 1
	var overflow := inventory.add_item(item, amount)
	if overflow == amount:
		_say("The bag is full.")


func _on_item_used(item: Item) -> void:
	if item.item_type == 0:
		_say("Used a %s." % item.name)
	else:
		_say("%s: equip it in your own game's use()." % item.name)


func _say(text: String) -> void:
	message.text = text
