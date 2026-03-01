extends ShopItem
class_name TowerShopItem

@export var type: Tower.TOWER_TYPE


func brought():
	super()
	GlobalDatas.towers_in_inventory[type] += 1
