extends VBoxContainer
class_name BattleUI
 
@onready var btn_attack: Button = $atack
@onready var btn_defend: Button = $defend
@onready var btn_item:   Button = $item
@onready var btn_flee:   Button = $fugir
 
@export var color_normal:   Color = Color(1, 1, 1, 1)
@export var color_hovered:  Color = Color(1, 1, 0.4, 1)
@export var color_disabled: Color = Color(0.4, 0.4, 0.4, 1)
@export var prefix_hovered: String = "▶ "
@export var prefix_normal:  String = "    "
 
@export var sfx_hover:   AudioStreamPlayer = null
@export var sfx_confirm: AudioStreamPlayer = null
 
var _buttons: Array[Button] = []
var _focused_index: int = -1
 
func _ready() -> void:
	_collect_buttons()
	# Começa desativado — BattleCena ativa quando for o turno do player
	set_buttons_disabled(true)
 
# -------------------------------------------------------
# Coleta e configura os botões
# -------------------------------------------------------
 
func _collect_buttons() -> void:
	_buttons.clear()
	for child in get_children():
		if child is Button:
			var btn := child as Button
			_buttons.append(btn)
			if not btn.mouse_entered.is_connected(_on_button_mouse_entered.bind(btn)):
				btn.mouse_entered.connect(_on_button_mouse_entered.bind(btn))
			if not btn.mouse_exited.is_connected(_on_button_mouse_exited.bind(btn)):
				btn.mouse_exited.connect(_on_button_mouse_exited.bind(btn))
			if not btn.pressed.is_connected(_on_button_pressed.bind(btn)):
				btn.pressed.connect(_on_button_pressed.bind(btn))
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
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
	# Só remove o hover se não for o botão com foco pelo teclado
	if _buttons.find(btn) != _focused_index:
		_apply_normal(btn)
 
func _on_button_pressed(_btn: Button) -> void:
	if sfx_confirm:
		sfx_confirm.play()
 
# -------------------------------------------------------
# Navegação por teclado
# -------------------------------------------------------
 
func _input(event: InputEvent) -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	if not vp:
		return
	if not visible or _buttons.is_empty():
		return
 
	if event.is_action_pressed("ui_down"):
		_move_focus(1)
		vp.set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_focus(-1)
		vp.set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _focused_index >= 0:
		var btn := _buttons[_focused_index]
		if not btn.disabled:
			btn.emit_signal("pressed")
			if sfx_confirm:
				sfx_confirm.play()
		vp.set_input_as_handled()
 
func _move_focus(direction: int) -> void:
	if _buttons.is_empty():
		return
	var start := _focused_index if _focused_index >= 0 else -1
	var next  := start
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
# API pública — chamada pelo BattleCena
# -------------------------------------------------------
 
func show_action_menu() -> void:
	visible = true
	set_buttons_disabled(false)
 
func set_buttons_disabled(disabled: bool) -> void:
	# Garante que os botões já foram carregados pelo _ready
	if not btn_attack:
		return
	btn_attack.disabled = disabled
	btn_defend.disabled = disabled
	btn_item.disabled   = disabled
	# Fugir nunca é desabilitado — só fica transparente para dar feedback
	btn_flee.modulate.a = 0.5 if disabled else 1.0
	# Sincroniza aparência com o novo estado
	_focused_index = -1
	_refresh_all()
 
# -------------------------------------------------------
# Fuga
# -------------------------------------------------------
 
func _on_fugir_pressed() -> void:
	get_tree().change_scene_to_file("res://cena/pantano.tscn")
