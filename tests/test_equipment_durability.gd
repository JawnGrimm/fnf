extends SceneTree

## Run with:
## godot --headless --path . --script res://tests/test_equipment_durability.gd

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_weapon_gear_bonus_wear()
	_test_armor_rating_wear()
	print("F&F equipment durability tests passed.")
	quit()


func _test_weapon_gear_bonus_wear() -> void:
	var weapon_base := ItemBase.new()
	weapon_base.name = "Test Knife"
	weapon_base.gear_bonus = 1
	weapon_base.min_damage = 2
	weapon_base.max_damage = 2
	var weapon := Item.new(weapon_base)
	assert(weapon.get_gear_bonus() == 1)
	assert(weapon.degrade_gear_bonus(1) == 1)
	assert(weapon.get_gear_bonus() == 0)
	assert(weapon.is_broken, "A weapon whose gear bonus reaches zero should break.")
	var saved := weapon.serialize()
	var restored := Item.new(weapon_base)
	restored.deserialize(saved)
	assert(restored.is_broken)
	assert(restored.get_gear_bonus() == 0)


func _test_armor_rating_wear() -> void:
	var armor_base := ItemBase.new()
	armor_base.name = "Test Vest"
	armor_base.armor = 2
	var armor := Item.new(armor_base)
	assert(armor.get_armor_rating() == 2)
	assert(armor.degrade_armor(1) == 1)
	assert(armor.get_armor_rating() == 1)
	assert(armor.degrade_armor(1) == 1)
	assert(armor.get_armor_rating() == 0)
	assert(armor.is_broken, "Armor should break when its rating reaches zero.")
