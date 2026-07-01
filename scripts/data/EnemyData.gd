extends Resource
class_name EnemyData

@export var display_name := "Training Wisp"
@export var max_health := 24.0
@export var move_speed := 3.2
@export var contact_damage := 8.0
@export var home_damage := 6.0
@export var experience_value := 5
@export var gold_value := 2
@export var wood_value := 1
@export_enum("none", "rush", "rally", "siege_aura", "summon_minion", "arcane_pulse") var ability := "none"
@export var ability_radius := 5.0
@export var ability_interval := 2.5
@export var ability_value := 1.0
@export var summon_data: EnemyData
@export var summon_count := 0
