class_name UltimateAction
extends BattleAction
 
# Golpe em área. Crie a .tres com target = ALL_ENEMIES — assim o AoE
# deixa de ser caso especial dentro do BattleManager: resolve_targets
# já entrega todos os inimigos vivos.
 
@export var multiplier: float = 2.5
@export var damage_type: String = "magical"
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var total := 0
	for t in targets:
		var raw := int(user.attack * multiplier)
		total += t.take_damage(raw, damage_type)
	return {
		"aoe": true,
		"message": "%s desencadeia %s em todos! (%d de dano total)" % [user.unit_name, display_name, total]
	}
