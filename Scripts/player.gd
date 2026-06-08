extends CharacterBody2D


const SPEED: float = 125
const JUMP_VELOCITY: float = -240.0

var in_end_transition: bool
var in_zoom_end_transition: bool
var zooming: bool
var can_move: bool = true

var default_zoom: float
@export var player_camera: Camera2D
var target_zoom: float
var zoom_tween : Tween = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio: AudioStreamPlayer = $AudioStreamPlayer
@export var land_sound: AudioStream
@export var zoom_sound: AudioStream
@export var jump_sound: AudioStream

func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_animation_finished)
	default_zoom = player_camera.zoom.x
	target_zoom = default_zoom * 0.5

# Play transition animations when needed, and return to idle/walk when they finish
func _on_animation_finished() -> void:
	print("Animation finished: ", animated_sprite.animation)
	if animated_sprite.animation == "jump move end":
		play_if_changed("walk")
		in_end_transition = false
	elif animated_sprite.animation == "jump end":
		play_if_changed("idle")
		in_end_transition = false
	elif animated_sprite.animation == "Meditate":
		play_if_changed("Meditate loop")
	elif animated_sprite.animation == "Meditate end":
		in_zoom_end_transition = false
		zooming = false
		
# PLay an animation if it's not already playing, to avoid restarting it every frame
func play_if_changed(anim_name: String) -> void:
	if animated_sprite.animation != anim_name:
		animated_sprite.play(anim_name)
		print("Playing animation: ", anim_name)
		
# Zoom smoothly
func smooth_zoom(target: float, duration: float = 0.3) -> void:
	if zoom_tween:
		zoom_tween.kill()
		zoom_tween = null
	
	zoom_tween = create_tween()
	zoom_tween.tween_property(player_camera, "zoom", Vector2(target, target), duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await zoom_tween.finished
	zoom_tween = null
	
# Disable movement
func _disable_movement() -> void:
	can_move = false
	print("Movement disabled")
	
# Enable movement
func _enable_movement() -> void:
	can_move = true
	print("Movement enabled")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump and play animation.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		audio.stream = jump_sound
		audio.play()
	
	# Handle zooming
	if Input.is_action_just_pressed("zoom_out") and is_on_floor() and not in_end_transition and can_move:
		zooming = true
		audio.stream = zoom_sound
		audio.play()
		smooth_zoom(target_zoom)
		play_if_changed("Meditate")
	elif Input.is_action_just_released("zoom_out"):
		in_zoom_end_transition = true
		play_if_changed("Meditate end")
		smooth_zoom(default_zoom)
	# Get the input direction and handle the movement/deceleration.
	var direction: float = 0
	if not zooming and can_move:
		direction = Input.get_axis("move_left", "move_right")
	
	# Flip sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	
	# Play jump animations
	if not is_on_floor():
		if velocity.y < 0.0 and direction == 0:
			play_if_changed("Jump start")
		elif direction == 0:
			play_if_changed("falling flail")
		elif velocity.y < 0.0:
			play_if_changed("jump move start")
		else:
			play_if_changed("falling flail move")
	elif direction != 0:
		if animated_sprite.animation == "falling flail move":
			play_if_changed("jump move end")
			in_end_transition = true
		elif animated_sprite.animation != "jump move end" and not in_end_transition:
			play_if_changed("walk")
	# Play landing animations and idle
	else:
		if animated_sprite.animation == "falling flail":
			play_if_changed("jump end")
			in_end_transition = true
		elif animated_sprite.animation != "jump end" and not in_end_transition and not zooming:
			play_if_changed("idle")
		
	# Calculate speed
	velocity.x = direction * SPEED
	
	# Move the character if 
	if not zooming and can_move:
		move_and_slide()
