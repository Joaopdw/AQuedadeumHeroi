# Mostra apenas o que é necessário para o sistema de retorno funcionar.
extends Node2D
 
@onready var player_sprite = $Player  # seu nó de player na cena
 
# Exemplo: chamado quando o encontro aleatório é ativado
func _iniciar_batalha() -> void:
	# 1. Salva cena atual e posição do player ANTES de trocar de cena
	BattleManager.prepare_battle(
		scene_file_path,          # caminho desta cena — Godot preenche automaticamente
		player_sprite.position    # posição atual do player no mapa
	)
 
	# 2. Troca para a cena de batalha
	get_tree().change_scene_to_file("res://cena/battle.tscn")
 
# Ao voltar da batalha, o Godot recria esta cena do zero.
# O _ready() é chamado novamente — reposicione o player aqui.
func _ready() -> void:
	# Se voltou de uma batalha, reposiciona o player na posição salva
	if BattleManager.return_position != Vector2.ZERO:
		player_sprite.position = BattleManager.return_position
		# Limpa a posição para não reaplicar em outras entradas na cena
		BattleManager.return_position = Vector2.ZERO
