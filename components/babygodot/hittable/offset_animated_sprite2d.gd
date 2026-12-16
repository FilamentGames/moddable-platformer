@tool
extends AnimatedSprite2D
class_name OffsetAnimatedSprite2D
## An AnimatedSprite2D that updates its offset depending on which animation is playing.

## Offset to apply for each specific animation.
@export var animation_offsets: Dictionary[StringName, Vector2] = {}

func _ready() -> void:
	animation_changed.connect(_adjust_offset)

func _adjust_offset():
	if animation_offsets.has(animation):
		offset = animation_offsets[animation]