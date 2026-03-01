extends ShopItem
class_name DeeperPocketsShopItem


func brought() -> void:
	super()
	GlobalDatas.extra_reach += 75
	price += 500
