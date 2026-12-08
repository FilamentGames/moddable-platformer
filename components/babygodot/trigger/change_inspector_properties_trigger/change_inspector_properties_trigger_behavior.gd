extends AbstractTriggerBehavior
class_name ChangeInspectorPropertiesTriggerBehavior
## Sets lock/visibility state for inspector properties in the streamlined editor. Does nothing but print debug info in vanilla Godot.

## A list of property names to make editable when this trigger is activated.
@export var add_editable_inspector_properties: Array[StringName] = []
## A list of property names to make read-only when this trigger is activated.
@export var remove_editable_inspector_properties: Array[StringName] = []

## A list of property names to make visible when this trigger is activated.
@export var add_visible_inspector_properties: Array[StringName] = []
## A list of property names to make hidden when this trigger is activated.
@export var remove_visible_inspector_properties: Array[StringName] = []

func run_trigger() -> void:
	print("Weeee")
	InGameQuestsBridge.set_inspector_properties_editable(add_editable_inspector_properties, true)
	InGameQuestsBridge.set_inspector_properties_editable(remove_editable_inspector_properties, false)

	InGameQuestsBridge.set_inspector_properties_visible(add_visible_inspector_properties, true)
	InGameQuestsBridge.set_inspector_properties_visible(remove_visible_inspector_properties, false)
	print("Woooo")
