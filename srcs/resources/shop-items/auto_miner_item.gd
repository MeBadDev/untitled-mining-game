extends ShopItem
class_name AutoMinerShopItem


func brought() -> void:
	super()
	GlobalDatas.auto_miner_start_requested.emit()
	is_sold_out = true


func reset() -> void:
	super()
