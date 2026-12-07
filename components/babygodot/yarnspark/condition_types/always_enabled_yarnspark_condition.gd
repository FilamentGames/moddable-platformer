@tool
extends CollectibleCondition
class_name AlwaysEnabledYarnsparkCondition
## Always enabled condition, used for the first YarnSpark the player finds.

func get_label_text() -> String:
	return "Collect this " + highlight_text("YarnSpark") + " to open the gate."

func is_condition_met() -> bool:
	return true
