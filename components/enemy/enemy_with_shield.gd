@tool
extends Enemy
class_name EnemyWithShield

@export var shield_mount: Node2D

@onready var _shield_parent: Node2D = %ShieldParent

func defeat(attack_sign: int = 0) -> void:
	if direction != attack_sign and _get_shield_child() != null:
		return
	super.defeat(attack_sign)
	
func _physics_process(delta: float) -> void:
	if not Engine.is_editor_hint():
		super._physics_process(delta)
	var shield := _get_shield_child()
	_shield_parent.scale.x = direction
	if shield:
		shield.scale.x = direction
		shield.global_position = shield_mount.global_position
	
func _on_shield_attack_hitbox_area_entered(area: Node) -> void:
	if _get_shield_child() == null:
		return
	var target := area.get_parent()
	if "hit" in target:
		if "seeks_onto" in target:
			target.seeks_onto = SeekingHittableController.Targets.None
		target.hit.emit(sign(target.global_position.x - global_position.x))
		stop()

func _get_shield_child() -> Shield:
	return BabyGodotUtils.get_first_child_of_type(self, Shield)
