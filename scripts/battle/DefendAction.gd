class_name DefendAction
extends BattleAction
 
# Postura defensiva por 1 turno. A mitigação dobrada é tratada em
# Unit._calculate_mitigation enquanto o status "defending" estiver ativo.
 
func apply(user: Unit, _targets: Array) -> Dictionary:
	user.apply_status("defending", 1)
	return {"message": "%s assume postura defensiva!" % user.unit_name}
 
