extends StaticBody2D

const SHOP_UI_SCENE: PackedScene = preload("res://cena/ShopUI.tscn")

@export var shop_data:          ShopData = null
@export var interact_label_text: String  = "[E] Comprar"
 
@onready var label_interagir: Label  = $LabelInteragir
@onready var interact_area:   Area2D = $InteractArea
 
var _player_nearby: bool = false
var _shop_ui:       ShopUI = null
 
func _ready() -> void:
	label_interagir.hide()
	interact_area.body_entered.connect(_on_player_entered)
	interact_area.body_exited.connect(_on_player_exited)
 
func _input(event: InputEvent) -> void:
	if not _player_nearby:
		return
	if event.is_action_pressed("Interact"):
		_abrir_loja()
		get_viewport().set_input_as_handled()
 
func _on_player_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_nearby = true
	label_interagir.text = interact_label_text
	label_interagir.show()
 
func _on_player_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_nearby = false
	label_interagir.hide()
 
func _abrir_loja() -> void:
	if shop_data == null:
		push_warning("NPC: shop_data não definido em %s" % name)
		return
	if _shop_ui == null or not is_instance_valid(_shop_ui):
		_shop_ui = SHOP_UI_SCENE.instantiate()
		get_tree().root.add_child(_shop_ui)
	_shop_ui.open(shop_data, PlayerData.unit)
 
