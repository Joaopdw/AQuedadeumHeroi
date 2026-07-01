extends Node

const PLAYER_SCENE := preload("res://cena/player.tscn")

const SCENES_WITHOUT_PLAYER := [
	"res://cena/menu.tscn",
	"res://cena/battle.tscn",
]

var player: CharacterBody2D = null
var unit:   PlayerUnit      = null

func _ready() -> void:
	unit = PlayerUnit.new()
	unit.init()
	player = PLAYER_SCENE.instantiate()
	player.set("unit", unit)

	Inventory.bind_player(unit)

	if SaveManager.has_save():
		var data := SaveManager.load_game()
		SaveManager.apply(data, player, unit)

	# Sinal correto do Godot 4 — dispara UMA vez após a cena nova estar pronta
	get_tree().tree_changed.connect(_on_tree_changed)

func _on_tree_changed() -> void:
	# tree_changed dispara para qualquer mudança na árvore
	# só nos interessa quando a current_scene mudou e é uma cena raiz
	var scene := get_tree().current_scene
	if scene == null:
		return
	# Ignora se o player já está nessa cena
	if is_instance_valid(player) and player.get_parent() == scene:
		return

	place_player_in_scene()

func place_player_in_scene() -> void:
	if not is_instance_valid(player):
		return

	var scene := get_tree().current_scene
	if scene == null:
		return

	# Remove da cena anterior
	if player.get_parent() != null:
		player.get_parent().remove_child(player)

	_reset_camera_limits()

	if scene.scene_file_path in SCENES_WITHOUT_PLAYER:
		return

	scene.add_child(player)

func _reset_camera_limits() -> void:
	if not is_instance_valid(player):
		return
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left   = -10000000
	camera.limit_top    = -10000000
	camera.limit_right  =  10000000
	camera.limit_bottom =  10000000
