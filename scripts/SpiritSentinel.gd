extends Node3D
class_name SpiritSentinel

@export var summon_data: SummonData = preload("res://resources/summons/spirit_sentinel.tres")
@export var arrow_scene: PackedScene = preload("res://scenes/projectiles/Arrow.tscn")
@export var enemy_container_path: NodePath
@export var attack_damage := 6.0
@export var attack_range := 12.0
@export var projectile_speed := 15.0
@export var projectile_lifetime := 1.0
@export var lifetime := 6.0

@onready var attack_timer: Timer = $AttackTimer
@onready var lifetime_timer: Timer = $LifetimeTimer

var enemy_container: Node3D

func _ready() -> void:
	enemy_container = get_node_or_null(enemy_container_path) as Node3D
	_apply_summon_data()
	attack_timer.timeout.connect(_attack_nearest_enemy)
	lifetime_timer.timeout.connect(queue_free)
	attack_timer.start()
	lifetime_timer.wait_time = lifetime
	lifetime_timer.start()

func _apply_summon_data() -> void:
	if summon_data == null:
		return
	attack_damage = summon_data.attack_damage
	attack_range = summon_data.attack_range
	projectile_speed = summon_data.projectile_speed
	projectile_lifetime = summon_data.projectile_lifetime
	lifetime = summon_data.lifetime
	attack_timer.wait_time = summon_data.attack_cooldown

func _attack_nearest_enemy() -> void:
	var target := _find_nearest_enemy()
	if target == null or arrow_scene == null:
		return

	var aim_position := Vector3(target.global_position.x, global_position.y, target.global_position.z)
	if global_position.distance_to(aim_position) < 0.1:
		return

	look_at(aim_position, Vector3.UP)
	var arrow: Arrow = arrow_scene.instantiate()
	arrow.damage = attack_damage
	arrow.speed = projectile_speed
	arrow.lifetime = projectile_lifetime
	get_tree().current_scene.add_child(arrow)
	arrow.global_transform = global_transform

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
