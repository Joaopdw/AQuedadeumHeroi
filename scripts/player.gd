extends CharacterBody2D
 
const SPEED := 200
 
var unit: PlayerUnit = null
 
@onready var animation := $Sprite2D as AnimatedSprite2D
 
func _ready() -> void:
	add_to_group("player")
 
	# Lê o unit persistente do autoload
	unit = PlayerData.unit
 
	# Reposiciona conforme o spawn definido antes da troca de cena
	var spawn := PlayerData.consume_spawn()
	if spawn != Vector2.ZERO:
		global_position = spawn
 
	animation.play("default")
 
	# Coleta recompensas pendentes ao voltar de batalha
	if BattleManager.has_pending_rewards:
		BattleManager.collect_rewards(unit)
 
func set_anim(anim_name: String) -> void:
	if animation.animation != anim_name or not animation.is_playing():
		animation.play(anim_name)
 
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		PauseMenu.toggle()
		return
 
	if get_tree().paused:
		return
 
	var input_vec := Vector2(
		Input.get_axis("move_left",  "move_right"),
		Input.get_axis("move_up",    "move_down")
	)
 
	velocity = input_vec * SPEED
 
	if input_vec == Vector2.ZERO:
		set_anim("default")
	else:
		if abs(input_vec.x) > abs(input_vec.y):
			set_anim("walkRight")
			animation.flip_h = input_vec.x < 0
		elif input_vec.y > 0:
			set_anim("walkDown")
		else:
			set_anim("walkUp")
 
	move_and_slide()
 
