extends Node

var next_spawn_marker: String = ""
var next_spawn_position: Vector2 = Vector2.ZERO

func set_spawn(marker: String) -> void:
	next_spawn_marker = marker

func consume_spawn() -> Vector2:
	# chamado pelo player.gd no _ready() — lê e limpa
	var pos := next_spawn_position
	next_spawn_marker = ""
	next_spawn_position = Vector2.ZERO
	return pos
