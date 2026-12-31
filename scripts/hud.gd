extends Control

# HUD for speed, gear, etc.
@onready var speed_label: Label = $SpeedLabel
@onready var gear_label: Label = $GearLabel
@onready var minimap: Control = $Minimap

var car: Node3D

func _process(_delta):
	if car and car.has_method("get_speed_kmh"):
		speed_label.text = str(int(car.get_speed_kmh())) + " km/h"
