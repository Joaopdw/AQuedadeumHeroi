class_name EnemyAI
extends RefCounted
 
enum AIType { AGGRESSIVE, DEFENSIVE, SUPPORT, RANDOM, BOSS }
 
# -------------------------------------------------------
# Ponto de entrada: retorna { "action": BattleAction, "targets": Array }.
# A IA só usa ações que o inimigo REALMENTE possui (enemy.actions); se a
# ação desejada não existe ou não tem MP, cai num ataque básico garantido.
# -------------------------------------------------------
static func decide_action(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	match enemy.ai_type:
		AIType.AGGRESSIVE: return _aggressive(enemy, allies, opponents)
		AIType.DEFENSIVE:  return _defensive(enemy, allies, opponents)
		AIType.SUPPORT:    return _support(enemy, allies, opponents)
		AIType.BOSS:       return _boss(enemy, allies, opponents)
		_:                 return _random(enemy, allies, opponents)
 
# Sempre ataca o alvo com menor HP
static func _aggressive(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	return _use(enemy, &"attack", _get_lowest_hp_target(opponents), allies, opponents)
 
# Cura se HP baixo, senão cura aliado fraco, senão ataca
static func _defensive(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	if enemy.current_hp < enemy.max_hp * 0.4:
		return _use(enemy, &"heal", enemy, allies, opponents)
 
	var weakest := _get_lowest_hp_target(allies)
	if weakest != null and weakest.current_hp < weakest.max_hp * 0.5:
		return _use(enemy, &"heal", weakest, allies, opponents)
 
	return _use(enemy, &"attack", _get_random_target(opponents), allies, opponents)
 
# Prioriza cura/buff nos aliados
static func _support(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	for ally in allies:
		if ally.is_alive and ally.current_hp < ally.max_hp * 0.3:
			return _use(enemy, &"heal", ally, allies, opponents)
 
	if "buffed" not in enemy.status_effects:
		return _use(enemy, &"protect", _get_random_target(allies), allies, opponents)
 
	return _use(enemy, &"attack", _get_random_target(opponents), allies, opponents)
 
# Chefe com fases por HP. Se não tiver a skill da fase, _use cai no ataque.
static func _boss(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	var hp_ratio := float(enemy.current_hp) / float(enemy.max_hp)
 
	if hp_ratio <= 0.3:
		return _use(enemy, &"ultimate", null, allies, opponents)
 
	if hp_ratio <= 0.6 and randf() < 0.6:
		return _use(enemy, &"special_attack", _get_lowest_hp_target(opponents), allies, opponents)
 
	return _aggressive(enemy, allies, opponents)
 
static func _random(enemy: EnemyUnit, allies: Array, opponents: Array) -> Dictionary:
	if enemy.actions.is_empty():
		return _aggressive(enemy, allies, opponents)
	var pick: BattleAction = enemy.actions[randi() % enemy.actions.size()]
	return _use(enemy, pick.id, _get_random_target(opponents), allies, opponents)
 
# -------------------------------------------------------
# Núcleo: escolhe a ação (com fallback) e resolve os alvos
# -------------------------------------------------------
static func _use(user: Unit, id: StringName, picked: Unit, allies: Array, opponents: Array) -> Dictionary:
	var action := user.action_by_id(id)
	if action == null or not action.can_afford(user):
		action = _basic_attack(user)
 
	var targets := action.resolve_targets(user, picked, allies, opponents)
	if targets.is_empty():
		var fallback := _get_random_target(opponents)
		targets = [fallback] if fallback != null else []
 
	return {"action": action, "targets": targets}
 
static func _basic_attack(user: Unit) -> BattleAction:
	var existing := user.action_by_id(&"attack")
	if existing != null:
		return existing
	# Fallback final em memória, caso o inimigo nem tenha "attack" configurado
	var atk := AttackAction.new()
	atk.id = &"attack"
	atk.display_name = "Ataque"
	atk.target = BattleAction.Target.ENEMY
	return atk
 
# --- Helpers de seleção ---
static func _get_lowest_hp_target(units: Array) -> Unit:
	var alive := units.filter(func(u): return u.is_alive)
	if alive.is_empty(): return null
	return alive.reduce(func(a, b): return a if a.current_hp < b.current_hp else b)
 
static func _get_random_target(units: Array) -> Unit:
	var alive := units.filter(func(u): return u.is_alive)
	if alive.is_empty(): return null
	return alive[randi() % alive.size()]
