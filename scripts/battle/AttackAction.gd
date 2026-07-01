class_name AttackAction
extends BattleAction
 
# Ataque físico. Passa o dano BRUTO (sem defesa) para take_damage —
# a defesa é aplicada num lugar só, dentro de Unit._calculate_mitigation.
# (Isso corrige a defesa que era subtraída duas vezes no SkillSystem antigo.)
 
@export var atk_multiplier: float = 1.0
@export var damage_type: String = "physical"
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var t: Unit = targets[0]
	var raw := int(user.attack * atk_multiplier * randf_range(0.9, 1.1))
	var dealt := t.take_damage(raw, damage_type)
	return {
		"damage": dealt,
		"type": damage_type,
		"message": "%s usa %s em %s por %d de dano!" % [user.unit_name, display_name, t.unit_name, dealt]
	}
 
