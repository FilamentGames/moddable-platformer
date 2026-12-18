extends BabyGodotTest

class MockProjectile extends Node2D:
	var target: Node2D
	pass

var parent: Node2D
var controller: PinCushionController
var switch: Switch
var prefab: PackedScene

func _create_launch_point(position: Vector2 = Vector2(0, 0)) -> Node2D:
	var node: Node2D = autofree(Node2D.new())
	node.position = position
	return node

func before_each():
	var projectile: MockProjectile = autofree(MockProjectile.new())
	prefab = autofree(PackedScene.new())
	prefab.pack(projectile)

	parent = autofree(Node2D.new())

	switch = autofree(Switch.new())
	switch.position = Vector2(100, 0)
	add_child(switch)
	switch.owner = self

	controller = autofree(PinCushionController.new())
	controller.seeks_onto = PinCushion.Targets.Switches
	controller._scene = self
	controller._bridge = autofree(InGameQuestsBridge.new(
		autofree(MockEditorGameMessagingService.new())
	))
	controller.pin_prefab = prefab

	controller.launch_points = [
		_create_launch_point(Vector2(1, 1)),
		_create_launch_point(Vector2(10, 10)),
		_create_launch_point(Vector2(50, 50)),
	]
	controller.static_pin_sprites = [
		_create_launch_point(),
		_create_launch_point(),
		_create_launch_point(),
	]
	add_child(controller)
	controller.spawn_parent = parent
	controller.on_hit.connect(controller._do_launch)

func test_it_can_launch_a_pin():
	controller.hit(0)

	assert_eq(parent.get_child_count(), 1)
	assert_true(parent.get_child(0) is MockProjectile)
	assert_vector2_almost_eq(parent.get_child(0).position, Vector2(1, 1))
	assert_false(controller.static_pin_sprites[0].visible)
	assert_true(controller.static_pin_sprites[1].visible)
	assert_true(controller.static_pin_sprites[2].visible)
	assert_eq(parent.get_child(0).target, switch)

func test_it_can_launch_multiple_pins():
	controller.hit(0)
	controller.hit(0)
	controller.hit(0)

	assert_eq(parent.get_child_count(), 3)
	assert_true(parent.get_child(1) is MockProjectile)
	assert_vector2_almost_eq(parent.get_child(1).position, Vector2(10, 10))
	assert_true(parent.get_child(2) is MockProjectile)
	assert_vector2_almost_eq(parent.get_child(2).position, Vector2(50, 50))
	assert_false(controller.static_pin_sprites[0].visible)
	assert_false(controller.static_pin_sprites[1].visible)
	assert_false(controller.static_pin_sprites[2].visible)

func test_it_has_a_max_pin_quantity():
	controller.max_pins = 2
	controller.hit(0)
	controller.hit(0)
	controller.hit(0)
	controller.hit(0)
	controller.hit(0)

	assert_eq(parent.get_child_count(), 2)
	assert_false(controller.static_pin_sprites[0].visible)
	assert_false(controller.static_pin_sprites[1].visible)
	assert_true(controller.static_pin_sprites[2].visible)

func test_it_can_be_marked_unhittable():
	controller.hittable = false
	controller.hit(0)

	assert_eq(parent.get_child_count(), 0)

func test_it_resets_on_unpause():
	controller.hit(0)
	controller.hit(0)
	controller._bridge.game_unpaused.emit()

	assert_eq(controller._current_pin, 0)
	assert_true(controller.static_pin_sprites[0].visible)
	assert_true(controller.static_pin_sprites[1].visible)
	assert_true(controller.static_pin_sprites[2].visible)

func test_it_has_a_max_search_radius() -> void:
	controller.maximum_distance = 5

	controller.hit(0)

	assert_eq(parent.get_child_count(), 1)
	assert_true(parent.get_child(0) is MockProjectile)
	assert_vector2_almost_eq(parent.get_child(0).position, Vector2(1, 1))
	assert_false(controller.static_pin_sprites[0].visible)
	assert_true(controller.static_pin_sprites[1].visible)
	assert_true(controller.static_pin_sprites[2].visible)
	assert_eq(parent.get_child(0).target, null)