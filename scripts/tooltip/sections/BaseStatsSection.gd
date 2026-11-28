class_name BaseStatsSection
extends TooltipSection

func applies_to(item: Item) -> bool:
	return item.base.slot_type != ItemBase.SlotType.NONE or item.base.weight > 0.0 or not item.base.item_notes.is_empty() or not item.base.traits.is_empty()

func append(item: Item, tooltip) -> void:
	var base := item.base
	if base.armor > 0:
		tooltip.add_line("%s %s" % [_prefix("Armor Rating"), _suffix("%d" % item.get_armor_rating())])
	if base.block_chance > 0:
		tooltip.add_line("%s %s" % [_prefix("Block Bonus"), _suffix("+%d" % item.get_block_bonus())])
	if base.required_strength > 0:
		tooltip.add_line("%s %s" % [_prefix("Required Strength"), _suffix("%d" % base.required_strength)])
	if base.slot_type == ItemBase.SlotType.WEAPON:
		tooltip.add_line("%s %s" % [_prefix("Gear Bonus"), _suffix("+%d" % item.get_gear_bonus())])
		tooltip.add_line("%s %s" % [_prefix("Damage"), _suffix("%d" % base.min_damage)])
		if not base.grip.is_empty():
			tooltip.add_line("%s %s" % [_prefix("Grip"), _suffix(base.grip)])
		if not base.range_category.is_empty():
			tooltip.add_line("%s %s" % [_prefix("Range"), _suffix(base.range_category)])
	if base.weight > 0.0:
		tooltip.add_line("%s %s" % [_prefix("Weight"), _suffix(_format_weight(base.weight))])
	if not base.traits.is_empty():
		tooltip.add_line("%s %s" % [_prefix("Traits"), _suffix(", ".join(PackedStringArray(base.traits)))])
	if not base.item_notes.is_empty():
		tooltip.add_line("[color=#D8C9A6]%s[/color]" % base.item_notes)

func _format_weight(value: float) -> String:
	if is_equal_approx(value, 0.25):
		return "¼ item"
	if is_equal_approx(value, 0.5):
		return "½ item"
	if is_equal_approx(value, 0.75):
		return "¾ item"
	if is_equal_approx(value, roundf(value)):
		return "%d item(s)" % int(value)
	return "%.2f items" % value

func _prefix(s: String) -> String:
	return "[color=#999999]%s:[/color]" % s

func _suffix(s: String) -> String:
	return "[color=#FFFFFF]%s[/color]" % s
