extends TileMapLayer
class_name MiningLayer

@export var DEPTH = 48 # Updated to 48
@export var WIDTH = 36
@export var top_layer := 15
@export var coin_particle : PackedScene

# Two noise generators for terrain and ores
var cave_noise := FastNoiseLite.new()
var ore_noise := FastNoiseLite.new()

const tiles = {
	"bedrock": { "source_id": 7 },
	"dirt": { "source_id": 8 },
	"stone": { "source_id": 9 },
	"coal_ore": {
		"source_id": 10,
		"threshold": 0.4,
		"min_depth": 5.0, 
		"offset": 1000 
	},
	"iron_ore": {
		"source_id": 13,
		"threshold": 0.55,
		"min_depth": 0.2, 
		"offset": 2000
	},
	"gold_ore": {
		"source_id": 12,
		"threshold": 0.7,
		"min_depth": 0.5, 
		"offset": 3000
	},
	"diamond_ore": {
		"source_id": 11,
		"threshold": 0.7,
		"min_depth": 0.75, 
		"offset": 3000
	},
}

func _ready() -> void:
	randomize()
	cave_noise.seed = randi()
	cave_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	cave_noise.frequency = 0.07
	
	ore_noise.seed = randi()
	ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	ore_noise.frequency = 0.15 
	
	generate_world()

func generate_world() -> void:
	for x in range(WIDTH):
		for y in range(top_layer, top_layer + DEPTH):
			var coords := Vector2i(x, y)
			if y == top_layer + DEPTH - 1:
				set_cell(coords, tiles.bedrock.source_id, Vector2i.ZERO)
				continue
				
			if cave_noise.get_noise_2d(x, y) > 0.4:
				continue 
				
			var depth_ratio : float = float(y - top_layer) / float(DEPTH)
			
			var final_source_id = tiles.stone.source_id
			

			if depth_ratio >= tiles.diamond_ore.min_depth and ore_noise.get_noise_2d(x + tiles.diamond_ore.offset, y) > tiles.diamond_ore.threshold:
				final_source_id = tiles.diamond_ore.source_id
			elif depth_ratio >= tiles.gold_ore.min_depth and ore_noise.get_noise_2d(x + tiles.gold_ore.offset, y) > tiles.gold_ore.threshold:
				final_source_id = tiles.gold_ore.source_id
			elif depth_ratio >= tiles.iron_ore.min_depth and ore_noise.get_noise_2d(x + tiles.iron_ore.offset, y) > tiles.iron_ore.threshold:
				final_source_id = tiles.iron_ore.source_id
			elif depth_ratio >= tiles.coal_ore.min_depth and ore_noise.get_noise_2d(x + tiles.coal_ore.offset, y) > tiles.coal_ore.threshold:
				final_source_id = tiles.coal_ore.source_id
				
			set_cell(coords, final_source_id, Vector2i.ZERO)

# TODO: Remove this. This reloads the scene every time R is pressed to debug
func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("DEBUG_reload_scene"):
		get_tree().reload_current_scene()

func mine_cell(coords: Vector2i):
	if get_cell_source_id(coords) == tiles.bedrock.source_id:
		return
	
	if not get_cell_tile_data(coords):
		return
		
	var block_worth : int = get_cell_tile_data(coords).get_custom_data("price")
	GlobalDatas.add_money(block_worth)
	
	var particle : CoinParticle = coin_particle.instantiate()
	add_child(particle)
	particle.global_position = to_global(map_to_local(coords))
	particle.start_particle(str(block_worth))
	erase_cell(coords)
