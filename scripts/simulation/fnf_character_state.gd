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

func add_condition(category: String, condition_name: String) -> bool:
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
	state_changed.emit()
	return true

func apply_health_damage(amount: int) -> int:
	var applied := mini(health_current, maxi(0, amount))
	health_current -= applied
	if health_current <= 0: _break_character("Health reduced to zero")
	state_changed.emit()
	return applied

func apply_resolve_damage(amount: int) -> int:
	var applied := mini(resolve_current, maxi(0, amount))
	resolve_current -= applied
	if resolve_current <= 0: _break_character("Resolve reduced to zero")
	state_changed.emit()
	return applied

func set_health_current(value: int) -> void:
	health_current = clampi(value, 0, health_max)
	if health_current <= 0:
		_break_character("Health reduced to zero")
	state_changed.emit()


func set_resolve_current(value: int) -> void:
	resolve_current = clampi(value, 0, resolve_max)
	if resolve_current <= 0:
		_break_character("Resolve reduced to zero")
	state_changed.emit()

## Caller explicitly selects the condition; this method never guesses which one.
func apply_external_physical_damage(amount: int, condition_name: String, damage_causes_condition: bool) -> int:
	var applied := apply_health_damage(amount)
	if applied > 0 and damage_causes_condition and not condition_name.is_empty():
		add_condition("physical", condition_name)
	return applied

func apply_attribute_trauma(attribute_name: String, amount: int) -> int:
	if not ATTRIBUTES.has(attribute_name): return 0
	var applied := mini(effective_attribute(attribute_name), maxi(0, amount))
	attribute_trauma[attribute_name] = int(attribute_trauma.get(attribute_name, 0)) + applied
	if effective_attribute(attribute_name) <= 0:
		_break_character("%s reduced to zero by trauma" % attribute_name)
	_clamp_willpower()
	state_changed.emit()
	return applied

## Attribute-die banes damage Health/Resolve and the rolled attribute.
## One WP is generated per point of attribute trauma, subject to the Wits cap.
func apply_push_attribute_banes(attribute_name: String, attribute_die_banes: int, is_mental_skill: bool) -> Dictionary:
	var banes := maxi(0, attribute_die_banes)
	var track_damage := apply_resolve_damage(banes) if is_mental_skill else apply_health_damage(banes)
	var trauma := apply_attribute_trauma(attribute_name, banes)
	willpower = mini(get_willpower_max(), willpower + trauma)
	state_changed.emit()
	return {"track_damage": track_damage, "attribute_trauma": trauma, "willpower_gained": trauma, "willpower_total": willpower}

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
