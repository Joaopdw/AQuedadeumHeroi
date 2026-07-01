extends Area2D
 
# Zona de encontro aleatório. Cada Area2D pode ter o SEU pool de inimigos.
@export var battle_chance: float  = 0.15
@export var steps_per_roll: float = 32.0
@export var battle_scene:  String = "res://cena/battle.tscn"
 
# Pool de inimigos desta zona. Arraste um ou vários EnemyData.tres no inspector.
#  - 1 elemento  -> sempre enfrenta aquele inimigo
#  - vários      -> sorteia um a cada encontro
#  - vazio       -> cai no @export/fallback do BattleCena
@export var enemies: Array[EnemyData] = []
 
var _player_inside:        bool    = false
var _player_ref:           Node2D  = null
var _last_position:        Vector2 = Vector2.ZERO
var _distance_accumulator: float   = 0.0
 
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside        = true
	_player_ref           = body
	_last_position        = body.global_position
	_distance_accumulator = 0.0
 
func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = false
	_player_ref    = null
 
func _process(_delta: float) -> void:
	if not _player_inside or not is_instance_valid(_player_ref):
		return
 
	var dist := _player_ref.global_position.distance_to(_last_position)
	_last_position         = _player_ref.global_position
	_distance_accumulator += dist
 
	if _distance_accumulator < steps_per_roll:
		return
 
	_distance_accumulator = 0.0
 
	if randf() > battle_chance:
		return
 
	_iniciar_batalha()
 
func _iniciar_batalha() -> void:
	var chosen := _pick_enemy()
	var party: Array[EnemyData] = []
	if chosen != null:
		party.append(chosen)
 
	# Salva cena de retorno, posição e QUEM será enfrentado
	BattleManager.prepare_battle(
		get_tree().current_scene.scene_file_path,
		_player_ref.global_position,
		party
	)
	SceneTransition.go_to(battle_scene)
 
# Sorteia um inimigo do pool, ignorando slots vazios
func _pick_enemy() -> EnemyData:
	var pool := enemies.filter(func(e): return e != null)
	if pool.is_empty():
		return null
	return pool[randi() % pool.size()]
 
