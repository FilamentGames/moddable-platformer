@tool
extends EditorDebuggerPlugin
class_name BabyGodotQuestsBridge
## An EditorDebuggerPlugin designed to act as a bridge between the editor's quest tools and stuff that happens in the game runtime.
## See: https://docs.godotengine.org/en/stable/classes/class_editordebuggerplugin.html

const prefix = "baby_godot"

## Contains a list of object IDs that have been collected, to remove at the end of the session to avoid making a lot of editor changes all at once.
var _collected_objects: Array[String] = []

## Contains a list of objects that have been swapped, to remove at the end of the session to avoid making a lot of editor changes all at once.
## Each dictionary contains the object to swap and the prefab path of the new object.
var _swapped_objects: Array[Dictionary] = []

## Contains a list of objects which have had their properties updated dynamically by a script which we want to persist into the editor (e.g. switches which we want the player to trigger in-game but persist their on state into the editor)
var _set_properties: Array[Dictionary] = []

## Contains the state of the editor's docks, so that they can be restored at the end of the session.
var _editor_unlock_state: Dictionary = {
	"inspector": false,
	"scene_tree": false,
}

var _inspector_properties: Dictionary = {
	"unlocked": [],
	"locked": [],
	"hidden": [],
	"visible": [],
}

func _has_capture(capture):
	return capture == prefix

func _send_message(session_id, object_id: int, message: String, data: Array) -> void:
	var full_data = [object_id]
	full_data.append_array(data)
	get_session(session_id).send_message(prefix + ":" + message, full_data)

func _get_sender_id(data: Array) -> int:
	if data.size() > 0:
		return data[0]
	return -1

func _capture(message, data, session_id):
	var sender_id := _get_sender_id(data)
	var parsed_message = message.split(prefix + ":")[1]
	match parsed_message:
		"get_quest_text":
			_send_message(session_id, sender_id, "reply_get_quest_text", [GlobalQuests.quests.get_current_text()])
			return true
		"get_all_nextbutton_quest_text":
			_send_message(session_id, sender_id, "reply_get_all_nextbutton_quest_text", [GlobalQuests.quests.get_all_nextbutton_quest_text()])
			return true
		"progress_quest":
			var trigger_type := QuestLine.ProgressMethod.ScriptTrigger
			if data.size() > 1:
				trigger_type = data[1]
			GlobalQuests.quests.next(trigger_type)
			_send_message(session_id, sender_id, "text_updated", [GlobalQuests.quests.get_current_text()])
			return true
		"save_player_position":
			GlobalQuests.quests.register_player_position(data[1])
			return true
		"collect_scroll":
			GlobalQuests.quests.collect_scroll(data[1])
			_collected_objects.append(data[1])
			_send_message(session_id, -1, "scrolls_updated", [GlobalQuests.quests.scrolls_collected.size()])
			return true
		"get_number_of_scrolls":
			_send_message(session_id, sender_id, "reply_get_number_of_scrolls", [GlobalQuests.quests.scrolls_collected.size()])
			return true
		"set_inspector_dock_visible":
			_editor_unlock_state["inspector"] = data[1]
			GlobalQuests.quests._register_dock_visible("inspector", data[1], true)
			return true
		"set_scene_tree_dock_visible":
			_editor_unlock_state["scene_tree"] = data[1]
			GlobalQuests.quests._register_dock_visible("scenetree", data[1], true)
			return true
		"register_mode_switch":
			GlobalQuests.quests.register_mode_switch(data[1])
			return true
		"set_current_edited_scene":
			GlobalQuests.quests.set_current_edited_scene(data[1])
			return true
		"activate_level_checkpoint":
			_swapped_objects.push_back({
				"parent": data[1],
				"prefab": data[2]
			})
			GlobalQuests.quests.activate_level_checkpoint(data[1], _collected_objects, _swapped_objects)
			return true
		"delete_node_in_editor":
			_collected_objects.append(data[1])
			_save_session_data()
			return true
		"update_editable_objects":
			GlobalQuests.quests.update_editable_objects(data[1], data[2])
			return true
		"collect_coin":
			GlobalQuests.quests.collect_coin()
			_collected_objects.append(data[1])
			_save_session_data()
			return true
		"get_global_coins":
			_send_message(session_id, sender_id, "reply_get_global_coins", [GlobalQuests.quests.global_coins])
			return true
		"get_last_checkpoint_position":
			_send_message(session_id, sender_id, "reply_get_last_checkpoint_position", [GlobalQuests.quests.get_last_checkpoint_position()])
			return true
		"skip_to_text_line":
			GlobalQuests.quests.skip_to_text_line(data[1])
			_send_message(session_id, sender_id, "text_updated", [GlobalQuests.quests.get_current_text()])
			return true
		"deplete_scrolls":
			GlobalQuests.quests.deplete_scrolls(data[1])
			_send_message(session_id, -1, "scrolls_updated", [GlobalQuests.quests.scrolls_collected.size()])
			return true
		"swap_node_with_prefab":
			_swapped_objects.append({
				"parent": data[1],
				"prefab": data[2],
			})
			_save_session_data()
			return true
		"set_node_property":
			_set_properties.append({
				"node": data[1],
				"property": data[2],
				"value": data[3]
			})
			_save_session_data()
			return true
		"set_inspector_properties_editable":
			BabyGodotInspectorUnlocks.set_property_array_unlocked(data[1], data[2])
			var target_arr: Array = _inspector_properties["unlocked"] if data[2] else _inspector_properties["locked"]
			target_arr.append_array(data[1])
			return true
		"set_inspector_properties_visible":
			BabyGodotInspectorUnlocks.set_property_array_visible(data[1], data[2])
			var target_arr: Array = _inspector_properties["visible"] if data[2] else _inspector_properties["hidden"]
			target_arr.append_array(data[1])
			return true
		"get_audio_bus_volumes":
			var volumes: Array[float] = []
			for i: int in AudioServer.bus_count:
				volumes.push_back(AudioServer.get_bus_volume_db(i))
			_send_message(session_id, sender_id, "reply_get_audio_bus_volumes", [volumes])
			return true
	return false

func _setup_session(session_id):
	var session = get_session(session_id)
	session.started.connect(_on_session_start)
	session.stopped.connect(_on_session_stop)
	session.breaked.connect(_on_session_stop.unbind(1))
	session.continued.connect(_on_session_continue.bind(session_id))
	GlobalQuests.quests.scroll_collected.connect(_on_scroll_collected.bind(session_id))
	GlobalQuests.quests.hint_purchased.connect(_on_hint_purchased.bind(session_id))
	GlobalQuests.quests.celebration_animation.connect(_on_celebration_animation.bind(session_id))

func _on_scroll_collected(session_id: int) -> void:
	_send_message(session_id, -1, "scrolls_updated", [GlobalQuests.quests.scrolls_collected.size()])

func _on_hint_purchased(session_id: int) -> void:
	_send_message(session_id, -1, "coins_updated", [GlobalQuests.quests.global_coins])

func _on_celebration_animation(session_id: int) -> void:
	_send_message(session_id, -1, "celebration_animation", [])

func _on_session_start() -> void:
	print("Quest bridge started")
	_editor_unlock_state["inspector"] = GlobalQuests.quests._unlocked_docks.has("inspector")
	_editor_unlock_state["scene_tree"] = GlobalQuests.quests._unlocked_docks.has("scenetree")
	GlobalQuests.quests.set_inspector_dock_visible(false, false)
	GlobalQuests.quests.set_scene_tree_dock_visible(false, false)
	GlobalQuests.quests.set_quest_dock_visible(false, false)
	GlobalQuests.quests.hide_bottom_panel()
	GlobalQuests.quests.mode_switched.emit()
	GlobalQuests.quests.music.crossfade_tracks(MusicManager.Mode.PLAY_MODE)

	if GlobalQuests.quests._inspector_properties:
		_inspector_properties = GlobalQuests.quests._inspector_properties

func _on_session_continue(session_id: int) -> void:
	_on_session_start()
	_send_message(session_id, -1, "game_unpaused", [])

func _on_session_stop() -> void:
	print("Quest bridge stopped")
	GlobalQuests.quests.swap_nodes_with_prefabs(_swapped_objects)
	_swapped_objects.clear()
	GlobalQuests.quests.delete_nodes_in_editor(_collected_objects, false)
	_collected_objects.clear()
	GlobalQuests.quests.set_node_properties(_set_properties)
	_set_properties.clear()
	GlobalQuests.quests.update_player_position()
	GlobalQuests.quests.register_mode_switch(BabyGodotQuests.EditorMode.EDIT)
	GlobalQuests.quests.set_inspector_dock_visible(_editor_unlock_state["inspector"], false)
	GlobalQuests.quests.set_scene_tree_dock_visible(_editor_unlock_state["scene_tree"], false)
	GlobalQuests.quests.set_quest_dock_visible(true)
	GlobalQuests.quests.mode_switched.emit()
	GlobalQuests.quests.music.crossfade_tracks(MusicManager.Mode.EDIT_MODE)

func _save_session_data() -> void:
	GlobalQuests.quests.save_current_play_session(
		QuestsBridgeSerializer.serialize(self)
	)