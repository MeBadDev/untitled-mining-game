extends ShopItem
class_name MagnetShopItem


func brought() -> void:
	super()
	GlobalDatas.magnet_count += 1
