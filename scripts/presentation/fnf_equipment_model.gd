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
	for slot_type in [ItemBase.SlotType.HEAD, ItemBase.SlotType.CHEST, ItemBase.SlotType.LEGS, ItemBase.SlotType.FEET]:
		var item: Item = items.get(slot_type)
		if item != null:
			total += item.get_armor_rating()
	return total


func get_block_armor_bonus() -> int:
	var shield: Item = items.get(ItemBase.SlotType.SHIELD)
	return shield.get_block_bonus() if shield != null else 0

func get_weapon_bonus() -> int:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	return weapon.get_gear_bonus() if weapon != null and not weapon.is_broken else 0


func degrade_armor(amount: int, shield_used: bool = false, source_is_animal: bool = false) -> int:
	var remaining := maxi(0, amount)
	var lost_total := 0
	if shield_used and remaining > 0:
		var shield: Item = items.get(ItemBase.SlotType.SHIELD)
		if shield != null and not shield.is_broken:
			var shield_loss := shield.degrade_block_bonus(remaining)
			lost_total += shield_loss
			remaining -= shield_loss
	for slot_type in [ItemBase.SlotType.HEAD, ItemBase.SlotType.CHEST, ItemBase.SlotType.LEGS, ItemBase.SlotType.FEET]:
		if remaining <= 0:
			break
		var item: Item = items.get(slot_type)
		if item == null or item.is_broken:
			continue
		if source_is_animal and item.base.traits.has("Tough"):
			continue
		var lost := item.degrade_armor(remaining)
		lost_total += lost
		remaining -= lost
	_refresh_stats()
	return lost_total


func degrade_weapon_bonus(amount: int) -> int:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	if weapon == null:
		return 0
	var lost := weapon.degrade_gear_bonus(amount)
	_refresh_stats()
	return lost


func get_weapon_damage_range() -> Vector2i:
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	if weapon == null or weapon.is_broken:
		return Vector2i(1, 1) # F&F unarmed base damage.
	return Vector2i(maxi(0, weapon.base.min_damage), maxi(weapon.base.min_damage, weapon.base.max_damage))

func _on_equipment_changed(_item: Item) -> void:
	_refresh_stats()

func _refresh_stats() -> void:
	if not is_instance_valid(stats_label):
		return
	var damage := get_weapon_damage_range()
	var weapon: Item = items.get(ItemBase.SlotType.WEAPON)
	var weapon_text := "Unarmed" if weapon == null else ("Broken Weapon" if weapon.is_broken else "Weapon")
	stats_label.text = "Armor: %d (+%d block)    %s: %d–%d damage    Gear Dice: +%d" % [
		get_total_armor(), get_block_armor_bonus(), weapon_text, damage.x, damage.y, get_weapon_bonus()
	]


## Enforce F&F-specific shield requirements before the shared equipment model accepts an item.
func equip_item(item: Item) -> int:
	if item != null and item.base.required_strength > 0:
		var actor := get_tree().current_scene
		var character_state := actor.get("player_character_state") as FNFCharacterState if actor != null else null
		if character_state == null or character_state.effective_attribute("Strength") < item.base.required_strength:
			return false
	return super.equip_item(item)


func add_item_at(item: Item, slot_type: ItemBase.SlotType) -> bool:
	if item != null and item.base.required_strength > 0:
		var actor := get_tree().current_scene
		var character_state := actor.get("player_character_state") as FNFCharacterState if actor != null else null
		if character_state != null and character_state.effective_attribute("Strength") < item.base.required_strength:
			return false
	return super.add_item_at(item, slot_type)
