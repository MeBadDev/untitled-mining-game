extends Panel
@onready var display := $HBoxContainer/CoinDisplay

func _ready() -> void:
	GlobalDatas.money_amount_changed.connect(update_coin_count)
	
	
func update_coin_count() -> void:
	display.text = GlobalDatas.format_number(GlobalDatas.get_money())
