extends DialogueBox
class_name GenericMessageBox

func _on_dialogue_text_end_animating() -> void:
	corner_idle_sprite.visible = true
	if _is_next_page():
		animation_player.play(&"MorePages_Enter")
	else:
		animation_player.play(&"LastPage_Enter")

func _on_dialogue_text_start_animating() -> void:
	pass
