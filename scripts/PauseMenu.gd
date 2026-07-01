extends CanvasLayer
 
@onready var label_gold:  Label = $Panel/VBox/LabelGold
@onready var label_level: Label = $Panel/VBox/LabelLevel
@onready var label_xp:    Label = $Panel/VBox/LabelXP
 
var _inventory_ui: InventoryUI = null
 
func _ready() -> void:
	process_mode  = Node.PROCESS_MODE_ALWAYS
	_inventory_ui = get_node_or_null("InventoryUI")
	if _inventory_ui:
		_inventory_ui.closed.connect(_on_inventory_closed)
	hide()
 
func toggle() -> void:
	if visible: _fechar()
	else: _abrir()
 
func _abrir() -> void:
	_atualizar_labels()
	show()
	get_tree().paused = true
 
func _fechar() -> void:
	if _inventory_ui:
		_inventory_ui.close()
	hide()
	get_tree().paused = false
 
func _atualizar_labels() -> void:
	var unit := PlayerData.unit
	if not is_instance_valid(unit):
		label_gold.text  = "Gold: --"
		label_level.text = "Level: --"
		label_xp.text    = "XP: --"
		return
	label_gold.text  = "Gold: %d"     % unit.gold
	label_level.text = "Level: %d"    % unit.level
	label_xp.text    = "XP: %d / %d" % [unit.experience, unit.xp_to_next_level]
 
# -------------------------------------------------------
# Botões
# -------------------------------------------------------
 
func _on_btn_salvar_pressed() -> void:
	SaveManager.save()
	label_gold.text = "Salvo!"
	await get_tree().create_timer(1.0).timeout
	_atualizar_labels()
 
func _on_btn_inventario_pressed() -> void:
	if _inventory_ui:
		$Panel.hide()
		_inventory_ui.open(InventoryUI.Mode.ALL)
 
func _on_inventory_closed() -> void:
	$Panel.show()
	_atualizar_labels()
 
func _on_btn_continuar_pressed() -> void:
	_fechar()
 
func _on_btn_sair_pressed() -> void:
	get_tree().quit()
 
