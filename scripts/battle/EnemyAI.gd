class_name EnemyAI
extends RefCounted

enum AIType { AGGRESSIVE, DEFENSIVE, SUPPORT, RANDOM, BOSS }

# Ponto de entrada: retorna um Dictionary com a ação escolhida
static func decide_action(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	match enemy.ai_type:
		AIType.AGGRESSIVE:
			return _aggressive(enemy, allies, opponents)
		AIType.DEFENSIVE:
			return _defensive(enemy, allies, opponents)
		AIType.SUPPORT:
			return _support(enemy, allies, opponents)
		AIType.BOSS:
			return _boss(enemy, allies, opponents)
		_:  # RANDOM
			return _random(enemy, allies, opponents)

# Sempre ataca o alvo com menor HP
static func _aggressive(enemy: EnemyUnit, _allies: Array, opponents: Array) -> Dictionary:
	var target := _get_lowest_hp_target(opponents)
	var skill := _pick_offensive_skill(enemy)
	return {"action": "skill", "skill": skill, "target": target}

# Cura se HP baixo, caso contrário ataca
static func _defensive(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	if enemy.current_hp < enemy.max_hp * 0.4 and enemy.current_mp >= 10:
		return {"action": "skill", "skill": "heal", "target": enemy}

	# Cura aliado mais fraco se disponível
	var weakest_ally := _get_lowest_hp_target(allies)
	if weakest_ally and weakest_ally.current_hp < weakest_ally.max_hp * 0.5:
		return {"action": "skill", "skill": "heal", "target": weakest_ally}

	var target := _get_random_target(opponents)
	return {"action": "skill", "skill": "attack", "target": target}

# Prioriza buffs e curas nos aliados
static func _support(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	# Primeiro verifica se algum aliado precisa de cura urgente
	for ally in allies:
		if ally.current_hp < ally.max_hp * 0.3 and enemy.current_mp >= 10:
			return {"action": "skill", "skill": "heal", "target": ally}

	# Aplica buff se ainda não foi aplicado
	if "buffed" not in enemy.status_effects and enemy.current_mp >= 15:
		return {"action": "skill", "skill": "protect", "target": _get_random_target(allies)}

	# Fallback: ataque básico
	return {"action": "skill", "skill": "attack", "target": _get_random_target(opponents)}

# IA de chefe com fases baseadas no HP
static func _boss(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	var hp_ratio := float(enemy.current_hp) / float(enemy.max_hp)

	if hp_ratio > 0.6:
		# Fase 1: comportamento agressivo normal
		return _aggressive(enemy, allies, opponents)
	elif hp_ratio > 0.3:
		# Fase 2: usa habilidades especiais com maior frequência
		if enemy.current_mp >= 20 and randf() < 0.6:
			var target := _get_lowest_hp_target(opponents)
			return {"action": "skill", "skill": "special_attack", "target": target}
		return _aggressive(enemy, allies, opponents)
	else:
		# Fase 3: desesperado — ataca todos ou usa ultimate
		if enemy.current_mp >= 30:
			return {"action": "skill", "skill": "ultimate", "target": null}  # null = todos
		return _aggressive(enemy, allies, opponents)

static func _random(enemy: EnemyUnit, _allies: Array, opponents: Array) -> Dictionary:
	var target := _get_random_target(opponents)
	var skill := enemy.skills[randi() % enemy.skills.size()] if not enemy.skills.is_empty() else "attack"
	return {"action": "skill", "skill": skill, "target": target}

# --- Helpers ---
static func _get_lowest_hp_target(units: Array) -> Unit:
	var alive := units.filter(func(u): return u.is_alive)
	if alive.is_empty(): return null
	return alive.reduce(func(a, b): return a if a.current_hp < b.current_hp else b)

static func _get_random_target(units: Array) -> Unit:
	var alive := units.filter(func(u): return u.is_alive)
	if alive.is_empty(): return null
	return alive[randi() % alive.size()]

static func _pick_offensive_skill(enemy: EnemyUnit) -> String:
	var offensive := enemy.skills.filter(func(s): return s in ["attack", "slash", "fireball", "thunder"])
	if offensive.is_empty(): return "attack"
	return offensive[randi() % offensive.size()]
