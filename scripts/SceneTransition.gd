extends Node
 
const FADE_DURATION := 0.4
 
var _overlay: ColorRect   = null
var _canvas:  CanvasLayer = null
var _busy:    bool        = false
 
func _ready() -> void:
	_canvas              = CanvasLayer.new()
	_canvas.layer        = 100
	_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_canvas)
 
	_overlay              = ColorRect.new()
	_overlay.color        = Color(0, 0, 0, 0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas.add_child(_overlay)
	# Cobre a tela INTEIRA de fato (o método aplica anchors + offsets;
	# a propriedade anchors_preset sozinha não redimensiona por código).
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 
# Chamado por ExitArea, BattleManager, MenuInicial etc.
# spawn_marker   — nome de um Marker2D na cena destino (prioridade)
# spawn_position — posição direta caso não haja marker
func go_to(scene_path: String, spawn_position: Vector2 = Vector2.ZERO, spawn_marker: String = "") -> void:
	if _busy:
		return
	_busy = true
	_do_transition.call_deferred(scene_path, spawn_position, spawn_marker)
 
func _do_transition(scene_path: String, spawn_position: Vector2, spawn_marker: String) -> void:
	# Congela o player atual (movimento E animação) antes de escurecer
	_freeze_player()
 
	await _fade_to(1.0)
 
	# Registra o spawn ANTES de trocar — o player.gd vai ler no _ready()
	if spawn_marker != "":
		PlayerData.set_spawn_marker(spawn_marker)
	elif spawn_position != Vector2.ZERO:
		PlayerData.set_spawn_position(spawn_position)
 
	get_tree().change_scene_to_file(scene_path)
 
	# Aguarda a nova cena e o player estarem prontos
	await get_tree().process_frame
	await get_tree().process_frame
 
	# Mantém o novo player parado durante o fade-in (mesmo segurando tecla)
	_freeze_player()
 
	await _fade_to(0.0)
 
	_unfreeze_player()
	_busy = false
 
func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_overlay, "color:a", alpha, FADE_DURATION)
	await tween.finished
 
# -------------------------------------------------------
# Congela/descongela o player (movimento + animação)
# -------------------------------------------------------
 
func _freeze_player() -> void:
	var p := _get_player()
	if p == null:
		return
	p.set_physics_process(false)
	p.set_process_input(false)
	if p is CharacterBody2D:
		p.velocity = Vector2.ZERO
	# Volta o sprite pro idle, senão o loop de "andar" continua tocando
	var spr := p.get_node_or_null("Sprite2D")
	if spr is AnimatedSprite2D:
		spr.play("default")
 
func _unfreeze_player() -> void:
	var p := _get_player()
	if p == null:
		return
	p.set_physics_process(true)
	p.set_process_input(true)
 
func _get_player() -> Node:
	var players := get_tree().get_nodes_in_group("player")
	return players[0] if not players.is_empty() else null
 
