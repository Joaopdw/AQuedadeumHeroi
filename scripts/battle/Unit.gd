class_name Unit
extends Node
 
signal died(unit)
signal hp_changed(old_hp, new_hp)
 
@export var unit_name: String = "Unit"
@export var max_hp: int = 100
@export var max_mp: int = 50
@export var attack: int = 10
@export var defense: int = 5
@export var magic: int = 8
@export var speed: int = 10
@export var level: int = 1
 
# Ações disponíveis em batalha (data-driven). Atribua via .tres no editor
# ou via DefaultActions em código.
@export var actions: Array[BattleAction] = []
 
var current_hp: int = 0
var current_mp: int = 0
var is_alive: bool = true
var status_effects: Array[String] = []
 
var status_durations: Dictionary = {}
 
func init() -> void:
	current_hp = max_hp
	current_mp = max_mp
	is_alive = true
	status_effects.clear()
	status_durations.clear()
 
# Busca uma ação pelo id (ex.: &"attack", &"fireball"). Retorna null se não tiver.
func action_by_id(id: StringName) -> BattleAction:
	for a in actions:
		if a.id == id:
			return a
	return null
 
func take_damage(amount: int, damage_type: String = "physical") -> int:
	var mitigated := _calculate_mitigation(amount, damage_type)
	var old_hp := current_hp
	current_hp = maxi(0, current_hp - mitigated)
	hp_changed.emit(old_hp, current_hp)
	if current_hp == 0:
		is_alive = false
		died.emit(self)
	return mitigated
 
func heal(amount: int) -> void:
	var old_hp := current_hp
	current_hp = mini(max_hp, current_hp + amount)
	hp_changed.emit(old_hp, current_hp)
 
func restore_mp(amount: int) -> void:
	current_mp = mini(max_mp, current_mp + amount)
 
func _calculate_mitigation(damage: int, type: String) -> int:
	# Reduz dano recebido se estiver defendendo
	var defense_mult := 2.0 if "defending" in status_effects else 1.0
	match type:
		"physical":
			return maxi(4, damage - int(defense * defense_mult))
		"magical":
			return maxi(1, damage - int(defense * 0.5 * defense_mult))
		"true":
			return damage  # ignora defesa
	return damage
 
func apply_status(effect: String, duration: int = -1) -> void:
	if effect not in status_effects:
		status_effects.append(effect)
	status_durations[effect] = duration
 
func remove_status(effect: String) -> void:
	status_effects.erase(effect)
	status_durations.erase(effect)
 
func has_status(effect: String) -> bool:
	return effect in status_effects
 
func process_status_effects() -> void:
	# Itera em cópia para poder remover durante o loop
	for effect in status_effects.duplicate():
		match effect:
			"poison":
				take_damage(maxi(1, max_hp / 10), "true")
			"regen":
				heal(maxi(1, max_hp / 10))
			"paralyzed":
				pass  # Tratado no BattleManager — unidade pula o turno
			"defending":
				# Defesa dura apenas 1 turno — remove após processar
				remove_status("defending")
				continue
			"buffed":
				pass  # Apenas marcador — efeito aplicado na mitigação
 
		# Decrementa duração e remove se expirou
		if effect in status_durations:
			if status_durations[effect] > 0:
				status_durations[effect] -= 1
				if status_durations[effect] == 0:
					remove_status(effect)
