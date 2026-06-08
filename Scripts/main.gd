extends Node
@onready var door : Node2D = $SubViewportContainer/SubViewport/"Game scene"/Door
@onready var player : Node2D = $SubViewportContainer/SubViewport/"Game scene"/Alien
@onready var HUD: Label= $CanvasLayer/"In Game UI"/HUD/VBoxContainer/"Text Box"/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	door.offering_started.connect(HUD._on_door_opened)
	door.door_opening.connect(player._disable_movement)
	door.offering_accepted.connect(HUD._on_offering_accepted)
	door.offering_accepted.connect(player._enable_movement)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
