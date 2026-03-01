extends ShopItem
class_name DeeperPocketsShopItem

const BASE_PRICE := 1000

func brought() -> void:
	super()
	GlobalDatas.extra_reach += 75
	price += 500


func reset() -> void:
	super()
	price = BASE_PRICE
