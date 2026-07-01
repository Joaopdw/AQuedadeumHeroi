class_name SpecialAttackAction
extends BattleAction
 
# Ataque especial pesado que paralisa o alvo por 1 turno.
 
@export var atk_multiplier: float = 2.2
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var t: Unit = targets[0]
	var raw := int(user.attack * atk_multiplier * randf_range(0.9, 1.1))
	var dealt := t.take_damage(raw, "physical")
	t.apply_status("paralyzed", 1)
	return {
		"damage": dealt,
		"message": "%s usa %s em %s por %d! %s foi paralisado!" % [
			user.unit_name, display_name, t.unit_name, dealt, t.unit_name
		]
	}
