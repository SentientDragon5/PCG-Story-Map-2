extends Node2D


const places : Array[String] = [
	"Forest",
	"Cliffs",
	"Mountain",
	"Field",
	"Lake",
	"River",
	"Village"
]

const emotions : Array[String] = [
	"Joy",
	"Sadness",
	"Terror",
	"Indifference",
	"Mystery"
]

const emotion_colors : Array[Color] = [
	Color.DARK_ORANGE,
	Color.DARK_BLUE,
	Color.DARK_RED,
	Color.DIM_GRAY,
	Color.REBECCA_PURPLE
]

var locations : Array[Node]
@onready var world: Node2D = $World
@onready var cam: Camera2D = $Camera2D

@export var margin = 60

func _ready() -> void:
	make_locations()
	
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("regenerate"):
		make_locations()
		
func make_locations():
	for c in world.get_children():
		c.queue_free()

	var viewport_size = cam.get_viewport_rect().size
	
	for i in range(5):
		var zone = Label.new()
		var emotion_index = randi() % emotions.size()
		
		zone.text = places.pick_random() + " of " + emotions[emotion_index]
		zone.modulate = emotion_colors[emotion_index]
		
		zone.position = Vector2(
			randf_range(margin, viewport_size.x - margin),
			randf_range(margin, viewport_size.y - margin)
		) - viewport_size * 0.5
		
		world.add_child(zone)
