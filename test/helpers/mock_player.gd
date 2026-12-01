extends CharacterBody2D
class_name MockPlayer
## Stand-in for player that allows us to modify properties of the player object without loading in all player-specific code.

var movement_locked := false
var control_locked := false
var turned_to_face := false
var is_stunned := false

func turn_to_face_npc(_npc: Npc) -> void:
	turned_to_face = true