class_name LootEntry
extends Resource
 
# Uma entrada da tabela de loot de um inimigo.
# Arraste o .tres do item no campo "item" e ajuste chance/quantidade.
 
@export var item: ItemData
@export_range(0.0, 1.0) var chance: float = 0.5
@export var min_qty: int = 1
@export var max_qty: int = 1
