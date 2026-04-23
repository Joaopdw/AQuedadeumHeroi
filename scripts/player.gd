extends CharacterBody2D
 
const SPEED = 200
 
var unit: PlayerUnit
 
@onready var animation := $Sprite2D as AnimatedSprite2D
 
func _ready() -> void:
	add_to_group("player")
	animation.play("default")
 
	# Cria e inicializa o PlayerUnit
	unit = PlayerUnit.new()
	unit.init()
 
	# Carrega save se existir
	if SaveManager.has_save():
		var data := SaveManager.load_game()
		SaveManager.apply(data, self, unit)
 
	# Reposiciona se voltou de batalha
	if BattleManager.return_position != Vector2.ZERO:
		global_position = BattleManager.return_position
		BattleManager.return_position = Vector2.ZERO
 
	# Coleta recompensas pendentes da batalha anterior
	if BattleManager.has_pending_rewards:
		BattleManager.collect_rewards(unit)
 
func set_anim(anim_name: String) -> void:
	if animation.animation != anim_name or not animation.is_playing():
		animation.play(anim_name)
 
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_toggle_pause()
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
 
func _toggle_pause() -> void:
	PauseMenu.toggle()
 
