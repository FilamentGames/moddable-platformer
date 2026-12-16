extends Resource
class_name OffsetData

## The animation name for these frames
@export var animation: StringName

## Offset for each frame of animation
@export var offsets: Array[Vector2] = []

static func create(name: StringName, arr: Array[Vector2]):
	var data = OffsetData.new()
	data.animation = name
	data.offsets = arr
	return data