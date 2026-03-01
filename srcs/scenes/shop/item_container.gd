extends GridContainer
@export var avaliable_items : Array[ShopItem]

@onready var item_template :PanelContainer = $ItemTemplate
@onready var template_texture_resource :StyleBoxTexture= $ItemTemplate/MarginContainer/Button.get_theme_stylebox("normal")

signal item_selected(item: ShopItem)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalDatas.rebirth_reset_requested.connect(_on_rebirth_reset)
	for items in avaliable_items:
		var new_item := item_template.duplicate(true)
		var new_style :StyleBoxTexture = template_texture_resource.duplicate(true)
		var icon_button :Button= new_item.get_node("MarginContainer/Button")
		new_style.set_texture(items.icon)
		icon_button.remove_theme_stylebox_override("normal")
		icon_button.add_theme_stylebox_override("normal", new_style)
		new_item.show()
		add_child(new_item)
		
		icon_button.pressed.connect(_on_item_pressed.bind(items))

func _on_item_pressed(item: ShopItem) -> void:
	item_selected.emit(item)


func _on_rebirth_reset() -> void:
	for item in avaliable_items:
		item.reset()
