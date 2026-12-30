extends Control

@export var tile_scene = preload("res://scenes/tile.tscn")
@export var spawn_interval: float = 0.82
var level_loader = preload("res://scripts/level_loader.gd").new()

var beat_events: Array = []
var next_beat_index := 0

func prepare_beat_events() -> void:
	beat_events.clear()
	beat_events = level_loader.level_data["events"]
	next_beat_index = 0
	print("Prepared beats: ", beat_events.size())

func _ready() -> void:
	#update_layout()
	if level_loader.load_level("res://assets/levels/library/level_processed.json"):
		print("Level loaded!")
		print("BPM: ", level_loader.level_data["bpm"])
		Global.bpm = level_loader.level_data["bpm"]
		spawn_interval = 60/Global.bpm
		print("Duration: ", level_loader.level_data["duration"])
		print("Total events: ", level_loader.level_data["events"].size())
		prepare_beat_events()
	$AudioManager.play_song("res://assets/audio/library/song_001.mp3")
	
	print("Travel time: ", get_tile_travel_time())

	for i in range(5):
		print(beat_events[i]["time"])

#func update_layout() -> void:
	#var screen_size = get_viewport_rect().size
#
	## Hit zone occupies a small horizontal strip
	## at approximately 82% of screen height.
	#var hit_y = screen_size.y * 0.82
#
	#hit_zone.position = Vector2(0, hit_y)
	#hit_zone.size = Vector2(screen_size.x, 5)


var timer: float = 0.0

func _process(_delta: float) -> void:
	if not $AudioManager.song_started:
		return

	var song_time = $AudioManager.get_song_time()
	var travel_time = get_tile_travel_time()
	

	while next_beat_index < beat_events.size():

		var beat_time = beat_events[next_beat_index]["time"]
		var spawn_time = beat_time - travel_time

		if song_time < spawn_time:
			break

		spawn_tile()
		next_beat_index += 1

func spawn_tile() -> void:
	var tile = tile_scene.instantiate()
	var tile_number = randi_range(0, 3)
	add_child(tile)
	tile.position = Vector2((tile_number*Global.tileWidth)+2, -Global.tileHeight)

func get_tile_travel_time() -> float:
	#var tile_height = Global.tileHeight
	var spawn_y = -Global.tileHeight
	

	var target_y = (
		Global.hitZonerelative * get_viewport_rect().size.y
	)

	var distance = target_y - spawn_y
	
	

	return distance / (Global.bpm * Global.speedCoefficient)
	
func game_over() -> void:
	print("GAME OVER!")
	Global.reset_score()
	get_tree().reload_current_scene()
