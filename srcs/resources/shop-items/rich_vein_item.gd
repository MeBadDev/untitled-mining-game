extends ShopItem
class_name RichVeinShopItem


func brought() -> void:
	super()
	GlobalDatas.rich_vein_requested.emit()
