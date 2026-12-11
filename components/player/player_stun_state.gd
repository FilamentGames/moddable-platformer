extends Node
class_name PlayerStunState
## Controls the state when the player gets stunned from attacking a shielded enemy.

## The velocity the player is pushed back by
@export_range(0, 1000.0, 5.0) var push_velocity: float

## If easing should be applied to the push velocity
@export var ease_push := false

@export_group("Internal Refs")
## A reference to the Player object
@export var player: CharacterBody2D
## The timer used to manage how long the state lasts
@export var timer: Timer

var _saved_sign: int = 0
var _active := false
var _progress_time: float = 0

func _ready() -> void:
	timer.timeout.connect(_on_finish)

func activate(_push_sign: int = 0) -> void:
	_saved_sign = _push_sign
	_active = true
	_progress_time = 0
	timer.start()
	if "_parry_sfx" in player and player._parry_sfx:
		player._parry_sfx.play()
	_do_push()

func _do_push() -> void:
	player.control_locked = true
	player.is_stunned = true
	player.velocity.x = push_velocity * _saved_sign
	if ease_push:
		player.velocity.x *= 1 - clampf(_progress_time / timer.wait_time, 0, 1)

func _on_finish() -> void:
	_active = false
	player.velocity.x = 0
	player.control_locked = false
	player.is_stunned = false

func _process(delta: float) -> void:
	if _active:
		_progress_time += delta
		_do_push()
