extends RefCounted
class_name BabyGodotInspectorUnlocks
## Static class that holds methods for controlling inspector unlocks.

## True when running on the Baby Godot engine fork, which has the property usage override API on `Node`.
static func _has_property_usage_api() -> bool:
	return ClassDB.class_has_method("Node", "set_property_usage_override")

## Tell the inspector to rebuild, since it only re-validates properties when the property list changes.
static func _refresh_inspector() -> void:
	if Engine.is_editor_hint():
		var edited := EditorInterface.get_inspector().get_edited_object()
		if edited:
			edited.notify_property_list_changed()

## Override how a property is shown in the inspector, on every node of class `class_name_scope`.[br]
## `usage` only uses `PROPERTY_USAGE_EDITOR` and `PROPERTY_USAGE_READ_ONLY`:[br]
## `PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY` locks it, `PROPERTY_USAGE_NONE` hides it. Other usage bits (e.g. storage) are kept.[br]
## An empty `class_name_scope` keeps the class of the existing entry, or `Node` for a new one.[br]
## Example: `set_property_usage("modulate", PROPERTY_USAGE_NONE)`
static func set_property_usage(property_name: StringName, usage: int, class_name_scope: StringName = &"") -> void:
	if not _has_property_usage_api():
		print("Tried to set the usage of property `" + property_name + "` but it's not possible in this version of Godot!")
		return
	ClassDB.class_call_static("Node", "set_property_usage_override", property_name, usage, class_name_scope)
	_refresh_inspector()

## Remove the override for a property, so it is editable again.
static func remove_property_usage(property_name: StringName) -> void:
	if not _has_property_usage_api():
		print("Tried to remove the usage override of property `" + property_name + "` but it's not possible in this version of Godot!")
		return
	ClassDB.class_call_static("Node", "remove_property_usage_override", property_name)
	_refresh_inspector()

## Make an engine-locked property editable on its nodes (`true`), or lock it again (`false`).[br]
## Example: `set_property_unlocked_state("visible", true)`
static func set_property_unlocked_state(property_name: StringName, unlocked: bool) -> void:
	if unlocked:
		remove_property_usage(property_name)
	else:
		set_property_usage(property_name, PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY)

## Hide a property from the inspector (`false`), or make it visible and editable again (`true`). Hidden properties are still saved.[br]
## Example: `set_property_visible_state("modulate", true)`
static func set_property_visible_state(property_name: StringName, visible: bool) -> void:
	if visible:
		remove_property_usage(property_name)
	else:
		set_property_usage(property_name, PROPERTY_USAGE_NONE)

## Restore the engine's default locked properties, discarding every script override.
static func reset_property_usages() -> void:
	if not _has_property_usage_api():
		print("Tried to reset the property usage overrides but it's not possible in this version of Godot!")
		return
	ClassDB.class_call_static("Node", "reset_property_usage_overrides")
	_refresh_inspector()

## Calls `set_property_unlocked_state` on an array of property names.
static func set_property_array_unlocked(arr: Array[StringName], unlocked: bool):
	for prop in arr:
		set_property_unlocked_state(prop, unlocked)

## Calls `set_property_visible_state` on an array of property names.
static func set_property_array_visible(arr: Array[StringName], visible: bool):
	for prop in arr:
		set_property_visible_state(prop, visible)