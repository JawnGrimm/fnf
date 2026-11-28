extends Resource
class_name FNFCharacterState

## Authoritative F&F character state. Presentation observes this Resource.

signal state_changed
signal broken(reason: String)
signal critical_injury_required(category: String)

const ATTRIBUTES := ["Strength", "Agility", "Wits", "Empathy"]
const SKILLS := ["Force", "Melee", "Stamina", "Marksmanship", "Mobility", "Stealth", "Crafting", "Observation", "Survival", "Healing", "Insight", "Persuasion"]
const PHYSICAL_CONDITIONS := ["Exhausted", "Battered", "Wounded"]
const MENTAL_CONDITIONS := ["Angry", "Scared", "Disheartened"]
const ENVIRONMENTAL_CONDITIONS := ["Starving", "Dehydrated", "Sleepless", "Hypothermic"]

@export var character_name: String = ""
@export var player_name: String = ""
@export_enum("Colonist", "Native", "Maroon") var origin: String = "Colonist"
@export_enum("Soldier", "Spy", "Leader", "Healer", "Scout") var character_class: String = "Soldier"
@export var faction: String = ""
@export var experience: int = 0
@export var experience_to_next: int = 5

@export var attributes: Dictionary = {"Strength": 2, "Agility": 2, "Wits": 2, "Empathy": 2}
@export var attribute_trauma: Dictionary = {"Strength": 0, "Agility": 0, "Wits": 0, "Empathy": 0}
@export var skills: Dictionary = {"Force": 0, "Melee": 0, "Stamina": 0, "Marksmanship": 0, "Mobility": 0, "Stealth": 0, "Crafting": 0, "Observation": 0, "Survival": 0, "Healing": 0, "Insight": 0, "Persuasion": 0}

@export var health_current: int = 4
@export var health_max: int = 4
@export var resolve_current: int = 4
@export var resolve_max: int = 4
@export var willpower: int = 0

@export var physical_conditions: Dictionary = {"Exhausted": 0, "Battered": 0, "Wounded": 0}
@export var mental_conditions: Dictionary = {"Angry": 0, "Scared": 0, "Disheartened": 0}
@export var environmental_conditions: Dictionary = {"Starving": 0, "Dehydrated": 0, "Sleepless": 0, "Hypothermic": 0}
@export var critical_injuries: Array[Dictionary] = []

@export var talents: Array[String] = []
@export var magic_specialties: Array[String] = []
@export var pride: String = ""
@export var weakness: String = ""
@export var dark_secret: String = ""
@export var big_dream: String = ""
@export var relationships: Array[String] = []
@export var buddy: String = ""

@export var is_broken: bool = false
@export var break_reason: String = ""

func initialize_derived_tracks() -> void:
	health_max = ceili(float(int(attributes.get("Strength", 1)) + int(attributes.get("Agility", 1))) / 2.0) + 1
	resolve_max = ceili(float(int(attributes.get("Wits", 1)) + int(attributes.get("Empathy", 1))) / 2.0) + 1
	health_current = health_max
	resolve_current = resolve_max
	_clamp_willpower()
	state_changed.emit()

func effective_attribute(attribute_name: String) -> int:
	if not ATTRIBUTES.has(attribute_name):
		return 0
	return maxi(0, int(attributes.get(attribute_name, 0)) - int(attribute_trauma.get(attribute_name, 0)))

func get_skill_penalty(attribute_name: String) -> int:
	if attribute_name == "Strength" or attribute_name == "Agility":
		return -_active_count(physical_conditions)
	if attribute_name == "Wits" or attribute_name == "Empathy":
		return -_active_count(mental_conditions)
	return 0

func get_skill_pool(attribute_name: String, skill_name: String, gear_bonus: int = 0, modifier: int = 0) -> int:
	if not SKILLS.has(skill_name):
		return 0
	return maxi(0, effective_attribute(attribute_name) + int(skills.get(skill_name, 0)) + gear_bonus + modifier + get_skill_penalty(attribute_name))

func get_active_condition_count(category: String) -> int:
	match category:
		"physical": return _active_count(physical_conditions)
		"mental": return _active_count(mental_conditions)
		"environmental": return _active_count(environmental_conditions)
	return 0

func add_condition(category: String, condition_name: String, suppress_critical_injury: bool = false) -> bool:
	var conditions: Dictionary
	match category:
		"physical":
			conditions = physical_conditions
			if not PHYSICAL_CONDITIONS.has(condition_name): return false
		"mental":
			conditions = mental_conditions
			if not MENTAL_CONDITIONS.has(condition_name): return false
		"environmental":
			conditions = environmental_conditions
			if not ENVIRONMENTAL_CONDITIONS.has(condition_name): return false
		_: return false
	conditions[condition_name] = int(conditions.get(condition_name, 0)) + 1
	if category != "environmental" and _active_count(conditions) > 3:
		_break_character("%s condition limit reached" % category)
		if not suppress_critical_injury:
			critical_injury_required.emit(category)
	state_changed.emit()
	return true

func clear_condition(category: String, condition_name: String) -> bool:
	var conditions: Dictionary
	match category:
		"physical": conditions = physical_conditions
		"mental": conditions = mental_conditions
		"environmental": conditions = environmental_conditions
		_: return false
	var current_count := int(conditions.get(condition_name, 0))
	if current_count <= 0:
		return false
	conditions[condition_name] = current_count - 1
	_refresh_broken_status()
	state_changed.emit()
	return true

func apply_health_damage(amount: int, suppress_critical_injury: bool = false) -> int:
	var applied := mini(health_current, maxi(0, amount))
	health_current -= applied
	if health_current <= 0 and applied > 0:
		_break_character("Health reduced to zero")
		if not suppress_critical_injury:
			critical_injury_required.emit("physical")
	state_changed.emit()
	return applied

func apply_resolve_damage(amount: int, suppress_critical_injury: bool = false) -> int:
	var applied := mini(resolve_current, maxi(0, amount))
	resolve_current -= applied
	if resolve_current <= 0 and applied > 0:
		_break_character("Resolve reduced to zero")
		if not suppress_critical_injury:
			critical_injury_required.emit("mental")
	state_changed.emit()
	return applied

func set_health_current(value: int) -> void:
	var was_above_zero := health_current > 0
	health_current = clampi(value, 0, health_max)
	if health_current <= 0:
		_break_character("Health reduced to zero")
		if was_above_zero:
			critical_injury_required.emit("physical")
	state_changed.emit()


func set_resolve_current(value: int) -> void:
	var was_above_zero := resolve_current > 0
	resolve_current = clampi(value, 0, resolve_max)
	if resolve_current <= 0:
		_break_character("Resolve reduced to zero")
		if was_above_zero:
			critical_injury_required.emit("mental")
	state_changed.emit()

## Caller explicitly selects the condition; this method never guesses which one.
func apply_external_physical_damage(amount: int, condition_name: String, damage_causes_condition: bool) -> int:
	var applied := apply_health_damage(amount)
	if applied > 0 and damage_causes_condition and not condition_name.is_empty():
		for _point in range(applied):
			add_condition("physical", condition_name)
	return applied

func apply_attribute_trauma(attribute_name: String, amount: int, suppress_critical_injury: bool = false) -> int:
	if not ATTRIBUTES.has(attribute_name): return 0
	var applied := mini(effective_attribute(attribute_name), maxi(0, amount))
	attribute_trauma[attribute_name] = int(attribute_trauma.get(attribute_name, 0)) + applied
	if effective_attribute(attribute_name) <= 0 and applied > 0:
		_break_character("%s reduced to zero by trauma" % attribute_name)
		if not suppress_critical_injury:
			if attribute_name == "Strength":
				critical_injury_required.emit("physical")
			elif attribute_name == "Wits":
				critical_injury_required.emit("mental")
	_clamp_willpower()
	state_changed.emit()
	return applied

## Apply the locked hybrid push cost. Colonist Resilient Mind may convert
## attribute trauma into additional Resolve stress instead of attribute loss.
func apply_push_attribute_banes(attribute_name: String, attribute_die_banes: int, is_mental_skill: bool, convert_trauma_to_resolve: bool = false) -> Dictionary:
	var banes := maxi(0, attribute_die_banes)
	var track_damage := apply_resolve_damage(banes, true) if is_mental_skill else apply_health_damage(banes, true)
	var trauma := 0
	var converted_resolve_damage := 0
	if convert_trauma_to_resolve:
		converted_resolve_damage = apply_resolve_damage(mini(effective_attribute(attribute_name), banes), true)
	else:
		trauma = apply_attribute_trauma(attribute_name, banes, true)
	var before_wp := willpower
	willpower = mini(get_willpower_max(), willpower + trauma)
	var wp_gained := willpower - before_wp
	state_changed.emit()
	return {
		"track_damage": track_damage,
		"attribute_trauma": trauma,
		"trauma_converted_to_resolve": converted_resolve_damage,
		"willpower_gained": wp_gained,
		"willpower_total": willpower
	}

func get_willpower_max() -> int:
	return effective_attribute("Wits")

func spend_willpower(amount: int) -> bool:
	var cost := maxi(0, amount)
	if cost > willpower: return false
	willpower -= cost
	state_changed.emit()
	return true

func heal_health(amount: int) -> int:
	var restored := mini(health_max - health_current, maxi(0, amount))
	health_current += restored
	state_changed.emit()
	return restored

func restore_resolve(amount: int) -> int:
	var restored := mini(resolve_max - resolve_current, maxi(0, amount))
	resolve_current += restored
	state_changed.emit()
	return restored

## A safe rest Shift restores 1 Health and 1 Resolve and clears the
## caller-selected Condition(s). Pass two names and secured_colonial_rest=true
## for a Colonist in a secured Colonial Inn or Haven; otherwise pass one.
func recover_rest_shift(condition_category: String, condition_names: Array[String], broken_track: String = "Health", secured_colonial_rest: bool = false) -> Dictionary:
	var was_broken := is_broken
	for condition in ["Starving", "Dehydrated", "Hypothermic"]:
		if int(environmental_conditions.get(condition, 0)) > 0:
			return {"ok": false, "reason": "Environmental hardship prevents natural recovery."}
	if condition_names.is_empty():
		return {"ok": false, "reason": "Choose a Condition to clear."}
	var condition_limit := 2 if origin == "Colonist" and secured_colonial_rest else 1
	if condition_names.size() > condition_limit:
		return {"ok": false, "reason": "This rest can clear at most %d Condition(s)." % condition_limit}
	var cleared := 0
	for condition_name in condition_names:
		if clear_condition(condition_category, condition_name):
			cleared += 1
	var health_restored := 0
	var resolve_restored := 0
	if was_broken:
		if broken_track == "Health":
			health_restored = heal_health(1)
		elif broken_track == "Resolve":
			resolve_restored = restore_resolve(1)
		_refresh_broken_status()
	else:
		health_restored = heal_health(1)
		resolve_restored = restore_resolve(1)
	return {"ok": true, "health_restored": health_restored, "resolve_restored": resolve_restored, "conditions_cleared": cleared}

## Once back on their feet, a Quarter Day of proper rest clears all
## attribute trauma. Critical injuries are not affected.
func recover_attribute_trauma_after_quarter_day() -> bool:
	if is_broken:
		return false
	for condition in ["Starving", "Dehydrated", "Hypothermic"]:
		if int(environmental_conditions.get(condition, 0)) > 0:
			return false
	for attribute_name in ATTRIBUTES:
		attribute_trauma[attribute_name] = 0
	_clamp_willpower()
	state_changed.emit()
	return true

## A successful Healing roll on a Broken character restores damage or stress
## equal to its successes. The caller selects which track is treated.
func heal_broken_track(track: String, amount: int) -> int:
	if not is_broken:
		return 0
	var restored := 0
	match track:
		"Health":
			restored = heal_health(amount)
		"Resolve":
			restored = restore_resolve(amount)
		_: return 0
	if restored > 0:
		_refresh_broken_status()
		state_changed.emit()
	return restored

## If no helper is available, a Broken character recovers one chosen track
## after a Shift.
func recover_broken_after_shift(track: String) -> int:
	return heal_broken_track(track, 1)

func _active_count(conditions: Dictionary) -> int:
	var count := 0
	for value in conditions.values():
		count += int(value)
	return count

func _clamp_willpower() -> void:
	willpower = clampi(willpower, 0, get_willpower_max())

func _break_character(reason: String) -> void:
	if is_broken: return
	is_broken = true
	break_reason = reason
	broken.emit(reason)

## A character is no longer Broken only after every active break condition
## has been cleared. Critical injuries remain separate and are not removed.
func _refresh_broken_status() -> void:
	if not is_broken:
		return
	var has_zero_track := health_current <= 0 or resolve_current <= 0
	var has_zero_attribute := false
	for attribute_name in ATTRIBUTES:
		if effective_attribute(attribute_name) <= 0:
			has_zero_attribute = true
			break
	var has_condition_break := _active_count(physical_conditions) > 3 or _active_count(mental_conditions) > 3
	if not has_zero_track and not has_zero_attribute and not has_condition_break:
		is_broken = false
		break_reason = ""
		state_changed.emit()

## Restore attribute points by reducing trauma. Used by the On Your Feet
## specialty and the approved Quarter Day recovery rule.
func restore_attribute_trauma(attribute_name: String, amount: int) -> int:
	if not ATTRIBUTES.has(attribute_name):
		return 0
	var restored := mini(int(attribute_trauma.get(attribute_name, 0)), maxi(0, amount))
	attribute_trauma[attribute_name] = int(attribute_trauma.get(attribute_name, 0)) - restored
	_refresh_broken_status()
	_clamp_willpower()
	state_changed.emit()
	return restored
