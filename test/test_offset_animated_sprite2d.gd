extends BabyGodotTest

var sprite: OffsetAnimatedSprite2D

func before_each():
	sprite = autofree(OffsetAnimatedSprite2D.new())
	sprite.sprite_frames = load("res://components/babygodot/hittable/assets/bobbin/bobbin.tres")
	add_child(sprite)

func test_it_doesnt_do_anything_if_no_offsets_defined():
	sprite.offset = Vector2(67, 1337)
	sprite.play(&"roll")

	assert_vector2_almost_eq(sprite.offset, Vector2(67, 1337))

func test_it_can_apply_a_custom_offset():
	sprite.animation_offsets = {
		&"roll": Vector2(1, 2),
		&"default": Vector2(-1, -2)
	}
	sprite.play(&"roll")

	assert_vector2_almost_eq(sprite.offset, Vector2(1, 2))

	sprite.play(&"default")

	assert_vector2_almost_eq(sprite.offset, Vector2(-1, -2))