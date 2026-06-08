extends Label
@onready var label_text: Label = self
@onready var text_box: Control = get_parent()
var expanding_tween: Tween = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	label_text.text = ""
	text_box.custom_minimum_size = Vector2(600.0, 0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
func _on_door_opened() -> void:
	smooth_zoom(200.0)
	print("Got here, opening text box")
	label_text.text = "Accept?"

func _on_offering_accepted() -> void:
	smooth_zoom(0)
	label_text.text = ""

func smooth_zoom(target: float, duration: float = 0.4) -> void:
	if expanding_tween:
		expanding_tween.kill()
		expanding_tween = null
	
	expanding_tween = create_tween()
	expanding_tween.tween_property(text_box, "custom_minimum_size", Vector2(600.0, target), duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await expanding_tween.finished
	expanding_tween = null
