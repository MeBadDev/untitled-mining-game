extends ShopItem
class_name EarthquakeShopItem


func brought() -> void:
	super()
	GlobalDatas.earthquake_requested.emit()
