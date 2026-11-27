extends EquipmentModel

## Resolves equipment slot nodes from scene paths before the addon model initializes.
@export var slot_paths: Dictionary = {}

func _ready() -> void:
	slots.clear()
	for slot_key in slot_paths:
		var slot := get_node_or_null(slot_paths[slot_key]) as EquipmentSlot
		if slot:
			slots[int(slot_key)] = slot
		else:
			push_warning("F&F equipment slot path is missing: %s" % str(slot_paths[slot_key]))
	super._ready()
