extends EquipmentModel

## Resolves equipment slot nodes from scene paths before the addon model initializes.
@export var slot_paths: Dictionary = {}

@onready var stats_label: Label = $Margin/VBox/Stats

func _ready() -> void:
	slots.clear()
	for slot_key in slot_paths:
		var slot := get_node_or_null(slot_paths[slot_key]) as EquipmentSlot
		if slot:
			slots[int(slot_key)] = slot
		else:
			push_warning("F&F equipment slot path is missing: %s" % str(slot_paths[slot_key]))
	item_equipped.connect(_on_equipment_changed)
	item_unequipped.connect(_on_equipment_changed)
	super._ready()
	_refresh_stats()

func get_total_armor() -> int:
	var total := 0
	for item in items.values():
		if item != null:
			total += item.base.armor
	return total

func get_weapon_bonus() -> int:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	return weapon.get_gear_bonus() if weapon != null else 0


func degrade_weapon_bonus(amount: int) -> int:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	if weapon == null:
		return 0
	var lost := weapon.degrade_gear_bonus(amount)
	_refresh_stats()
	return lost


func get_weapon_damage_range() -> Vector2i:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	if weapon == null:
		return Vector2i(1, 2) # Unarmed baseline for the prototype.
	return Vector2i(maxi(0, weapon.base.min_damage), maxi(weapon.base.min_damage, weapon.base.max_damage))

func _on_equipment_changed(_item: Item) -> void:
	_refresh_stats()

func _refresh_stats() -> void:
	if not is_instance_valid(stats_label):
		return
	var damage := get_weapon_damage_range()
	var weapon_text := "Unarmed" if not items.has(ItemBase.SlotType.WEAPON) else "Weapon"
	stats_label.text = "Armor: %d    %s: %d–%d damage    Gear Dice: +%d" % [
		get_total_armor(), weapon_text, damage.x, damage.y, get_weapon_bonus()
	]
