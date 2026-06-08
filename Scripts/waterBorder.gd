extends Area2D

@onready var waterLine: Area2D = self
@export var death_sound: AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	waterLine.connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node) -> void:
	print("Collision detected with: ", body)
	body.position = Vector2.ZERO
	var player_audio: AudioStreamPlayer = body.get_node("AudioStreamPlayer")
	if player_audio:
		player_audio.stream = death_sound
		player_audio.play()
