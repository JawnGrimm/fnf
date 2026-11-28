@tool
class_name ItemBase
extends Resource
## Base item created using editor, saved as Resource.
##
## New inventory items will reference this base item.
## Attributes such as name, description, icon, and other
## properties are stored in this resource.

enum SlotType {
	NONE,
	HEAD,
	CHEST,
	LEGS,
	FEET,
	WEAPON,
	SHIELD,
	NECK,
	RING
}

@export_group("Basic Info")
@export var name: String
@export var item_id: String = "" ## Stable ID used by inventories and saves.
@export var description: String
@export var icon: Texture2D

@export_group("Properties")
@export var stackable: bool
@export var max_stacks: int = 1
@export var base_value: int = 1

@export_group("Equipment")
@export var slot_type: SlotType:
	set(value):
		slot_type = value
		notify_property_list_changed()

## conditional variables (_validate_property)
## (helmets, body armors, legginds, boots, shields)
@export var armor: int
## (weapons)
@export var min_damage: int
@export var gear_bonus: int = 0
@export var max_damage: int
@export var attack_speed: float
## (shields)
@export var block_chance: int
@export_range(0, 10, 1) var required_strength: int = 0
@export var traits: Array[String] = []
## Encumbrance in regular-item units (e.g. 0.25, 0.5, 1, 2).
@export_range(0.0, 20.0, 0.25) var weight: float = 0.0
## Weapon hand requirement from the F&F weapons table: 1H or 2H.
@export_enum("", "1H", "2H") var grip: String = ""
## Maximum combat range category: Engaged, Short, Medium, or Long.
@export_enum("", "Engaged", "Short", "Medium", "Long") var range_category: String = ""
## Rules-facing item properties or handling notes.
@export_multiline var item_notes: String = ""

@export_group("Events")
@export var on_use: ItemEvent
@export var on_equip: ItemEvent
@export var on_unequip: ItemEvent

var id: String:
	get:
		return item_id if not item_id.is_empty() else name.to_snake_case()

func is_valid() -> bool:
	return not name.is_empty() and icon != null

func _validate_property(property: Dictionary):
	if property.name == "armor" and slot_type not in [SlotType.HEAD, SlotType.CHEST, SlotType.LEGS, SlotType.FEET, SlotType.SHIELD]:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name == "gear_bonus" and slot_type != SlotType.WEAPON:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name in ["min_damage", "max_damage", "attack_speed"] and slot_type not in [SlotType.WEAPON]:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name == "block_chance" and slot_type != SlotType.SHIELD:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name == "traits" and slot_type not in [SlotType.HEAD, SlotType.CHEST, SlotType.LEGS, SlotType.FEET, SlotType.SHIELD]:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name in ["grip", "range_category"] and slot_type != SlotType.WEAPON:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	elif property.name == "required_strength" and slot_type != SlotType.SHIELD:
		property.usage = PROPERTY_USAGE_NO_EDITOR
