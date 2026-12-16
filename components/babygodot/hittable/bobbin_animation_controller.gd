extends Node
class_name BobbinAnimationController

@export_group("External Refs")
## The sprite to trigger animations on
@export var sprite: AnimatedSprite2D
@export var hittable: HittableController

func set_animation(moving: bool) -> void:
	sprite.play(&"roll" if moving else &"default")
	var attack_sign := hittable.attack_sign
	if attack_sign != 0:
		sprite.flip_h = attack_sign == -1
