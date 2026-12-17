@tool
extends Node2D
class_name PinCushionTargetVisual
## Placeholder visual to show which object a Pin Cushion's pins will target.

@export var line_color: Color = Color(0, 0, 0, 0.8)
@export var line_width: float = 3.0
## Radius of the marker drawn on the target end of the line. Set to 0 to disable.
@export var marker_radius: float = 6.0

@export_group("External Refs")
@export var controller: PinCushionController

var _target_node: Node2D

func _process(_delta: float) -> void:
	_target_node = _find_next_target()
	# Both ends can move every frame, so always redraw.
	queue_redraw()

func _draw() -> void:
	if not _target_node or not controller or not is_instance_valid(controller.spawn_parent):
		return
	var from := to_local(controller.spawn_parent.global_position)
	var to := to_local(_target_node.global_position)
	draw_line(from, to, line_color, line_width, true)
	if marker_radius > 0.0:
		draw_circle(to, marker_radius, line_color)


func _find_next_target() -> Node2D:
	if not controller or not is_instance_valid(controller.spawn_parent) or not controller._scene:
		return null

	if controller.seeks_onto == PinCushion.Targets.None:
		return null

	var object := controller._get_closest_target_of_type(controller._get_target_type())
	if _is_defeated_enemy(object):
		return null
	return object

func _is_defeated_enemy(object: Node2D) -> bool:
	return object is Enemy and "defeated" in object and object.defeated
