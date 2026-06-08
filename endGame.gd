extends Area2D

@onready var endGameBox: Area2D = self

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	endGameBox.connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node) -> void:
	print("Collision detected with: ", body)
	get_tree().quit()