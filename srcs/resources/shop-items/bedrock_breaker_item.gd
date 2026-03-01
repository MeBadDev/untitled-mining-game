extends ShopItem
class_name BedrockBreakerShopItem


func brought() -> void:
	super()
	GlobalDatas.bedrock_breakable = true
	is_sold_out = true


func reset() -> void:
	super()
