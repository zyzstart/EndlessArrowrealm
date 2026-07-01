extends Resource
class_name TalentData

@export_enum("attack", "health", "gold_income", "armor", "attack_speed", "pet_damage") var key := "attack"
@export var label := ""
@export var value := 1.0
@export var max_rank := 5
@export var base_cost := 1
@export var cost_step := 1
