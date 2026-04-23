# EnemyData.gd
class_name EnemyData
extends Resource

@export var enemy_name: String = "Slime"
@export var max_hp: int = 40
@export var max_mp: int = 0
@export var attack: int = 8
@export var defense: int = 3
@export var magic: int = 0
@export var speed: int = 6
@export var level: int = 1

@export var xp_reward: int = 20
@export var gold_reward: int = 10
@export var loot_table: Array[Dictionary] = []
# ex: [{"item": "Potion", "chance": 0.3}]

@export var ai_type: String = "aggressive"
# "aggressive" | "defensive" | "support" | "random" | "boss"

@export var skills: Array[String] = []
# nomes das habilidades que o inimigo pode usar
