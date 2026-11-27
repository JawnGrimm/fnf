class_name FnfHealingPotion
extends ItemEvent

func can_use(item: Item, user: Node) -> bool:
	return not item.vendor_item and user.has_method("apply_healing")

func on_use(item: Item, user: Node) -> bool:
	if not can_use(item, user):
		return false
	var amount := randi_range(1, 6)
	user.call("apply_healing", amount)
	item.remove(1)
	return true
