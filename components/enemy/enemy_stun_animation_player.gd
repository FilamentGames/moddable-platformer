extends Node
class_name EnemyStunAnimationPlayer
## A code-driven animation to shake the enemy sprite while they are stunned.
## May be replaced with either an actual timeline anim or sprite animation later
## this is just an easy drop-in solution for now.

## A reference to the sprite to shake
@export var enemy_sprite: AnimatedSprite2D
## A reference to the timer to calculate how far into the shake animation we are.
@export var stun_timer: Timer
## The maximum shake applied to the sprite
@export var shake_amount: float = 10.0
## The exponent applied to the timer ratio
@export var curve_power: float = 3.0

var _initial_sprite_pos: float = 0.0

func _ready() -> void:
	_initial_sprite_pos = enemy_sprite.position.x

func _process(_delta: float) -> void:
	var bounds := shake_amount * pow(stun_timer.time_left / stun_timer.wait_time, curve_power)
	enemy_sprite.position.x = randf_range(-bounds, bounds)
	if is_zero_approx(stun_timer.time_left):
		enemy_sprite.position.x = _initial_sprite_pos
		queue_free()