extends Node
 
@export var background: Sprite2D = null
@export var margin:     int      = 0
 
func _ready() -> void:
	# Aguarda o player._ready() terminar antes de aplicar
	await get_tree().process_frame
	_apply_limits()
 
func _apply_limits() -> void:
	if background == null:
		push_warning("CameraLimit: background não definido em %s" % get_parent().name)
		return
 
	var tex_size     := background.texture.get_size() * background.scale
	var origin       := background.global_position - tex_size * 0.5
 
	var limit_left   := int(origin.x) + margin
	var limit_top    := int(origin.y) + margin
	var limit_right  := int(origin.x + tex_size.x) - margin
	var limit_bottom := int(origin.y + tex_size.y) - margin
 
	# Busca o player na cena atual pelo grupo
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		push_warning("CameraLimit: nenhum player encontrado no grupo 'player'.")
		return
 
	var camera := players[0].get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		push_warning("CameraLimit: Camera2D não encontrada no player.")
		return
 
	camera.limit_left   = limit_left
	camera.limit_top    = limit_top
	camera.limit_right  = limit_right
	camera.limit_bottom = limit_bottom
 
