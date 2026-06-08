extends Camera2D

var actual_cam_pos : Vector2

@export var player: CharacterBody2D
@export var cam_offset: float = 3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Move camera smoothly
	actual_cam_pos = actual_cam_pos.lerp(player.global_position, delta * cam_offset)

	# Get distance between nearest pixel and actual camera position
	var cam_subpixel_offset: Vector2 = actual_cam_pos.round() - actual_cam_pos
	
	# Send value to shader
	get_parent().get_parent().get_parent().material.set_shader_parameter("cam_offset", cam_subpixel_offset)
	
	# set camera position
	global_position = actual_cam_pos.round()