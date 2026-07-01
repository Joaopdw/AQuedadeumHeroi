class_name BattleAction
extends Resource
 
# -------------------------------------------------------
# Ação de batalha (data-driven).
# Cada ataque/magia/skill é um recurso BattleAction (ou subclasse).
# O "como" o efeito acontece fica no apply(); o "quem" recebe fica no
# resolve_targets(). O BattleManager não precisa conhecer skills específicas.
# -------------------------------------------------------
 
enum Target { ENEMY, ALL_ENEMIES, ALLY, ALL_ALLIES, SELF }
 
# Efeito visual que o BattleAnimator vai tocar para esta ação.
enum Fx { NONE, FLASH, SWEEP }
 
@export var id: StringName = &"attack"
@export var display_name: String = "Atacar"
@export var target: Target = Target.ENEMY
@export var mp_cost: int = 0
@export var anim: StringName = &"attack"     # chave usada pelo BattleAnimator/cena
@export var is_ability: bool = false         # true = aparece no submenu "Habilidades"
 
# --- Aparência (data-driven) ---
# Defina aqui o brilho de cada magia direto no inspector da .tres.
@export var fx: Fx = Fx.NONE
@export var fx_color: Color = Color(1, 1, 1, 1)
 
func can_afford(user: Unit) -> bool:
	return user.current_mp >= mp_cost
 
# Aplica o efeito. Sobrescreva nas subclasses.
# Deve devolver o MESMO formato de Dictionary que o BattleCena já espera
# em _on_action_resolved (chaves "message", "damage", "heal", etc.).
func apply(_user: Unit, _targets: Array) -> Dictionary:
	return {"message": "Ação sem efeito."}
 
# Converte o alvo escolhido + o tipo da ação na lista final de alvos.
# allies/enemies são sempre do ponto de vista de quem AGE.
func resolve_targets(user: Unit, picked: Unit, allies: Array, enemies: Array) -> Array:
	match target:
		Target.SELF:
			return [user]
		Target.ENEMY:
			return [picked] if picked != null and picked.is_alive else _first_alive(enemies)
		Target.ALL_ENEMIES:
			return enemies.filter(func(u): return u.is_alive)
		Target.ALLY:
			return [picked] if picked != null and picked.is_alive else [user]
		Target.ALL_ALLIES:
			return allies.filter(func(u): return u.is_alive)
	return []
 
func _first_alive(units: Array) -> Array:
	for u in units:
		if u.is_alive:
			return [u]
	return []
 
