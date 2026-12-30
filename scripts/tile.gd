extends ColorRect

@export var fall_speed = Global.bpm*Global.speedCoefficient
@export var accuracy_ratio: float = 0.13

var clicked: bool = false

func _ready() -> void:
	size.x = (get_viewport_rect().size.x / 4)-2
	size.y = get_viewport_rect().size.y / 4
	Global.tileHeight = size.y
	Global.tileWidth = size.x
	
func _process(delta: float) -> void:
	position.y += fall_speed * delta
	
	if global_position.y > get_viewport_rect().size.y:
		
		if not clicked:
			get_parent().game_over()
		queue_free()


func _on_gui_input(event: InputEvent) -> void:
	if clicked:
		return
	
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			print(global_position.y)
			onClicky()
	elif event is InputEventScreenTouch:
		if event.pressed:
			onClicky()
		
func onClicky() -> void:
	clicked = true
	
	var distance = abs(global_position.y + (size.y/2)  - (get_viewport_rect().size.y * Global.hitZonerelative))
	var tolerance = get_viewport_rect().size.y * accuracy_ratio
	
	var points = 2 if distance <= tolerance else 1
	
	Global.add_score(points)
	color = Color.ANTIQUE_WHITE if points == 2 else Color.SKY_BLUE
	
