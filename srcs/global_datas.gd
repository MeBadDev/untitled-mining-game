extends Node

var money :int = 0
var block_mine_cooldown := 0.15:
	set(value):
		block_mine_cooldown = value
		mine_cooldown_changed.emit()

var block_mine_cooldown_tier = 0
var tnt_count := 0:
	set(value):
		tnt_count = value
		tnt_count_changed.emit()
var rebirth_count := 0
var extra_reach := 0
var lucky_strike_tier := 0
var coin_multiplier_tier := 0
var gold_rush_active := false
var bedrock_breakable := false
var drill_charge_count := 0
var magnet_count := 0
var towers_in_inventory :Dictionary[Tower.TOWER_TYPE,int] = {
	Tower.TOWER_TYPE.ARCHER: 0,
	Tower.TOWER_TYPE.MAGE: 0,
	Tower.TOWER_TYPE.EXPLOSIVE: 0
}:
	set(value):
		towers_in_inventory = value
		towers_amount_changed.emit()
	
signal towers_amount_changed
signal mine_cooldown_changed
signal money_amount_changed
signal tnt_count_changed
signal mine_reset_requested
signal rich_vein_requested
signal cave_in_requested
signal earthquake_requested
signal auto_miner_start_requested
signal gold_rush_started
signal rebirth_reset_requested


func reset_for_rebirth() -> void:
	block_mine_cooldown = 0.15
	block_mine_cooldown_tier = 0
	tnt_count = 0
	extra_reach = 0
	lucky_strike_tier = 0
	coin_multiplier_tier = 0
	gold_rush_active = false
	bedrock_breakable = false
	drill_charge_count = 0
	magnet_count = 0
	towers_in_inventory = {
		Tower.TOWER_TYPE.ARCHER: 0,
		Tower.TOWER_TYPE.MAGE: 0,
		Tower.TOWER_TYPE.EXPLOSIVE: 0,
	}

func add_money(amount: int):
	money += amount
	money_amount_changed.emit()

func set_money(amount: int):
	money = amount
	money_amount_changed.emit()

func get_money() -> int:
	return money

func format_number(number: float) -> String:
	# this is making me dizzy...
	# hopefully this is correct, because ahhhhhh
	if number >= 1000000000:
		return str(snapped(number / 1000000000.0, 0.1)) + "B"
	elif number >= 1000000:
		return str(snapped(number / 1000000.0, 0.1)) + "M"
	elif number >= 1000:
		return str(snapped(number / 1000.0, 0.1)) + "k"
	else:
		return str(number)
