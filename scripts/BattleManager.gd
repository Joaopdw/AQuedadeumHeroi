# BattleManager.gd
# Registre como Autoload em: Project > Project Settings > Autoload
extends Node
 
signal battle_started
signal turn_started(unit: Unit)
signal action_resolved(result: Dictionary)
signal battle_ended(victory: bool)
 
enum BattleState { IDLE, START, PLAYER_TURN, ENEMY_TURN, RESOLVE, REWARD, END }
 
var state: BattleState = BattleState.IDLE
var player_units: Array[PlayerUnit] = []
var enemy_units: Array[EnemyUnit] = []
var turn_order: Array[Unit] = []
var current_unit_index: int = 0
 
# --- Dados de retorno ao mapa ---
var return_scene: String = "res://cena/pantano.tscn"
var return_position: Vector2 = Vector2.ZERO
 
# --- Recompensas pendentes — coletadas pelo player ao voltar ao mapa ---
var pending_xp:    int = 0
var pending_gold:  int = 0
var pending_items: Array[String] = []
var has_pending_rewards: bool = false
 
func prepare_battle(scene_path: String, player_pos: Vector2) -> void:
	return_scene    = scene_path
	return_position = player_pos
 
func start_battle(players: Array[PlayerUnit], enemies: Array[EnemyUnit]) -> void:
	current_unit_index = 0
	turn_order = []
	player_units = players
	enemy_units  = enemies
 
	for unit in player_units:
		unit.init()
	for unit in enemy_units:
		unit.init()
 
	_build_turn_order()
	state = BattleState.START
	battle_started.emit()
	await get_tree().create_timer(0.5).timeout
	_next_turn()
 
func _build_turn_order() -> void:
	turn_order = []
	turn_order.append_array(player_units)
	turn_order.append_array(enemy_units)
	turn_order.sort_custom(func(a, b): return a.speed > b.speed)
 
func _next_turn() -> void:
	var alive_before := turn_order.size()
	turn_order = turn_order.filter(func(u): return u.is_alive)
	var removed := alive_before - turn_order.size()
 
	if removed > 0 and current_unit_index > 0:
		current_unit_index = maxi(0, current_unit_index - removed)
 
	if _check_battle_end():
		return
 
	if current_unit_index >= turn_order.size():
		current_unit_index = 0
 
	var current_unit := turn_order[current_unit_index]
 
	if current_unit.has_status("paralyzed"):
		var skip_result := {"message": "%s está paralisado e não pode agir!" % current_unit.unit_name}
		action_resolved.emit(skip_result)
		current_unit.remove_status("paralyzed")
		await get_tree().create_timer(0.8).timeout
		current_unit_index += 1
		_next_turn()
		return
 
	current_unit.process_status_effects()
 
	if not current_unit.is_alive:
		current_unit_index += 1
		_next_turn()
		return
 
	turn_started.emit(current_unit)
 
	if current_unit is PlayerUnit:
		state = BattleState.PLAYER_TURN
	else:
		state = BattleState.ENEMY_TURN
		await get_tree().create_timer(0.8).timeout
		_execute_enemy_turn(current_unit as EnemyUnit)
 
func execute_player_action(skill_name: String, target: Unit) -> void:
	if state != BattleState.PLAYER_TURN:
		return
	state = BattleState.RESOLVE
 
	var current_unit := turn_order[current_unit_index]
	var result := SkillSystem.execute_skill(skill_name, current_unit, target)
	action_resolved.emit(result)
 
	await get_tree().create_timer(1.0).timeout
	current_unit_index += 1
	_next_turn()
 
func _execute_enemy_turn(enemy: EnemyUnit) -> void:
	state = BattleState.RESOLVE
	var result: Dictionary = {"message": "%s hesitou!" % enemy.unit_name}
	var decision := EnemyAI.decide_action(enemy, enemy_units, player_units)
 
	if decision.get("action") == "skill":
		var skill: String = decision.get("skill", "attack")
		var target = decision.get("target")
 
		if skill == "ultimate":
			result = SkillSystem.execute_skill(skill, enemy, enemy)
			if result.get("aoe"):
				for player in player_units:
					if player.is_alive:
						var dmg := int(enemy.attack * result.get("multiplier", 2.0))
						player.take_damage(dmg, "magical")
		elif target != null and target.is_alive:
			result = SkillSystem.execute_skill(skill, enemy, target)
 
	action_resolved.emit(result)
	await get_tree().create_timer(1.0).timeout
	current_unit_index += 1
	_next_turn()
 
func _check_battle_end() -> bool:
	var all_players_dead := player_units.all(func(u): return not u.is_alive)
	var all_enemies_dead  := enemy_units.all(func(u): return not u.is_alive)
 
	if all_players_dead:
		state = BattleState.END
		battle_ended.emit(false)
		return true
 
	if all_enemies_dead:
		state = BattleState.REWARD
		_distribute_rewards()
		return true
 
	return false
 
func _distribute_rewards() -> void:
	var total_xp   := 0
	var total_gold := 0
	var items_dropped: Array[String] = []
 
	for enemy in enemy_units:
		total_xp   += enemy.xp_reward
		total_gold += enemy.gold_reward
		for loot in enemy.loot_table:
			if randf() <= loot.get("chance", 0.0):
				items_dropped.append(loot["item"])
 
	# Guarda como pendente — o player.gd coleta ao voltar ao mapa
	pending_xp    = total_xp
	pending_gold  = total_gold
	pending_items = items_dropped
	has_pending_rewards = true
 
	var reward_result := {
		"xp":      total_xp,
		"gold":    total_gold,
		"items":   items_dropped,
		"message": "Vitória! +%d XP  +%d Gold" % [total_xp, total_gold]
	}
	action_resolved.emit(reward_result)
 
	await get_tree().create_timer(2.0).timeout
	state = BattleState.END
	battle_ended.emit(true)
 
# Chamado pelo player.gd ao voltar ao mapa — aplica recompensas no unit real
func collect_rewards(player_unit: PlayerUnit) -> void:
	if not has_pending_rewards:
		return
	player_unit.gain_xp(pending_xp)
	player_unit.gold += pending_gold
	# Limpa após coletar
	pending_xp    = 0
	pending_gold  = 0
	pending_items.clear()
	has_pending_rewards = false
 
func return_to_map() -> void:
	if return_scene == "":
		push_warning("BattleManager: return_scene não foi definido.")
		return
	get_tree().change_scene_to_file(return_scene)
 
