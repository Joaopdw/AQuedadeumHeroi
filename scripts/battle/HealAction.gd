class_name HealAction
extends BattleAction
 
# Cura um aliado (ou a si mesmo). target = ALLY funciona tanto para o
# jogador se curando (picked = ele mesmo) quanto para inimigos de suporte.
 
@export var base_amount: int = 10
@export var magic_scale: float = 1.5
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var t: Unit = targets[0]
	var amount := int(user.magic * magic_scale + base_amount)
	t.heal(amount)
	return {
		"heal": amount,
		"message": "%s restaura %d HP de %s!" % [user.unit_name, amount, t.unit_name]
	}
