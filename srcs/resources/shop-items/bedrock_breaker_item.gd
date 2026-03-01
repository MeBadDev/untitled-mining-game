extends ShopItem
class_name BedrockBreakerShopItem


func brought() -> void:
	super()
	GlobalDatas.bedrock_breakable = true
	price = 9999999
