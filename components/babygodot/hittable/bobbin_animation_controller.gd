extends Node
class_name BobbinAnimationController

const roll_anim := &"roll"
const default_anim := &"default"

@export_group("External Refs")
## The sprite to trigger animations on
@export var sprite: AnimatedSprite2D
@export var hittable: HittableController

func set_animation(moving: bool) -> void:
	sprite.play(roll_anim if moving else default_anim)
	var attack_sign := hittable.attack_sign
	if attack_sign != 0:
		sprite.flip_h = attack_sign == -1
