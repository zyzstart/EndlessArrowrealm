extends StaticBody3D
class_name Home

signal health_changed(current: float, maximum: float)
signal destroyed
signal shield_changed(current: float)

@export var data: HomeData = preload("res://resources/home/base_home.tres")
@export var max_health := 180.0

var health := max_health
var shield := 0.0
var is_destroyed := false

func _ready() -> void:
	_apply_data()
	health = max_health
	health_changed.emit(health, max_health)

func _apply_data() -> void:
	if data == null:
		return
	max_health = data.max_health

func take_damage(amount: float) -> void:
	if is_destroyed:
		return

	var remaining_damage := amount
	if shield > 0.0:
		var absorbed := min(shield, remaining_damage)
		shield -= absorbed
		remaining_damage -= absorbed
		shield_changed.emit(shield)
	if remaining_damage <= 0.0:
		return

	health = max(health - remaining_damage, 0.0)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_destroyed = true
		destroyed.emit()

func repair(amount: float) -> void:
	if is_destroyed:
		return

	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)

func upgrade_max_health(amount: float) -> void:
	if is_destroyed:
		return

	max_health += amount
	health += amount
	health_changed.emit(health, max_health)

func add_shield(amount: float, cap: float) -> void:
	if is_destroyed:
		return

	shield = min(shield + amount, cap)
	shield_changed.emit(shield)
