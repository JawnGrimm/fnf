extends SceneTree

## Run with:
## godot --headless --path . --script res://tests/test_fnf_dice_pool.gd

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 91427
	var roller := FNFDicePool.new(random)
	var character := FNFCharacterState.new()
	character.attributes = {"Strength": 3, "Agility": 2, "Wits": 3, "Empathy": 2}
	character.skills = {"Force": 1, "Melee": 2, "Stamina": 0, "Marksmanship": 0, "Mobility": 0, "Stealth": 0, "Crafting": 0, "Observation": 0, "Survival": 0, "Healing": 0, "Insight": 0, "Persuasion": 0}
	character.health_current = 6
	character.health_max = 6
	character.resolve_current = 4
	character.resolve_max = 4
	character.willpower = 3

	_test_passive_roll_cannot_spend_wp(roller, character)
	_test_skill_roll_uses_separate_dice(roller, character)
	_test_push_preserves_banes_and_counts_costs(roller, character)
	_test_push_existing_result(roller)
	_test_hybrid_push_costs(roller)
	_test_colonist_resilient_mind(roller)
	_test_push_breaks_without_critical_injury(roller)
	_test_approved_recovery()

	print("F&F dice pool tests passed.")
	quit()


func _test_passive_roll_cannot_spend_wp(roller: FNFDicePool, character: FNFCharacterState) -> void:
	var before := character.willpower
	var result := roller.roll_pool(2, 1, 0, {
		"character_state": character,
		"willpower_spent": 1,
		"push": true,
		"active": false
	})
	assert(not result.get("ok", false), "Passive rolls must reject pushing.")
	assert(character.willpower == before, "Rejected rolls must not spend WP.")


func _test_skill_roll_uses_separate_dice(roller: FNFDicePool, character: FNFCharacterState) -> void:
	var result := roller.roll_skill(character, "Melee", {"gear_bonus": 2})
	assert(result.get("ok", false), "Melee roll should resolve.")
	assert(result["initial_dice"]["attribute"].size() == 3, "Strength should supply three attribute dice.")
	assert(result["initial_dice"]["skill"].size() == 2, "Melee should supply two skill dice.")
	assert(result["initial_dice"]["gear"].size() == 2, "Gear bonus should supply two gear dice.")


func _test_push_preserves_banes_and_counts_costs(roller: FNFDicePool, character: FNFCharacterState) -> void:
	var result := roller.roll_pool(2, 2, 1, {
		"character_state": character,
		"attribute_name": "Strength",
		"willpower_spent": 2,
		"advantage": 1,
		"disadvantage": 1,
		"push": true
	})
	assert(result.get("ok", false), "Pushed pool should resolve.")
	assert(result["net_advantage"] == 2, "WP Advantage and situational modifiers should cancel one-for-one.")
	assert(result["initial_dice"]["attribute"].size() == 4, "Net Advantage should add two Base Dice.")
	assert(result["initial_dice"]["skill"].size() == 2)
	assert(result["initial_dice"]["gear"].size() == 1)
	assert(result["doom_points_generated"] == 1, "Each push should generate one Doom Point.")

	for category in ["attribute", "skill", "gear"]:
		var initial: Array = result["initial_dice"][category]
		var final: Array = result["final_dice"][category]
		assert(initial.size() == final.size(), "Pushing must not change pool size.")
		for index in range(initial.size()):
			if int(initial[index]) == 1:
				assert(int(final[index]) == 1, "A bane must remain locked after a push.")

	var applied := roller.apply_push_consequences(character, result, "Exhausted")
	assert(applied.get("ok", false), "Push consequences should apply.")
	assert(applied["condition_added"], "The caller-selected physical condition should be applied.")
	assert(applied["gear_bonus_loss"] == result["gear_banes"], "Gear banes should degrade the matching gear bonus.")



func _test_colonist_resilient_mind(roller: FNFDicePool) -> void:
	var character := FNFCharacterState.new()
	character.origin = "Colonist"
	character.attributes = {"Strength": 3, "Agility": 2, "Wits": 3, "Empathy": 2}
	character.health_current = 5
	character.health_max = 5
	character.resolve_current = 5
	character.resolve_max = 5
	var pushed_result := {
		"ok": true,
		"pushed": true,
		"attribute_name": "Strength",
		"attribute_banes": 2,
		"push_track": "Health",
		"push_condition_category": "physical",
		"gear_bonus_loss": 0,
		"doom_points_generated": 1
	}
	var applied := roller.apply_push_consequences(character, pushed_result, "Battered", true)
	assert(applied["track_damage"] == 2, "Strength pushes still damage Health.")
	assert(applied["trauma_converted_to_resolve"] == 2, "Resilient Mind converts attribute trauma to Resolve stress.")
	assert(applied["attribute_trauma"] == 0, "Converted trauma must not reduce Strength.")
	assert(applied["willpower_gained"] == 0, "Converted trauma does not generate WP.")
	assert(character.health_current == 3 and character.resolve_current == 3)
	assert(character.effective_attribute("Strength") == 3)
	assert(character.get_active_condition_count("physical") == 1)


func _test_approved_recovery() -> void:
	var character := FNFCharacterState.new()
	character.attributes = {"Strength": 3, "Agility": 2, "Wits": 3, "Empathy": 2}
	character.attribute_trauma = {"Strength": 1, "Agility": 0, "Wits": 0, "Empathy": 0}
	character.health_current = 2
	character.health_max = 4
	character.resolve_current = 1
	character.resolve_max = 4
	character.add_condition("physical", "Exhausted")
	var rest := character.recover_rest_shift("physical", ["Exhausted"])
	assert(rest["ok"], "A safe rest Shift should recover an unbroken character.")
	assert(character.health_current == 3 and character.resolve_current == 2)
	assert(character.get_active_condition_count("physical") == 0)
	assert(character.effective_attribute("Strength") == 2)
	assert(character.recover_attribute_trauma_after_quarter_day())
	assert(character.effective_attribute("Strength") == 3, "A Quarter Day should clear all attribute trauma.")



func _test_push_breaks_without_critical_injury(roller: FNFDicePool) -> void:
	var character := FNFCharacterState.new()
	character.attributes = {"Strength": 1, "Agility": 2, "Wits": 3, "Empathy": 2}
	character.health_current = 1
	character.health_max = 4
	character.resolve_current = 4
	character.resolve_max = 4
	character.add_condition("physical", "Exhausted")
	character.add_condition("physical", "Battered")
	character.add_condition("physical", "Wounded")
	var criticals: Array[String] = []
	character.critical_injury_required.connect(func(category: String): criticals.append(category))
	var pushed_result := {
		"ok": true,
		"pushed": true,
		"attribute_name": "Strength",
		"attribute_banes": 1,
		"push_track": "Health",
		"push_condition_category": "physical",
		"gear_bonus_loss": 0,
		"doom_points_generated": 1
	}
	var applied := roller.apply_push_consequences(character, pushed_result, "Wounded")
	assert(applied["ok"])
	assert(character.is_broken, "A fourth physical Condition and zero tracks/attributes must break the character.")
	assert(character.health_current == 0)
	assert(character.effective_attribute("Strength") == 0)
	assert(criticals.is_empty(), "A character broken by their own push does not suffer a critical injury.")
	var blocked_roll := roller.roll_skill(character, "Force")
	assert(not blocked_roll.get("ok", false), "Broken characters cannot make ordinary skill rolls.")



func _test_hybrid_push_costs(roller: FNFDicePool) -> void:
	var character := FNFCharacterState.new()
	character.attributes = {"Strength": 3, "Agility": 2, "Wits": 3, "Empathy": 2}
	character.health_current = 5
	character.health_max = 5
	character.resolve_current = 5
	character.resolve_max = 5
	var pushed_result := {
		"ok": true,
		"pushed": true,
		"attribute_name": "Strength",
		"attribute_banes": 2,
		"push_track": "Health",
		"push_condition_category": "physical",
		"gear_bonus_loss": 0,
		"doom_points_generated": 1
	}
	var applied := roller.apply_push_consequences(character, pushed_result, "Exhausted")
	assert(applied["track_damage"] == 2, "Each Attribute Die bane causes Health damage on a Strength roll.")
	assert(applied["attribute_trauma"] == 2, "Each Attribute Die bane also causes attribute trauma.")
	assert(applied["willpower_gained"] == 2, "Each point of actual attribute trauma generates WP.")
	assert(character.health_current == 3)
	assert(character.effective_attribute("Strength") == 1)
	assert(character.willpower == 2, "WP is capped by current Wits.")

func _test_push_existing_result(roller: FNFDicePool) -> void:
	var previous := {
		"ok": true,
		"active": true,
		"pushed": false,
		"attribute_name": "Strength",
		"final_dice": {"attribute": [1, 4], "skill": [2], "gear": [5]}
	}
	var result := roller.push_result(previous)
	assert(result["ok"] and result["pushed"])
	assert(result["final_dice"]["attribute"][0] == 1, "Previously rolled 1s stay locked.")
	assert(result["final_dice"]["attribute"].size() == 2)
	assert(result["final_dice"]["skill"].size() == 1)
	assert(result["final_dice"]["gear"].size() == 1)
	assert(not roller.push_result(result)["ok"], "A roll cannot be pushed twice.")
