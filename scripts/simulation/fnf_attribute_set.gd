@tool
extends AttributeSet
class_name FNFAttributeSet

## GodotGAS mirror of the F&F values needed by the current combat prototype.
## FNFCharacterState remains the source of truth for these values.

@export var health: AttributeData = AttributeData.new(0.0)
@export var max_health: AttributeData = AttributeData.new(1.0)
@export var resolve: AttributeData = AttributeData.new(0.0)
@export var max_resolve: AttributeData = AttributeData.new(1.0)
@export var strength: AttributeData = AttributeData.new(1.0)
@export var agility: AttributeData = AttributeData.new(1.0)
@export var wits: AttributeData = AttributeData.new(1.0)
@export var empathy: AttributeData = AttributeData.new(1.0)


func pre_attribute_change(attribute_name: String, proposed_value: float) -> float:
	match attribute_name:
		"health":
			return clampf(proposed_value, 0.0, maxf(0.0, max_health.current_value))
		"max_health":
			return maxf(1.0, proposed_value)
		"resolve":
			return clampf(proposed_value, 0.0, maxf(0.0, max_resolve.current_value))
		"max_resolve":
			return maxf(1.0, proposed_value)
		"strength", "agility", "wits", "empathy":
			return clampf(proposed_value, 0.0, 5.0)
		_:
			return proposed_value


func post_attribute_change(asc: Node, attribute_name: String, _old_value: float, new_value: float) -> void:
	var asc_component := asc as AbilitySystemComponent
	if asc_component == null:
		return
	match attribute_name:
		"max_health":
			if health.current_value > new_value:
				asc_component._apply_attribute_change("health", new_value - health.current_value)
		"max_resolve":
			if resolve.current_value > new_value:
				asc_component._apply_attribute_change("resolve", new_value - resolve.current_value)
