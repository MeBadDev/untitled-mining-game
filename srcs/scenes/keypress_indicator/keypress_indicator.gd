@tool
extends TextureRect
@export var listen_for : InputEventKey
var key_texture: CompressedTexture2D
var width : int
func _ready() -> void:
	assert(listen_for, "Keybind not assigned!")
	var key := listen_for.as_text_keycode().to_upper()
	var path := "res://srcs/assets/SimpleKeys/SimpleKeys/Jumbo/Dark/Spritesheets/%s.png" % key
	key_texture = load(path)
	width = key_texture.get_width() / 3
	(texture as AtlasTexture).atlas = key_texture
	(texture as AtlasTexture).region = Rect2(0,0,width,20)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == listen_for.keycode:
		if event.pressed:
			(texture as AtlasTexture).region = Rect2(width, 0, width, 20)
		else:
			(texture as AtlasTexture).region = Rect2(0, 0, width, 20)
