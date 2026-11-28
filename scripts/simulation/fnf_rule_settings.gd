extends Resource
class_name FNFRuleSettings

## The ordinary push model is locked in code. This setting remains for the
## separate external-attack damage/Condition interaction.
@export_group("Damage and Conditions")
@export var external_physical_damage_causes_condition: bool = true
