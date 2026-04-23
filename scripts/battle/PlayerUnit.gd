class_name PlayerUnit
extends Unit

var experience: int = 0
var xp_to_next_level: int = 100
var gold: int = 0

const XP_CURVE := 1.5  # fator de crescimento

func gain_xp(amount: int) -> void:
	experience += amount
	while experience >= xp_to_next_level:
		experience -= xp_to_next_level
		_level_up()

func _level_up() -> void:
	level += 1
	xp_to_next_level = int(100 * pow(level, XP_CURVE))

	# Incrementos de status ao subir de nível
	max_hp    += 10 + level * 2
	max_mp    += 5  + level
	attack    += 2  + level / 3
	defense   += 1  + level / 4
	magic     += 2  + level / 3
	speed     += 1

	current_hp = max_hp  # cura completa ao subir de nível
	current_mp = max_mp
	print("Level Up! Agora level %d" % level)
