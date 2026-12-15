@tool
extends EditorPlugin

## Holds the dock for the lifetime of the plugin
var dock: EditorDock

## Holds the actual scene contained within the dock
var dock_scene: BabyGodotQuestDock

## Holds the instance of the quests bridge debugger plugin
var bridge: BabyGodotQuestsBridge

## True while the dock is registered with the editor (remove_dock errors otherwise)
var _dock_added := false

## Enforces a cooldown between scene saves. Saving several times in quick succession from the debugger thread used to crash the engine.
var save_timer: Timer

## Whether a save was requested during the cooldown and should run when it ends.
var _save_pending := false

var checkpoints := CheckpointHelper.new()

const global_message_service_name = "GlobalMessagingService"
const game_continuity_service_name = "GlobalContinuityManager"
const auto_play_on_start_setting_name = "babygodot/auto_play_on_start"
const auto_play_ready_timeout_sec = 60.0

func _enable_plugin() -> void:
	add_autoload_singleton(global_message_service_name, "res://addons/quests/bridge/editor_game_messaging_service.gd")
	add_autoload_singleton(game_continuity_service_name, "res://addons/quests/continuity/game_continuity_manager.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton(global_message_service_name)
	remove_autoload_singleton(game_continuity_service_name)

func save_editor_scene_as_checkpoint() -> void:
	checkpoints.save_editor_scene_as_checkpoint()

func get_editor_scene():
	return EditorInterface.get_edited_scene_root()

func get_editor_viewport_2d() -> SubViewport:
	return EditorInterface.get_editor_viewport_2d()

func set_editor_scene() -> void:
	checkpoints.set_editor_scene()

## Marks the node as edited and saves the current scene. Saves immediately unless one ran within the cooldown; requests made during the cooldown are combined into a single save when it ends, so none are dropped.
func update_and_save_node(node: Node) -> void:
	EditorInterface.set_object_edited(node, true)
	if not save_timer.is_stopped():
		_save_pending = true
		return
	_save_scene_now()

func _save_scene_now() -> void:
	_save_pending = false
	EditorInterface.save_scene()
	save_timer.start()

func _on_save_timer_timeout() -> void:
	if _save_pending:
		_save_scene_now()

func set_inspector_dock_min_size(width: int, height: int = 0) -> void:
	BabyGodotUtils.set_streamlined_exclusive_min_dock_size("get_inspector_dock", width, height);

func set_scene_tree_dock_min_size(width: int, height: int = 0) -> void:
	BabyGodotUtils.set_streamlined_exclusive_min_dock_size("get_scene_tree_dock", width, height);

func set_inspector_dock_visible(visible: bool) -> void:
	BabyGodotUtils.toggle_streamlined_exclusive_dock("get_inspector_dock", visible)

func set_scene_tree_dock_visible(visible: bool) -> void:
	BabyGodotUtils.toggle_streamlined_exclusive_dock("get_scene_tree_dock", visible)

func set_quest_dock_visible(visible: bool) -> void:
	if visible:
		dock_scene.show()
		if not _dock_added:
			add_dock(dock)
			_dock_added = true
	else:
		dock_scene.hide()
		if _dock_added:
			remove_dock(dock)
			_dock_added = false

func set_2d_viewport_focus(position: Vector2, zoom: float) -> void:
	# EditorInterface.get_canvas_item_editor only exists in our customized version of
	# Godot, so avoid an error by checking for the method ahead of time.
	var interface = EditorInterface
	if interface.has_method("set_editor_viewport_2d_focus"):
		interface.set_editor_viewport_2d_focus(position, zoom)
	else:
		print("Tried to center camera in viewport, but can't!")
		pass # Do nothing

func set_current_edited_scene(path: String) -> void:
	EditorInterface.open_scene_from_path(path)

func stop_game() -> void:
	EditorInterface.stop_playing_scene()

func _enter_tree() -> void:
	save_timer = Timer.new()
	save_timer.wait_time = 2
	save_timer.one_shot = true
	save_timer.timeout.connect(_on_save_timer_timeout)
	add_child(save_timer)

	add_child(LevelResetter.new())

	checkpoints.undo_redo = get_undo_redo()

	var quests: BabyGodotQuests = preload("res://addons/quests/quests/quests.tscn").instantiate()
	quests.editor_scene_provider = self
	quests._checkpoint_helper = checkpoints
	quests._save_data_handler = SaveFactory.create()
	quests._save_data_handler.load(quests)
	GlobalQuests.quests = quests
	dock_scene = preload("res://addons/quests/quest_dock/quest_dock.tscn").instantiate()

	add_child(quests)

	dock = EditorDock.new()
	dock.add_child(dock_scene)
	dock.title = "Quest"
	dock.default_slot = EditorDock.DOCK_SLOT_LEFT_UL
	dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL
	
	add_dock(dock)
	_dock_added = true

	set_quest_dock_visible(false)
	set_inspector_dock_visible(false)
	set_scene_tree_dock_visible(false)

	#	We can't hard-set a dock size, but what we can do is set a minimum
	#	 so that when the dock *does* open, it can't go below this:
	set_inspector_dock_min_size(500)
	set_scene_tree_dock_min_size(200)
	#	Quest dock
	dock.custom_minimum_size = Vector2(300.0, 0)

	_connect_scene_edit_signal()

	bridge = BabyGodotQuestsBridge.new()
	add_debugger_plugin(bridge)

	BabyGodotUtils.toggle_streamlined_exclusive_dock("get_inspector_dock", false)
	BabyGodotUtils.toggle_streamlined_exclusive_dock("get_scene_tree_dock", false)

	# if not ProjectSettings.has_setting(auto_play_on_start_setting_name):
	# 	ProjectSettings.set_setting(auto_play_on_start_setting_name, true)
	# 	var property_info := {
	# 		"name": auto_play_on_start_setting_name,
	# 		"type": TYPE_BOOL,
	# 	}
	# 	ProjectSettings.add_property_info(property_info)
	# ProjectSettings.set_initial_value(auto_play_on_start_setting_name, true)
	# if ProjectSettings.get_setting(auto_play_on_start_setting_name):
	# 	call_deferred("_auto_play_when_ready")

func _auto_play_when_ready() -> void:
	var filesystem = EditorInterface.get_resource_filesystem()
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	var deadline_msec = Time.get_ticks_msec() + int(auto_play_ready_timeout_sec * 1000.0)

	var web_timeout = 3.0
	var desktop_timeout = 0.5

	while Time.get_ticks_msec() < deadline_msec:
		if not filesystem.is_scanning() and not filesystem.is_importing():
			var scene: PackedScene = ResourceLoader.load(main_scene, "PackedScene")
			if scene != null and not scene.resource_path.is_empty():
				var delay_sec = web_timeout if OS.has_feature("web") else desktop_timeout
				await get_tree().create_timer(delay_sec).timeout
				EditorInterface.play_main_scene()
				return
		await get_tree().process_frame

	push_warning(
		"Auto-play aborted: main scene was not ready within %s seconds." % auto_play_ready_timeout_sec
	)

func _connect_scene_edit_signal() -> void:
	scene_changed.connect(func(_arg: Variant):
		GlobalQuests.quests.current_scene_updated.emit()
	)

func _exit_tree() -> void:
	remove_debugger_plugin(bridge)
	if _dock_added:
		remove_dock(dock)
		_dock_added = false
	dock.queue_free()
