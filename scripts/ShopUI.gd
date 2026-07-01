class_name ShopUI
extends CanvasLayer
 
signal closed
 
enum Mode { BUY, SELL }
 
# Quanto do buy_price o item vale na venda, quando o ItemData não tem sell_price.
const SELL_RATIO: float = 0.5
 
@onready var label_nome:     Label         = $Panel/LabelNomeLoja
@onready var label_gold:     Label         = $Panel/LabelGold
@onready var label_mensagem: Label         = $Panel/LabelMensagem
@onready var item_grid:      GridContainer = $Panel/ScrollContainer/ItemGrid
@onready var btn_fechar:     Button        = $Panel/BtnFechar
@onready var btn_comprar:    Button        = $Panel/BtnComprar   # ajuste o caminho se estiverem noutro pai
@onready var btn_vender:     Button        = $Panel/BtnVender
 
var _shop_data:   ShopData   = null
var _player_unit: PlayerUnit = null
var _mode: Mode = Mode.BUY
 
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_tabs()
	hide()
 
func open(shop: ShopData, unit: PlayerUnit) -> void:
	_shop_data   = shop
	_player_unit = unit
	label_nome.text = shop.shop_name
	label_mensagem.text = ""
	_set_mode(Mode.BUY)
	_update_gold()
	show()
	get_tree().paused = true
 
func close() -> void:
	hide()
	get_tree().paused = false
	closed.emit()
 
# -------------------------------------------------------
# Abas Comprar / Vender (botões criados na cena)
# -------------------------------------------------------
 
func _setup_tabs() -> void:
	# Faz as duas abas se comportarem como toggle exclusivo,
	# sem precisar configurar nada no editor.
	var grupo := ButtonGroup.new()
	for b in [btn_comprar, btn_vender]:
		b.toggle_mode = true
		b.button_group = grupo
	btn_comprar.pressed.connect(_set_mode.bind(Mode.BUY))
	btn_vender.pressed.connect(_set_mode.bind(Mode.SELL))
 
func _set_mode(mode: Mode) -> void:
	_mode = mode
	btn_comprar.button_pressed = (mode == Mode.BUY)
	btn_vender.button_pressed  = (mode == Mode.SELL)
	label_mensagem.text = ""
	_populate()
 
# -------------------------------------------------------
# Popula o grid conforme a aba ativa
# -------------------------------------------------------
 
func _populate() -> void:
	for child in item_grid.get_children():
		child.queue_free()
 
	if _mode == Mode.BUY:
		if _shop_data == null:
			return
		for item in _shop_data.stock:
			_create_item_card(item, item.buy_price, "Comprar", _on_comprar_pressed)
	else:
		for entry in Inventory.get_all_items():
			var item: ItemData = entry["data"]
			var qty: int = entry["quantity"]
			_create_item_card(item, _sell_price(item), "Vender", _on_vender_pressed, qty)
 
func _create_item_card(item: ItemData, price: int, button_text: String, on_pressed: Callable, qty: int = 0) -> void:
	# Card container
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(320, 72)
 
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
 
	# Ícone do item
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode  = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	if item.icon:
		icon.texture = item.icon
	else:
		var placeholder := PlaceholderTexture2D.new()
		placeholder.size = Vector2(56, 56)
		icon.texture = placeholder
	row.add_child(icon)
 
	# Informações do item
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
 
	var lbl_nome := Label.new()
	lbl_nome.text = item.display_name if qty <= 0 else "%s  x%d" % [item.display_name, qty]
	lbl_nome.add_theme_font_size_override("font_size", 14)
	info.add_child(lbl_nome)
 
	var lbl_desc := Label.new()
	lbl_desc.text = item.description
	lbl_desc.add_theme_font_size_override("font_size", 11)
	lbl_desc.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(lbl_desc)
 
	var lbl_preco := Label.new()
	lbl_preco.text = "%d Gold" % price
	lbl_preco.add_theme_font_size_override("font_size", 12)
	lbl_preco.add_theme_color_override("font_color", Color(1, 0.9, 0.3, 1))
	info.add_child(lbl_preco)
 
	# Botão de ação (Comprar ou Vender)
	var btn := Button.new()
	btn.text = button_text
	btn.custom_minimum_size = Vector2(80, 40)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", 13)
	btn.pressed.connect(on_pressed.bind(item, btn))
	row.add_child(btn)
 
	item_grid.add_child(card)
 
# -------------------------------------------------------
# Ações
# -------------------------------------------------------
 
func _on_comprar_pressed(item: ItemData, btn: Button) -> void:
	if _player_unit == null:
		return
	if _player_unit.gold < item.buy_price:
		_show_message("Gold insuficiente!", Color(1, 0.3, 0.3, 1))
		return
 
	_player_unit.gold -= item.buy_price
	Inventory.add_item(item)
 
	_update_gold()
	_show_message("%s comprado!" % item.display_name, Color(0.3, 1, 0.5, 1))
 
	# Evita clique duplo
	btn.disabled = true
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(btn):
		btn.disabled = false
 
func _on_vender_pressed(item: ItemData, _btn: Button) -> void:
	if _player_unit == null:
		return
	# Só credita o gold se a remoção confirmar (id + quantidade conferem)
	if not Inventory.remove_item(item.id, 1):
		return
 
	_player_unit.gold += _sell_price(item)
	_update_gold()
	_show_message("%s vendido!" % item.display_name, Color(0.3, 1, 0.5, 1))
	_populate()   # atualiza quantidades / remove o card quando chega a zero
 
# -------------------------------------------------------
# Helpers
# -------------------------------------------------------
 
func _sell_price(item: ItemData) -> int:
	if "sell_price" in item and item.sell_price > 0:
		return item.sell_price
	return int(item.buy_price * SELL_RATIO)
 
func _update_gold() -> void:
	if _player_unit:
		label_gold.text = "Gold: %d" % _player_unit.gold
 
func _show_message(text: String, color: Color = Color(1, 1, 1, 1)) -> void:
	label_mensagem.text = text
	label_mensagem.add_theme_color_override("font_color", color)
 
func _on_btn_fechar_pressed() -> void:
	close()
