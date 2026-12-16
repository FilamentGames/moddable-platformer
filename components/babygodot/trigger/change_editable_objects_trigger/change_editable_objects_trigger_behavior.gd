extends AbstractTriggerBehavior
class_name ChangeEditableObjectsTriggerBehavior

@export var add_objects: Array[Node] = []

@export var remove_objects: Array[Node] = []

@export var editable_object_indicator_prefab: PackedScene = load("res://components/babygodot/editable_object_indicator/editable_object_indicator.tscn")

var scene: Node

func run_trigger() -> void:
	InGameQuestsBridge.update_editable_objects(_to_id_strings(add_objects), _to_id_strings(remove_objects))

	_add_editable_object_indicators_in_play_mode()
	_remove_editable_object_indicators_in_play_mode()

func _to_id_strings(objects: Array[Node]) -> Array[String]:
	if is_inside_tree():
		scene = get_tree().current_scene
	return objects.map(func(object): return UniqueSceneId.get_id(object, scene))

func _add_editable_object_indicators_in_play_mode():
	for object: Node in add_objects:
		object.add_child(editable_object_indicator_prefab.instantiate(), true)

func _remove_editable_object_indicators_in_play_mode():
	var reference_indicator: Node = editable_object_indicator_prefab.instantiate()
	for object: Node in remove_objects:
		for child in object.get_children(true):
			if child.get_script() and child.get_script() == reference_indicator.get_script():
				child.queue_free()
	reference_indicator.free()
