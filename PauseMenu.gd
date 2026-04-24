extends CanvasLayer
 
@onready var label_gold:   Label = $Panel/VBox/LabelGold
@onready var label_level:  Label = $Panel/VBox/LabelLevel
@onready var label_xp:     Label = $Panel/VBox/LabelXP
 
var _player_node: CharacterBody2D = null
var _player_unit: PlayerUnit      = null
var _inventory_ui: InventoryUI    = null
 
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Carrega InventoryUI filha se existir
	_inventory_ui = get_node_or_null("InventoryUI")
	if _inventory_ui:
		_inventory_ui.closed.connect(_on_inventory_closed)
	hide()
	if Input.is_key_pressed(KEY_ESCAPE):
		_fechar()
 
func toggle() -> void:
	if visible:
		_fechar()
	else:
		_abrir()
 
func _abrir() -> void:
	_buscar_player()
	_atualizar_labels()
	show()
	get_tree().paused = true
 
func _fechar() -> void:
	if _inventory_ui:
		_inventory_ui.close()
	hide()
	get_tree().paused = false
 
func _buscar_player() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	_player_node = players[0] as CharacterBody2D
	if _player_node and "unit" in _player_node:
		_player_unit = _player_node.unit
		Inventory.bind_player(_player_unit)
 
func _atualizar_labels() -> void:
	if not is_instance_valid(_player_unit):
		label_gold.text  = "Gold: --"
		label_level.text = "Level: --"
		label_xp.text    = "XP: --"
		return
	label_gold.text  = "Gold: %d"     % _player_unit.gold
	label_level.text = "Level: %d"    % _player_unit.level
	label_xp.text    = "XP: %d / %d" % [_player_unit.experience, _player_unit.xp_to_next_level]
 
# -------------------------------------------------------
# Botões — conecte os sinais pressed no editor
# -------------------------------------------------------
 
func _on_btn_salvar_pressed() -> void:
	if not is_instance_valid(_player_node) or not is_instance_valid(_player_unit):
		return
	SaveManager.save(_player_node, _player_unit)
	label_gold.text = "Salvo!"
	await get_tree().create_timer(1.0).timeout
	_atualizar_labels()
 
func _on_btn_inventario_pressed() -> void:
	if _inventory_ui:
		$Panel.hide()                    # esconde o painel do pause
		_inventory_ui.open(InventoryUI.Mode.ALL)
 
func _on_inventory_closed() -> void:
	$Panel.show()
	_atualizar_labels()  # atualiza gold/stats após equips
 
func _on_btn_continuar_pressed() -> void:
	_fechar()
 
func _on_btn_sair_pressed() -> void:
	get_tree().quit()
 
