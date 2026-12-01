extends Object
class_name BabyGodotUtils
## Utility functions for Baby Godot

## Gets the first child of the `parent` node that matches the type `type`. Pass in the type directly instead of as a string.
static func get_first_child_of_type(parent: Node, type):
	var flat_children = parent.find_children("*")
	var index := flat_children.find_custom(func(child):
		return is_instance_of(child, type)
	)
	if index != -1:
		return flat_children[index]
	return null

static func get_all_children_of_type(parent: Node, type) -> Array[Node]:
	var flat_children = parent.find_children("*")
	var children: Array[Node] = []
	for child in flat_children:
		if is_instance_of(child, type):
			children.push_back(child)
	return children

## Obtain a reference to a dock object exclusive to the Streamlined editor
static func _get_streamlined_exclusive_dock(name: StringName):
	var interface = EditorInterface
	if interface.has_method(name):
		return interface.call(name)
	else:
		return null

## Toggle the visibility of a dock we only have access to in the streamlined editor.[br]
## Example: `toggle_streamlined_exclusive_dock("get_inspector_dock", false)`
static func toggle_streamlined_exclusive_dock(name: StringName, visible: bool) -> void:
	var dock: EditorDock = _get_streamlined_exclusive_dock(name)
	if dock:
		dock.open() if visible else dock.close()
	else:
		# Print a message to the output window so we know it would have worked in streamlined Godot
		var verb := "open" if visible else "close"
		print("Tried to " + verb + " the dock via `" + name + "` but it's not possible in this version of Godot!")

## Set the minimum size of a dock we have access to in the streamlined editor.[br]
## Example: `set_streamlined_exclusive_min_dock_size("get_inspector_dock", 120, 0)`
static func set_streamlined_exclusive_min_dock_size(name: StringName, width: int, height: int = 0) -> void:
	var dock: EditorDock = _get_streamlined_exclusive_dock(name)
	if dock:
		dock.custom_minimum_size = Vector2(maxf(0.0, width), maxf(0.0, height))
	else:
		print("Tried to set the size of the dock via `" + name + "` but it's not possible in this version of Godot!")

## Gets a string representation of a node's path, without it needing to be inside the root tree.
static func get_node_path(node: Node, stop_node: Node = null) -> String:
	if node.get_parent() and node != stop_node:
		return get_node_path(node.get_parent(), stop_node) + "/" + node.name
	return node.name

static func serialize_vector2(vec: Vector2) -> Array:
	return [vec.x, vec.y]

static func deserialize_vector2(arr: Array) -> Vector2:
	return Vector2(arr[0], arr[1])

## Make an engine-locked (read-only) property editable on every node, or lock it again.[br]
## Communicates with the Minimal Godot engine fork, which skips `PROPERTY_USAGE_READ_ONLY` for unlocked names in `Node::_validate_property`.[br]
## Example: `set_property_unlocked("visible", true)`
static func set_property_unlocked(property_name: StringName, unlocked: bool) -> void:
	if not ClassDB.class_has_method("Node", "set_property_unlocked"):
		print("Tried to unlock property `" + property_name + "` but it's not possible in this version of Godot!")
		return

	ClassDB.class_call_static("Node", "set_property_unlocked", property_name, unlocked)
	
	#	signal to the editor that the property list has changes.
	if Engine.is_editor_hint():
		var edited := EditorInterface.get_inspector().get_edited_object()
		if edited:
			edited.notify_property_list_changed()
