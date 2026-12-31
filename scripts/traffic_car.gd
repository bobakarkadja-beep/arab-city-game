extends CharacterBody3D

# AI traffic car
@export var speed: float = 50.0
@export var max_speed: float = 120.0
var target_speed: float = 50.0
var lane_offset: float = 0.0
var changing_lane: bool = false

func _physics_process(delta):
	# Simple AI: move forward, occasionally change lanes
	velocity = -transform.basis.z * speed
	move_and_slide()
	
	# Random lane changes
	if randf() < 0.001 and not changing_lane:
		changing_lane = true
		lane_offset = (randi() % 3 - 1) * 3.5
	
	if changing_lane:
		position.x = lerp(position.x, lane_offset, 2.0 * delta)
		if abs(position.x - lane_offset) < 0.1:
			changing_lane = false
	
	# Speed variation
	speed = lerp(speed, target_speed, 1.0 * delta)
	if randf() < 0.005:
		target_speed = 30.0 + randf() * 90.0
