extends ColorRect

@export var fall_speed: float = 500.0
@export var accuracy_ratio: float = 0.05

var clicked: bool = false

func _process(delta: float) -> void:
	position.y += fall_speed * delta
	
	if global_position.y > get_viewport_rect().size.y:
		print(global_position.y)
		print(get_viewport_rect().size.y)
		
		if not clicked:
			get_parent().game_over()
		queue_free()


func _on_gui_input(event: InputEvent) -> void:
	if clicked:
		return
	
	var hit_zone = get_tree().get_first_node_in_group("hit_zone")
	
	if hit_zone == null:
		push_error("HitZone not found!")
		return
	
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked = true
			color = Color.ANTIQUE_WHITE
	elif event is InputEventScreenTouch:
		if event.pressed:
			clicked = true
		
