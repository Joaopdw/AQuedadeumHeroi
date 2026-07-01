extends Control
class_name MenuInicial
 
func _on_start_pressed() -> void:
	SceneTransition.go_to("res://cena/VilaInicial.tscn")
 
func _on_exit_pressed() -> void:
	get_tree().quit()
 
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Tela_cheia"):
		_toggle_fullscreen()
 
func _toggle_fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
 
