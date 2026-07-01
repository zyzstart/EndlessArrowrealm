extends Resource
class_name EquipmentData

@export var slot := ""
@export var label := ""
@export_enum("damage", "armor", "max_health", "move_speed", "crit_chance", "pet_damage") var stat := "damage"
@export var value := 1.0
@export var max_rank := 3
