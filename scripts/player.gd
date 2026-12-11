@tool
class_name Player
extends CharacterBody2D
## A player's character, which can walk, jump, and stomp on enemies.

#region Constants used by special abilities
## The player-character's maximum downwards speed while gliding.
## Making this number smaller allows the player to glide further.
## [br][br]
## Used by [method _glide].
const GLIDE_TERMINAL_VELOCITY = 100

## How many pixels the player-character should teleport horizontally when the
## teleport special ability is used.
## [br][br]
## Used by [method _teleport].
const TELEPORT_DISTANCE = 512

## How much to scale [member jump_velocity] when the player-character is shrunk. Setting this close
## to or below [code]0[/code] prevents jumping; setting this to [code]1[/code] or greater causes
## jumps while shrunk to be the same as normal size.
## [br][br]
## Used by [method _shrink].
const JUMP_VELOCITY_SCALE_WHEN_SMALL = 0.85
#endregion

#region Exported parameters that the game designer can adjust in the Inspector tab for the Player
## Which player controls this character?
@export var player: Global.Player = Global.Player.ONE

## Use this to change the sprite frames of your character.
@export var sprite_frames: SpriteFrames = _initial_sprite_frames:
	set = _set_sprite_frames

## How fast does your character move?
@export_range(0, 1000, 10, "suffix:px/s") var speed: float = 500.0:
	set = _set_speed

## How fast does your character accelerate?
@export_range(0, 5000, 1000, "suffix:px/s²") var acceleration: float = 5000.0

## How high does your character jump? Note that the gravity will
## be influenced by the [member GameLogic.gravity].
@export_range(0, 2000, 10, "suffix:px/s") var jump_velocity = 880.0

## How much should the character's jump be reduced if you let go of the jump
## key before the top of the jump? [code]0[/code] means “not at all”;
## [code]100[/code] means “upwards movement completely stops”.
@export_range(0, 100, 5, "suffix:%") var jump_cut_factor: float = 20

## How long after the character walks off a ledge can they still jump?
## This is often set to a small positive number to allow the player a little
## margin for error before they start falling.
@export_range(0, 0.5, 1 / 60.0, "suffix:s") var coyote_time: float = 5.0 / 60.0

## If the character is about to land on the floor, how early can the player
## the jump key to jump as soon as the character lands? This is often set to
## a small positive number to allow the player a little margin for error.
@export_range(0, 0.5, 1 / 60.0, "suffix:s") var jump_buffer: float = 5.0 / 60.0

## If the character can't attack (e.g. in the air or currently attacking)
## how long after the attack action is pressed can the character attack again?
@export_range(0, 0.5, 1 / 60.0, "suffix:s") var attack_buffer: float = 5.0 / 60.0

## Can your character jump a second time while still in the air?
@export var double_jump: bool = false

## Can your character attack?
@export var can_attack: bool = true
#endregion

#region Internal variables
# If positive, the player is either on the ground, or left the ground less than this long ago
var coyote_timer: float = 0

# If positive, the player pressed jump this long ago
var jump_buffer_timer: float = 0

# Set to true when the player jumps from the floor, if double_jump is true (i.e. double-jumps are
# enabled). When this is true, the player can press the jump button to perform a double-jump. Reset
# to false when the player performs a double-jump, or lands on the floor.
var double_jump_armed: bool = false

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# Stores the player's original position when the game begins. Used by reset() to send the player
# back to the start of the level after losing a life.
var original_position: Vector2

# Whether the player-character is currently shrunk. See _shrink().
var _is_shrunk := false

## If the player's movement is locked (e.g. they are in a dialogue conversation)
var movement_locked: bool = false

## If the player is currently attacking.
var is_attacking: bool = false

## Amount of time the attack action is buffered.
var attack_buffer_timer: float = 0

## List of enemies that the player would currently hit with their attack.
var attack_hitbox_targets: Array[Node2D] = []

## List of hittable objects that will get triggered by their attack
var attack_hittable_objects: Array[Node2D] = []

## If the player has been defeated and we are watching their lifeless corpse. Er, I mean whimsical thread full of imagination.
var defeated := false

## If the global lives variable has been initialized. Since the game is programmed to "reset" the player whenever lives are adjusted, the code that initially sets the global lives to its default value (3) needs to not immediately kill the player.
var global_lives_initialized := false

## Similar to movement_locked, but still allows the player to be affected by gravity and other physics.
var control_locked := false

## If the player is stunned. Actual processing of the stun state is done in `PlayerStunState`, but this variable is used for handling the sprite.
var is_stunned := false

## The position the camera was at when the player was defeated.
var _defeated_camera_position: Vector2 = Vector2.ZERO
#endregion

static var last_checkpoint_position: Vector2 = Vector2.ZERO

#region References to other nodes and resources in the Player scene
@onready var _sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var _initial_sprite_frames: SpriteFrames = %AnimatedSprite2D.sprite_frames
@onready var _double_jump_particles: CPUParticles2D = %DoubleJumpParticles

@onready var _jump_sfx: AudioStreamPlayer = %JumpSFX
@onready var _glide_sfx: AudioStreamPlayer = %GlideSFX
@onready var _teleport_sfx: AudioStreamPlayer = %TeleportSFX
@onready var _attack_sfx: AudioStreamPlayer = %AttackSFX
@onready var _defeat_sfx: AudioStreamPlayer = %DefeatSFX
@onready var _parry_sfx: AudioStreamPlayer = %ParrySFX

@onready var _attack_hitbox: Area2D = %AttackHitbox
@onready var _sword_trigger_hitbox: Area2D = %SwordTriggerHitbox
@onready var _defeated_timer: Timer = %DefeatedTimer
#endregion

## Emitted when the player is stunned (tries to attack a shielded enemy)
signal stunned(push_sign: int)

#region Custom property-setting functions used by exported variables
func _set_sprite_frames(new_sprite_frames):
	sprite_frames = new_sprite_frames
	if sprite_frames and is_node_ready():
		_sprite.sprite_frames = sprite_frames


func _set_speed(new_speed):
	speed = new_speed
	if is_node_ready():
		_sprite.speed_scale = speed / 500


#endregion

var bridge: InGameQuestsBridge

# Called when the node enters the scene tree for the first time.
func _ready():
	if Engine.is_editor_hint():
		set_process(false)
		set_physics_process(false)
		_sprite.play("idle", 0)
	else:
		bridge = InGameQuestsBridge.new()
		Global.gravity_changed.connect(_on_gravity_changed)
		Global.lives_changed.connect(_on_lives_changed)
		Global.checkpoint_activated.connect(_on_checkpoint_reached)
		GlobalContinuityManager.register_player_object(self)
		bridge.checkpoint_position.connect(_on_checkpoint_reached)
		bridge.get_last_checkpoint_position()
	
	if last_checkpoint_position != Vector2.ZERO:
		original_position = last_checkpoint_position
	else:
		original_position = position

	_set_speed(speed)
	_set_sprite_frames(sprite_frames)


#region Signal handlers
# Handler for the Global.gravity_changed signal.
func _on_gravity_changed(new_gravity):
	gravity = new_gravity


# Handler for the Global.lives_changed signal, which is emitted when the player loses a life.
func _on_lives_changed():
	if Global.lives > 0 and not control_locked and not movement_locked:
		reset()


#endregion


# Propels the player-character upwards, as if jumping. Used by _physics_process in response to
# player input, and by stomp() when the player-character stomps on an enemy.
func _jump():
	velocity.y = -jump_velocity
	coyote_timer = 0
	jump_buffer_timer = 0
	if double_jump_armed:
		double_jump_armed = false
		_double_jump_particles.emitting = true
	elif double_jump:
		double_jump_armed = true
	_jump_sfx.play()


## Called from [class Enemy] when the player-character stomps on an enemy.
func stomp():
	double_jump_armed = false
	_jump()


#region Special abilities
## If the player-character is in the air, and the "jump" action is held, clamp the downwards
## velocity to a constant. Should be called from [code]_physics_process[/code] after applying
## gravity to the player-character.
func _glide() -> void:
	if not is_on_floor() and Input.is_action_pressed(Actions.lookup(player, "jump")):
		if velocity.y > GLIDE_TERMINAL_VELOCITY:
			velocity.y = GLIDE_TERMINAL_VELOCITY

		# Only play the sound effect when the player-character is moving downwards, not while
		# jumping upwards
		if velocity.y > 0 and not _glide_sfx.playing:
			_glide_sfx.play()
	elif _glide_sfx.playing:
		_glide_sfx.stop()


## If the "teleport" action is pressed, and the player is moving the character horizontally,
## teleport the character in that horizontal direction.
func _teleport(input_direction: float) -> void:
	if (
		Input.is_action_just_pressed(Actions.lookup(player, "teleport"))
		and not is_zero_approx(input_direction)
	):
		# TODO: Check if we are teleporting into a wall (in which case the player should lose a
		# life) or an enemy (in which case maybe the enemy should be telefragged/defeated?)
		global_position.x += TELEPORT_DISTANCE * input_direction
		_teleport_sfx.play()


## If the "phase" action is pressed, make the player-character invulnerable, but also unable to
## interact with coins. Should be called from [code]_physics_process[/code] before calling
## [code]move_and_slide()[/code].
func _phase() -> void:
	# Check if the player is holding the "phase" action button.
	if Input.is_action_just_pressed(Actions.lookup(player, "phase")):
		# While phasing, disable collisions on the PLAYER physics layer.
		set_collision_layer_value(Global.PhysicsLayers.PLAYER, false)
		set_collision_mask_value(Global.PhysicsLayers.PLAYER, false)

		# Make the sprite semitransparent
		_sprite.modulate.a = 0.5

		# TODO: Is this ability too powerful? Should it have a timer/stamina so the player can only
		# use it occasionally and for a short time?
	elif Input.is_action_just_released(Actions.lookup(player, "phase")):
		# Re-enable collisions on the PLAYER physics layer.
		set_collision_layer_value(Global.PhysicsLayers.PLAYER, true)
		set_collision_mask_value(Global.PhysicsLayers.PLAYER, true)

		# Make the sprite opaque again
		_sprite.modulate.a = 1


## When the "shrink" action is pressed, toggle the player between normal size and half-size. While
## shrunk, the player can pass through narrower passages, but cannot jump so high. Should be called
## from [code]_physics_process[/code] after handling any jump inputs.
func _shrink() -> void:
	if Input.is_action_just_pressed(Actions.lookup(player, "shrink")):
		_is_shrunk = not _is_shrunk

		if _is_shrunk:
			# Shrink the player-character's sprite and collision shape
			scale = Vector2(0.5, 0.5)
		else:
			scale = Vector2(1, 1)

	if _is_shrunk:
		# Reduce the jump height while shrunk. _jump() sets velocity.y to -jump_velocity, so
		# clamping this to a smaller value cuts the initial upwards velocity, and hence the jump
		# height.
		if velocity.y < -jump_velocity * JUMP_VELOCITY_SCALE_WHEN_SMALL:
			velocity.y = -jump_velocity * JUMP_VELOCITY_SCALE_WHEN_SMALL

	# TODO: should there be other consequences to being small? Could we make the player somehow more
	# vulnerable to enemies?

func _attack():
	if can_attack:
		is_attacking = true
		_attack_sfx.play()
		_sprite.play("attack")
		_attack_hitbox.visible = true # Only actually visible when debugging enabled
		_attack_hitbox.monitorable = true
		for target in attack_hitbox_targets:
			## Defeat all enemies immediately on the start of the attack so it feels responsive.
			var _sign: int = sign(target.global_position.x - global_position.x)
			target.defeat(_sign)
			if "defeated" in target and not target.defeated:
				stunned.emit(-_sign)
				target.stop.call_deferred()
		for target in attack_hittable_objects:
			target.hit.emit(sign(target.global_position.x - global_position.x))
		attack_hitbox_targets.clear()
		await _sprite.animation_finished
		_attack_hitbox.visible = false
		_attack_hitbox.monitorable = false
		is_attacking = false
#endregion


# Called by Godot for every physics frame. Moves the player-character in response to player inputs,
# gravity, and the physics of the level.
func _physics_process(delta):
	# Don't move if there are no lives left.
	if Global.lives <= 0:
		return

	if is_stunned:
		is_attacking = false
		_attack_hitbox.visible = false
		_attack_hitbox.monitorable = false
		_sprite.play("stunned")
		_sprite.flip_h = velocity.x > 0
		move_and_slide()
		return

	if movement_locked:
		if is_on_floor():
			_sprite.play("idle")
		else:
			if velocity.y > 0:
				_sprite.play("jump_down")
			else:
				_sprite.play("jump_up")
		return
	
	# Don't move if in some kind of cutscene, dialogue, etc.
	if movement_locked or is_attacking:
		return

	# Remove the '#' below to enable the phase special ability
	#_phase()

	if Input.is_action_just_pressed(Actions.lookup(player, "attack")) and not control_locked:
		attack_buffer_timer = (attack_buffer + delta)

	# Handle jump
	if is_on_floor():
		if attack_buffer_timer > 0 and not defeated:
			_attack()
			attack_buffer_timer = 0
			return
		coyote_timer = (coyote_time + delta)
		double_jump_armed = false

	if Input.is_action_just_pressed(Actions.lookup(player, "jump")) and not control_locked and not defeated:
		jump_buffer_timer = (jump_buffer + delta)

	if jump_buffer_timer > 0 and (double_jump_armed or coyote_timer > 0):
		_jump()

	# Reduce velocity if the player lets go of the jump key before the apex.
	# This allows controlling the height of the jump.
	if Input.is_action_just_released(Actions.lookup(player, "jump")) and velocity.y < 0:
		velocity.y *= (1 - (jump_cut_factor / 100.00))

	# Add the gravity.
	if coyote_timer <= 0:
		velocity.y += gravity * delta
	
	if defeated:
		attack_buffer_timer = 0
		jump_buffer_timer = 0
		get_viewport().get_camera_2d().global_position = _defeated_camera_position
		if velocity.y < 0:
			velocity.y = 0
		velocity.x /= 2.0
		move_and_slide()
		return

	# Remove the '#' below to enable the shrink special ability
	#_shrink()

	# Get the input direction and handle the movement/deceleration.
	var direction = Input.get_axis(Actions.lookup(player, "left"), Actions.lookup(player, "right"))
	if direction and not control_locked:
		velocity.x = move_toward(
			velocity.x,
			sign(direction) * speed,
			abs(direction) * acceleration * delta,
		)
	else:
		velocity.x = move_toward(velocity.x, 0, acceleration * delta)

	# Remove the '#' below to enable the glide special ability
	#_glide()

	if velocity == Vector2.ZERO:
		_sprite.play("idle")
	else:
		if not is_on_floor():
			if velocity.y > 0:
				_sprite.play("jump_down")
			else:
				_sprite.play("jump_up")
		else:
			_sprite.play("walk")
		if velocity.x != 0:
			_sprite.flip_h = velocity.x < 0

	_attack_hitbox.scale.x = -1 if _sprite.flip_h else 1
	_sword_trigger_hitbox.scale.x = _attack_hitbox.scale.x
	move_and_slide()

	# Remove the '#' below to enable the teleport special ability
	#_teleport(direction)

	coyote_timer -= delta
	jump_buffer_timer -= delta
	attack_buffer_timer -= delta

## Restore the player to their initial position in the level. Called by _on_lives_changed.
func reset():
	if defeated:
		return
	if not global_lives_initialized:
		global_lives_initialized = true
		return
	if _sprite.sprite_frames.has_animation("defeated"):
		_sprite.play("defeated")
		_defeat_sfx.play()
		defeated = true
		var camera: Camera2D = get_viewport().get_camera_2d()
		_defeated_camera_position = camera.global_position
		await _sprite.animation_finished
		_defeated_timer.start()
		await _defeated_timer.timeout
		camera.position = Vector2.ZERO
	
	position = original_position
	velocity = Vector2.ZERO
	coyote_timer = 0
	jump_buffer_timer = 0
	double_jump_armed = false
	defeated = false


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body is Enemy:
		attack_hitbox_targets.append(body)

func _on_attack_hitbox_body_exited(body: Node2D) -> void:
	attack_hitbox_targets.erase(body)

func _on_checkpoint_reached(pos: Vector2) -> void:
	original_position = pos
	last_checkpoint_position = pos

func turn_to_face_npc(npc: Npc) -> void:
	if npc.position.x < position.x:
		_sprite.flip_h = true
	else:
		_sprite.flip_h = false
	_attack_hitbox.scale.x = -1 if _sprite.flip_h else 1

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	var parent := area.get_parent()
	if not SwordTriggerObject.is_sword_trigger_object(parent):
		return
	if is_attacking:
		parent.hit.emit(sign(parent.global_position.x - global_position.x))
	else:
		attack_hittable_objects.append(area.get_parent())

func _on_attack_hitbox_area_exited(area: Area2D) -> void:
	attack_hittable_objects.erase(area.get_parent())
