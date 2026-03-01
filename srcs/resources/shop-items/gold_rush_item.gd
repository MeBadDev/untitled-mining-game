extends ShopItem
class_name GoldRushShopItem


func brought() -> void:
	super()
	GlobalDatas.gold_rush_started.emit()
