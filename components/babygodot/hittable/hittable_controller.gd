extends Node
class_name HittableController

@export var speed: float = 0.0

@export_group("Stuck Detection")
## How often (in seconds) to check whether the target is still making progress while moving.
@export var stuck_check_interval: float = 0.2
## If the target covers less than this fraction of the distance it should have covered
## during one check interval, it is considered stuck and stops moving.
@export_range(0.0, 1.0, 0.05) var stuck_progress_ratio: float = 0.25

@export_group("External Refs")
@export var target: PhysicsBody2D

signal move_state_changed(active: bool)

var _preserve_y_velocity := true
var _is_active := false
var attack_sign := 1

var _stuck_check_origin: Vector2
var _stuck_check_elapsed := 0.0

func on_hit(p_attack_sign: int = 1) -> void:
	attack_sign = p_attack_sign
	target.velocity = _get_velocity()
	_is_active = true
	_reset_stuck_check()
	move_state_changed.emit(true)

func stop() -> void:
	_is_active = false
	target.velocity = Vector2(0, 0)
	move_state_changed.emit(false)
	if "use_gravity" in target:
			target.use_gravity = true

func _process(_delta: float) -> void:
	if _is_active:
		var last_y_velocity: float = target.velocity.y
		target.velocity = _get_velocity()
		if _preserve_y_velocity:
			target.velocity.y = last_y_velocity

func _physics_process(delta: float) -> void:
	if not _is_active:
		return
	_check_for_stuck_object(delta)

## Stops the target if it is pinned against terrain without touching a wall (e.g. trying to
## climb a slope too steep for its speed), so it doesn't sit still with its attack hitbox on.
func _check_for_stuck_object(delta: float) -> void:
	_stuck_check_elapsed += delta
	if _stuck_check_elapsed < stuck_check_interval:
		return
	var travelled := target.global_position.distance_to(_stuck_check_origin)
	var expected := speed * _stuck_check_elapsed
	if travelled < expected * stuck_progress_ratio:
		stop()
	else:
		_reset_stuck_check()

func _reset_stuck_check() -> void:
	_stuck_check_origin = target.global_position
	_stuck_check_elapsed = 0.0

func _get_velocity() -> Vector2:
	return Vector2(speed * attack_sign, 0)
