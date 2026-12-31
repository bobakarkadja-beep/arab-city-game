extends Node3D

# Traffic manager - spawns and manages AI traffic cars
@export var traffic_car_scene: PackedScene
@export var spawn_interval: float = 2.0
@export var max_cars: int = 20
@export var road_length: float = 500.0

var cars: Array = []
var spawn_timer: float = 0.0
var lanes: Array = [-3.5, 0.0, 3.5]

func _ready():
	for i in range(5):
		_spawn_car()

func _process(delta):
	spawn_timer += delta
	if spawn_timer >= spawn_interval and cars.size() < max_cars:
		spawn_timer = 0.0
		_spawn_car()
	
	# Remove off-screen cars
	for car in cars.duplicate():
		if car.global_position.z > 100 or car.global_position.z < -road_length:
			cars.erase(car)
			car.queue_free()

func _spawn_car():
	if traffic_car_scene == null:
		return
	var car = traffic_car_scene.instantiate()
	var lane = lanes[randi() % lanes.size()]
	car.global_position = Vector3(lane, 0.5, -road_length + randf() * 50)
	car.speed = 40.0 + randf() * 60.0
	add_child(car)
	cars.append(car)
