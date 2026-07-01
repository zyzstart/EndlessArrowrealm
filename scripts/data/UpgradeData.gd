extends Resource
class_name UpgradeData

@export var id := ""
@export var title := ""
@export_multiline var description := ""
@export_enum("basic", "crit", "poison", "summon", "counter", "defense", "mobility") var school := "basic"
@export_enum("damage", "fire_rate", "move_speed", "max_health", "projectile_speed", "multishot", "crit_chance", "crit_damage", "on_hit_damage", "poison_damage", "summon_chance", "counter_damage") var stat := "damage"
@export var value := 1.0
@export var min_level := 1
