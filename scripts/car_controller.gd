extends Node3D

# Car controller - realistic driving physics
@export var max_speed: float = 180.0
@export var acceleration: float = 40.0
@export var brake_force: float = 60.0
@export var steer_angle: float = 35.0
@export var engine_power: float = 1.0
@export var mass: float = 1200.0
@export var friction: float = 0.98
@export var drift_factor: float = 0.95

var velocity: Vector3 = Vector3.ZERO
var current_speed: float = 0.0
var steer_input: float = 0.0
var throttle: float = 0.0
var braking: bool = false
var reversing: bool = false
var engine_on: bool = true
var handbrake_on: bool = false
var camera_mode: int = 0

@onready var body: RigidBody3D = $Body
@onready var front_left: VehicleWheel3D = $Body/FrontLeft
@onready var front_right: VehicleWheel3D = $Body/FrontRight
@onready var rear_left: VehicleWheel3D = $Body/RearLeft
@onready var rear_right: VehicleWheel3D = $Body/RearRight
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var engine_audio: AudioStreamPlayer3D = $EngineAudio

func _ready():
	body.mass = mass
	body.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	body.center_of_mass = Vector3(0, -0.3, 0)

func _physics_process(delta):
	if not engine_on:
		throttle = 0.0
		return
	
	# Steering input smoothing
	var target_steer = 0.0
	if Input.is_action_pressed("steer_left"):
		target_steer = 1.0
	elif Input.is_action_pressed("steer_right"):
		target_steer = -1.0
	steer_input = lerp(steer_input, target_steer, 8.0 * delta)
	
	# Throttle
	throttle = 0.0
	if Input.is_action_pressed("accelerate"):
		throttle = 1.0
	braking = Input.is_action_pressed("brake")
	reversing = Input.is_action_pressed("reverse")
	handbrake_on = Input.is_action_pressed("handbrake")
	
	# Apply steering to front wheels
	var steer_rad = deg_to_rad(steer_angle) * steer_input
	front_left.steering = steer_rad
	front_right.steering = steer_rad
	
	# Engine force
	var engine_force_val = 0.0
	if throttle > 0:
		engine_force_val = acceleration * engine_power * throttle
	if reversing:
		engine_force_val = -acceleration * 0.6
	
	body.apply_central_force(-body.global_transform.basis.z * engine_force_val * mass)
	
	# Braking
	if braking:
		body.apply_central_force(body.linear_velocity.normalized() * -brake_force * mass)
	if handbrake_on:
		rear_left.brake = 50.0
		rear_right.brake = 50.0
	else:
		rear_left.brake = 0.0
		rear_right.brake = 0.0
	
	# Speed limit
	current_speed = body.linear_velocity.length() * 3.6
	if current_speed > max_speed:
		body.linear_velocity = body.linear_velocity.normalized() * (max_speed / 3.6)
	
	# Drift at high speed turns
	if abs(steer_input) > 0.5 and current_speed > 60:
		var drift = body.linear_velocity * (1.0 - drift_factor) * delta
		body.linear_velocity -= drift
	
	# Camera follow
	_update_camera(delta)
	_update_audio()

func _update_camera(delta):
	var target_pos = body.global_position + Vector3(0, 3, 6)
	camera_pivot.global_position = camera_pivot.global_position.lerp(target_pos, 5.0 * delta)
	camera_pivot.look_at(body.global_position + Vector3(0, 1, 0), Vector3.UP)
	# Camera shake at high speed
	if current_speed > 100:
		camera.h_offset = sin(Time.get_ticks_msec() * 0.05) * 0.05
		camera.v_offset = cos(Time.get_ticks_msec() * 0.07) * 0.03
	else:
		camera.h_offset = 0
		camera.v_offset = 0

func _update_audio():
	if engine_audio:
		engine_audio.pitch_scale = 0.8 + (current_speed / max_speed) * 1.2
		if not engine_audio.playing:
			engine_audio.play()

func _input(event):
	if event.is_action_pressed("horn"):
		$HornAudio.play()
	if event.is_action_pressed("change_camera"):
		camera_mode = (camera_mode + 1) % 3
		_apply_camera_mode()
	if event.is_action_pressed("toggle_engine"):
		engine_on = not engine_on
		if engine_on:
			$EngineStartAudio.play()
		else:
			engine_audio.stop()

func _apply_camera_mode():
	match camera_mode:
		0:
			camera.position = Vector3(0, 3, 6)
		1:
			camera.position = Vector3(0, 8, 12)
		2:
			camera.position = Vector3(0, 1.5, 0.5)

func get_speed_kmh() -> float:
	return current_speed
