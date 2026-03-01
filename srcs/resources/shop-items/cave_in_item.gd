extends ShopItem
class_name CaveInShopItem


func brought() -> void:
	super()
	GlobalDatas.cave_in_requested.emit()
