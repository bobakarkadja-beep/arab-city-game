extends Node3D

# Main scene controller
@onready var car: Node3D = $PlayerCar
@onready var traffic: Node3D = $TrafficManager
@onready var hud: CanvasLayer = $HUD

func _ready():
	if hud:
		hud.car = car
