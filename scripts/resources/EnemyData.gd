class_name EnemyData
extends Resource
 
@export var enemy_name: String = "Inimigo"
 
@export_group("Atributos")
@export var max_hp: int = 40
@export var max_mp: int = 0
@export var attack: int = 8
@export var defense: int = 3
@export var magic: int = 0
@export var speed: int = 6
@export var level: int = 1
 
@export_group("Comportamento")
@export var ai_type: EnemyAI.AIType = EnemyAI.AIType.AGGRESSIVE
# Arraste .tres de BattleAction (AttackAction, MagicAction...) aqui.
# Se ficar vazio, o EnemyUnit dá um ataque básico de fallback.
@export var actions: Array[BattleAction] = []
 
@export_group("Recompensas")
@export var xp_reward: int = 20
@export var gold_reward: int = 10
# Arraste .tres de LootEntry aqui (cada um aponta para um ItemData + chance).
@export var loot_table: Array[LootEntry] = []
 
@export_group("Visual (opcional)")
@export var sprite_frames: SpriteFrames
@export var idle_anim: StringName = &"idle"
@export var attack_anim: StringName = &"attack"
# Escala do sprite na batalha. 1,1 = tamanho original; 0.5,0.5 = metade.
# Só é aplicada se for diferente de (1,1), então não mexe em quem não setar.
@export var sprite_scale: Vector2 = Vector2.ONE
 
