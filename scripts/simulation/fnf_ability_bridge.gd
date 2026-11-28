extends Node
class_name FNFAbilityBridge

## Keeps GodotGAS attributes connected to the authoritative F&F character resource.
## GAS effects can change Health and Resolve; F&F state applies the break rules.

var character_state: FNFCharacterState
var ability_system: AbilitySystemComponent

var _syncing_from_ability_system := false
var _syncing_to_ability_system := false


func configure(state: FNFCharacterState, asc: AbilitySystemComponent) -> void:
	character_state = state
	ability_system = asc


func _ready() -> void:
	if character_state == null or ability_system == null:
		push_error("FNFAbilityBridge requires a character state and AbilitySystemComponent.")
		return
	ability_system.attribute_changed.connect(_on_attribute_changed)
	character_state.state_changed.connect(_on_character_state_changed)
	_sync_character_state_to_ability_system()


func _on_attribute_changed(attribute_name: String, _old_value: float, new_value: float, _effect_spec: GameplayEffectSpec) -> void:
	if _syncing_to_ability_system or _syncing_from_ability_system:
		return
	_syncing_from_ability_system = true
	match attribute_name:
		"health":
			character_state.set_health_current(roundi(new_value))
		"resolve":
			character_state.set_resolve_current(roundi(new_value))
	_syncing_from_ability_system = false


func _on_character_state_changed() -> void:
	if _syncing_from_ability_system:
		return
	_sync_character_state_to_ability_system()


func _sync_character_state_to_ability_system() -> void:
	if character_state == null or ability_system == null:
		return
	var overrides: Dictionary[String, float] = {
		"max_health": float(character_state.health_max),
		"max_resolve": float(character_state.resolve_max),
		"health": float(character_state.health_current),
		"resolve": float(character_state.resolve_current),
		"strength": float(character_state.effective_attribute("Strength")),
		"agility": float(character_state.effective_attribute("Agility")),
		"wits": float(character_state.effective_attribute("Wits")),
		"empathy": float(character_state.effective_attribute("Empathy"))
	}
	_syncing_to_ability_system = true
	ability_system.initialize_attribute_overrides(overrides)
	_syncing_to_ability_system = false
