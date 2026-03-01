extends Resource
class_name ShopItem

@export var price := 0
@export var name := "Placeholder Item"
@export var description := "Lorem ipsum or whatever i forgot the rest"
@export var icon :Texture
var is_sold_out := false
signal on_brought


func brought():
	print("Item '%s' brought!" % name)


func reset() -> void:
	is_sold_out = false
