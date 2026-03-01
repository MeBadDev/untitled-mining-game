extends Resource
class_name Tower

@export var name : String
@export var damage : int
@export var range : int
@export var tier : int
@export var fire_rate : int

enum TOWER_TYPE {
	ARCHER,
	MAGE,
	EXPLOSIVE
}
