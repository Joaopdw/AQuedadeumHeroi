class_name DefaultActions
extends RefCounted
 
# -------------------------------------------------------
# Fábrica de ações em código.
# Útil para a migração: você atribui unit.actions = DefaultActions.xxx()
# e a batalha já funciona, SEM precisar criar os .tres na mão.
# Depois, se quiser ajustar valores pelo editor, converta cada ação
# em um .tres (botão direito no FileSystem > New Resource > AttackAction).
# -------------------------------------------------------
 
static func player_actions() -> Array[BattleAction]:
	var list: Array[BattleAction] = []
 
	# --- Menu principal (is_ability = false) ---
	var atk := AttackAction.new()
	atk.id = &"attack"
	atk.display_name = "Ataque"
	atk.target = BattleAction.Target.ENEMY
	atk.anim = &"attack"
	list.append(atk)
 
	var def := DefendAction.new()
	def.id = &"defend"
	def.display_name = "Defesa"
	def.target = BattleAction.Target.SELF
	list.append(def)
 
	# --- Submenu "Habilidades" (is_ability = true) ---
	var fireball := MagicAction.new()
	fireball.id = &"fireball"
	fireball.display_name = "Bola de Fogo"
	fireball.target = BattleAction.Target.ENEMY
	fireball.mp_cost = 10
	fireball.multiplier = 1.8
	fireball.is_ability = true
	fireball.anim = &"cast"
	fireball.fx = BattleAction.Fx.FLASH
	fireball.fx_color = Color(1.0, 0.25, 0.1)   # vermelho-alaranjado
	list.append(fireball)
 
	var thunder := MagicAction.new()
	thunder.id = &"thunder"
	thunder.display_name = "Trovão"
	thunder.target = BattleAction.Target.ENEMY
	thunder.mp_cost = 12
	thunder.multiplier = 2.0
	thunder.is_ability = true
	thunder.anim = &"cast"
	thunder.fx = BattleAction.Fx.FLASH
	thunder.fx_color = Color(1.0, 0.95, 0.4)    # amarelo
	list.append(thunder)
 
	var heal := HealAction.new()
	heal.id = &"heal"
	heal.display_name = "Cura"
	heal.target = BattleAction.Target.ALLY   # 1v1: o picked vira o próprio player
	heal.mp_cost = 10
	heal.base_amount = 10
	heal.magic_scale = 1.5
	heal.is_ability = true
	heal.fx = BattleAction.Fx.SWEEP
	heal.fx_color = Color(0.3, 1.0, 0.45)       # verde
	list.append(heal)
 
	return list
 
# Conjunto básico do Lobo do BattleCena.
static func enemy_wolf() -> Array[BattleAction]:
	var list: Array[BattleAction] = []
	var bite := AttackAction.new()
	bite.id = &"attack"
	bite.display_name = "Mordida"
	bite.target = BattleAction.Target.ENEMY
	list.append(bite)
	return list
 
# Exemplo de chefe — mostra como dar acesso a especiais/ultimate à IA.
static func enemy_boss() -> Array[BattleAction]:
	var list: Array[BattleAction] = []
 
	var atk := AttackAction.new()
	atk.id = &"attack"
	atk.display_name = "Golpe"
	atk.target = BattleAction.Target.ENEMY
	list.append(atk)
 
	var special := SpecialAttackAction.new()
	special.id = &"special_attack"
	special.display_name = "Investida Brutal"
	special.target = BattleAction.Target.ENEMY
	special.fx = BattleAction.Fx.FLASH
	special.fx_color = Color(1.0, 0.4, 0.0)
	list.append(special)
 
	var ult := UltimateAction.new()
	ult.id = &"ultimate"
	ult.display_name = "Fúria"
	ult.target = BattleAction.Target.ALL_ENEMIES
	ult.mp_cost = 30
	ult.multiplier = 2.5
	ult.fx = BattleAction.Fx.FLASH
	ult.fx_color = Color(0.8, 0.0, 0.2)
	list.append(ult)
 
	return list
 
