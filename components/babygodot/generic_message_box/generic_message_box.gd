extends DialogueBox
class_name GenericMessageBox

## Image shown in the box
@export var image: Texture2D

## Toggled on when an image is passed into this box
@export var image_panel: Control

## TextureRect that displays the image passed into the box
@export var image_panel_texture: TextureRect

func _ready() -> void:
	if image and image_panel and image_panel_texture:
		image_panel.visible = true
		image_panel_texture.texture = image
	super._ready()


func _on_dialogue_text_end_animating() -> void:
	corner_idle_sprite.visible = true
	if _is_next_page():
		animation_player.play(&"MorePages_Enter")
	else:
		animation_player.play(&"LastPage_Enter")

func _on_dialogue_text_start_animating() -> void:
	pass
