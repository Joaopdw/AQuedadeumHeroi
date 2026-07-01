extends Node
 
# -------------------------------------------------------
# Unit — dados do personagem
# -------------------------------------------------------
 
var unit: PlayerUnit = null
 
func _ready() -> void:
	unit = PlayerUnit.new()
	unit.unit_name = "Felicia"
	unit.init()
	Inventory.bind_player(unit)
 
	if SaveManager.has_save():
		var data := SaveManager.load_game()
		_apply_unit_from_save(data)
 
# -------------------------------------------------------
# Spawn — para onde o player vai ao entrar na nova cena
# -------------------------------------------------------
 
var _spawn_marker:   String  = ""
var _spawn_position: Vector2 = Vector2.ZERO
 
# Chamado pelo ExitArea / BattleManager antes de trocar de cena
func set_spawn_marker(marker_name: String) -> void:
	_spawn_marker   = marker_name
	_spawn_position = Vector2.ZERO
 
func set_spawn_position(pos: Vector2) -> void:
	_spawn_position = pos
	_spawn_marker   = ""
 
# Chamado pelo player.gd no _ready() — lê e limpa de uma vez
func consume_spawn() -> Vector2:
	var scene := get_tree().current_scene
	if _spawn_marker != "" and scene != null:
		var marker := scene.find_child(_spawn_marker, true, false)
		if marker is Marker2D:
			_spawn_marker = ""
			return (marker as Marker2D).global_position
		else:
			push_warning("PlayerData: Marker2D '%s' não encontrado." % _spawn_marker)
			_spawn_marker = ""
 
	var pos := _spawn_position
	_spawn_position = Vector2.ZERO
	return pos  # Vector2.ZERO = não reposiciona, fica onde a cena definir
 
# -------------------------------------------------------
# Serialização — usada pelo SaveManager
# -------------------------------------------------------
 
func to_save_dict() -> Dictionary:
	return {
		"level":      unit.level,
		"experience": unit.experience,
		"xp_to_next": unit.xp_to_next_level,
		"gold":       unit.gold,
		"max_hp":     unit.max_hp,
		"max_mp":     unit.max_mp,
		"current_hp": unit.current_hp,
		"current_mp": unit.current_mp,
		"attack":     unit.attack,
		"defense":    unit.defense,
		"magic":      unit.magic,
		"speed":      unit.speed,
	}
 
func _apply_unit_from_save(data: Dictionary) -> void:
	if data.is_empty():
		return
	unit.level            = data.get("level",      1)
	unit.experience       = data.get("experience", 0)
	unit.xp_to_next_level = data.get("xp_to_next", 100)
	unit.gold             = data.get("gold",       0)
	unit.max_hp           = data.get("max_hp",     100)
	unit.max_mp           = data.get("max_mp",     50)
	unit.current_hp       = data.get("current_hp", unit.max_hp)
	unit.current_mp       = data.get("current_mp", unit.max_mp)
	unit.attack           = data.get("attack",     10)
	unit.defense          = data.get("defense",    5)
	unit.magic            = data.get("magic",      8)
	unit.speed            = data.get("speed",      10)
 
	var inv_json: String = data.get("inventory", "{}")
	var inv_data = JSON.parse_string(inv_json)
	if inv_data is Dictionary:
		Inventory.from_save_data(inv_data)
