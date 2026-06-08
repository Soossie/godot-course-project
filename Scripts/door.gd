extends Node

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var doorTrigger: Area2D = $DoorTrigger
@export var tilemapLayer: TileMapLayer
var opened: bool
var offering: bool
signal offering_started
signal door_opening
signal offering_accepted
var accepted: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	doorTrigger.connect("body_entered", Callable(self, "_on_body_entered"))
	animated_sprite.animation_finished.connect(_on_animation_finished)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and not accepted and offering:
		print("Interact pressed")
		accepted = true
		animated_sprite.play("Close")
		emit_signal("offering_accepted")
		_move_tile_area(
			tilemapLayer,
			Vector2i(40, 11),
			Vector2i(4, 6),
			Vector2i(0, -2)
		)
		_move_tile_area(
			tilemapLayer,
			Vector2i(-8, -4),
			Vector2i(4, 5),
			Vector2i(0, 3)
		)

func _on_body_entered(body: Node) -> void:
	if opened: return
	print("Collision detected with: ", body)
	opened = true
	animated_sprite.play("Open")
	emit_signal("door_opening")
	
	
func _on_animation_finished() -> void:
	if animated_sprite.animation == "Open":
		offering = true
		emit_signal("offering_started")
		
func _move_tile_area(
	layer: TileMapLayer,
	origin: Vector2i,
	size: Vector2i,
	offset: Vector2i
) -> void:
	var tiles := []
	for y in size.y:
		for x in size.x:
			var pos: Vector2i = origin + Vector2i(x, y)
			var source_id: int = layer.get_cell_source_id(pos)
			
			if source_id != -1:
				tiles.append({
					"from": pos,
					"to": pos + offset,
					"source": source_id,
					"atlas": layer.get_cell_atlas_coords(pos),
					"alt": layer.get_cell_alternative_tile(pos)
				})
				
	for tile: Variant in tiles:
		layer.erase_cell(tile.from)
	
	for tile: Variant in tiles:
		layer.set_cell(
			tile.to,
			tile.source,
			tile.atlas,
			tile.alt
		)
