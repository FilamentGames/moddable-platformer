extends Object
class_name EditorToolButtons
## Enable or disable the tool buttons of the 2D and 3D editor toolbars.[br]
## The engine doesn't expose these buttons to scripts, so we find them in the editor UI tree.[br]
## Prefer the wrappers in `BabyGodotUtils` (`set_3d_tool_enabled_state`, `set_2d_tool_enabled_state`).

## Which editor toolbar to work on.
enum Space { EDITOR_3D, EDITOR_2D }

## Accessibility names the engine gives the tool buttons.[br]
## Select/Move/Rotate/Scale exist in both editors with identical names, so searches are scoped to one editor.
const TOOL_SELECT: StringName = &"Select Mode"
const TOOL_MOVE: StringName = &"Move Mode"
const TOOL_ROTATE: StringName = &"Rotate Mode"
const TOOL_SCALE: StringName = &"Scale Mode"
## 3D only (node_3d_editor_plugin.cpp)
const TOOL_TRANSFORM: StringName = &"Transform Mode"
## 2D only (canvas_item_editor_plugin.cpp)
const TOOL_SCENE_PAINT: StringName = &"Scene Paint Mode"
const TOOL_PIVOT: StringName = &"Change Pivot"
const TOOL_PAN: StringName = &"Pan View"
const TOOL_RULER: StringName = &"Ruler Mode"

## Set to true to log which button was found and its state before/after each change.
static var debug_logging := false

static func _editor_class_name(space: Space) -> String:
	return "Node3DEditor" if space == Space.EDITOR_3D else "CanvasItemEditor"

static func _space_label(space: Space) -> String:
	return "3D" if space == Space.EDITOR_3D else "2D"

## Find the editor node for `space`. These classes aren't scriptable, so match by `get_class()`.
static func _get_editor(space: Space) -> Node:
	if not Engine.is_editor_hint():
		return null
	var class_name_to_find := _editor_class_name(space)
	for node in EditorInterface.get_editor_main_screen().find_children("*", "", true, false):
		if node.get_class() == class_name_to_find:
			return node
	return null

## All buttons inside the editor for `space` whose accessibility name is `tool_name`.
static func _get_buttons(space: Space, tool_name: StringName) -> Array[Button]:
	var found: Array[Button] = []
	var editor := _get_editor(space)
	if not editor:
		return found
	for node in editor.find_children("*", "Button", true, false):
		if node.accessibility_name == tool_name:
			found.push_back(node)
	return found

## The first button inside the editor for `space` with the given accessibility name, or null.
static func _get_button(space: Space, tool_name: StringName) -> Button:
	var buttons := _get_buttons(space, tool_name)
	return buttons[0] if not buttons.is_empty() else null

## Enable (`true`) or disable (`false`) a tool button. Disabling also blocks its shortcut.[br]
## If the tool being disabled is the active one, switches to Select first so the editor's mode actually changes.
static func set_tool_enabled_state(space: Space, tool_name: StringName, enabled: bool) -> void:
	var button := _get_button(space, tool_name)
	if not button:
		print("Tried to set the enabled state of " + _space_label(space) + " tool `" + tool_name + "` but it's not possible in this version of Godot!")
		return
	if debug_logging:
		print("[EditorToolButtons] " + _space_label(space) + " `" + tool_name + "`: " + str(_get_buttons(space, tool_name).size()) + " match(es), using " + str(button.get_path()))
		print("[EditorToolButtons] before: disabled=" + str(button.disabled) + " pressed=" + str(button.button_pressed) + " visible_in_tree=" + str(button.is_visible_in_tree()))
	if not enabled and button.button_pressed:
		var select := _get_button(space, TOOL_SELECT)
		if select and select != button:
			select.pressed.emit() # The editor mode only changes via the `pressed` signal
		else:
			# Nothing to fall back to (e.g. disabling Select itself), at least release the toggle
			button.button_pressed = false
	button.disabled = not enabled
	button.queue_redraw()
	if debug_logging:
		print("[EditorToolButtons] after: disabled=" + str(button.disabled) + " pressed=" + str(button.button_pressed))

## True if the tool button exists and is enabled.
static func is_tool_enabled(space: Space, tool_name: StringName) -> bool:
	var button := _get_button(space, tool_name)
	return button != null and not button.disabled
