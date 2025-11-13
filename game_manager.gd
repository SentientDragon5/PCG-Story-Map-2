extends Node2D


const places : Array[String] = [
	"Forest",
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

@onready var world: Node2D = $World
@onready var cam: Camera2D = $Camera2D

@export var margin = 60
@export var min_distance = 150
@export var num_locations = 10
@export var max_attempts_per_location = 50

@onready var sample_label: Label = $SampleLabel

var tree_walked : Array[Label]

func _ready() -> void:
	make_locations()
	
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("regenerate"):
		make_locations()

func _process(_delta: float) -> void:
	var mouse_pos = get_local_mouse_position()
	sample_label.position = mouse_pos + Vector2(15, 15)
	
	var closest_zone = get_closest_zone(mouse_pos)
	if closest_zone:
		sample_label.text = closest_zone.text
	else:
		sample_label.text = "..."



# loosely based of https://editor.p5js.org/Cacarisse/sketches/vBSru9PBF
# Poisson Scatter
func make_locations():
	for c in world.get_children():
		c.queue_free()

	var viewport_size = cam.get_viewport_rect().size
	
	for i in range(num_locations):
		for j in range(max_attempts_per_location):
			var candidate_pos = Vector2(
				randf_range(margin, viewport_size.x - margin),
				randf_range(margin, viewport_size.y - margin)
			) - viewport_size * 0.5
			
			var ok = true
			for c in world.get_children():
				if candidate_pos.distance_to(c.position) < min_distance:
					ok = false
					break
			
			if ok:
				var zone = Label.new()
				var emotion_index = randi() % emotions.size()
				
				zone.text = places.pick_random() + " of " + emotions[emotion_index]
				zone.modulate = emotion_colors[emotion_index]
				zone.position = candidate_pos
				
				world.add_child(zone)
				break

func get_closest_zone(point: Vector2) -> Label:
	var min_dist_sq = INF
	var closest_zone: Label = null
	
	for zone in world.get_children():
		if not zone is Label:
			continue
		var dist_sq = point.distance_squared_to(zone.position)
		if dist_sq < min_dist_sq:
			min_dist_sq = dist_sq
			closest_zone = zone
	return closest_zone

@onready var tile_map: TileMapLayer = $TileMapLayer

func paint_ground():
	pass
	
	

func walk_path():
	pass
	#var start_radius = 150
	#var start_pos = cam.global_position + Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * start_radius
	#var start = get_closest_zone(start_pos)
	## pick a point near and branch out in a tree
	#var adj = get_adjecent_zones(start)
