extends RefCounted
class_name FNFDicePool

## F&F's color-coded D6 pool roller.
## Attribute, skill, and gear dice remain separate so pushed-roll costs can
## be resolved by their source instead of treating every die as interchangeable.

const SKILL_ATTRIBUTES := {
	"Force": "Strength",
	"Melee": "Strength",
	"Stamina": "Strength",
	"Marksmanship": "Agility",
	"Mobility": "Agility",
	"Stealth": "Agility",
	"Crafting": "Wits",
	"Observation": "Wits",
	"Survival": "Wits",
	"Healing": "Empathy",
	"Insight": "Empathy",
	"Persuasion": "Empathy"
}

var rng: RandomNumberGenerator


func _init(random_number_generator: RandomNumberGenerator = null) -> void:
	rng = random_number_generator if random_number_generator != null else RandomNumberGenerator.new()
	if random_number_generator == null:
		rng.randomize()


## Roll a named F&F skill using the character's current attribute, skill,
## condition penalties, and optional gear bonus/modifiers.
##
## Options:
##   gear_bonus: int
##   modifier: int (general situational modifier)
##   advantage: int / disadvantage: int (situational dice modifiers)
##   willpower_spent: int (0-3; declared before rolling)
##   active: bool (defaults true; passive rolls cannot be pushed)
##   push: bool (perform the one allowed push)
##   allow_broken: bool (specialty exception; broken rolls still cannot be pushed)
func roll_skill(character: FNFCharacterState, skill_name: String, options: Dictionary = {}) -> Dictionary:
	if character == null:
		return _error_result("A character state is required.")
	if character.is_broken and not bool(options.get("allow_broken", false)):
		return _error_result("Broken characters cannot make skill rolls.")
	if not SKILL_ATTRIBUTES.has(skill_name):
		return _error_result("Unknown F&F skill: %s" % skill_name)

	var attribute_name: String = SKILL_ATTRIBUTES[skill_name]
	var attribute_dice := character.effective_attribute(attribute_name)
	var skill_dice := maxi(0, int(character.skills.get(skill_name, 0)))
	var gear_dice := maxi(0, int(options.get("gear_bonus", 0)))
	var combined_options := options.duplicate()
	combined_options["modifier"] = int(options.get("modifier", 0)) + character.get_skill_penalty(attribute_name)
	combined_options["character_state"] = character
	combined_options["attribute_name"] = attribute_name
	combined_options["skill_name"] = skill_name
	return roll_pool(attribute_dice, skill_dice, gear_dice, combined_options)


## Roll a custom pool. Counts are kept separate in the result:
## attribute dice (Base Dice), skill dice, and gear dice.
func roll_pool(attribute_dice: int, skill_dice: int, gear_dice: int, options: Dictionary = {}) -> Dictionary:
	var character: FNFCharacterState = options.get("character_state") as FNFCharacterState
	var attribute_name := str(options.get("attribute_name", ""))
	var active := bool(options.get("active", true))
	var should_push := bool(options.get("push", false))
	var wp_spent := int(options.get("willpower_spent", 0))
	var advantage := maxi(0, int(options.get("advantage", 0)))
	var disadvantage := maxi(0, int(options.get("disadvantage", 0)))
	var modifier := int(options.get("modifier", 0))

	if character != null and character.is_broken:
		if not bool(options.get("allow_broken", false)):
			return _error_result("Broken characters cannot make skill rolls.")
		if should_push:
			return _error_result("A Broken character cannot push a roll.")
	if should_push and not active:
		return _error_result("Passive rolls cannot be pushed.")
	if attribute_dice < 0 or skill_dice < 0 or gear_dice < 0:
		return _error_result("Dice pool counts cannot be negative.")
	if wp_spent < 0 or wp_spent > 3:
		return _error_result("You may spend between 0 and 3 WP on one roll.")
	if wp_spent > 0:
		if character == null:
			return _error_result("Willpower spending requires a character state.")
		if not character.spend_willpower(wp_spent):
			return _error_result("Not enough Willpower Points.")

	# Advantage and Disadvantage cancel one-for-one. WP-funded Advantage
	# contributes +1 Base Die per WP, up to the F&F limit of 3 WP per roll.
	var net_advantage := advantage + wp_spent - disadvantage
	var base_count := attribute_dice
	var skill_count := skill_dice
	var gear_count := gear_dice

	if net_advantage > 0:
		base_count += net_advantage
	elif net_advantage < 0:
		var removed := _remove_dice(skill_count, gear_count, base_count, -net_advantage)
		skill_count = removed["skill"]
		gear_count = removed["gear"]
		base_count = removed["attribute"]

	# General positive modifiers add Skill Dice. Negative modifiers remove
	# Skill Dice first, then Gear Dice, then Attribute/Base Dice.
	if modifier > 0:
		skill_count += modifier
	elif modifier < 0:
		var removed_modifier := _remove_dice(skill_count, gear_count, base_count, -modifier)
		skill_count = removed_modifier["skill"]
		gear_count = removed_modifier["gear"]
		base_count = removed_modifier["attribute"]

	var initial := {
		"attribute": _roll_dice(base_count),
		"skill": _roll_dice(skill_count),
		"gear": _roll_dice(gear_count)
	}
	var final_dice := _copy_dice(initial)
	var initial_successes := _count_successes(initial)
	var pushed := false

	if should_push:
		final_dice = _push_dice(initial)
		pushed = true

	var successes := _count_successes(final_dice)
	var attribute_banes := _count_banes(final_dice["attribute"])
	var skill_banes := _count_banes(final_dice["skill"])
	var gear_banes := _count_banes(final_dice["gear"])
	var mental_roll := attribute_name == "Wits" or attribute_name == "Empathy"

	return {
		"ok": true,
		"attribute_name": attribute_name,
		"skill_name": str(options.get("skill_name", "")),
		"initial_dice": initial,
		"final_dice": final_dice,
		"initial_successes": initial_successes,
		"successes": successes,
		"succeeded": successes > 0,
		"pushed": pushed,
		"active": active,
		"willpower_spent": wp_spent,
		"net_advantage": net_advantage,
		"attribute_banes": attribute_banes if pushed else 0,
		"skill_banes": skill_banes if pushed else 0,
		"gear_banes": gear_banes if pushed else 0,
		"push_track": "Resolve" if mental_roll else "Health",
		"push_condition_category": ("mental" if mental_roll else "physical") if pushed else "",
		"push_track_damage": attribute_banes if pushed else 0,
		"attribute_trauma": attribute_banes if pushed else 0,
		"willpower_gained_before_cap": attribute_banes if pushed else 0,
		"gear_bonus_loss": gear_banes if pushed else 0,
		"doom_points_generated": 1 if pushed else 0
	}


## Push a previously resolved active roll. Existing 1s remain locked and
## every other die is rerolled; this method never spends WP a second time.
func push_result(previous_result: Dictionary) -> Dictionary:
	if not bool(previous_result.get("ok", false)):
		return _error_result("A successful initial roll result is required.")
	if not bool(previous_result.get("active", false)):
		return _error_result("Passive rolls cannot be pushed.")
	if bool(previous_result.get("pushed", false)):
		return _error_result("A roll can only be pushed once.")
	var final_dice := _push_dice(previous_result.get("final_dice", {}))
	var result := previous_result.duplicate(true)
	var successes := _count_successes(final_dice)
	var attribute_name := str(result.get("attribute_name", ""))
	var mental_roll := attribute_name == "Wits" or attribute_name == "Empathy"
	result["final_dice"] = final_dice
	result["successes"] = successes
	result["succeeded"] = successes > 0
	result["pushed"] = true
	result["attribute_banes"] = _count_banes(final_dice["attribute"])
	result["skill_banes"] = _count_banes(final_dice["skill"])
	result["gear_banes"] = _count_banes(final_dice["gear"])
	result["push_track"] = "Resolve" if mental_roll else "Health"
	result["push_condition_category"] = "mental" if mental_roll else "physical"
	result["push_track_damage"] = int(result["attribute_banes"])
	result["attribute_trauma"] = int(result["attribute_banes"])
	result["willpower_gained_before_cap"] = int(result["attribute_banes"])
	result["gear_bonus_loss"] = int(result["gear_banes"])
	result["doom_points_generated"] = 1
	return result


## Apply the locked push costs after the action resolves. The caller must
## supply the player's Condition choice. Colonists may opt into Resilient Mind.
func apply_push_consequences(character: FNFCharacterState, result: Dictionary, chosen_condition: String = "", use_resilient_mind: bool = false) -> Dictionary:
	if character == null or not bool(result.get("ok", false)) or not bool(result.get("pushed", false)):
		return {"ok": false, "reason": "A valid pushed roll and character are required."}

	var attribute_name := str(result.get("attribute_name", ""))
	var banes := maxi(0, int(result.get("attribute_banes", 0)))
	var condition_category := str(result.get("push_condition_category", ""))
	var condition_added := false
	if not chosen_condition.is_empty() and not condition_category.is_empty():
		condition_added = character.add_condition(condition_category, chosen_condition, true)

	var convert_trauma := use_resilient_mind and character.origin == "Colonist"
	var consequence := character.apply_push_attribute_banes(
		attribute_name,
		banes,
		str(result.get("push_track", "Health")) == "Resolve",
		convert_trauma
	)

	return {
		"ok": true,
		"track_damage": int(consequence.get("track_damage", 0)),
		"attribute_trauma": int(consequence.get("attribute_trauma", 0)),
		"trauma_converted_to_resolve": int(consequence.get("trauma_converted_to_resolve", 0)),
		"willpower_gained": int(consequence.get("willpower_gained", 0)),
		"condition_category": condition_category,
		"condition_added": condition_added,
		"gear_bonus_loss": int(result.get("gear_bonus_loss", 0)),
		"doom_points_generated": int(result.get("doom_points_generated", 0))
	}

func _roll_dice(count: int) -> Array[int]:
	var dice: Array[int] = []
	for _index in range(maxi(0, count)):
		dice.append(rng.randi_range(1, 6))
	return dice


func _push_dice(dice: Dictionary) -> Dictionary:
	var pushed := _copy_dice(dice)
	for category in ["attribute", "skill", "gear"]:
		var values: Array = pushed[category]
		for index in range(values.size()):
			if values[index] != 1:
				values[index] = rng.randi_range(1, 6)
	return pushed


func _copy_dice(dice: Dictionary) -> Dictionary:
	return {
		"attribute": (dice.get("attribute", []) as Array).duplicate(),
		"skill": (dice.get("skill", []) as Array).duplicate(),
		"gear": (dice.get("gear", []) as Array).duplicate()
	}


func _count_successes(dice: Dictionary) -> int:
	var total := 0
	for category in ["attribute", "skill", "gear"]:
		for value in dice[category]:
			if int(value) == 6:
				total += 1
	return total


func _count_banes(dice: Array) -> int:
	var total := 0
	for value in dice:
		if int(value) == 1:
			total += 1
	return total


func _remove_dice(skill_count: int, gear_count: int, attribute_count: int, amount: int) -> Dictionary:
	var remaining := amount
	var remove_skill := mini(skill_count, remaining)
	skill_count -= remove_skill
	remaining -= remove_skill

	var remove_gear := mini(gear_count, remaining)
	gear_count -= remove_gear
	remaining -= remove_gear

	var remove_attribute := mini(attribute_count, remaining)
	attribute_count -= remove_attribute
	return {"skill": skill_count, "gear": gear_count, "attribute": attribute_count}


func _error_result(message: String) -> Dictionary:
	return {"ok": false, "error": message}
