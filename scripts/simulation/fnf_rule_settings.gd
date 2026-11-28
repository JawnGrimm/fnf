extends Resource
class_name FNFRuleSettings

## Centralized switches for interpretations awaiting playtest.
@export_group("Damage and Conditions")
@export var external_physical_damage_causes_condition: bool = true
@export_group("Push Consequences")
@export var attribute_die_banes_damage_track: bool = true
@export var attribute_die_banes_cause_attribute_trauma: bool = true
@export var attribute_trauma_generates_willpower: bool = true
