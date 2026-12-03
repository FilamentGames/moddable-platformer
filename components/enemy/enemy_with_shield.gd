extends Enemy
class_name EnemyWithShield

@onready var _shield_parent: Node2D = %ShieldParent

func defeat(attack_sign: int = 0) -> void:
	if direction != attack_sign:
		return
	super.defeat(attack_sign)
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_shield_parent.scale.x = direction
	
func _on_shield_attack_hitbox_area_entered(area: Node) -> void:
	var target := area.get_parent()
	if "hit" in target:
		if "seeks_onto" in target:
			print("wahoo")
			target.seeks_onto = SeekingHittableController.Targets.None
		target.hit.emit(sign(target.global_position.x - global_position.x))
		stop()
