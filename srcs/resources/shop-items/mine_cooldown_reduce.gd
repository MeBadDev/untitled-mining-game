extends ShopItem
class_name ReduceMineCooldownShopItem
var cooldown_steps = {
	0: 0.15,
	1: 0.1,
	2: 0.07,
	3: 0.03,
	4: 0.0
}

var price_tiers = {
	0: 500,
	1: 1000,
	2: 1500,
	3: 3000,
	4: 5000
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
	print(new_cooldown)
	GlobalDatas.block_mine_cooldown = new_cooldown
	if price_tiers.has(GlobalDatas.block_mine_cooldown_tier):
		price = price_tiers[GlobalDatas.block_mine_cooldown_tier]
