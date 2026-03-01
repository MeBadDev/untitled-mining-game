extends ShopItem
class_name DrillChargeShopItem


func brought() -> void:
	super()
	GlobalDatas.drill_charge_count += 1
