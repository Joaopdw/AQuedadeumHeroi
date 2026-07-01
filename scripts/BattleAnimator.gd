class_name BattleAnimator
extends Node
 
# =======================================================
# BattleAnimator
# Anima os sprites de batalha. As animações são awaitable, então
# encaixam direto no handshake do BattleManager:
#   action_started -> await play_ability(...) -> notify_animation_done()
#
# >>> SE VOCÊ JÁ CUSTOMIZOU O SEU BattleAnimator <<<
# Copie só a seção "FX data-driven" (flash / sweep / play_ability) e a
# atribuição de material em _attach_material().
# =======================================================
 
const FX_SHADER_PATH := "res://shaders/battle_fx.gdshader"
 
# Nomes das animações no SpriteFrames de cada sprite.
# Ajuste aqui se renomear no editor.
@export var player_idle_anim:   StringName = &"default"
@export var player_attack_anim: StringName = &"Ataque"
@export var enemy_idle_anim:    StringName = &"LoboIdle"
@export var enemy_attack_anim:  StringName = &"AtaqueLobo"
 
var player_sprite: CanvasItem
var enemy_sprite:  CanvasItem
 
var _player_home: Vector2
var _enemy_home:  Vector2
var _fx_shader:   Shader
 
func setup(p: CanvasItem, e: CanvasItem) -> void:
	player_sprite = p
	enemy_sprite  = e
	_player_home  = p.position
	_enemy_home   = e.position
 
	# Carrega o shader em runtime (load, não preload) para não quebrar o
	# script caso o arquivo ainda não exista — os FX só viram no-op.
	_fx_shader = load(FX_SHADER_PATH)
	_attach_material(player_sprite)
	_attach_material(enemy_sprite)
 
	# IMPORTANTE: começa os dois no frame idle. Sem isto, eles ficam presos
	# no frame de ataque que vem setado na cena.
	_play_anim(player_sprite, player_idle_anim)
	_play_anim(enemy_sprite, enemy_idle_anim)
 
# Cada sprite ganha o SEU próprio material — assim um flash não vaza pro outro.
func _attach_material(sprite: CanvasItem) -> void:
	if _fx_shader == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = _fx_shader
	sprite.material = mat
 
# Troca o frame/animação com segurança (só se o nome existir)
func _play_anim(sprite: CanvasItem, anim_name: StringName) -> void:
	if anim_name == &"":
		return
	if sprite is AnimatedSprite2D:
		var s := sprite as AnimatedSprite2D
		if s.sprite_frames != null and s.sprite_frames.has_animation(anim_name):
			s.play(anim_name)
 
# -------------------------------------------------------
# FX data-driven (o que liga na BattleAction)
# -------------------------------------------------------
 
func play_ability(action: BattleAction, is_player: bool) -> void:
	var sprite: CanvasItem = player_sprite if is_player else enemy_sprite
	match action.fx:
		BattleAction.Fx.FLASH:
			await flash(sprite, action.fx_color)
		BattleAction.Fx.SWEEP:
			await sweep(sprite, action.fx_color)
		_:
			# Sem FX definido: usa a animação de ataque padrão
			if is_player:
				await play_player_attack()
			else:
				await play_enemy_attack()
 
# Pisca o sprite com uma cor sólida e volta
func flash(sprite: CanvasItem, color: Color, duration: float = 0.35) -> void:
	var mat := sprite.material as ShaderMaterial
	if mat == null:
		await get_tree().create_timer(duration).timeout
		return
	mat.set_shader_parameter("flash_color", color)
	mat.set_shader_parameter("flash_strength", 0.0)
	var t := create_tween()
	t.tween_property(mat, "shader_parameter/flash_strength", 1.0, duration * 0.35)
	t.tween_property(mat, "shader_parameter/flash_strength", 0.0, duration * 0.65)
	await t.finished
 
# Passa uma faixa de cor de baixo p/ cima (cura, buff)
func sweep(sprite: CanvasItem, color: Color, duration: float = 0.6) -> void:
	var mat := sprite.material as ShaderMaterial
	if mat == null:
		await get_tree().create_timer(duration).timeout
		return
	mat.set_shader_parameter("sweep_color", color)
	mat.set_shader_parameter("sweep_progress", 0.0)
	mat.set_shader_parameter("sweep_active", true)
	var t := create_tween()
	t.tween_property(mat, "shader_parameter/sweep_progress", 1.0, duration).from(0.0)
	await t.finished
	mat.set_shader_parameter("sweep_active", false)
 
# -------------------------------------------------------
# Animações básicas
# -------------------------------------------------------
 
func play_player_attack() -> void:
	await _lunge(player_sprite, _player_home, Vector2(120, 0), player_attack_anim, player_idle_anim)
 
func play_enemy_attack() -> void:
	await _lunge(enemy_sprite, _enemy_home, Vector2(-120, 0), enemy_attack_anim, enemy_idle_anim)
 
func play_player_hurt() -> void:
	await _hurt(player_sprite, _player_home)
 
func play_enemy_hurt() -> void:
	await _hurt(enemy_sprite, _enemy_home)
 
func play_player_death() -> void:
	await _death(player_sprite)
 
func play_enemy_death() -> void:
	await _death(enemy_sprite)
 
# Troca pro frame de ataque, avança em direção ao alvo, volta e retorna ao idle
func _lunge(sprite: CanvasItem, home: Vector2, offset: Vector2, attack_anim: StringName, idle_anim: StringName, dur: float = 0.18) -> void:
	_play_anim(sprite, attack_anim)
	var t := create_tween()
	t.tween_property(sprite, "position", home + offset, dur)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "position", home, dur)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	_play_anim(sprite, idle_anim)   # volta pro idle ao terminar
 
# Flash branco + tremidinha (mantém o frame atual)
func _hurt(sprite: CanvasItem, home: Vector2) -> void:
	var mat := sprite.material as ShaderMaterial
	var t := create_tween()
	if mat != null:
		mat.set_shader_parameter("flash_color", Color(1, 1, 1))
		mat.set_shader_parameter("flash_strength", 0.7)
		t.tween_property(mat, "shader_parameter/flash_strength", 0.0, 0.25)
	t.parallel().tween_property(sprite, "position", home + Vector2(10, 0), 0.06)
	t.tween_property(sprite, "position", home, 0.08)
	await t.finished
 
# Some por fade
func _death(sprite: CanvasItem) -> void:
	var t := create_tween()
	t.tween_property(sprite, "modulate:a", 0.0, 0.5)
	await t.finished
 
