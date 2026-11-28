extends SceneTree

## Run with:
## godot --headless --path . --script res://tests/test_item_catalog.gd

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_weapon_table()
	_test_armor_and_shields()
	_test_survival_gear()
	print("F&F item catalogue tests passed.")
	quit()


func _load_item(path: String, expected_id: String) -> ItemBase:
	var item := load(path) as ItemBase
	assert(item != null, "Could not load %s" % path)
	assert(item.id == expected_id, "Unexpected item ID for %s: %s" % [path, item.id])
	assert(item.icon != null, "Missing item icon for %s" % path)
	return item


func _test_weapon_table() -> void:
	var knife := _load_item("res://data/items/knife_dagger.tres", "knife_dagger")
	assert(knife.gear_bonus == 1 and knife.min_damage == 2 and knife.max_damage == 2)
	assert(knife.grip == "1H" and knife.range_category == "Engaged")
	assert(is_equal_approx(knife.weight, 0.25))

	var club := _load_item("res://data/items/club_cudgel.tres", "club_cudgel")
	assert(club.gear_bonus == 2 and club.min_damage == 1 and club.grip == "1H")

	var axe := _load_item("res://data/items/battleaxe.tres", "battleaxe")
	assert(axe.gear_bonus == 2 and axe.min_damage == 3 and axe.grip == "2H")
	assert(is_equal_approx(axe.weight, 2.0))

	var spear := _load_item("res://data/items/spear.tres", "spear")
	assert(spear.range_category == "Short" and spear.min_damage == 2)

	var rifle := _load_item("res://data/items/pennsylvania_rifle.tres", "pennsylvania_rifle")
	assert(rifle.range_category == "Long" and rifle.grip == "2H")


func _test_armor_and_shields() -> void:
	var furs := _load_item("res://data/items/layered_furs_hide_coat.tres", "layered_furs_hide_coat")
	assert(furs.armor == 1 and furs.traits.has("Warm"))

	var cuirass := _load_item("res://data/items/woven_slat_cuirass.tres", "woven_slat_cuirass")
	assert(cuirass.armor == 2 and cuirass.traits.has("Arrow-Resistant"))

	var breastplate := _load_item("res://data/items/steel_breastplate.tres", "steel_breastplate")
	assert(breastplate.armor == 3 and is_equal_approx(breastplate.weight, 2.0))

	var rawhide := _load_item("res://data/items/native_rawhide_shield.tres", "native_rawhide_shield")
	assert(rawhide.block_chance == 1)

	var iron_shield := _load_item("res://data/items/iron_bound_shield.tres", "iron_bound_shield")
	assert(iron_shield.block_chance == 2 and iron_shield.required_strength == 3)


func _test_survival_gear() -> void:
	var tinderbox := _load_item("res://data/items/tinderbox.tres", "tinderbox")
	assert(is_equal_approx(tinderbox.weight, 0.25))

	var pemmican := _load_item("res://data/items/pemmican_ration.tres", "pemmican_ration")
	assert(pemmican.stackable and is_equal_approx(pemmican.weight, 0.25))

	var backpack := _load_item("res://data/items/frontier_backpack.tres", "backpack")
	assert(is_equal_approx(backpack.weight, 0.0))
