class_name MagicAction
extends BattleAction
 
# Magia ofensiva de alvo único (Bola de Fogo, Trovão, etc.).
# Escala com o atributo "magic" e ignora parte da defesa via tipo "magical".
 
@export var multiplier: float = 1.8
@export var damage_type: String = "magical"
 
func apply(user: Unit, targets: Array) -> Dictionary:
	var t: Unit = targets[0]
	var raw := int(user.magic * multiplier * randf_range(0.9, 1.1))
	var dealt := t.take_damage(raw, damage_type)
	return {
		"damage": dealt,
		"type": damage_type,
		"message": "%s lança %s em %s por %d de dano!" % [user.unit_name, display_name, t.unit_name, dealt]
	}
 
