@tool
extends Node2D
class_name SeekingTargetVisual
## Placeholder visual to show which object a seeking hittable object will target.

@export var line_color: Color = Color(0, 0, 0, 0.8)
@export var line_width: float = 3.0
## Radius of the marker drawn on the target end of the line. Set to 0 to disable.
@export var marker_radius: float = 6.0

@export_group("External Refs")
@export var controller: SeekingHittableController

var _target_node: Node2D

func _process(_delta: float) -> void:
	_target_node = _find_next_target()
	# Both ends can move every frame, so always redraw.
	queue_redraw()

func _draw() -> void:
	if not _target_node or not controller or not is_instance_valid(controller.target):
		return
	var from := to_local(controller.target.global_position)
	var to := to_local(_target_node.global_position)
	draw_line(from, to, line_color, line_width, true)
	if marker_radius > 0.0:
		draw_circle(to, marker_radius, line_color)


func _find_next_target() -> Node2D:
	if not controller or not is_instance_valid(controller.target) or not controller._current_scene:
		return null

	var seeks_onto := controller.seeks_onto
	if seeks_onto == SeekingHittableController.Targets.None:
		return null

	if controller._is_active and is_instance_valid(controller._seek_target):
		return controller._seek_target
	var object := controller._get_closest_target_of_type(SeekingHittableController._seek_classes[seeks_onto])
	if _is_defeated_enemy(object):
		return null
	return object

func _is_defeated_enemy(object: Node2D) -> bool:
	return object is Enemy and "defeated" in object and object.defeated

