extends Node
 
const SAVE_PATH := "user://savegame.cfg"
 
func save(player_node: CharacterBody2D, player_unit: PlayerUnit) -> void:
	var cfg := ConfigFile.new()
 
	cfg.set_value("world",  "scene",      get_tree().current_scene.scene_file_path)
	cfg.set_value("world",  "pos_x",      player_node.global_position.x)
	cfg.set_value("world",  "pos_y",      player_node.global_position.y)
 
	cfg.set_value("player", "level",      player_unit.level)
	cfg.set_value("player", "experience", player_unit.experience)
	cfg.set_value("player", "xp_to_next", player_unit.xp_to_next_level)
	cfg.set_value("player", "gold",       player_unit.gold)
	cfg.set_value("player", "max_hp",     player_unit.max_hp)
	cfg.set_value("player", "max_mp",     player_unit.max_mp)
	cfg.set_value("player", "current_hp", player_unit.current_hp)
	cfg.set_value("player", "current_mp", player_unit.current_mp)
	cfg.set_value("player", "attack",     player_unit.attack)
	cfg.set_value("player", "defense",    player_unit.defense)
	cfg.set_value("player", "magic",      player_unit.magic)
	cfg.set_value("player", "speed",      player_unit.speed)
 
	# Salva inventário como JSON dentro do cfg
	var inv_data := Inventory.to_save_data()
	cfg.set_value("inventory", "data", JSON.stringify(inv_data))
 
	var err := cfg.save(SAVE_PATH)
	if err == OK:
		print("SaveManager: jogo salvo com sucesso.")
	else:
		push_error("SaveManager: falha ao salvar — código %d" % err)
 
func load_game() -> Dictionary:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		push_warning("SaveManager: nenhum save encontrado.")
		return {}
 
	return {
		"scene":      cfg.get_value("world",  "scene",      ""),
		"pos_x":      cfg.get_value("world",  "pos_x",      0.0),
		"pos_y":      cfg.get_value("world",  "pos_y",      0.0),
		"level":      cfg.get_value("player", "level",      1),
		"experience": cfg.get_value("player", "experience", 0),
		"xp_to_next": cfg.get_value("player", "xp_to_next", 100),
		"gold":       cfg.get_value("player", "gold",       0),
		"max_hp":     cfg.get_value("player", "max_hp",     100),
		"max_mp":     cfg.get_value("player", "max_mp",     50),
		"current_hp": cfg.get_value("player", "current_hp", 100),
		"current_mp": cfg.get_value("player", "current_mp", 50),
		"attack":     cfg.get_value("player", "attack",     10),
		"defense":    cfg.get_value("player", "defense",    5),
		"magic":      cfg.get_value("player", "magic",      8),
		"speed":      cfg.get_value("player", "speed",      10),
		"inventory":  cfg.get_value("inventory", "data",    "{}"),
	}
 
func apply(data: Dictionary, player_node: CharacterBody2D, player_unit: PlayerUnit) -> void:
	if data.is_empty():
		return
 
	player_node.global_position = Vector2(data["pos_x"], data["pos_y"])
 
	player_unit.level            = data["level"]
	player_unit.experience       = data["experience"]
	player_unit.xp_to_next_level = data["xp_to_next"]
	player_unit.gold             = data["gold"]
	player_unit.max_hp           = data["max_hp"]
	player_unit.max_mp           = data["max_mp"]
	player_unit.current_hp       = data["current_hp"]
	player_unit.current_mp       = data["current_mp"]
	player_unit.attack           = data["attack"]
	player_unit.defense          = data["defense"]
	player_unit.magic            = data["magic"]
	player_unit.speed            = data["speed"]
 
	# Restaura inventário — precisa do player_unit vinculado antes
	Inventory.bind_player(player_unit)
	var inv_json: String = data.get("inventory", "{}")
	var inv_data = JSON.parse_string(inv_json)
	if inv_data is Dictionary:
		Inventory.from_save_data(inv_data)
 
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
 
func delete_save() -> void:
	DirAccess.remove_absolute(SAVE_PATH)
 
