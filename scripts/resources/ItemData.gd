class_name ItemData
extends Resource
 
enum ItemType { CONSUMABLE, WEAPON, ARMOR, ACCESSORY, QUEST }
 
@export var id: String = ""                  # ex: "potion_hp", "sword_iron"
@export var display_name: String = "Item"
@export var description: String = ""
@export var item_type: ItemType = ItemType.CONSUMABLE
@export var max_stack: int = 99             # 1 para equipamentos
 
# --- Efeitos de consumível ---
@export var hp_restore:  int = 0
@export var mp_restore:  int = 0
@export var remove_status: String = ""      # ex: "poison", "paralyzed"
 
# --- Bônus de equipamento ---
@export var bonus_attack:  int = 0
@export var bonus_defense: int = 0
@export var bonus_magic:   int = 0
@export var bonus_speed:   int = 0
@export var bonus_max_hp:  int = 0
@export var bonus_max_mp:  int = 0
 
# --- Valor de compra/venda ---
@export var buy_price:  int = 0
@export var sell_price: int = 0
 
# Atalho para checar se é equipável
func is_equipment() -> bool:
	return item_type in [ItemType.WEAPON, ItemType.ARMOR, ItemType.ACCESSORY]
 
func is_consumable() -> bool:
	return item_type == ItemType.CONSUMABLE
 
func is_quest_item() -> bool:
	return item_type == ItemType.QUEST
