extends ShopItem
class_name TNTShopItem


func brought() -> void:
	super()
	GlobalDatas.tnt_count += 1
