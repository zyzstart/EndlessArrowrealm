extends Resource
class_name WaveData

@export var id := ""
@export var display_name := ""
@export var start_time := 0
@export var enemy_count := 8
@export var spawn_interval := 0.8
@export var enemy_data: EnemyData
@export var enemy_pool: Array[EnemyData] = []
@export var is_boss_wave := false
@export var gold_clear_bonus := 0
@export var wood_clear_bonus := 0
