extends ShopItem
class_name AutoMinerShopItem


func brought() -> void:
	super()
	GlobalDatas.auto_miner_start_requested.emit()
	price = 9999999
