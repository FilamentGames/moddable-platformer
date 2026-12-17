extends Node
class_name PinCushionAnimation

@export var controller: PinCushionController
@export var cushion_sprite: AnimatedSprite2D
@export var fluff_sprite: AnimatedSprite2D

func _play_anim(anim: StringName) -> void:
	cushion_sprite.play(anim)
	fluff_sprite.play(anim)

func play_launch_anim() -> void:
	_play_anim(&"hit_with_pins")
	controller.hittable = false
	await cushion_sprite.frame_changed
	controller._do_launch()
	await cushion_sprite.animation_finished
	controller.hittable = true
	_play_anim(&"default")
