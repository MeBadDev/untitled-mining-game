extends ShopItem
class_name ReduceMineCooldownShopItem
var cooldown_steps = {
	0: 0.15,
	1: 0.12,
	2: 0.09,
	3: 0.06,
	4: 0.03,
}

var price_tiers = {
	0: 1000,
	1: 2500,
	2: 6000,
	3: 15000,
	4: 35000,
}

func calculate_new_cooldown() -> float:
	var level = GlobalDatas.block_mine_cooldown_tier
	if cooldown_steps.has(level):
		return cooldown_steps[level]
	
	return 0.0

func brought():
	super()
	GlobalDatas.block_mine_cooldown_tier += 1
	var new_cooldown = calculate_new_cooldown()
	GlobalDatas.block_mine_cooldown = new_cooldown
	if price_tiers.has(GlobalDatas.block_mine_cooldown_tier):
		price = price_tiers[GlobalDatas.block_mine_cooldown_tier]
	else:
		is_sold_out = true


func reset() -> void:
	super()
	price = price_tiers[0]
