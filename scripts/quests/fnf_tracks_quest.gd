extends Quest
class_name FNFTracksQuest

var stage: int = 0

func start(_args: Dictionary = {}) -> void:
	stage = 0
	objective_completed = false
	super.start(_args)

func advance_to(next_stage: int) -> void:
	stage = maxi(stage, next_stage)
	objective_completed = stage >= 3
	updated.emit()

func get_objective_text() -> String:
	match stage:
		0: return "Investigate the abandoned cart east of the settlement."
		1: return "Find what drove the travelers from the road. Deal with the wolf."
		2: return "Recover the missing supply crate near the cart."
		3: return "Return to Mara Venn with the recovered supplies."
		_: return "The trail has gone cold."
