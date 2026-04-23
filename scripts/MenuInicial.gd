class_name MenuInicial extends Control

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://cena/pantano.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()

func _ready() -> void:
	# Verifica se a ação "Tela cheia" foi pressionada (ex: F11 ou tecla customizada).
	if Input.is_action_just_pressed("Tela_cheia"):  # Note: Usei underscore para evitar espaços no nome da ação.
		_toggle_fullscreen()

func _toggle_fullscreen() -> void:
	var current_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	
	if current_mode == DisplayServer.WindowMode.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WindowMode.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WindowMode.WINDOW_MODE_WINDOWED)
