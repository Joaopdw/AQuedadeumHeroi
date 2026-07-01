class_name EnemyUnit
extends Unit
 
var ai_type: EnemyAI.AIType = EnemyAI.AIType.AGGRESSIVE
var xp_reward: int = 20
var gold_reward: int = 10
var loot_table: Array[LootEntry] = []
 
func setup_from_data(data: EnemyData) -> void:
	unit_name   = data.enemy_name
	max_hp      = data.max_hp
	max_mp      = data.max_mp
	attack      = data.attack
	defense     = data.defense
	magic       = data.magic
	speed       = data.speed
	level       = data.level
	ai_type     = data.ai_type
	xp_reward   = data.xp_reward
	gold_reward = data.gold_reward
	loot_table  = data.loot_table.duplicate()
 
	# Cada inimigo recebe a SUA cópia da lista (sem entradas nulas)
	actions = data.actions.filter(func(a): return a != null)
	if actions.is_empty():
		actions = DefaultActions.enemy_wolf()   # fallback: nunca fica sem ação
 
	init()   # zera HP/MP/status e marca como vivo
