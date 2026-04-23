class_name EnemyUnit
extends Unit

var ai_type: EnemyAI.AIType = EnemyAI.AIType.AGGRESSIVE
var xp_reward: int = 20
var gold_reward: int = 10
var loot_table: Array[Dictionary] = []
var skills: Array[String] = ["attack"]

func setup_from_data(data: EnemyData) -> void:
	unit_name = data.enemy_name
	max_hp = data.max_hp
	max_mp = data.max_mp
	attack = data.attack
	defense = data.defense
	magic = data.magic
	speed = data.speed
	level = data.level
	xp_reward = data.xp_reward
	gold_reward = data.gold_reward
	loot_table = data.loot_table
	skills = data.skills

	match data.ai_type:
		"aggressive": ai_type = EnemyAI.AIType.AGGRESSIVE
		"defensive":  ai_type = EnemyAI.AIType.DEFENSIVE
		"support":    ai_type = EnemyAI.AIType.SUPPORT
		"boss":       ai_type = EnemyAI.AIType.BOSS
		_:            ai_type = EnemyAI.AIType.RANDOM

	current_hp = max_hp
	current_mp = max_mp
