extends Object
class_name BabyGodotUtils
## Utility functions for Baby Godot

## Tool button names, shared by the 2D and 3D editors. The logic lives in `EditorToolButtons`.
const TOOL_SELECT: StringName = EditorToolButtons.TOOL_SELECT
const TOOL_MOVE: StringName = EditorToolButtons.TOOL_MOVE
const TOOL_ROTATE: StringName = EditorToolButtons.TOOL_ROTATE
const TOOL_SCALE: StringName = EditorToolButtons.TOOL_SCALE
## 3D only
const TOOL_TRANSFORM: StringName = EditorToolButtons.TOOL_TRANSFORM
## 2D only
const TOOL_SCENE_PAINT: StringName = EditorToolButtons.TOOL_SCENE_PAINT
const TOOL_PIVOT: StringName = EditorToolButtons.TOOL_PIVOT
const TOOL_PAN: StringName = EditorToolButtons.TOOL_PAN
const TOOL_RULER: StringName = EditorToolButtons.TOOL_RULER

## Enable (`true`) or disable (`false`) a 3D editor tool button. Disabling also blocks its shortcut.[br]
## If the tool being disabled is the active one, switches to Select first.[br]
## Example: `set_3d_tool_enabled_state(BabyGodotUtils.TOOL_ROTATE, true)`
static func set_3d_tool_enabled_state(tool_name: StringName, enabled: bool) -> void:
	EditorToolButtons.set_tool_enabled_state(EditorToolButtons.Space.EDITOR_3D, tool_name, enabled)

## True if the 3D editor tool button exists and is enabled.
static func is_3d_tool_enabled(tool_name: StringName) -> bool:
	return EditorToolButtons.is_tool_enabled(EditorToolButtons.Space.EDITOR_3D, tool_name)

## Enable (`true`) or disable (`false`) a 2D editor tool button. Disabling also blocks its shortcut.[br]
## If the tool being disabled is the active one, switches to Select first.[br]
## Example: `set_2d_tool_enabled_state(BabyGodotUtils.TOOL_SCALE, false)`
static func set_2d_tool_enabled_state(tool_name: StringName, enabled: bool) -> void:
	EditorToolButtons.set_tool_enabled_state(EditorToolButtons.Space.EDITOR_2D, tool_name, enabled)

## True if the 2D editor tool button exists and is enabled.
static func is_2d_tool_enabled(tool_name: StringName) -> bool:
	return EditorToolButtons.is_tool_enabled(EditorToolButtons.Space.EDITOR_2D, tool_name)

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

## Converts a Vector2 into an array of floats to make it JSON-serializable
static func serialize_vector2(vec: Vector2) -> Array:
	return [vec.x, vec.y]

## Deserializes a Vector2 previously serialized with `serialize_vector2`
static func deserialize_vector2(arr: Array) -> Vector2:
	return Vector2(arr[0], arr[1])
