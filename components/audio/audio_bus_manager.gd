extends Node
class_name BabyGodotAudioBusManager
## It turns out there are actually TWO copies of each AudioBus for this game.
## Ones specific to the editor and ones specific to the running game. It turns
## out that the latter don't update in web builds of the editor. So this manager
## class is an autorun singleton that monitors the play session and keeps the
## game audio bus volumes in sync with the editor ones.

var bridge: InGameQuestsBridge

func _ready() -> void:
	if !get_tree().current_scene:
		## Disable the autoload singleton in tests
		queue_free()
		return
	if not bridge:
		bridge = InGameQuestsBridge.new()
	bridge.audio_bus_volumes.connect(_bus_volumes_received)
	bridge.game_unpaused.connect(sync_audio_buses)
	sync_audio_buses()

func sync_audio_buses() -> void:
	bridge.get_audio_bus_volumes()

func _bus_volumes_received(values: Array) -> void:
	for i in values.size():
		if values[i] is float:
			AudioServer.set_bus_volume_db(i, values[i])