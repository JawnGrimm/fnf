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

	var applied := roller.apply_push_consequences(character, result, FNFRuleSettings.new(), "Exhausted")
	assert(applied.get("ok", false), "Push consequences should apply.")
	assert(applied["condition_added"], "The caller-selected physical condition should be applied.")
	assert(applied["gear_bonus_loss"] == result["gear_banes"], "Gear banes should degrade the matching gear bonus.")
