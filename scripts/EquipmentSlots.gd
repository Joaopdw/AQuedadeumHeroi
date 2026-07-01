class_name EquipmentSlots
extends RefCounted
 
enum Slot { WEAPON, ARMOR, ACCESSORY }
 
var _slots: Dictionary = {
	Slot.WEAPON:    null,
	Slot.ARMOR:     null,
	Slot.ACCESSORY: null,
}
 
# Equipa um item no slot correto e atualiza os stats
func equip(item: ItemData, unit: PlayerUnit) -> bool:
	var slot := _slot_for(item)
	if slot == -1:
		return false
 
	# Remove bônus do item atual antes de trocar
	if _slots[slot] != null:
		_remove_bonus(_slots[slot], unit)
 
	_slots[slot] = item
	_apply_bonus(item, unit)
	return true
 
# Remove o item do slot e reverte os bônus
func unequip(slot: Slot, unit: PlayerUnit) -> ItemData:
	var item: ItemData = _slots[slot]
	if item == null:
		return null
	_remove_bonus(item, unit)
	_slots[slot] = null
	return item
 
func get_equipped(slot: Slot) -> ItemData:
	return _slots[slot]
 
func get_all_equipped() -> Dictionary:
	return _slots.duplicate()
 
func is_equipped(item_id: String) -> bool:
	for slot in _slots:
		if _slots[slot] and _slots[slot].id == item_id:
			return true
	return false
 
# -------------------------------------------------------
# Helpers
# -------------------------------------------------------
 
func _slot_for(item: ItemData) -> int:
	match item.item_type:
		ItemData.ItemType.WEAPON:    return Slot.WEAPON
		ItemData.ItemType.ARMOR:     return Slot.ARMOR
		ItemData.ItemType.ACCESSORY: return Slot.ACCESSORY
	return -1
 
func _apply_bonus(item: ItemData, unit: PlayerUnit) -> void:
	unit.attack   += item.bonus_attack
	unit.defense  += item.bonus_defense
	unit.magic    += item.bonus_magic
	unit.speed    += item.bonus_speed
	unit.max_hp   += item.bonus_max_hp
	unit.max_mp   += item.bonus_max_mp
	# Garante que HP/MP atual não ultrapasse o novo máximo
	unit.current_hp = mini(unit.current_hp, unit.max_hp)
	unit.current_mp = mini(unit.current_mp, unit.max_mp)
 
func _remove_bonus(item: ItemData, unit: PlayerUnit) -> void:
	unit.attack   -= item.bonus_attack
	unit.defense  -= item.bonus_defense
	unit.magic    -= item.bonus_magic
	unit.speed    -= item.bonus_speed
	unit.max_hp   -= item.bonus_max_hp
	unit.max_mp   -= item.bonus_max_mp
	unit.current_hp = mini(unit.current_hp, unit.max_hp)
	unit.current_mp = mini(unit.current_mp, unit.max_mp)
 
# Serializa para o SaveManager
func to_dict() -> Dictionary:
	var result := {}
	for slot in _slots:
		var item: ItemData = _slots[slot]
		result[str(slot)] = item.id if item else ""
	return result
 
