extends Control
 
@onready var battle_ui: BattleUI = $Options/VOptions
 
@onready var message_label:     Label       = get_node_or_null("HUD/MessageLabel")
@onready var player_hp_bar:     ProgressBar = get_node_or_null("HUD/PlayerHUD/PlayerHP")
@onready var player_mp_bar:     ProgressBar = get_node_or_null("HUD/PlayerHUD/PlayerMP")
@onready var player_hp_value:   Label       = get_node_or_null("HUD/PlayerHUD/PlayerHPValue")
@onready var player_name_label: Label       = get_node_or_null("HUD/PlayerHUD/PlayerName")
@onready var enemy_hp_bar:      ProgressBar = get_node_or_null("HUD/EnemyHUD/EnemyHP")
@onready var enemy_hp_value:    Label       = get_node_or_null("HUD/EnemyHUD/EnemyHPValue")
@onready var enemy_name_label:  Label       = get_node_or_null("HUD/EnemyHUD/EnemyName")
 
var player: PlayerUnit
var enemy: EnemyUnit
var _inventory_ui: InventoryUI = null
 
func _ready() -> void:
	BattleManager.battle_started.connect(_on_battle_started)
	BattleManager.turn_started.connect(_on_turn_started)
	BattleManager.action_resolved.connect(_on_action_resolved)
	BattleManager.battle_ended.connect(_on_battle_ended)
 
	player = PlayerUnit.new()
	player.unit_name = "Felicia"
	player.hp_changed.connect(_on_player_hp_changed)
	player.died.connect(_on_player_died)
 
	# Vincula o player ao Inventory para efeitos de consumíveis
	Inventory.bind_player(player)
 
	enemy = EnemyUnit.new()
	enemy.unit_name = "Lobo"
	enemy.max_hp    = 40
	enemy.max_mp    = 0
	enemy.attack    = 8
	enemy.defense   = 3
	enemy.magic     = 0
	enemy.speed     = 6
	enemy.level     = 1
	enemy.xp_reward  = 40
	enemy.gold_reward = 10
	enemy.ai_type   = EnemyAI.AIType.AGGRESSIVE
	enemy.skills    = ["attack"]
	enemy.loot_table = [{"item": "potion_hp", "chance": 0.3}]
	enemy.hp_changed.connect(_on_enemy_hp_changed)
	enemy.died.connect(_on_enemy_died)
 
	# Carrega InventoryUI se existir na cena
	_inventory_ui = get_node_or_null("InventoryUI")
	if _inventory_ui:
		_inventory_ui.item_used_in_battle.connect(_on_inventory_item_used)
		_inventory_ui.closed.connect(_on_inventory_closed)
 
	BattleManager.start_battle([player], [enemy])
 
# -------------------------------------------------------
# Callbacks do BattleManager
# -------------------------------------------------------
 
func _on_battle_started() -> void:
	_update_hud()
	_show_message("O combate começou!")
	battle_ui.set_buttons_disabled(true)
 
func _on_turn_started(unit: Unit) -> void:
	if unit is PlayerUnit:
		_show_message("Seu turno! Escolha uma ação.")
		battle_ui.show_action_menu()
	else:
		_show_message("%s está agindo..." % unit.unit_name)
		battle_ui.set_buttons_disabled(true)
 
func _on_action_resolved(result: Dictionary) -> void:
	_show_message(result.get("message", ""))
	_update_hud()
 
func _on_battle_ended(victory: bool) -> void:
	battle_ui.set_buttons_disabled(true)
 
	if victory:
		# Adiciona drops ao inventário real
		if BattleManager.pending_items.size() > 0:
			for item_id in BattleManager.pending_items:
				Inventory.add_item_by_id(item_id)
		_show_message("Vitória!")
	else:
		_show_message("Você foi derrotado...")
 
	await get_tree().create_timer(2.0).timeout
	BattleManager.return_to_map()
 
# -------------------------------------------------------
# Callbacks dos botões
# -------------------------------------------------------
 
func _on_atack_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	BattleManager.execute_player_action("attack", enemy)
 
func _on_defend_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	BattleManager.execute_player_action("defend", player)
 
func _on_item_pressed() -> void:
	if BattleManager.state != BattleManager.BattleState.PLAYER_TURN:
		return
	if _inventory_ui:
		battle_ui.set_buttons_disabled(true)
		_inventory_ui.open(InventoryUI.Mode.CONSUMABLES_ONLY, player)
	else:
		# Fallback: usa cura básica se não tiver UI de inventário
		BattleManager.execute_player_action("heal", player)
 
# Chamado quando o jogador usa um item pela InventoryUI durante a batalha
func _on_inventory_item_used(result: Dictionary) -> void:
	_show_message(result.get("message", ""))
	_update_hud()
	await get_tree().create_timer(1.0).timeout
	# Avança o turno como se fosse uma ação normal
	BattleManager.current_unit_index += 1
	BattleManager._next_turn()
 
func _on_inventory_closed() -> void:
	# Se fechou sem usar item e ainda é turno do player, reativa os botões
	if BattleManager.state == BattleManager.BattleState.PLAYER_TURN:
		battle_ui.show_action_menu()
 
# -------------------------------------------------------
# Callbacks de HP
# -------------------------------------------------------
 
func _on_player_hp_changed(_old: int, _new: int) -> void:
	_update_hud()
 
func _on_enemy_hp_changed(_old: int, _new: int) -> void:
	_update_hud()
 
func _on_enemy_died(_unit: Unit) -> void:
	_show_message("%s foi derrotado!" % enemy.unit_name)
 
func _on_player_died(_unit: Unit) -> void:
	_show_message("Você foi derrotado...")
 
# -------------------------------------------------------
# Helpers de UI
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
 
