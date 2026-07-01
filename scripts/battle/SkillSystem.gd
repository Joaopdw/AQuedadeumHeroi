class_name SkillSystem
extends RefCounted
 
static func execute_skill(skill_name: String, user: Unit, target: Unit) -> Dictionary:
	match skill_name:
 
		"attack":
			var dmg := _physical(user.attack, target.defense)
			target.take_damage(dmg, "physical")
			return {
				"damage": dmg,
				"type": "physical",
				"message": "%s ataca %s por %d de dano!" % [user.unit_name, target.unit_name, dmg]
			}
 
		"defend":
			# Aplica defesa por 1 turno — a mitigação é tratada em Unit._calculate_mitigation
			user.apply_status("defending", 1)
			return {
				"message": "%s assume postura defensiva!" % user.unit_name
			}
 
		"slash":
			var dmg := _physical(int(user.attack * 1.5), target.defense)
			target.take_damage(dmg, "physical")
			return {
				"damage": dmg,
				"type": "physical",
				"message": "%s usa Corte em %s por %d de dano!" % [user.unit_name, target.unit_name, dmg]
			}
 
		"fireball":
			if user.current_mp < 10:
				return _not_enough_mp()
			user.current_mp -= 10
			var dmg := _magical(user.magic, 1.8)
			target.take_damage(dmg, "magical")
			return {
				"damage": dmg,
				"type": "fire",
				"message": "%s lança Bola de Fogo em %s por %d de dano!" % [user.unit_name, target.unit_name, dmg]
			}
 
		"thunder":
			if user.current_mp < 12:
				return _not_enough_mp()
			user.current_mp -= 12
			var dmg := _magical(user.magic, 2.0)
			target.take_damage(dmg, "magical")
			return {
				"damage": dmg,
				"type": "thunder",
				"message": "%s usa Trovão em %s por %d de dano!" % [user.unit_name, target.unit_name, dmg]
			}
 
		"heal":
			if user.current_mp < 10:
				return _not_enough_mp()
			user.current_mp -= 10
			var amount := int(user.magic * 1.5 + 10)
			target.heal(amount)
			return {
				"heal": amount,
				"message": "%s restaura %d HP de %s!" % [user.unit_name, amount, target.unit_name]
			}
 
		"special_attack":
			var dmg := _physical(int(user.attack * 2.2), int(target.defense * 0.5))
			target.take_damage(dmg, "physical")
			target.apply_status("paralyzed", 1)
			return {
				"damage": dmg,
				"message": "%s usa Ataque Especial em %s por %d! %s foi paralisado!" % [
					user.unit_name, target.unit_name, dmg, target.unit_name
				]
			}
 
		"ultimate":
			# Sinal para o BattleManager aplicar dano em todos — não aplica dano aqui
			return {
				"aoe": true,
				"multiplier": 2.5,
				"message": "%s desencadeia ULTIMATE em todos os inimigos!" % user.unit_name
			}
 
		"protect":
			target.apply_status("buffed", 3)
			return {
				"message": "%s conjura Proteção em %s por 3 turnos!" % [user.unit_name, target.unit_name]
			}
 
	return {"message": "Ação desconhecida: %s" % skill_name}
 
# --- Fórmulas ---
 
static func _physical(atk: int, def: int) -> int:
	var base: int = maxi(1, atk - def)
	var variance := randf_range(0.9, 1.1)
	return int(base * variance)
 
static func _magical(mag: int, multiplier: float) -> int:
	var base := int(mag * multiplier)
	var variance := randf_range(0.9, 1.1)
	return int(base * variance)
 
static func _not_enough_mp() -> Dictionary:
	return {"damage": 0, "message": "MP insuficiente!"}
