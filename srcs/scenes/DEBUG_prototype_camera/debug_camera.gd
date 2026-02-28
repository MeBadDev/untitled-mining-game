extends Camera2D


func _input(event: InputEvent) -> void:
	# TODO: review where this camera is used and remove it in release
	position += Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * 100
	if Input.is_action_just_pressed("ui_accept"):
		print(get_global_mouse_position())
