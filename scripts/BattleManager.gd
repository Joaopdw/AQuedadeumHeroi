extends Node
 
signal battle_started
signal turn_started(unit: Unit)
signal state_changed(old_state: BattleState, new_state: BattleState)
signal action_started(user: Unit, action: BattleAction, targets: Array)
signal action_resolved(result: Dictionary)
signal battle_ended(victory: bool)
 
enum BattleState { IDLE, START, PLAYER_TURN, ENEMY_TURN, RESOLVING, REWARD, END }
 
var state: BattleState = BattleState.IDLE
 
var player_units: Array[PlayerUnit] = []
var enemy_units:  Array[EnemyUnit]  = []
 
var current_unit: Unit = null
var _turn_queue:  Array[Unit] = []
 
# Cena e posição para retornar após a batalha
var return_scene:    String  = ""
var return_position: Vector2 = Vector2.ZERO
 
# Inimigos do encontro preparado pelo mapa (Area2D)
var encounter_enemies: Array[EnemyData] = []
 
# Recompensas pendentes — coletadas pelo player.gd no _ready()
var pending_xp:          int               = 0
var pending_gold:        int               = 0
var pending_items:       Array[Dictionary] = []   # [{ "item": ItemData, "qty": int }]
var has_pending_rewards: bool              = false
 
# -------------------------------------------------------
# Estado — ponto único de transição
# -------------------------------------------------------
 
func _set_state(next: BattleState) -> void:
	if next == state:
		return
	var prev := state
	state = next
	state_changed.emit(prev, next)
 
func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
 
# -------------------------------------------------------
# Preparação — chamado pelo area_battle antes de trocar de cena
# -------------------------------------------------------
 
func prepare_battle(scene_path: String, player_pos: Vector2, enemies: Array[EnemyData] = []) -> void:
	return_scene      = scene_path
	return_position   = player_pos
	encounter_enemies = enemies
 
# -------------------------------------------------------
# Início da batalha — chamado pelo BattleCena._ready()
# -------------------------------------------------------
 
func start_battle(players: Array[PlayerUnit], enemies: Array[EnemyUnit]) -> void:
	player_units = players
	enemy_units  = enemies
	current_unit = null
	_turn_queue.clear()
 
	_set_state(BattleState.START)
	battle_started.emit()
	await _pause(0.5)
	_advance()
 
# -------------------------------------------------------
# Loop de turnos — fila por referência
# -------------------------------------------------------
 
func _build_round() -> void:
	_turn_queue = []
	_turn_queue.append_array(player_units)
	_turn_queue.append_array(enemy_units)
	_turn_queue = _turn_queue.filter(func(u): return u.is_alive)
	_turn_queue.sort_custom(func(a, b): return a.speed > b.speed)
 
func _advance() -> void:
	if _check_battle_end():
		return
 
	if _turn_queue.is_empty():
		_build_round()
		if _check_battle_end():   # ninguém vivo (caso raro)
			return
 
	current_unit = _turn_queue.pop_front()
 
	# Unidade pode ter morrido depois de entrar na fila
	if not current_unit.is_alive:
		_advance()
		return
 
	# Paralisia: pula o turno
	if current_unit.has_status("paralyzed"):
		current_unit.remove_status("paralyzed")
		action_resolved.emit({"message": "%s está paralisado!" % current_unit.unit_name})
		await _pause(0.8)
		_advance()
		return
 
	current_unit.process_status_effects()
	if not current_unit.is_alive:
		_advance()
		return
 
	turn_started.emit(current_unit)
 
	if current_unit is PlayerUnit:
		_set_state(BattleState.PLAYER_TURN)
	else:
		_set_state(BattleState.ENEMY_TURN)
		await _pause(0.6)
		_take_enemy_turn(current_unit as EnemyUnit)
 
# -------------------------------------------------------
# API pública — a cena chama estes métodos (nunca mexe nas tripas)
# -------------------------------------------------------
 
# Jogador escolheu uma ação + alvo (do menu principal ou do submenu)
func submit_player_action(action: BattleAction, picked_target: Unit) -> void:
	if state != BattleState.PLAYER_TURN:
		return                                   # guarda contra clique duplo
	if action == null:
		return
	if not action.can_afford(current_unit):
		action_resolved.emit({"message": "MP insuficiente!"})
		return
	var targets := action.resolve_targets(current_unit, picked_target, player_units, enemy_units)
	await _perform(current_unit, action, targets)
 
# Item foi usado pelo InventoryUI (que já aplicou o efeito). Consome o turno.
func finish_item_turn(result: Dictionary) -> void:
	if state != BattleState.PLAYER_TURN:
		return
	_set_state(BattleState.RESOLVING)
	action_resolved.emit(result)
	await _pause(0.8)
	_advance()
 
func _take_enemy_turn(enemy: EnemyUnit) -> void:
	var choice := EnemyAI.decide_action(enemy, enemy_units, player_units)
	await _perform(enemy, choice.action, choice.targets)
 
# -------------------------------------------------------
# Execução de uma ação — ponto único de resolução
# -------------------------------------------------------
 
func _perform(user: Unit, action: BattleAction, targets: Array) -> void:
	# Sem alvo válido (ex.: todos morreram) — só passa o turno
	if targets.is_empty():
		_advance()
		return
 
	_set_state(BattleState.RESOLVING)
	user.current_mp = maxi(0, user.current_mp - action.mp_cost)
 
	# 1) avisa a cena para tocar a animação e ESPERA ela terminar
	action_started.emit(user, action, targets)
	await _await_animation()
 
	# 2) aplica o efeito (muda HP/status). hp_changed/died disparam aqui.
	var result := action.apply(user, targets)
	action_resolved.emit(result)
	await _pause(0.6)
 
	# 3) próximo turno — só o manager avança
	_advance()
 
# -------------------------------------------------------
# Sincronização de animação (handshake com timeout de segurança)
# -------------------------------------------------------
 
var _anim_done: bool = false
 
# Chamado pela cena quando a animação da ação termina
func notify_animation_done() -> void:
	_anim_done = true
 
func _await_animation(timeout: float = 3.0) -> void:
	_anim_done = false
	var elapsed := 0.0
	# Timeout evita travar a batalha caso a cena esqueça de notificar
	while not _anim_done and elapsed < timeout:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
 
# -------------------------------------------------------
# Fim de batalha
# -------------------------------------------------------
 
func _check_battle_end() -> bool:
	var players_dead := player_units.all(func(u): return not u.is_alive)
	var enemies_dead := enemy_units.all(func(u): return not u.is_alive)
 
	# Empate (ambos morrem no mesmo frame): vitória tem prioridade
	if enemies_dead:
		_set_state(BattleState.REWARD)
		_distribute_rewards()
		return true
 
	if players_dead:
		_set_state(BattleState.END)
		battle_ended.emit(false)
		return true
 
	return false
 
func _distribute_rewards() -> void:
	var total_xp:      int               = 0
	var total_gold:    int               = 0
	var items_dropped: Array[Dictionary] = []   # [{ "item": ItemData, "qty": int }]
 
	for e in enemy_units:
		total_xp   += e.xp_reward
		total_gold += e.gold_reward
		for entry in e.loot_table:
			if entry != null and entry.item != null and randf() <= entry.chance:
				var qty := randi_range(entry.min_qty, entry.max_qty)
				items_dropped.append({"item": entry.item, "qty": qty})
 
	pending_xp          = total_xp
	pending_gold        = total_gold
	pending_items       = items_dropped
	has_pending_rewards = true
 
	action_resolved.emit({
		"xp":      total_xp,
		"gold":    total_gold,
		"items":   items_dropped,
		"message": "Vitória! +%d XP  +%d Gold" % [total_xp, total_gold]
	})
 
	await _pause(2.0)
	_set_state(BattleState.END)
	battle_ended.emit(true)
 
# Chamado pelo player.gd no _ready() ao voltar da batalha
func collect_rewards(player_unit: PlayerUnit) -> void:
	if not has_pending_rewards:
		return
	player_unit.gain_xp(pending_xp)
	player_unit.gold += pending_gold
	for drop in pending_items:
		Inventory.add_item(drop["item"], drop["qty"])
	pending_xp          = 0
	pending_gold        = 0
	pending_items.clear()
	has_pending_rewards = false
 
# -------------------------------------------------------
# Retorno ao mapa
# -------------------------------------------------------
 
func return_to_map() -> void:
	encounter_enemies.clear()   # limpa o encontro pro próximo combate
	if return_scene == "":
		push_warning("BattleManager: return_scene não definido.")
		return
	PlayerData.set_spawn_position(return_position)
	SceneTransition.go_to(return_scene)

func flee() -> void:
	_set_state(BattleState.END)
	return_to_map()
