extends Node
 
const SAVE_PATH := "user://savegame.cfg"
 
func save() -> void:
	var cfg := ConfigFile.new()
 
	# Cena atual
	cfg.set_value("world", "scene", get_tree().current_scene.scene_file_path)
 
	# Posição do player — busca o nó na cena
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		var pos: Vector2 = players[0].global_position
		cfg.set_value("world", "pos_x", pos.x)
		cfg.set_value("world", "pos_y", pos.y)
 
	# Stats via PlayerData
	var unit_dict := PlayerData.to_save_dict()
	for key in unit_dict:
		cfg.set_value("player", key, unit_dict[key])
 
	# Inventário
	cfg.set_value("inventory", "data", JSON.stringify(Inventory.to_save_data()))
 
	var err := cfg.save(SAVE_PATH)
	if err == OK:
		print("SaveManager: jogo salvo com sucesso.")
	else:
		push_error("SaveManager: falha ao salvar — código %d" % err)
 
func load_game() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		push_warning("SaveManager: nenhum save encontrado.")
		return {}
 
	return {
		"scene":      cfg.get_value("world",     "scene",      ""),
		"pos_x":      cfg.get_value("world",     "pos_x",      0.0),
		"pos_y":      cfg.get_value("world",     "pos_y",      0.0),
		"level":      cfg.get_value("player",    "level",      1),
		"experience": cfg.get_value("player",    "experience", 0),
		"xp_to_next": cfg.get_value("player",    "xp_to_next", 100),
		"gold":       cfg.get_value("player",    "gold",       0),
		"max_hp":     cfg.get_value("player",    "max_hp",     100),
		"max_mp":     cfg.get_value("player",    "max_mp",     50),
		"current_hp": cfg.get_value("player",    "current_hp", 100),
		"current_mp": cfg.get_value("player",    "current_mp", 50),
		"attack":     cfg.get_value("player",    "attack",     10),
		"defense":    cfg.get_value("player",    "defense",    5),
		"magic":      cfg.get_value("player",    "magic",      8),
		"speed":      cfg.get_value("player",    "speed",      10),
		"inventory":  cfg.get_value("inventory", "data",       "{}"),
	}
 
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
 
func delete_save() -> void:
	DirAccess.remove_absolute(SAVE_PATH)
 
