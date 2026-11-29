extends CharacterBody2D

signal open_time_machine
signal talk_to_npc

const SPEED = 50.0
const AIR_SPEED = 30.0
const JUMP_VELOCITY = -600.0
const LIFT_VELOCITY = [25.0,20.0] # og 36, 25
const MAX_LIFT_VELOCITY = -200.0
const MAX_JUMPS = 1
const JUMP_WINDOW = 0.2
var jump_time = 0
var jumps = MAX_JUMPS

# lets make this less difficult
const MAX_LIVES = 3
const INVINCIBILITY_TIME = 1.0 # lets not immediately take damage again
var lives = MAX_LIVES
var invincibility_timer = 0.0

var gamemode = 'rocket'


@export var texture_front: Texture2D
@export var texture_left: Texture2D
@export var texture_right: Texture2D

@export var teleport_destination: Node2D
const TEXTBOX = preload("res://text_box.tscn")

func _ready() -> void:
	%DeathScreen.visible = false
	update_health_ui()

func _physics_process(delta: float) -> void:
	#if Input.is_action_just_pressed("change_mode"):
		#gamemode = 'normal' if gamemode != 'normal' else 'jetpack'
	
	if invincibility_timer > 0.0:
		invincibility_timer -= delta
		$Sprite2D.modulate.a = 0.6 if int(invincibility_timer * 7) % 2 == 0 else 1.0
	else:
		$Sprite2D.modulate.a = 1.0
	
	if gamemode == 'normal':
		var gravity_multi = 3
		# Add the gravity.
		if is_on_floor():
			jumps = MAX_JUMPS
			jump_time = 0
		else:
			velocity += get_gravity() * gravity_multi * delta
		
		# Handle jump.
		if Input.is_action_just_pressed("up") and jumps > 0:
			if not is_on_floor():
				jumps -= 1
			
			velocity.y = JUMP_VELOCITY
			jump_time = delta
			
		if jump_time < JUMP_WINDOW:
			if Input.is_action_pressed("up"):
				velocity.y = JUMP_VELOCITY
				jump_time += delta
			else:
				jump_time = JUMP_WINDOW
				
	else:
		var gravity_multi = 1
		
		if not is_on_floor():
			velocity += get_gravity() * delta
			
		if Input.is_action_pressed("up"):
			velocity.y -= LIFT_VELOCITY[0] if velocity.y >= 0 else LIFT_VELOCITY[1]
			velocity.y = maxf(velocity.y, MAX_LIFT_VELOCITY)
		if Input.is_action_just_pressed("up") and %DeathScreen.visible == false:
			%rocket_launch.play()
		elif Input.is_action_just_released("up"):
			$rocket_launch.stop() 
			
	var accel = Input.get_axis("left", "right")
	var current_speed = SPEED if is_on_floor() else AIR_SPEED
	velocity.x += accel * current_speed
	velocity.x *= 0.9
	if abs(velocity.x) < 15: velocity.x = 0
	if accel:
		# switch
		if accel > 0:
			$Sprite2D.texture = texture_right
		else:
			$Sprite2D.texture = texture_left
	else:
		# reset
		$Sprite2D.texture = texture_front
	
	move_and_slide()
	
	if is_on_floor() and (Input.is_action_pressed("left") or Input.is_action_pressed("right")):
		if not %step_asteroid.playing:
			%step_asteroid.play()
	elif not is_on_floor() or Input.is_action_just_released("left") or Input.is_action_just_released("right"):
		$step_asteroid.stop()

	var tm_interaction_range = %TimeMachineBox.get_overlapping_bodies()
	for body in tm_interaction_range:
		if body.name == "Player" and Input.is_action_just_pressed("open_time_machine"):
			open_time_machine.emit()
	
	var disable_rocket = %no_fly.get_overlapping_bodies()
	
	for body in disable_rocket:
		if body.name == "Player":
			gamemode = "normal"
	
	check_tile_teleport()

func update_health_ui() -> void:
	var lives_ui = %health_bar.get_children()
	for i in range(lives_ui.size()):
		lives_ui[i].modulate.a = 1.0 if i < lives else 0.25

func _respawn() -> void:
	# go to global position
	lives = MAX_LIVES
	invincibility_timer = 0.0
	
	global_position = %teleport_player.global_position
	velocity = Vector2.ZERO
	_ready()
	# Replace with function body.
	
func check_tile_teleport() -> void:
	if invincibility_timer > 0.0:
		return
				
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider.get_parent().is_in_group("teleporter"):
			lives -= 1
			invincibility_timer = INVINCIBILITY_TIME
			update_health_ui()
			if lives <= 0:
				%DeathScreen.visible = true
			break
