extends Control
@onready var item_name_display :Label= %ItemNameLabel
@onready var item_price_display :Label= %PriceLabel
@onready var item_description_display :Label= %ItemDescription
@onready var item_icon_display: TextureRect = %ItemIcon
@onready var item_buy_button :Button= %BuyButton

var current_signal :int = -1
var is_shop_open := false

func update_shop_entry(item: ShopItem):
	if item_buy_button.is_connected("pressed", _on_buy_button_pressed):
			item_buy_button.disconnect("pressed", _on_buy_button_pressed)
	item_name_display.text = item.name
	item_description_display.text = item.description
	item_icon_display.texture = item.icon
	if item.is_sold_out:
		item_price_display.text = "SOLD OUT"
		item_buy_button.disabled = true
		return
	item_price_display.text = str(GlobalDatas.format_number(item.price))
	item_buy_button.disabled = false
	current_signal = item_buy_button.pressed.connect(_on_buy_button_pressed.bind(item))
	
func _on_item_container_item_selected(item: ShopItem) -> void:
	update_shop_entry(item)

func _on_buy_button_pressed(item: ShopItem):
	var players_money := GlobalDatas.get_money()
	if players_money >= item.price:
		GlobalDatas.set_money(players_money - item.price)
		item.brought()
	else:
		$NotEnough.show()
		get_tree().create_timer(1.5).timeout.connect($NotEnough.hide)
	update_shop_entry(item)
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_released("open_shop") and not $AnimationPlayer.is_playing():
		if not is_shop_open:
			$AnimationPlayer.play("fly")
		else:
			$AnimationPlayer.play("fly",-1,-1,true)
		
		is_shop_open = not is_shop_open

func _on_close_button_pressed() -> void:
	if $AnimationPlayer.is_playing():
		return
	if is_shop_open:
		$AnimationPlayer.play("fly",-1,-1,true)
	is_shop_open = false
