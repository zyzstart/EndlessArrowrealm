extends Node3D
class_name Pet

@export var pet_data: PetData = preload("res://resources/pets/sprout_wisp.tres")
@export var projectile_scene: PackedScene = preload("res://scenes/projectiles/Arrow.tscn")
@export var owner_path: NodePath
@export var enemy_container_path: NodePath

@onready var attack_timer: Timer = $AttackTimer

var owner: Player
var enemy_container: Node3D
var level := 1
var evolved := false
var attack_damage := 0.0
var attack_range := 0.0
var projectile_speed := 0.0
var external_damage_bonus := 0.0

func _ready() -> void:
	owner = get_node_or_null(owner_path) as Player
	enemy_container = get_node_or_null(enemy_container_path) as Node3D
	_apply_pet_data(true)
	attack_timer.timeout.connect(_attack_nearest_enemy)
	attack_timer.start()

func switch_pet(data: PetData) -> String:
	pet_data = data
	_apply_pet_data(true)
	return "Switched to %s" % pet_data.display_name

func _apply_pet_data(reset_growth := false) -> void:
	if reset_growth:
		level = 1
		evolved = false
	attack_damage = pet_data.attack_damage + external_damage_bonus
	attack_range = pet_data.attack_range
	projectile_speed = pet_data.projectile_speed
	_refresh_attack_timer()

func _physics_process(delta: float) -> void:
	if owner == null:
		return

	var desired_position := owner.global_position + Vector3(-pet_data.follow_distance, 0.4, pet_data.follow_distance)
	global_position = global_position.move_toward(desired_position, pet_data.follow_speed * delta)

func _attack_nearest_enemy() -> void:
	var target := _find_nearest_enemy()
	if target == null or projectile_scene == null:
		return
	var aim_position := Vector3(target.global_position.x, global_position.y, target.global_position.z)
	if global_position.distance_to(aim_position) < 0.1:
		return

	look_at(aim_position, Vector3.UP)
	match pet_data.attack_style:
		"heavy_slow":
			_spawn_projectile(global_transform, 1.0, pet_data.effect_value, 1.4)
		"split_shot":
			_spawn_projectile(global_transform, 0.75)
			_spawn_projectile(global_transform.rotated_local(Vector3.UP, deg_to_rad(10.0)), 0.55)
			_spawn_projectile(global_transform.rotated_local(Vector3.UP, deg_to_rad(-10.0)), 0.55)
		_:
			_spawn_projectile(global_transform, 1.0)

func _spawn_projectile(spawn_transform: Transform3D, damage_scale := 1.0, slow_multiplier := 1.0, slow_duration := 0.0) -> void:
	var projectile: Arrow = projectile_scene.instantiate()
	projectile.damage = attack_damage * damage_scale
	projectile.speed = projectile_speed
	projectile.lifetime = 1.2
	projectile.slow_multiplier = slow_multiplier
	projectile.slow_duration = slow_duration
	get_tree().current_scene.add_child(projectile)
	projectile.global_transform = spawn_transform

func upgrade() -> String:
	level += 1
	attack_damage += pet_data.damage_per_level
	if not evolved and level >= pet_data.evolve_level:
		evolved = true
		attack_range += pet_data.evolved_range_bonus
		projectile_speed += pet_data.evolved_projectile_speed_bonus
		_refresh_attack_timer()
		return "%s evolved" % pet_data.display_name

	_refresh_attack_timer()
	return "%s level %s" % [pet_data.display_name, level]

func add_damage_bonus(amount: float) -> void:
	external_damage_bonus += amount
	attack_damage += amount

func _find_nearest_enemy() -> Enemy:
	if enemy_container == null:
		return null

	var nearest: Enemy
	var nearest_distance := attack_range
	for child in enemy_container.get_children():
		if child is Enemy:
			var distance := global_position.distance_to(child.global_position)
			if distance <= nearest_distance:
				nearest = child
				nearest_distance = distance
	return nearest

func _refresh_attack_timer() -> void:
	var multiplier := pow(pet_data.cooldown_multiplier_per_level, level - 1)
	attack_timer.wait_time = max(pet_data.attack_cooldown * multiplier, 0.35)
