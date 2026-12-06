
extends Control

@onready var hit_zone = get_tree().get_first_node_in_group("hit_zone")
@export var tile_scene = preload("res://scenes/tile.tscn")
@export var spawn_interval: float = 0.82

func _ready() -> void:
	update_layout()

func update_layout() -> void:
	var screen_size = get_viewport_rect().size

	# Hit zone occupies a small horizontal strip
	# at approximately 82% of screen height.
	var hit_y = screen_size.y * 0.82

	hit_zone.position = Vector2(0, hit_y)
	hit_zone.size = Vector2(screen_size.x, 5)


var timer: float = 0.0

func _process(delta: float) -> void:
	timer += delta

	if timer >= spawn_interval:
		spawn_tile()
		timer = 0.0

func spawn_tile() -> void:
	var tile = tile_scene.instantiate()
	var tile_number = randi_range(0, 3)
	add_child(tile)
	tile.position = Vector2(tile_number*180, -300)
	
func game_over() -> void:
	print("GAME OVER!")
	get_tree().reload_current_scene()
