extends Control

@export var tile_scene = preload("res://scenes/tile.tscn")
@export var spawn_interval: float = 0.82
var level_loader = preload("res://scripts/level_loader.gd").new()

var beat_events: Array = []
var next_beat_index := 0
var lane_cooldowns: Array[float] = [0.0, 0.0, 0.0, 0.0]
const LANE_ACTIONS: Array[String] = ["lane_0", "lane_1", "lane_2", "lane_3"]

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

func _process(delta: float) -> void:
	for i in range(lane_cooldowns.size()):
		if lane_cooldowns[i] > 0.0:
			lane_cooldowns[i] = max(0.0, lane_cooldowns[i] - delta)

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
	var available_lanes: Array[int] = []
	for i in range(lane_cooldowns.size()):
		if lane_cooldowns[i] <= 0.0:
			available_lanes.append(i)

	if available_lanes.is_empty():
		return

	var tile_number: int = available_lanes.pick_random()
	lane_cooldowns[tile_number] = Global.lane_cooldown

	var tile = tile_scene.instantiate()
	tile.lane = tile_number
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
	
func _unhandled_input(event: InputEvent) -> void:
	for lane_index in range(LANE_ACTIONS.size()):
		if event.is_action_pressed(LANE_ACTIONS[lane_index]):
			try_hit_lane(lane_index)
			break

func try_hit_lane(lane_index: int) -> void:
	var best_tile = null
	var lowest_y: float = -INF

	for child in get_children():
		if child.has_method("is_in_hit_zone") and child.lane == lane_index and not child.clicked:
			if child.is_in_hit_zone() and child.global_position.y > lowest_y:
				lowest_y = child.global_position.y
				best_tile = child

	if best_tile != null:
		best_tile.onClicky()

func game_over() -> void:
	print("GAME OVER!")
	Global.reset_score()
	get_tree().reload_current_scene()
