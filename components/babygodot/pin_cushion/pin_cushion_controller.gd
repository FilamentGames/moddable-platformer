@tool
extends Node
class_name PinCushionController
## Controls the Pin Cushion object. This behavior is separated into a "Controller" object so that it can be encapsulated away from the player, since we know that the player will be able to modify Pin Cushion objects.

## This is passed to the controller by the parent Pin Cushion object
@export var seeks_onto: PinCushion.Targets

## The max distance targets can be from the pin cushion. Also the max distance pins will fly before they despawn.
@export var maximum_distance: float = INF:
	set(val):
		_max_distance_squared = val ** 2
	get():
		return sqrt(_max_distance_squared)

## The number of pins the cushion has by default
@export var max_pins: int = 3

## Whether the object is hittable
@export var hittable: bool = true

@export_group("Internal Refs")
## The pin object to instantiate when hit
@export var pin_prefab: PackedScene

## Positions from which to spawn the pins, in order of launches (first pin is launched from first position).
@export var launch_points: Array[Node2D]

## Objects to hide once each pin is launched (e.g. first object is hidden once the first pin is launched)
@export var static_pin_sprites: Array[Node2D]

## Where objects are spawned
@export var spawn_parent: Node2D

signal on_hit

var _scene: Node
var _current_pin: int = 0
var _max_distance_squared: float = INF

static var _seek_classes: Dictionary = {
	PinCushion.Targets.None: null,
	PinCushion.Targets.Switches: Switch,
	PinCushion.Targets.Enemies: Enemy
}

var _bridge: InGameQuestsBridge

func _ready() -> void:
	if not _scene:
		if Engine.is_editor_hint():
			_scene = get_tree().edited_scene_root
		else:
			_scene = get_tree().current_scene
	if not _bridge:
		if Engine.is_editor_hint():
			return
		_bridge = InGameQuestsBridge.new()
	_bridge.game_unpaused.connect(_reset)

func hit(_attack_sign: int = 0) -> void:
	if hittable:
		on_hit.emit()

func _do_launch() -> void:
	if _current_pin >= max_pins:
		return
	var pin: Node2D = pin_prefab.instantiate()
	spawn_parent.add_child(pin)
	pin.position = launch_points[_current_pin].position
	static_pin_sprites[_current_pin].visible = false
	if "target" in pin:
		pin.target = _get_closest_target_of_type(_get_target_type())
	if "max_distance_squared" in pin:
		pin.max_distance_squared = _max_distance_squared
	_current_pin += 1

func _get_target_type():
	return _seek_classes[seeks_onto]

func _get_closest_target_of_type(type) -> Node2D:
	if seeks_onto == PinCushion.Targets.None:
		return null
	var targets := BabyGodotUtils.get_all_children_of_type(_scene, type)
	var minimum_dist_squared: float = INF
	var closest_target: Node2D = null
	for node in targets:
		if node is Node2D:
			var dist: float = spawn_parent.global_position.distance_squared_to(node.global_position)
			if dist > _max_distance_squared:
				continue
			if dist < minimum_dist_squared:
				minimum_dist_squared = dist
				closest_target = node
	return closest_target

func _on_pin_cushion_target_changed(target: PinCushion.Targets) -> void:
	seeks_onto = target

func _reset() -> void:
	_current_pin = 0
	for i in static_pin_sprites:
		i.visible = true
