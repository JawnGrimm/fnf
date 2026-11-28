extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_initiative_and_action_refresh()
	_test_two_fast_actions()
	_test_slow_plus_fast_actions()
	_test_out_of_turn_block_costs_action()
	if failures == 0:
		print("FNFCombatEncounter tests passed.")
		quit(0)
	else:
		push_error("%d FNFCombatEncounter test(s) failed." % failures)
		quit(1)


func _make_entry(combatant_id: String, side: String) -> Dictionary:
	return {
		"id": combatant_id,
		"name": combatant_id.capitalize(),
		"side": side,
		"state": null,
		"grid": Vector2.ZERO
	}


func _new_encounter() -> FNFCombatEncounter:
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var encounter := FNFCombatEncounter.new(rng)
	var entries: Array[Dictionary] = [
		_make_entry("player", "player"),
		_make_entry("wolf", "enemy")
	]
	assert(encounter.start_encounter(entries))
	return encounter


func _test_initiative_and_action_refresh() -> void:
	var encounter := _new_encounter()
	var first_order := encounter.initiative_order.duplicate()
	assert(first_order.size() == 2)
	assert(int(encounter.get_combatant(first_order[0])["initiative"]) < int(encounter.get_combatant(first_order[1])["initiative"]))
	var first_id := encounter.get_current_combatant_id()
	assert(encounter.spend_action(first_id, FNFCombatEncounter.FAST))
	assert(encounter.spend_action(first_id, FNFCombatEncounter.FAST))
	encounter.finish_turn()
	encounter.finish_turn()
	assert(encounter.round_number == 2)
	assert(encounter.initiative_order == first_order)
	for combatant_id in encounter.initiative_order:
		assert(int(encounter.get_remaining_actions(combatant_id)["total"]) == 2)


func _test_two_fast_actions() -> void:
	var encounter := _new_encounter()
	var actor := encounter.get_current_combatant_id()
	assert(encounter.can_spend_action(actor, FNFCombatEncounter.FAST))
	assert(encounter.spend_action(actor, FNFCombatEncounter.FAST))
	assert(encounter.spend_action(actor, FNFCombatEncounter.FAST))
	assert(not encounter.can_spend_action(actor, FNFCombatEncounter.FAST))
	assert(not encounter.can_spend_action(actor, FNFCombatEncounter.SLOW))


func _test_slow_plus_fast_actions() -> void:
	var encounter := _new_encounter()
	var actor := encounter.get_current_combatant_id()
	assert(encounter.spend_action(actor, FNFCombatEncounter.SLOW))
	assert(encounter.can_spend_action(actor, FNFCombatEncounter.FAST))
	assert(encounter.spend_action(actor, FNFCombatEncounter.FAST))
	assert(not encounter.can_spend_action(actor, FNFCombatEncounter.SLOW))
	assert(not encounter.can_spend_action(actor, FNFCombatEncounter.FAST))


func _test_out_of_turn_block_costs_action() -> void:
	var encounter := _new_encounter()
	var current_id := encounter.get_current_combatant_id()
	var defender_id := "player" if current_id == "wolf" else "wolf"
	assert(encounter.can_spend_action(defender_id, FNFCombatEncounter.FAST, true))
	assert(encounter.spend_action(defender_id, FNFCombatEncounter.FAST, true))
	assert(not encounter.can_spend_action(defender_id, FNFCombatEncounter.FAST, true))
	assert(int(encounter.get_remaining_actions(defender_id)["total"]) == 1)
