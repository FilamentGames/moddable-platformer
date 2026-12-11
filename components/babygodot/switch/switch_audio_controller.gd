extends Node2D
class_name SwitchAudioController
## Controls graphics for the Switch object

@export_group("Internal Refs")
@export var switch: Switch
@export var enable_sound: AudioStreamPlayer2D
@export var disable_sound: AudioStreamPlayer2D

func _ready() -> void:
	_connect.call_deferred()

func _connect() -> void:
	switch.on_toggle.connect(_on_switch)

func _on_switch(value: bool) -> void:
	var target := enable_sound if value else disable_sound
	target.play()