class_name InventoryUI
extends CanvasLayer
 
signal item_used_in_battle(result: Dictionary)
signal closed
 
@onready var item_list:    VBoxContainer = $Panel/ItemList
@onready var label_titulo: Label         = $Panel/LabelTitulo
@export var color_normal:   Color = Color(1, 1, 1, 1)
@export var color_hovered:  Color = Color(1, 1, 0.4, 1)   # amarelo pixel art
@export var color_disabled: Color = Color(0.4, 0.4, 0.4, 1)
@export var prefix_hovered: String = "▶"
@export var prefix_normal:  String = ""               # espaço para alinhar
 
# Áudio opcional — arraste um AudioStreamPlayer no Inspector
@export var sfx_hover:   AudioStreamPlayer = null
@export var sfx_confirm: AudioStreamPlayer = null
 
var _buttons: Array[Button] = []
var _focused_index: int = -1
enum Mode { ALL, CONSUMABLES_ONLY }
var mode: Mode = Mode.ALL
var battle_target: Unit = null
 
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	_collect_buttons()
 
func open(display_mode: Mode = Mode.ALL, target: Unit = null) -> void:
	mode = display_mode
	battle_target = target
	label_titulo.text = "Consumíveis" if mode == Mode.CONSUMABLES_ONLY else "Inventário"
	_populate()
	show()
 
func close() -> void:
	hide()
	closed.emit()
 
func _populate() -> void:
	for child in item_list.get_children():
		child.queue_free()
 
	var items: Array[ItemData] = []
	if mode == Mode.CONSUMABLES_ONLY:
		items = Inventory.get_items_of_type(ItemData.ItemType.CONSUMABLE)
	else:
		# Converte Array para Array[ItemData] corretamente
		for entry in Inventory.get_all_items():
			items.append(entry["data"] as ItemData)
 
	if items.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Nenhum item."
		empty_label.add_theme_font_size_override("font_size", 14)
		item_list.add_child(empty_label)
		return
 
	for item in items:
		_create_item_row(item)
 
func _create_item_row(item: ItemData) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
 
	var label := Label.new()
	var qty := Inventory.get_quantity(item.id)
	label.text = "%s  x%d" % [item.display_name, qty]
	label.add_theme_font_size_override("font_size", 14)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
 
	var btn := Button.new()
	btn.add_theme_font_size_override("font_size", 13)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 
	if item.is_consumable():
		btn.text = "Usar"
		btn.pressed.connect(_on_use_pressed.bind(item.id))
	elif item.is_equipment():
		var is_eq := Inventory.equipment.is_equipped(item.id)
		btn.text = "Retirar" if is_eq else "Equipar"
		btn.pressed.connect(_on_equip_pressed.bind(item.id, is_eq))
	else:
		btn.text = "Quest"
		btn.disabled = true
 
	row.add_child(btn)
	item_list.add_child(row)
 
func _on_use_pressed(item_id: String) -> void:
	var result := Inventory.use_item(item_id, battle_target)
	if mode == Mode.CONSUMABLES_ONLY:
		item_used_in_battle.emit(result)
		close()
	else:
		_populate()
 
func _on_equip_pressed(item_id: String, is_equipped: bool) -> void:
	if is_equipped:
		var item: ItemData = Inventory._items[item_id]["data"]
		var slot := Inventory.equipment._slot_for(item)
		Inventory.unequip_slot(slot as EquipmentSlots.Slot)
	else:
		Inventory.equip_item(item_id)
	_populate()
 
# Chama isso sempre que os botões mudarem (ex: menu de itens dinâmico)
func _collect_buttons() -> void:
	_buttons.clear()
	for child in get_children():
		if child is Button:
			var btn := child as Button
			_buttons.append(btn)
 
			# Conecta sinais de mouse
			if not btn.mouse_entered.is_connected(_on_button_mouse_entered.bind(btn)):
				btn.mouse_entered.connect(_on_button_mouse_entered.bind(btn))
			if not btn.mouse_exited.is_connected(_on_button_mouse_exited.bind(btn)):
				btn.mouse_exited.connect(_on_button_mouse_exited.bind(btn))
			if not btn.pressed.is_connected(_on_button_pressed.bind(btn)):
				btn.pressed.connect(_on_button_pressed.bind(btn))
 
			# Cursor de mão ao passar o mouse
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 
			# Aparência inicial
			_apply_normal(btn)
 
# -------------------------------------------------------
# Hover com mouse
# -------------------------------------------------------
 
func _on_button_mouse_entered(btn: Button) -> void:
	if btn.disabled:
		return
	_focused_index = _buttons.find(btn)
	_refresh_all()
	if sfx_hover:
		sfx_hover.play()
 
func _on_button_mouse_exited(btn: Button) -> void:
	_apply_normal(btn)
 
func _on_button_pressed(btn: Button) -> void:
	if sfx_confirm:
		sfx_confirm.play()
 
# -------------------------------------------------------
# Navegação por teclado
# -------------------------------------------------------
 
func _input(event: InputEvent) -> void:
	# Só processa se o menu estiver visível e tiver botões habilitados
	if not visible or _buttons.is_empty():
		return
 
	if event.is_action_pressed("ui_down"):
		_move_focus(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_focus(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _focused_index >= 0:
		var btn := _buttons[_focused_index]
		if not btn.disabled:
			btn.emit_signal("pressed")
			if sfx_confirm:
				sfx_confirm.play()
		get_viewport().set_input_as_handled()
 
func _move_focus(direction: int) -> void:
	if _buttons.is_empty():
		return
 
	# Encontra o próximo botão habilitado na direção
	var start := _focused_index if _focused_index >= 0 else -1
	var next := start
	for i in _buttons.size():
		next = wrapi(next + direction, 0, _buttons.size())
		if not _buttons[next].disabled:
			break
 
	_focused_index = next
	_refresh_all()
	if sfx_hover:
		sfx_hover.play()
 
# -------------------------------------------------------
# Aparência
# -------------------------------------------------------
 
func _refresh_all() -> void:
	for i in _buttons.size():
		var btn := _buttons[i]
		if btn.disabled:
			_apply_disabled(btn)
		elif i == _focused_index:
			_apply_hovered(btn)
		else:
			_apply_normal(btn)
 
func _apply_hovered(btn: Button) -> void:
	btn.add_theme_color_override("font_color", color_hovered)
	btn.add_theme_color_override("font_hover_color", color_hovered)
	# Adiciona prefixo ▶ sem quebrar o texto original
	if not btn.text.begins_with(prefix_hovered):
		btn.text = prefix_hovered + btn.text.trim_prefix(prefix_normal)
 
func _apply_normal(btn: Button) -> void:
	btn.add_theme_color_override("font_color", color_normal)
	btn.add_theme_color_override("font_hover_color", color_hovered)
	if btn.text.begins_with(prefix_hovered):
		btn.text = prefix_normal + btn.text.trim_prefix(prefix_hovered)
 
func _apply_disabled(btn: Button) -> void:
	btn.add_theme_color_override("font_color", color_disabled)
	if btn.text.begins_with(prefix_hovered):
		btn.text = prefix_normal + btn.text.trim_prefix(prefix_hovered)
 
# -------------------------------------------------------
# API pública — chamada pelo BattleUI ou qualquer menu
# -------------------------------------------------------
 
# Habilita/desabilita todos os botões e reseta o foco
func set_all_disabled(disabled: bool) -> void:
	_focused_index = -1
	for btn in _buttons:
		btn.disabled = disabled
	_refresh_all()
 
# Habilita o menu e coloca foco no primeiro botão disponível
func activate() -> void:
	set_all_disabled(false)
	_focused_index = 0
	_refresh_all()
 
# Desabilita sem apagar o prefixo atual
func deactivate() -> void:
	set_all_disabled(true)

func _on_btn_fechar_pressed() -> void:
	close()
 
