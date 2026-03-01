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
	GlobalDatas.mine_reset_requested.connect(reset_mine)
	GlobalDatas.rich_vein_requested.connect(enrich_veins)
	GlobalDatas.cave_in_requested.connect(fill_caves)
	GlobalDatas.earthquake_requested.connect(earthquake)
	GlobalDatas.auto_miner_start_requested.connect(start_auto_miner)
	GlobalDatas.gold_rush_started.connect(start_gold_rush)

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

			if x == 0 or x == WIDTH  - 1:
				set_cell(coords, tiles.bedrock.source_id, Vector2i.ZERO)

const TNT_VALUE_MULTIPLIER := 0.75

const PROTECTED_CELLS := [Vector2i(33, 12), Vector2i(34, 12), Vector2i(35, 12)]

func _get_block_value(base_price: int) -> int:
	var value := float(base_price)
	if GlobalDatas.rebirth_count > 0:
		value *= pow(1.5, GlobalDatas.rebirth_count)
	if GlobalDatas.gold_rush_active:
		value *= 2.0
	if GlobalDatas.coin_multiplier_tier > 0:
		value *= (1.0 + 0.1 * GlobalDatas.coin_multiplier_tier)
	if GlobalDatas.lucky_strike_tier > 0:
		var luck_chances := [0.0, 0.05, 0.1, 0.2]
		if randf() < luck_chances[GlobalDatas.lucky_strike_tier]:
			value *= 2.0
	return int(value)

func _spawn_particle(coords: Vector2i, worth: int) -> void:
	var particle : CoinParticle = coin_particle.instantiate()
	add_child(particle)
	particle.global_position = to_global(map_to_local(coords))
	particle.start_particle(str(worth))

func mine_cell(coords: Vector2i):
	if coords in PROTECTED_CELLS:
		return
	if get_cell_source_id(coords) == tiles.bedrock.source_id:
		if not GlobalDatas.bedrock_breakable:
			return
		var block_worth := _get_block_value(1000)
		GlobalDatas.add_money(block_worth)
		_spawn_particle(coords, block_worth)
		erase_cell(coords)
		return

	if not get_cell_tile_data(coords):
		return

	var base_worth : int = get_cell_tile_data(coords).get_custom_data("price")
	var block_worth := _get_block_value(base_worth)
	GlobalDatas.add_money(block_worth)
	_spawn_particle(coords, block_worth)
	erase_cell(coords)

func explode_area(center: Vector2i, radius: int = 2) -> void:
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			_mine_cell_tnt(Vector2i(center.x + dx, center.y + dy))

func _mine_cell_tnt(coords: Vector2i) -> void:
	if coords in PROTECTED_CELLS:
		return
	if get_cell_source_id(coords) == tiles.bedrock.source_id:
		return
	if not get_cell_tile_data(coords):
		return
	var base_worth := int(get_cell_tile_data(coords).get_custom_data("price"))
	var block_worth := int(_get_block_value(base_worth) * TNT_VALUE_MULTIPLIER)
	GlobalDatas.add_money(block_worth)
	_spawn_particle(coords, block_worth)
	erase_cell(coords)


func _mine_scaled(coords: Vector2i, value_scale: float) -> void:
	if coords in PROTECTED_CELLS:
		return
	if get_cell_source_id(coords) == tiles.bedrock.source_id:
		return
	if not get_cell_tile_data(coords):
		return
	var base_worth := int(get_cell_tile_data(coords).get_custom_data("price"))
	var block_worth := int(_get_block_value(base_worth) * value_scale)
	GlobalDatas.add_money(block_worth)
	_spawn_particle(coords, block_worth)
	erase_cell(coords)


func reset_mine() -> void:
	if _auto_miner_timer != null:
		_auto_miner_timer.stop()
		_auto_miner_timer.queue_free()
		_auto_miner_timer = null
	get_tree().reload_current_scene()


func enrich_veins() -> void:
	for x in range(WIDTH):
		for y in range(top_layer, top_layer + DEPTH - 1):
			var coords := Vector2i(x, y)
			if get_cell_source_id(coords) != tiles.stone.source_id:
				continue
			if randf() > 0.10:
				continue
			var depth_ratio := float(y - top_layer) / float(DEPTH)
			var roll := randf()
			var new_source: int
			if depth_ratio >= 0.75 and roll < 0.25:
				new_source = tiles.diamond_ore.source_id
			elif depth_ratio >= 0.5 and roll < 0.35:
				new_source = tiles.gold_ore.source_id
			elif depth_ratio >= 0.2 and roll < 0.5:
				new_source = tiles.iron_ore.source_id
			else:
				new_source = tiles.coal_ore.source_id
			set_cell(coords, new_source, Vector2i.ZERO)


func fill_caves() -> void:
	for x in range(WIDTH):
		for y in range(top_layer, top_layer + DEPTH - 1):
			var coords := Vector2i(x, y)
			if not get_cell_tile_data(coords):
				set_cell(coords, tiles.stone.source_id, Vector2i.ZERO)


func earthquake() -> void:
	var all_cells: Array[Vector2i] = []
	for x in range(WIDTH):
		for y in range(top_layer, top_layer + DEPTH):
			var coords := Vector2i(x, y)
			if get_cell_tile_data(coords) and get_cell_source_id(coords) != tiles.bedrock.source_id:
				all_cells.append(coords)
	all_cells.shuffle()
	var destroy_count := int(all_cells.size() * 0.3)
	for i in range(destroy_count):
		_mine_scaled(all_cells[i], 0.6)


func drill_down(start: Vector2i) -> void:
	for i in range(8):
		mine_cell(Vector2i(start.x, start.y + i))


func magnet_mine(center_world: Vector2, radius: int = 5) -> void:
	var center_map := local_to_map(to_local(center_world))
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if sqrt(float(dx * dx + dy * dy)) <= radius:
				_mine_scaled(Vector2i(center_map.x + dx, center_map.y + dy), 0.5)


var _auto_miner_timer: Timer = null


func start_auto_miner() -> void:
	if _auto_miner_timer != null:
		return
	_auto_miner_timer = Timer.new()
	_auto_miner_timer.wait_time = 3.0
	_auto_miner_timer.autostart = true
	add_child(_auto_miner_timer)
	_auto_miner_timer.timeout.connect(_auto_mine)


func _auto_mine() -> void:
	var candidates: Array[Vector2i] = []
	for x in range(WIDTH):
		for y in range(top_layer, top_layer + DEPTH):
			var coords := Vector2i(x, y)
			if get_cell_tile_data(coords) and get_cell_source_id(coords) != tiles.bedrock.source_id:
				candidates.append(coords)
	if candidates.is_empty():
		return
	mine_cell(candidates[randi() % candidates.size()])


func start_gold_rush() -> void:
	GlobalDatas.gold_rush_active = true
	get_tree().create_timer(10.0).timeout.connect(func(): GlobalDatas.gold_rush_active = false)
