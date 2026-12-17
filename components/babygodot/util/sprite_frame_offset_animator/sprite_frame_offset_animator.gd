@tool
extends Node
class_name SpriteFrameOffsetAnimator
## Adjust the offset of a node based on the animation frame of an AnimatedSprite2D

## The offsets to apply to the target for the sprite's animation frames
@export var offset_data: Array[OffsetData]

## If enabled this controller uses the `offset` property instead of `position`
@export var use_offset: bool = false

@export_group("Internal Refs")
## The node to move while animating
@export var target: Node2D
## The animated sprite to watch
@export var sprite: AnimatedSprite2D

var _anim_dict: Dictionary

func _ready() -> void:
	sprite.frame_changed.connect(_apply_offset)

func _populate_dict() -> void:
	if not _anim_dict:
		for data in offset_data:
			_anim_dict[data.animation] = data.offsets.duplicate()
		
		if not Engine.is_editor_hint():
			offset_data.clear()

func _apply_offset() -> void:
	_populate_dict()
	if not _anim_dict.has(sprite.animation):
		return
	var offsets: Array[Vector2] = _anim_dict[sprite.animation]
	if not offsets:
		return
	var frame := mini(sprite.frame, offsets.size() - 1)
	if use_offset and "offset" in target:
		target.offset = offsets[frame]
	else:
		target.position = offsets[frame]

