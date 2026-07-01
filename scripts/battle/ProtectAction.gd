class_name ProtectAction
extends BattleAction
 
# Buff defensivo em um aliado (status "buffed" por N turnos).
 
@export var duration: int = 3
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var t: Unit = targets[0]
	t.apply_status("buffed", duration)
	return {
		"message": "%s conjura %s em %s por %d turnos!" % [user.unit_name, display_name, t.unit_name, duration]
	}
