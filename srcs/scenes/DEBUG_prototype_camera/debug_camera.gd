extends Camera2D


func _input(event: InputEvent) -> void:
	position += Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * 100
