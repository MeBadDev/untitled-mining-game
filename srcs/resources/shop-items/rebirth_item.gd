extends ShopItem
class_name RebirthShopItem


func brought() -> void:
	super()
	GlobalDatas.rebirth_count += 1
	GlobalDatas.reset_for_rebirth()
	GlobalDatas.set_money(0)
	GlobalDatas.rebirth_reset_requested.emit()
	GlobalDatas.mine_reset_requested.emit()
	price = int(price * 2.0)
