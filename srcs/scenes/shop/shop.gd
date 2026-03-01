extends Control
@onready var item_name_display :Label= %ItemNameLabel
@onready var item_price_display :Label= %PriceLabel
@onready var item_description_display :Label= %ItemDescription
@onready var item_icon_display: TextureRect = %ItemIcon
@onready var item_buy_button :Button= %BuyButton

var current_signal :int = -1

func _on_item_container_item_selected(item: ShopItem) -> void:
	if item_buy_button.is_connected("pressed", _on_buy_button_pressed):
		item_buy_button.disconnect("pressed", _on_buy_button_pressed)
	item_name_display.text = item.name
	item_price_display.text = str(GlobalDatas.format_number(item.price))
	item_description_display.text = item.description
	item_icon_display.texture = item.icon
	current_signal = item_buy_button.pressed.connect(_on_buy_button_pressed.bind(item))
	

func _on_buy_button_pressed(item: ShopItem):
	var players_money := GlobalDatas.get_money()
	if players_money >= item.price:
		item.brought()
		GlobalDatas.set_money(players_money - item.price)
	else:
		print("Not enough money")
