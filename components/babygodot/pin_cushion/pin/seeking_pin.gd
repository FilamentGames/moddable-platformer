extends CharacterBody2D
class_name SeekingPin
## Seeking projectile launched from Pin Cushion

## The speed of the projectile
@export var speed: float = 1.0

## The distance the pin can get from the target before it deactivates, squared for efficiency
@export var hit_distance_squared = 25.0

## The max distance the pin can go. Will be set by the pin cushion parent.
@export var max_distance_squared: float = INF

@export_group("Internal Refs")
## The target the pin seeks onto
@export var target: Node2D

## Emitted when the pin hits its target
signal hit_target

## PI / 2
const pi_2 = PI / 2

## If the pin is still actively seeking or if it has hit its target
var _actively_seeking := true

## The original position this object was on frame one
var _spawn_position: Vector2

var bridge: InGameQuestsBridge

func _ready() -> void:
	if not bridge:
		bridge = InGameQuestsBridge.new()
	bridge.game_unpaused.connect(queue_free)
	_update_velocity()

func _physics_process(delta: float) -> void:
	if _spawn_position == null:
		_spawn_position = global_position
	global_position += velocity * delta
	if not _actively_seeking:
		return
	if _has_hit_target():
		hit_target.emit()
		_actively_seeking = false
	_update_velocity()

func _has_hit_target() -> bool:
	return (
		target and global_position.distance_squared_to(target.global_position) < hit_distance_squared
	) or (
		_spawn_position != null and global_position.distance_squared_to(_spawn_position) >= max_distance_squared
	)

func _update_velocity() -> void:
	if not _actively_seeking:
		return
	var dir_to = global_position.direction_to(target.global_position) if target else Vector2.UP
	velocity = dir_to * speed
	rotation = dir_to.angle() - pi_2

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"hit_target":
		queue_free()
