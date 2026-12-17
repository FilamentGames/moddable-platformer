extends Node
class_name PinCushionAnimation

## Amount of seconds the fluff fades out from the no pins animation
@export var fluff_fade_out_duration: float = 2.0

@export var controller: PinCushionController
@export var cushion_sprite: AnimatedSprite2D
@export var fluff_sprite: AnimatedSprite2D
@export var cushion_no_pins_sprite: AnimatedSprite2D

func _play_anim(anim: StringName) -> void:
	cushion_sprite.play(anim)
	fluff_sprite.play(anim)

func play_launch_anim() -> void:
	if controller._current_pin >= controller.max_pins:
		await play_no_pins_anim()
		return
	_play_anim(&"hit_with_pins")
	controller.hittable = false
	await cushion_sprite.frame_changed
	controller._do_launch()
	await cushion_sprite.animation_finished
	controller.hittable = true
	_play_anim(&"default")

func play_no_pins_anim() -> void:
	controller.hittable = false
	fluff_sprite.visible = false
	_play_anim(&"default")
	cushion_sprite.frame = 0
	cushion_sprite.pause()
	fluff_sprite.pause()

	cushion_no_pins_sprite.visible = true
	cushion_no_pins_sprite.play(&"hit_without_pins")
	await cushion_no_pins_sprite.animation_finished
	fluff_sprite.visible = true
	
	var tween := create_tween()
	tween.tween_property(cushion_no_pins_sprite, "modulate:a", 0.0, fluff_fade_out_duration)

	await tween.finished
	cushion_no_pins_sprite.visible = false
	cushion_no_pins_sprite.modulate.a = 1.0
	cushion_sprite.visible = true
	_play_anim(&"default")

	controller.hittable = true
	
