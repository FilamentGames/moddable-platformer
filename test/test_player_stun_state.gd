extends BabyGodotTest

var player: MockPlayer
var state: PlayerStunState
var timer: Timer

func before_each():
	player = autofree(MockPlayer.new())
	state = autofree(PlayerStunState.new())
	timer = autofree(Timer.new())
	state.player = player
	state.timer = timer

	state.push_velocity = 1

	add_child(timer)
	add_child(state)
	add_child(player)

func test_it_control_locks_the_player_on_stun():
	state.activate(-1)

	assert_true(player.control_locked)

func test_it_pushes_the_player_back_on_stun():
	state.activate(1)

	assert_eq(player.velocity.x, 1.0)

	player.velocity.x = 0

	state._process(1)

	assert_eq(player.velocity.x, 1.0)

func test_it_pushes_the_player_until_the_timer_runs_out():
	state.activate(1)

	timer.timeout.emit()

	state._process(1)

	assert_ne(player.velocity.x, 1.0)
	assert_false(player.control_locked)

func test_it_can_slow_down_the_push_as_time_progresses():
	timer.wait_time = 100
	state.ease_push = true
	state.activate(1)

	state._process(50)

	assert_almost_eq(player.velocity.x, 0.5, EPSILON)
	assert_true(player.control_locked)

func test_it_can_push_the_player_in_different_directions():
	state.activate(-1)

	assert_eq(player.velocity.x, -1.0)

	state._process(1)

	assert_eq(player.velocity.x, -1.0)

