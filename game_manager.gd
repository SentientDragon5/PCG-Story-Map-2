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
var bounds : Rect2
@onready var cam: Camera2D = $Camera2D

func _ready() -> void:
	make_locations()
	
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("regenerate"):
		make_locations()
		
func make_locations():
	for c in world.get_children():
		c.queue_free()
		
	var pos = Vector2.ONE * 100
	for i in range(5):
		var zone = Label.new()
		zone.position = pos
		zone.text = places.pick_random() + " of " + emotions.pick_random()
		world.add_child(zone)
		pos += pos.rotated(rad_to_deg(randi_range(-30, 30))) * randf_range(0.8, 1.2)
		

	
