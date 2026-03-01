extends ShopItem
class_name LuckyStrikeShopItem

var price_tiers := {
	0: 2000,
	1: 5000,
	2: 10000,
}


func brought() -> void:
	super()
	GlobalDatas.lucky_strike_tier += 1
	var next_tier :int = GlobalDatas.lucky_strike_tier
	if price_tiers.has(next_tier):
		price = price_tiers[next_tier]
	else:
		is_sold_out = true


func reset() -> void:
	super()
	price = price_tiers[0]
