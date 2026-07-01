class_name ItemData
extends Resource

enum ItemType { CONSUMABLE, WEAPON, ARMOR, ACCESSORY, QUEST }

@export var id: String = ""
@export var display_name: String = "Item"
@export var description: String = ""
@export var icon: Texture2D = null        # imagem exibida na loja e inventário
@export var item_type: ItemType = ItemType.CONSUMABLE
@export var max_stack: int = 99
 
# --- Efeitos de consumível ---
@export var hp_restore:    int = 0
@export var mp_restore:    int = 0
@export var remove_status: String = ""
 
# --- Bônus de equipamento ---
@export var bonus_attack:  int = 0
@export var bonus_defense: int = 0
@export var bonus_magic:   int = 0
@export var bonus_speed:   int = 0
@export var bonus_max_hp:  int = 0
@export var bonus_max_mp:  int = 0
 
# --- Valor ---
@export var buy_price:  int = 0
@export var sell_price: int = 0
 
func is_equipment() -> bool:
	return item_type in [ItemType.WEAPON, ItemType.ARMOR, ItemType.ACCESSORY]
 
func is_consumable() -> bool:
	return item_type == ItemType.CONSUMABLE
 
func is_quest_item() -> bool:
	return item_type == ItemType.QUEST
 
