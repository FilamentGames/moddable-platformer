extends BabyGodotTest

var detector: PlayerDetector
var player: MockPlayer
var spy: CallableSpy

func before_each():
	PlayerDetector.shared_player = null
	detector = autofree(PlayerDetector.new())
	player = autofree(MockPlayer.new())
	spy = create_spy()

	detector.player_class = MockPlayer
	detector.scene = self
	detector.player_detected.connect(spy.callable)

	add_child(player)
	player.owner = self

func test_can_detect_player():
	player.global_position = Vector2(0, 0)
	detector.global_position = Vector2(1, 0)
	detector.distance = 5.0
	detector.player = player
	add_child(detector)

	assert_eq(spy.get_number_of_calls(), 1)

func test_does_nothing_if_player_out_of_radius():
	player.global_position = Vector2(0, 0)
	detector.global_position = Vector2(10, 0)
	detector.distance = 5.0
	detector.player = player
	add_child(detector)

	assert_eq(spy.get_number_of_calls(), 0)

func test_can_find_player_if_not_wired_in_advance():
	player.global_position = Vector2(0, 0)
	detector.global_position = Vector2(1, 0)
	detector.distance = 5.0
	add_child(detector)

	assert_eq(spy.get_number_of_calls(), 1)

func test_caches_player_object_for_future_use():
	add_child(detector)
	remove_child(player)
	remove_child(detector)
	detector.player = null
	detector.request_ready()
	add_child(detector)

	assert_eq(detector.player, player)

func test_cache_is_invalidated_when_player_is_destroyed():
	add_child(detector)
	remove_child(player)
	remove_child(detector)
	player.free()

	var player2 = autofree(MockPlayer.new())
	add_child(player2)
	player2.owner = self

	detector.player = null
	detector.request_ready()
	add_child(detector)

	assert_eq(detector.player, player2)

func test_it_checks_for_player_presence_each_frame():
	player.global_position = Vector2(0, 0)
	detector.global_position = Vector2(10, 0)
	detector.distance = 5.0
	detector.player = player
	add_child(detector)

	detector._process(1.0)
	player.global_position = Vector2(5.0, 0)
	detector._process(1.0)

	assert_eq(spy.get_number_of_calls(), 1)

func test_it_does_not_spam_calls_once_the_player_is_in_radius():
	player.global_position = Vector2(0, 0)
	detector.global_position = Vector2(1, 0)
	detector.distance = 5.0
	detector.player = player
	add_child(detector)

	detector._process(1.0)
	detector._process(1.0)
	detector._process(1.0)

	assert_eq(spy.get_number_of_calls(), 1)

	player.global_position = Vector2(-10, 0)
	detector._process(1.0)
	player.global_position = Vector2(0, 0)
	detector._process(1.0)

	assert_eq(spy.get_number_of_calls(), 2)
