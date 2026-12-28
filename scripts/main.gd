extends Control

var money: float = 25000.0
var inventory: Dictionary = {}
var components = [
	{"name": "RTX 5090 32GB", "type": "GPU", "price": 6999, "stock": 5},
	{"name": "RTX 5080 16GB", "type": "GPU", "price": 1999, "stock": 12},
	{"name": "RTX 5070 Ti 16GB", "type": "GPU", "price": 1399, "stock": 20},
	{"name": "RX 9070 XT 16GB", "type": "GPU", "price": 999, "stock": 15},
	{"name": "Ryzen 9 9950X3D", "type": "CPU", "price": 699, "stock": 8},
	{"name": "Ryzen 7 9800X3D", "type": "CPU", "price": 444, "stock": 14},
	{"name": "Ryzen 5 9600X", "type": "CPU", "price": 199, "stock": 25},
	{"name": "Intel Core Ultra 9", "type": "CPU", "price": 599, "stock": 10},
	{"name": "DDR5 32GB", "type": "RAM", "price": 485, "stock": 30},
	{"name": "DDR5 64GB", "type": "RAM", "price": 1000, "stock": 18},
	{"name": "DDR4 32GB", "type": "RAM", "price": 184, "stock": 40}
]

var balance_label: Label
var shop_container: VBoxContainer
var category = "ALL"

func _ready():
	build_interface()
	refresh_shop()

func build_interface():
	var background = ColorRect.new()
	background.color = Color("#10151d")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var main = VBoxContainer.new()
	main.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.add_theme_constant_override("separation", 12)
	main.add_theme_constant_override("margin_left", 25)
	main.add_theme_constant_override("margin_right", 25)
	main.add_theme_constant_override("margin_top", 20)
	add_child(main)

	var header = HBoxContainer.new()
	main.add_child(header)

	var title = Label.new()
	title.text = "CompCreate"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#38e59a"))
	header.add_child(title)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	balance_label = Label.new()
	balance_label.add_theme_font_size_override("font_size", 22)
	balance_label.add_theme_color_override("font_color", Color.WHITE)
	header.add_child(balance_label)

	var subtitle = Label.new()
	subtitle.text = "PC COMPONENT STORE  |  BUILD YOUR BUSINESS"
	subtitle.add_theme_color_override("font_color", Color("#8493a5"))
	main.add_child(subtitle)

	var separator = HSeparator.new()
	main.add_child(separator)

	var categories = HBoxContainer.new()
	main.add_child(categories)

	for item in ["ALL", "GPU", "CPU", "RAM"]:
		var button = Button.new()
		button.text = item
		button.custom_minimum_size = Vector2(100, 40)
		button.pressed.connect(func(): select_category(item))
		categories.add_child(button)

	var heading = Label.new()
	heading.text = "COMPONENT MARKET"
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", Color("#38e59a"))
	main.add_child(heading)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(scroll)

	shop_container = VBoxContainer.new()
	shop_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_container.add_theme_constant_override("separation", 8)
	scroll.add_child(shop_container)

func select_category(value: String):
	category = value
	refresh_shop()

func refresh_shop():
	if shop_container == null:
		return

	for child in shop_container.get_children():
		child.queue_free()

	balance_label.text = "BALANCE: $" + str(int(money))

	for part in components:
		if category != "ALL" and part.type != category:
			continue

		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 75)
		shop_container.add_child(panel)

		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 15)
		panel.add_child(row)

		var info = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var name_label = Label.new()
		name_label.text = part.name
		name_label.add_theme_font_size_override("font_size", 18)
		info.add_child(name_label)

		var details = Label.new()
		details.text = part.type + "  |  Stock: " + str(part.stock)
		details.add_theme_color_override("font_color", Color("#9baabd"))
		info.add_child(details)

		var price = Label.new()
		price.text = "$" + str(part.price)
		price.add_theme_font_size_override("font_size", 18)
		price.add_theme_color_override("font_color", Color("#38e59a"))
		row.add_child(price)

		var buy = Button.new()
		buy.text = "BUY"
		buy.custom_minimum_size = Vector2(90, 40)
		buy.pressed.connect(func(): buy_component(part))
		row.add_child(buy)

func buy_component(part: Dictionary):
	if part.stock <= 0:
		return

	if money < part.price:
		return

	money -= part.price
	part.stock -= 1
	inventory[part.name] = inventory.get(part.name, 0) + 1
	refresh_shop()
