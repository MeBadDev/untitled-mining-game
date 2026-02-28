extends TileMapLayer
class_name MiningLayer
@export var STONE_START = 16
@export var DEPTH = 24
@export var WIDTH = 64
@export var ore_head_count = 32
@export var coin_particle :PackedScene
@onready var rng := RandomNumberGenerator.new()
const tiles = {
	"bedrock": {
		"source_id": 7,
		
		},
	"dirt": {
		"source_id": 8,
		},
	"stone": {
		"source_id": 9,
		},
	"coal_ore": {
		"source_id": 10,
		"connect_rate": 0.8
		},
	"diamond_ore": {
		"source_id": 11,
		"connect_rate": 0.5
		},
	"gold_ore": {
		"source_id": 12,
		"connect_rate" : 0.6
		},
	"iron_ore": {
		"source_id": 13,
		"connect_rate": 0.7
		},
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for x in WIDTH:
		for i in 3:
			var coord := Vector2i(x, STONE_START - (i + 1))
			set_cell(coord, tiles.dirt.source_id, Vector2i.ZERO)
		for y in DEPTH:
			var coord := Vector2i(x, y + STONE_START)
			if y == DEPTH - 1:
				set_cell(coord, tiles.bedrock.source_id, Vector2i.ZERO)
				continue
			set_cell(coord, tiles.stone.source_id, Vector2i.ZERO)
	# place ores at random positions
	for i in ore_head_count:
		var ore_type :Dictionary = [tiles.coal_ore, tiles.diamond_ore, tiles.gold_ore, tiles.iron_ore].pick_random()
		var walk := true
		var head_x := rng.randi_range(0,WIDTH)
		var head_y := rng.randi_range(STONE_START, DEPTH + STONE_START)
		var head_coords := Vector2i(head_x, head_y)
		generate_ore(head_coords, ore_type)
		


func generate_ore(head_coords: Vector2i, ore_type: Dictionary):
	var walk = true
	while walk:
			var out_of_map := head_coords.y <= STONE_START or head_coords.y >= STONE_START + DEPTH - 1
			if out_of_map:
				walk = false
				return
			if rng.randf() <= 0.6:
				walk = false
				
			# Replace the cell with the ore
			set_cell(head_coords, ore_type.source_id, Vector2i.ZERO)
			# Randomly walk in these directions
			var directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
			head_coords += directions.pick_random()
# TODO: Remove this. This reloads the scene every time R is pressed to debug
func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("DEBUG_reload_scene"):
		get_tree().reload_current_scene()

func mine_cell(coords: Vector2i):
	# passing an empty/invalid source id + atlas coords replaces the cell with nothing
	# essentially removing the cell
	if get_cell_source_id(coords) == tiles.bedrock.source_id:
		return
	
	if not get_cell_tile_data(coords):
		# the tile does not exists or does not have a price.
		return
	# add block worth to player's wallet
	var block_worth : int = get_cell_tile_data(coords).get_custom_data("price")
	GlobalDatas.add_money(block_worth)
	# Play animation
	var particle :CoinParticle = coin_particle.instantiate()
	add_child(particle)
	particle.global_position = to_global(map_to_local(coords))
	particle.start_particle(str(block_worth))
	erase_cell(coords)
