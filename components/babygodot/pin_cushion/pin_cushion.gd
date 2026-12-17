@tool
extends Node2D
class_name PinCushion
## Launches seeking pins when hit with the player's needle sword.

enum Targets {
	None,
	Switches,
	Enemies
}

@export var seeks_onto: Targets = Targets.None:
	set(val):
		target_changed.emit(val)
		_seeks_onto = val
	get():
		return _seeks_onto

var _seeks_onto: Targets

signal target_changed(target: Targets)
signal hit(_attack_sign: int)

func _ready() -> void:
	target_changed.emit(seeks_onto)

func _simulate_hit() -> void:
	hit.emit(0)
