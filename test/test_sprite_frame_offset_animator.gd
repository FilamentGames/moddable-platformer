extends BabyGodotTest

var controller: SpriteFrameOffsetAnimator
var sprite: AnimatedSprite2D
var target: Node2D

func before_each():
	target = autofree(Node2D.new())
	sprite = autofree(AnimatedSprite2D.new())
	controller = autofree(SpriteFrameOffsetAnimator.new())

	sprite.sprite_frames = load("res://components/babygodot/hittable/assets/bobbin/bobbin.tres")
	
	controller.target = target
	controller.sprite = sprite

	add_child(controller)

func _set_sprite_frame(frame: int) -> void:
	sprite.frame = frame
	sprite.frame_changed.emit()

func test_can_offset_based_on_frame_definitions():
	controller.offset_data = [
		OffsetData.create(&"roll", [Vector2(0, 0), Vector2(1, 1), Vector2(-1, -1), Vector2(3,4)])
	]
	sprite.play(&"roll")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))
	_set_sprite_frame(1)
	assert_vector2_almost_eq(target.position, Vector2(1, 1))
	_set_sprite_frame(2)
	assert_vector2_almost_eq(target.position, Vector2(-1, -1))
	_set_sprite_frame(3)
	assert_vector2_almost_eq(target.position, Vector2(3, 4))

func test_can_handle_multiple_animations():
	controller.offset_data = [
		OffsetData.create(&"roll", [Vector2(0, 0), Vector2(1, 1), Vector2(-1, -1), Vector2(3,4)]),
		OffsetData.create(&"default", [Vector2(-10,-10),Vector2(0,0),Vector2(10,10)])
	]
	sprite.play(&"default")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(-10, -10))
	_set_sprite_frame(1)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))
	_set_sprite_frame(2)
	assert_vector2_almost_eq(target.position, Vector2(10, 10))

func test_it_can_handle_undefined_animations():
	controller.offset_data = []

	sprite.play(&"default")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))
	_set_sprite_frame(1)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))
	_set_sprite_frame(2)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))

func test_it_can_handle_missing_frames():
	controller.offset_data = [
		OffsetData.create(&"roll", [Vector2(-10, -10)])
	]

	sprite.play(&"roll")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(-10, -10))
	_set_sprite_frame(1)
	assert_vector2_almost_eq(target.position, Vector2(-10, -10))
	target.position = Vector2(0,0)
	_set_sprite_frame(2)
	assert_vector2_almost_eq(target.position, Vector2(-10, -10))

func test_it_can_handle_empty_offset_data():
	controller.offset_data = [autofree(OffsetData.new())]

	sprite.play(&"roll")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))

func test_it_can_handle_null_offset_array():
	controller.offset_data = [autofree(OffsetData.create(&"roll", []))]

	sprite.play(&"roll")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(target.position, Vector2(0, 0))

func test_it_can_apply_offset_instead_of_position():
	controller.target = sprite
	controller.use_offset = true
	controller.offset_data = [
		OffsetData.create(&"roll", [Vector2(0, 0), Vector2(1, 1), Vector2(-1, -1), Vector2(3,4)]),
	]

	sprite.play(&"roll")

	_set_sprite_frame(0)
	assert_vector2_almost_eq(sprite.offset, Vector2(0, 0))

	_set_sprite_frame(1)
	assert_vector2_almost_eq(sprite.offset, Vector2(1, 1))


