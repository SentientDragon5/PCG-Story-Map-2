extends Node2D


const places : Array[String] = [
	"Forest",
	"Mountain",
	"Field",
	"Lake",
	"Desert",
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

var tree_walked : Array[Label] = []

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
				
	paint_ground()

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
	tile_map.clear()
	var viewport_size = cam.get_viewport_rect().size
	
	var world_top_left = -viewport_size * 0.5
	var world_bottom_right = viewport_size * 0.5
	
	var map_top_left = tile_map.local_to_map(world_top_left)
	var map_bottom_right = tile_map.local_to_map(world_bottom_right)
	map_top_left -= Vector2i(2, 2)
	map_bottom_right += Vector2i(2, 2)

	for y in range(map_top_left.y, map_bottom_right.y + 1):
		for x in range(map_top_left.x, map_bottom_right.x + 1):
			var tile_pos = Vector2i(x, y)
			
			var world_pos = tile_map.map_to_local(tile_pos)
			
			var closest_zone = get_closest_zone(world_pos)
			var place = closest_zone.text.split(" ")[0]
			var atlas_coords = Vector2i(0, 0)
			
			match place:
				"Field", "Village", "Forest":
					atlas_coords = Vector2i(0, 0) # grass
				"Lake":
					atlas_coords = Vector2i(1, 0) # snow
				"Mountain":
					atlas_coords = Vector2i(1, 1) # rock
				"Desert":
					atlas_coords = Vector2i(0, 1) # sand
				_:
					atlas_coords = Vector2i(0, 0) # grass
			
			tile_map.set_cell(tile_pos, 0, atlas_coords)
	

func walk_path():
	pass
	#var start_radius = 150
	#var start_pos = cam.global_position + Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * start_radius
	#var start = get_closest_zone(start_pos)
	## pick a point near and branch out in a tree
	#var adj = get_adjecent_zones(start)
