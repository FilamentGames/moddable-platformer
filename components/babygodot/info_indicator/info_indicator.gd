@tool
extends Node2D
class_name InfoIndicator

## Texture to display with the info indicator
@export var image: Texture2D

@export_group("Internal Refs")

## The node that contains the indicator sprite
@export var indicator: Node2D

## The node that contains the info panel
@export var info_panel: Node2D

## The actual canvas layer that the info panel exists in
@export var info_panel_canvas_layer: CanvasLayer

## The animation player
@export var animation: AnimationPlayer

## The panel that displays a texture
@export var image_panel: Control

## The actual texturerect that displays the image
@export var image_texture_box: TextureRect

func _ready() -> void:
	if image and image_panel and image_texture_box:
		image_texture_box.texture = image
		image_panel.visible = true
	info_panel_canvas_layer.offset = info_panel.global_position
	animation.play(&"idle")

func _on_activate() -> void:
	animation.play(&"info_appear")

func _on_deactivate() -> void:
	animation.play(&"info_disappear")
	await animation.animation_finished
	animation.play(&"idle")

func _disable() -> void:
	visible = false
