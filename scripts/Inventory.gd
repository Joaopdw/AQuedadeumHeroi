extends Node
 
signal item_added(item: ItemData, quantity: int)
signal item_removed(item: ItemData, quantity: int)
signal item_used(item: ItemData, target: Unit)
signal equipment_changed(slot: int, item: ItemData)
 
# Estrutura: { "item_id": { "data": ItemData, "quantity": int } }
var _items: Dictionary = {}
 
# Slots de equipamento — instanciado quando o player é vinculado
var equipment: EquipmentSlots = EquipmentSlots.new()
 
# Referência ao PlayerUnit para aplicar efeitos
var _player_unit: PlayerUnit = null
 
# Registro de todos os ItemData disponíveis no jogo
# Preencha via _register_items() ou carregando da pasta res://items/
var _item_registry: Dictionary = {}
 
func _ready() -> void:
	_register_items()
 
# -------------------------------------------------------
# Registro de itens — adicione novos itens aqui
# ou carregue automaticamente de uma pasta
# -------------------------------------------------------
 
func _register_items() -> void:
	# Carrega todos os .tres da pasta res://resources/items/ automaticamente
	var dir := DirAccess.open("res://resources/items/")
	if dir:
		dir.list_dir_begin()
		var file := dir.get_next()
		while file != "":
			if file.ends_with(".tres"):
				var item := load("res://resources/items/" + file) as ItemData
				if item:
					_item_registry[item.id] = item
			file = dir.get_next()
 
# Vincula o PlayerUnit para aplicar efeitos de consumíveis e equipamentos
func bind_player(unit: PlayerUnit) -> void:
	_player_unit = unit
 
# -------------------------------------------------------
# API pública
# -------------------------------------------------------
 
func add_item(item: ItemData, quantity: int = 1) -> void:
	if item == null:
		return
	if item.id in _items:
		var new_qty := mini(_items[item.id]["quantity"] + quantity, item.max_stack)
		_items[item.id]["quantity"] = new_qty
	else:
		_items[item.id] = {"data": item, "quantity": mini(quantity, item.max_stack)}
	item_added.emit(item, quantity)
 
func add_item_by_id(item_id: String, quantity: int = 1) -> void:
	if item_id in _item_registry:
		add_item(_item_registry[item_id], quantity)
	else:
		push_warning("Inventory: item '%s' não encontrado no registro." % item_id)
 
func remove_item(item_id: String, quantity: int = 1) -> bool:
	if item_id not in _items:
		return false
	var entry: Dictionary = _items[item_id]
	if entry["quantity"] < quantity:
		return false
	entry["quantity"] -= quantity
	if entry["quantity"] <= 0:
		var item: ItemData = entry["data"]
		_items.erase(item_id)
		item_removed.emit(item, quantity)
	else:
		item_removed.emit(entry["data"], quantity)
	return true
 
func has_item(item_id: String, quantity: int = 1) -> bool:
	if item_id not in _items:
		return false
	return _items[item_id]["quantity"] >= quantity
 
func get_quantity(item_id: String) -> int:
	if item_id not in _items:
		return 0
	return _items[item_id]["quantity"]
 
# Retorna lista de ItemData filtrada por tipo
func get_items_of_type(type: ItemData.ItemType) -> Array[ItemData]:
	var result: Array[ItemData] = []
	for entry in _items.values():
		var item: ItemData = entry["data"]
		if item.item_type == type:
			result.append(item)
	return result
 
func get_all_items() -> Array:
	return Array(_items.values())
 
# -------------------------------------------------------
# Usar consumível
# -------------------------------------------------------
 
func use_item(item_id: String, target: Unit = null) -> Dictionary:
	if not has_item(item_id):
		return {"success": false, "message": "Item não encontrado."}
 
	var item: ItemData = _items[item_id]["data"]
 
	if not item.is_consumable():
		return {"success": false, "message": "%s não é consumível." % item.display_name}
 
	var use_target := target if target else _player_unit
	if use_target == null:
		return {"success": false, "message": "Nenhum alvo disponível."}
 
	# Aplica efeitos
	var message := ""
	if item.hp_restore > 0:
		use_target.heal(item.hp_restore)
		message += "+%d HP " % item.hp_restore
	if item.mp_restore > 0:
		use_target.restore_mp(item.mp_restore)
		message += "+%d MP " % item.mp_restore
	if item.remove_status != "":
		use_target.remove_status(item.remove_status)
		message += "(%s curado) " % item.remove_status
 
	remove_item(item_id, 1)
	item_used.emit(item, use_target)
 
	return {
		"success": true,
		"message": "%s usou %s. %s" % [use_target.unit_name, item.display_name, message.strip_edges()]
	}
 
# -------------------------------------------------------
# Equipar / desequipar
# -------------------------------------------------------
 
func equip_item(item_id: String) -> bool:
	if not has_item(item_id) or _player_unit == null:
		return false
	var item: ItemData = _items[item_id]["data"]
	if not item.is_equipment():
		return false
	var ok := equipment.equip(item, _player_unit)
	if ok:
		equipment_changed.emit(equipment._slot_for(item), item)
	return ok
 
func unequip_slot(slot: EquipmentSlots.Slot) -> bool:
	if _player_unit == null:
		return false
	var item := equipment.unequip(slot, _player_unit)
	if item:
		equipment_changed.emit(slot, null)
		return true
	return false
 
# -------------------------------------------------------
# Serialização para SaveManager
# -------------------------------------------------------
 
func to_save_data() -> Dictionary:
	var items_data := {}
	for item_id in _items:
		items_data[item_id] = _items[item_id]["quantity"]
	return {
		"items":     items_data,
		"equipment": equipment.to_dict(),
	}
 
func from_save_data(data: Dictionary) -> void:
	_items.clear()
	var items_data: Dictionary = data.get("items", {})
	for item_id in items_data:
		if item_id in _item_registry:
			var item: ItemData = _item_registry[item_id]
			_items[item_id] = {"data": item, "quantity": items_data[item_id]}
 
	# Restaura equipamentos
	var equip_data: Dictionary = data.get("equipment", {})
	for slot_str in equip_data:
		var item_id: String = equip_data[slot_str]
		if item_id != "" and item_id in _item_registry and _player_unit:
			equipment.equip(_item_registry[item_id], _player_unit)
 
