extends Area2D
 
# -------------------------------------------------------
# Configurações editáveis pelo Inspector
# -------------------------------------------------------
 
# Chance de batalha a cada passo (0.0 = nunca, 1.0 = sempre)
@export var battle_chance: float = 0.15
 
# Distância mínima que o player precisa andar para uma nova rolagem
@export var steps_per_roll: float = 32.0
 
# Cena de batalha a ser carregada
@export var battle_scene: String = "res://cena/battle.tscn"
 
# -------------------------------------------------------
# Estado interno
# -------------------------------------------------------
 
var _player_inside: bool = false
var _player_ref: Node2D = null
var _last_position: Vector2 = Vector2.ZERO
var _distance_accumulator: float = 0.0
 
# -------------------------------------------------------
# Sinais da Area2D
# -------------------------------------------------------
 
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = true
	_player_ref = body
	_last_position = body.global_position
	_distance_accumulator = 0.0
 
func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = false
	_player_ref = null
 
# -------------------------------------------------------
# Loop principal — checa movimento a cada frame
# -------------------------------------------------------
 
func _process(_delta: float) -> void:
	if not _player_inside or not is_instance_valid(_player_ref):
		return
 
	# Acumula distância percorrida
	var dist := _player_ref.global_position.distance_to(_last_position)
	_last_position = _player_ref.global_position
	_distance_accumulator += dist
 
	# Só rola quando o player andou o suficiente
	if _distance_accumulator < steps_per_roll:
		return
 
	_distance_accumulator = 0.0
	_tentar_batalha()
 
# -------------------------------------------------------
# Lógica de encontro
# -------------------------------------------------------
 
func _tentar_batalha() -> void:
	if randf() > battle_chance:
		return
 
	_iniciar_batalha()
 
func _iniciar_batalha() -> void:
	# Salva cena e posição antes de sair
	BattleManager.prepare_battle(
		get_tree().current_scene.scene_file_path,
		_player_ref.global_position
	)
	get_tree().change_scene_to_file(battle_scene)
 
