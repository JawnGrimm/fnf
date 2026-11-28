extends RefCounted
class_name FNFCombatEncounter

## Rules-facing combat turn state. Presentation and AI decide what to do;
## this class owns initiative, round refreshes, and action expenditure.

signal encounter_started
signal encounter_ended(reason: String)
signal round_started(round_number: int)
signal turn_started(combatant_id: String)
signal state_changed

const SLOW := "slow"
const FAST := "fast"
const MAX_INITIATIVE_CARDS := 10

var rng: RandomNumberGenerator
var combatants: Dictionary = {}
var initiative_order: Array[String] = []
var current_turn_index := -1
var round_number := 0
var active := false
var end_reason := ""


func _init(random_number_generator: RandomNumberGenerator = null) -> void:
	rng = random_number_generator if random_number_generator != null else RandomNumberGenerator.new()
	if random_number_generator == null:
		rng.randomize()


## Entries require id, name, side, and may include state, grid, actor, is_player.
## Initiative is drawn once from a shuffled 1-10 deck and never redrawn.
func start_encounter(entries: Array[Dictionary]) -> bool:
	if active or entries.size() < 2 or entries.size() > MAX_INITIATIVE_CARDS:
		return false

	var available_cards: Array[int] = []
	for card in range(1, MAX_INITIATIVE_CARDS + 1):
		available_cards.append(card)
	for index in range(available_cards.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var temporary := available_cards[index]
		available_cards[index] = available_cards[swap_index]
		available_cards[swap_index] = temporary

	combatants.clear()
	initiative_order.clear()
	var seen_ids: Dictionary = {}
	for index in range(entries.size()):
		var entry := entries[index].duplicate()
		var combatant_id := str(entry.get("id", ""))
		var side := str(entry.get("side", ""))
		if combatant_id.is_empty() or side.is_empty() or seen_ids.has(combatant_id):
			combatants.clear()
			initiative_order.clear()
			return false
		seen_ids[combatant_id] = true
		entry["initiative"] = available_cards[index]
		entry["actions_spent"] = 0
		entry["slow_actions_spent"] = 0
		entry["fast_actions_spent"] = 0
		entry["alive"] = bool(entry.get("alive", true))
		entry["prone"] = bool(entry.get("prone", false))
		combatants[combatant_id] = entry
		initiative_order.append(combatant_id)

	initiative_order.sort_custom(func(left: String, right: String) -> bool:
		return int(combatants[left]["initiative"]) < int(combatants[right]["initiative"])
	)
	active = true
	end_reason = ""
	round_number = 1
	current_turn_index = 0
	_reset_round_actions()
	_seek_active_turn()
	if not active:
		return false
	encounter_started.emit()
	round_started.emit(round_number)
	turn_started.emit(get_current_combatant_id())
	state_changed.emit()
	return true


func can_spend_action(combatant_id: String, action_type: String, allow_out_of_turn: bool = false) -> bool:
	if not active or not combatants.has(combatant_id):
		return false
	if action_type != SLOW and action_type != FAST:
		return false
	if not allow_out_of_turn and combatant_id != get_current_combatant_id():
		return false
	var combatant: Dictionary = combatants[combatant_id]
	if not _is_available(combatant):
		return false
	var spent := int(combatant["actions_spent"])
	if spent >= 2:
		return false
	if action_type == SLOW:
		return int(combatant["slow_actions_spent"]) == 0
	# One Slow + one Fast, or two Fast actions.
	var fast_limit := 2 if int(combatant["slow_actions_spent"]) == 0 else 1
	return int(combatant["fast_actions_spent"]) < fast_limit


func spend_action(combatant_id: String, action_type: String, allow_out_of_turn: bool = false) -> bool:
	if not can_spend_action(combatant_id, action_type, allow_out_of_turn):
		return false
	var combatant: Dictionary = combatants[combatant_id]
	combatant["actions_spent"] = int(combatant["actions_spent"]) + 1
	if action_type == SLOW:
		combatant["slow_actions_spent"] = int(combatant["slow_actions_spent"]) + 1
	else:
		combatant["fast_actions_spent"] = int(combatant["fast_actions_spent"]) + 1
	combatants[combatant_id] = combatant
	state_changed.emit()
	return true


func get_remaining_actions(combatant_id: String) -> Dictionary:
	var actions_spent := 2
	if combatants.has(combatant_id):
		actions_spent = int(combatants[combatant_id].get("actions_spent", 2))
	return {
		"slow": can_spend_action(combatant_id, SLOW, true),
		"fast": can_spend_action(combatant_id, FAST, true),
		"total": maxi(0, 2 - actions_spent)
	}


func finish_turn() -> void:
	if not active:
		return
	if _finish_if_one_side_is_out():
		return
	current_turn_index += 1
	if current_turn_index >= initiative_order.size():
		round_number += 1
		current_turn_index = 0
		_reset_round_actions()
		round_started.emit(round_number)
	_seek_active_turn()
	if active:
		turn_started.emit(get_current_combatant_id())
	state_changed.emit()


func get_current_combatant_id() -> String:
	if not active or current_turn_index < 0 or current_turn_index >= initiative_order.size():
		return ""
	return initiative_order[current_turn_index]


func get_current_combatant() -> Dictionary:
	return get_combatant(get_current_combatant_id())


func get_combatant(combatant_id: String) -> Dictionary:
	if not combatants.has(combatant_id):
		return {}
	return combatants[combatant_id]


func get_order_snapshot() -> Array[Dictionary]:
	var snapshot: Array[Dictionary] = []
	for combatant_id in initiative_order:
		var entry: Dictionary = combatants[combatant_id]
		var actions := get_remaining_actions(combatant_id)
		snapshot.append({
			"id": combatant_id,
			"name": str(entry.get("name", combatant_id)),
			"side": str(entry.get("side", "")),
			"initiative": int(entry.get("initiative", 0)),
			"is_current": combatant_id == get_current_combatant_id(),
			"slow_available": bool(actions["slow"]),
			"fast_available": bool(actions["fast"]),
			"actions_remaining": int(actions["total"]),
			"slow_spent": int(entry.get("slow_actions_spent", 0)),
			"fast_spent": int(entry.get("fast_actions_spent", 0)),
			"prone": bool(entry.get("prone", false))
		})
	return snapshot


func set_position(combatant_id: String, grid_position: Vector2) -> void:
	if not combatants.has(combatant_id):
		return
	var entry: Dictionary = combatants[combatant_id]
	entry["grid"] = grid_position
	combatants[combatant_id] = entry
	state_changed.emit()


func set_prone(combatant_id: String, is_prone: bool) -> void:
	if not combatants.has(combatant_id):
		return
	var entry: Dictionary = combatants[combatant_id]
	entry["prone"] = is_prone
	combatants[combatant_id] = entry
	state_changed.emit()


func set_alive(combatant_id: String, is_alive: bool) -> void:
	if not combatants.has(combatant_id):
		return
	var entry: Dictionary = combatants[combatant_id]
	entry["alive"] = is_alive
	combatants[combatant_id] = entry
	if active:
		_finish_if_one_side_is_out()
	state_changed.emit()


func end_encounter(reason: String = "Combat ended") -> void:
	if not active:
		return
	active = false
	end_reason = reason
	current_turn_index = -1
	encounter_ended.emit(reason)
	state_changed.emit()


func _reset_round_actions() -> void:
	for combatant_id in combatants:
		var entry: Dictionary = combatants[combatant_id]
		entry["actions_spent"] = 0
		entry["slow_actions_spent"] = 0
		entry["fast_actions_spent"] = 0
		combatants[combatant_id] = entry


func _seek_active_turn() -> void:
	if initiative_order.is_empty():
		end_encounter("No combatants remain.")
		return
	for _attempt in range(initiative_order.size()):
		if current_turn_index >= initiative_order.size():
			current_turn_index = 0
		var combatant_id := initiative_order[current_turn_index]
		if _is_available(combatants[combatant_id]):
			return
		current_turn_index += 1
	end_encounter("All combatants are incapacitated.")


func _is_available(combatant: Dictionary) -> bool:
	if not bool(combatant.get("alive", true)):
		return false
	var state := combatant.get("state") as FNFCharacterState
	return state == null or not state.is_broken


func _finish_if_one_side_is_out() -> bool:
	var active_sides: Dictionary = {}
	for combatant_id in combatants:
		var entry: Dictionary = combatants[combatant_id]
		if _is_available(entry):
			active_sides[str(entry.get("side", ""))] = true
	if active_sides.size() <= 1:
		var reason := "The encounter is over."
		if active_sides.is_empty():
			reason = "Everyone is incapacitated."
		else:
			for combatant_id in combatants:
				var entry: Dictionary = combatants[combatant_id]
				if not _is_available(entry):
					continue
				reason = "%s prevail." % str(entry.get("side", "Combatants")).capitalize()
				break
		end_encounter(reason)
		return true
	return false
