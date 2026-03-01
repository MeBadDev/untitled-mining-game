extends ShopItem
class_name ResetMineShopItem


func brought() -> void:
	super()
	GlobalDatas.mine_reset_requested.emit()
