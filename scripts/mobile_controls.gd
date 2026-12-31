extends Control

# Mobile touch controls
@onready var btn_accelerate: TouchScreenButton = $Accelerate
@onready var btn_brake: TouchScreenButton = $Brake
@onready var btn_reverse: TouchScreenButton = $Reverse
@onready var btn_left: TouchScreenButton = $Left
@onready var btn_right: TouchScreenButton = $Right
@onready var btn_handbrake: TouchScreenButton = $Handbrake
@onready var btn_horn: TouchScreenButton = $Horn
@onready var btn_camera: TouchScreenButton = $Camera
@onready var btn_engine: TouchScreenButton = $Engine

func _ready():
	# Connect touch buttons to input actions
	pass
