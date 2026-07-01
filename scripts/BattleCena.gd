extends Control
 
# =======================================================
# BattleCena — só ESCUTA sinais do BattleManager e MANDA intenção.
# Não mexe em current_unit_index/_next_turn/state. Toda ação do jogador
# (botão ou submenu de habilidades) passa por submit_player_action().
# =======================================================
 
@onready var battle_ui:     BattleUI         = $Options/VOptions
@onready var player_sprite: AnimatedSprite2D = $Players/PlayerBattle
@onready var enemy_sprite:  AnimatedSprite2D = $Enemies/Enemy
@onready var animator:      BattleAnimator   = $BattleAnimator
@onready var abilities_box: VBoxContainer = $Options/VAbilities
@onready var ability_back:  Button        = $Options/VAbilities/Back
@export var enemy_data: EnemyData
@onready var message_label:     Label       = get_node_or_null("HUD/MessageLabel")
@onready var player_hp_bar:     ProgressBar = get_node_or_null("HUD/PlayerHUD/PlayerHP")
@onready var player_mp_bar:     ProgressBar = get_node_or_null("HUD/PlayerHUD/PlayerMP")
@onready var player_hp_value:   Label       = get_node_or_null("HUD/PlayerHUD/PlayerHPValue")
@onready var player_name_label: Label       = get_node_or_null("HUD/PlayerHUD/PlayerName")
@onready var enemy_hp_bar:      ProgressBar = get_node_or_null("HUD/EnemyHUD/EnemyHP")
@onready var enemy_hp_value:    Label       = get_node_or_null("HUD/EnemyHUD/EnemyHPValue")
@onready var enemy_name_label:  Label       = get_node_or_null("HUD/EnemyHUD/EnemyName")
 
var player: PlayerUnit = null
var enemy:  EnemyUnit  = null
var _inventory_ui: InventoryUI = null
 
func _ready() -> void:
	# Usa o unit persistente — HP/MP/stats vêm da exploração
	player = PlayerData.unit
	# Garante que o player tenha ações (caso PlayerData ainda não tenha setado)
	if player.actions.is_empty():
		player.actions = DefaultActions.player_actions()
	player.hp_changed.connect(_on_player_hp_changed)
	player.died.connect(_on_player_died)
 
	Inventory.bind_player(player)
 
	# --- cria o inimigo a partir do EnemyData (.tres) ---
	# Se nenhum .tres estiver atribuído no inspector, usa o Lobo de fallback.
	var data: EnemyData
	if not BattleManager.encounter_enemies.is_empty():
		data = BattleManager.encounter_enemies[0]
	elif enemy_data != null:
		data = enemy_data
	else:
		data = _fallback_enemy()
	if data.sprite_frames != null:
		enemy_sprite.sprite_frames = data.sprite_frames
		animator.enemy_idle_anim   = data.idle_anim
		animator.enemy_attack_anim = data.attack_anim
	if data.sprite_scale != Vector2.ONE:
		enemy_sprite.scale = data.sprite_scale
	enemy = EnemyUnit.new()
	enemy.setup_from_data(data)
	enemy.hp_changed.connect(_on_enemy_hp_changed)
	enemy.died.connect(_on_enemy_died)
 
	animator.setup(player_sprite, enemy_sprite)
 
	# Submenu de habilidades começa escondido
	abilities_box.visible = false
 
	_inventory_ui = get_node_or_null("InventoryUI")
	if _inventory_ui:
		_inventory_ui.item_used_in_battle.connect(_on_inventory_item_used)
		_inventory_ui.closed.connect(_on_inventory_closed)
 
	BattleManager.battle_started.connect(_on_battle_started)
	BattleManager.turn_started.connect(_on_turn_started)
	BattleManager.state_changed.connect(_on_state_changed)
	BattleManager.action_started.connect(_on_action_started)
	BattleManager.action_resolved.connect(_on_action_resolved)
	BattleManager.battle_ended.connect(_on_battle_ended)
 
	BattleManager.start_battle([player], [enemy])
 
# Inimigo padrão usado se enemy_data não estiver atribuído
func _fallback_enemy() -> EnemyData:
	var d := EnemyData.new()
	d.enemy_name  = "Lobo"
	d.max_hp      = 40
	d.attack      = 8
	d.defense     = 3
	d.speed       = 6
	d.xp_reward   = 20
	d.gold_reward = 10
	return d
 
# -------------------------------------------------------
# Callbacks do BattleManager
# -------------------------------------------------------
 
func _on_battle_started() -> void:
	_update_hud()
	_show_message("O combate começou!")
	battle_ui.set_buttons_disabled(true)
 
func _on_turn_started(unit: Unit) -> void:
	abilities_box.visible = false          # nunca deixa o submenu aberto num turno novo
	if unit is PlayerUnit:
		_show_message("Seu turno! Escolha uma ação.")
		battle_ui.show_action_menu()
	else:
		_show_message("%s está agindo..." % unit.unit_name)
		battle_ui.set_buttons_disabled(true)
 
# Liga/desliga o menu conforme o estado — fonte única de controle da UI
func _on_state_changed(_old: int, new_state: int) -> void:
	var is_player_turn := new_state == BattleManager.BattleState.PLAYER_TURN
	battle_ui.set_buttons_disabled(not is_player_turn)
	if not is_player_turn:
		abilities_box.visible = false
 
# A cena toca a animação da ação e avisa o manager quando terminar
func _on_action_started(user: Unit, action: BattleAction, _targets: Array) -> void:
	await animator.play_ability(action, user is PlayerUnit)
	BattleManager.notify_animation_done()
 
func _on_action_resolved(result: Dictionary) -> void:
	_show_message(result.get("message", ""))
	_update_hud()
 
func _on_battle_ended(victory: bool) -> void:
	battle_ui.set_buttons_disabled(true)
	abilities_box.visible = false
	_show_message("Vitória!" if victory else "Você foi derrotado...")
	await get_tree().create_timer(2.0).timeout
	BattleManager.return_to_map()
 
# -------------------------------------------------------
# Menu principal — botões finos (só mandam intenção)
# -------------------------------------------------------
 
func _on_atack_pressed() -> void:
	battle_ui.set_buttons_disabled(true)
	BattleManager.submit_player_action(player.action_by_id(&"attack"), enemy)
 
func _on_defend_pressed() -> void:
	battle_ui.set_buttons_disabled(true)
	BattleManager.submit_player_action(player.action_by_id(&"defend"), player)
 
func _on_item_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	if _inventory_ui:
		battle_ui.set_buttons_disabled(true)
		_inventory_ui.open(InventoryUI.Mode.CONSUMABLES_ONLY, player)
	else:
		BattleManager.submit_player_action(player.action_by_id(&"heal"), player)

func _on_fugir_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	battle_ui.set_buttons_disabled(true)
	abilities_box.visible = false
	_show_message("Você fugiu da batalha!")
	await get_tree().create_timer(0.6).timeout
	BattleManager.flee()
 
# -------------------------------------------------------
# Submenu de Habilidades
# -------------------------------------------------------
 
# Ligue o botão "Abilites" (pressed) a este método na cena
func _on_abilites_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	_populate_abilities()
	battle_ui.visible     = false
	abilities_box.visible = true
 
func _on_ability_back_pressed() -> void:
	abilities_box.visible = false
	battle_ui.show_action_menu()
 
func _populate_abilities() -> void:
	# Remove botões gerados antes (mantém o "Voltar")
	for child in abilities_box.get_children():
		if child != ability_back:
			child.queue_free()
 
	# Gera um botão por habilidade do player (is_ability = true)
	for action in player.actions:
		if not action.is_ability:
			continue
		var btn := Button.new()
		btn.text = "%s  (%d MP)" % [action.display_name, action.mp_cost] \
			if action.mp_cost > 0 else action.display_name
		btn.add_theme_font_size_override("font_size", 16)
		btn.disabled = not action.can_afford(player)   # sem MP = botão desabilitado
		btn.pressed.connect(_on_ability_chosen.bind(action))
		abilities_box.add_child(btn)
 
	abilities_box.move_child(ability_back, abilities_box.get_child_count() - 1)
 
func _on_ability_chosen(action: BattleAction) -> void:
	abilities_box.visible = false
	# Em 1v1 o alvo é decidido pelo tipo da ação
	var picked: Unit = enemy
	match action.target:
		BattleAction.Target.SELF, BattleAction.Target.ALLY, BattleAction.Target.ALL_ALLIES:
			picked = player
	BattleManager.submit_player_action(action, picked)
 
# -------------------------------------------------------
# Inventário
# -------------------------------------------------------
 
func _on_inventory_item_used(result: Dictionary) -> void:
	# O InventoryUI já aplicou o efeito; aqui só consome o turno via API pública
	BattleManager.finish_item_turn(result)
 
func _on_inventory_closed() -> void:
	if BattleManager.state == BattleManager.BattleState.PLAYER_TURN:
		battle_ui.show_action_menu()
 
# -------------------------------------------------------
# Callbacks de HP (animações reativas)
# -------------------------------------------------------
 
func _on_player_hp_changed(old_hp: int, new_hp: int) -> void:
	if new_hp < old_hp:
		animator.play_player_hurt()
	_update_hud()
 
func _on_enemy_hp_changed(old_hp: int, new_hp: int) -> void:
	if new_hp < old_hp:
		animator.play_enemy_hurt()
	_update_hud()
 
func _on_player_died(_unit: Unit) -> void:
	_show_message("Você foi derrotado...")
	animator.play_player_death()
 
func _on_enemy_died(_unit: Unit) -> void:
	_show_message("%s foi derrotado!" % enemy.unit_name)
	animator.play_enemy_death()
 
# -------------------------------------------------------
# Helpers
# -------------------------------------------------------
 
func _update_hud() -> void:
	if not is_instance_valid(player) or not is_instance_valid(enemy):
		return
	if player_hp_bar:
		player_hp_bar.max_value = player.max_hp
		player_hp_bar.value     = player.current_hp
	if player_mp_bar:
		player_mp_bar.max_value = maxi(1, player.max_mp)
		player_mp_bar.value     = player.current_mp
	if player_hp_value:
		player_hp_value.text    = "%d / %d" % [player.current_hp, player.max_hp]
	if player_name_label:
		player_name_label.text  = player.unit_name
	if enemy_hp_bar:
		enemy_hp_bar.max_value  = enemy.max_hp
		enemy_hp_bar.value      = enemy.current_hp
	if enemy_hp_value:
		enemy_hp_value.text     = "%d / %d" % [enemy.current_hp, enemy.max_hp]
	if enemy_name_label:
		enemy_name_label.text   = enemy.unit_name
 
func _show_message(text: String) -> void:
	if message_label:
		message_label.text = text
 
