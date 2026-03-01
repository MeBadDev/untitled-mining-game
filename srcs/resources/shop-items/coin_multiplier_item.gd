extends ShopItem
class_name CoinMultiplierShopItem

var price_tiers := {
	0: 1000,
	1: 2000,
	2: 4000,
	3: 8000,
	4: 16000,
}


func brought() -> void:
	super()
	GlobalDatas.coin_multiplier_tier += 1
	var next_tier :int = GlobalDatas.coin_multiplier_tier
	if price_tiers.has(next_tier):
		price = price_tiers[next_tier]
	else:
		is_sold_out = true


func reset() -> void:
	super()
	price = price_tiers[0]
