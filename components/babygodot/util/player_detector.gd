extends Node2D
class_name PlayerDetector
## Utility object that detects if the player is within a certain radius.

## The radius that we'll detect the player in
@export var distance: float = 100.0:
	set(value):
		_distance_squared = value ** 2
	get():
		return sqrt(_distance_squared)

## Emitted when the player is detect in this object's radius
signal player_detected

## Used to cache the player lookup for other PlayerDetector nodes
static var shared_player: Node2D

## The class to search for when looking up the Player. Used for unit testing only.
var player_class = Player

## A reference to the actual Player node we're detecting
var player: Node2D

## The scene we're searching in. Used for unit testing only.
var scene: Node

## To make calculations more efficient, we're actually storing the distance squared for each object.
var _distance_squared: float

## Used to prevent spamming the signal on each frame once a player is in range.
var _player_in_radius: bool = false

func _ready() -> void:
	if not scene:
		scene = get_tree().current_scene
		if not scene:
			## Scene stuff is funky, probably running in unit tests, so abort!
			queue_free()
			return
	if not player:
		if shared_player and is_instance_valid(shared_player):
			player = shared_player
		else:
			player = BabyGodotUtils.get_first_child_of_type(scene, player_class)
			shared_player = player
		if not player:
			push_error("Player object cannot be found by Player Detector.")
			return
	_check_player_position()

func _process(_delta: float) -> void:
	_check_player_position()

func _check_player_position() -> void:
	if global_position.distance_squared_to(player.global_position) <= _distance_squared:
		if not _player_in_radius:
			player_detected.emit()
		_player_in_radius = true
	else:
		_player_in_radius = false