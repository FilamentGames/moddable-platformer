extends BabyGodotTest

var pin: SeekingPin
var switch: Switch

class MockEnemy extends Node2D:
	var defeated := false

func before_all():
	InGameQuestsBridge._enabled = false

func before_each():
	pin = autofree(SeekingPin.new())
	pin.bridge = autofree(InGameQuestsBridge.new(
		autofree(MockEditorGameMessagingService.new())
	))
	switch = autofree(Switch.new())
	pin.speed = 1

	add_child(switch)
	switch.owner = self

	pin.position = Vector2(0, 0)
	switch.position = Vector2(100, 0)

func test_it_can_move_towards_a_switch():
	pin.target = switch
	add_child(pin)

	assert_vector2_almost_eq(pin.velocity, Vector2(1, 0))
	assert_almost_eq(pin.rotation, -PI / 2, EPSILON)

func test_it_retargets_every_frame():
	pin.target = switch
	add_child(pin)

	switch.position = Vector2(0, 1000000)
	pin._physics_process(1)

	assert_vector2_almost_eq(pin.velocity, Vector2(0, 1))
	assert_almost_eq(pin.rotation, 0.0, EPSILON)

func test_it_emits_a_signal_after_hitting_its_target():
	var spy := create_spy()
	pin.hit_target.connect(spy.callable)

	switch.position = Vector2(1, 0)
	pin.target = switch
	add_child(pin)

	pin._physics_process(1)

	assert_eq(spy.get_number_of_calls(), 1)

func test_it_stops_updating_velocity_after_hit():
	switch.position = Vector2(1, 0)
	pin.target = switch
	add_child(pin)

	pin._physics_process(1)
	pin._physics_process(1)
	pin._physics_process(1)
	pin._physics_process(1)
	pin._physics_process(1)

	assert_vector2_almost_eq(pin.velocity.normalized(), Vector2(1, 0))

func test_it_destroys_itself_after_game_is_unpaused() -> void:
	pin.target = switch
	add_child(pin)
	pin.bridge.game_unpaused.emit()

	assert_true(pin.is_queued_for_deletion())

func test_it_goes_straight_up_if_no_target() -> void:
	pin.target = null
	add_child(pin)

	pin._physics_process(1)

	assert_vector2_almost_eq(pin.velocity, Vector2(0, -1))

func test_it_has_a_maximum_distance_before_it_disappears() -> void:
	var spy := create_spy()
	pin.hit_target.connect(spy.callable)
	pin.target = switch
	add_child(pin)

	pin.max_distance_squared = 25.0

	pin._physics_process(4)

	assert_eq(spy.get_number_of_calls(), 0)

	pin.global_position = Vector2(5, 0)
	pin._physics_process(1)

	assert_eq(spy.get_number_of_calls(), 1)