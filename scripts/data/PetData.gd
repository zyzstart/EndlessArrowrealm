extends Resource
class_name PetData

@export var id := ""
@export var display_name := ""
@export var follow_distance := 1.8
@export var follow_speed := 5.5
@export var attack_range := 13.0
@export var attack_damage := 5.0
@export var attack_cooldown := 1.25
@export var projectile_speed := 14.0
@export_enum("shot", "heavy_slow", "split_shot") var attack_style := "shot"
@export var effect_value := 0.0
@export var damage_per_level := 2.0
@export var cooldown_multiplier_per_level := 0.94
@export var evolve_level := 3
@export var evolved_range_bonus := 4.0
@export var evolved_projectile_speed_bonus := 4.0
