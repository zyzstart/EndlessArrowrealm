extends CharacterBody3D
class_name Enemy

signal died(enemy: Enemy, experience_value: int, gold_value: int, wood_value: int)
signal breached_home(enemy: Enemy)
signal minion_summoned(minion: Enemy)

@export var enemy_data: EnemyData = preload("res://resources/enemies/training_wisp.tres")

var target: Node3D
var health := 1.0
var is_dead := false
var is_boss := false
var speed_multiplier := 1.0
var ability_cooldown := 0.0
var temporary_speed_timer := 0.0
var slow_timer := 0.0
var slow_multiplier := 1.0
var poison_damage_per_second := 0.0
var poison_timer := 0.0
var path_points: Array[Vector3] = []
var path_index := 0
var path_reach_distance := 0.35

func _ready() -> void:
	health = enemy_data.max_health
	_update_visual()
	$DamageArea.body_entered.connect(_on_damage_area_body_entered)

func configure(data: EnemyData, boss_flag := false) -> void:
	enemy_data = data
	is_boss = boss_flag
	health = enemy_data.max_health
	is_dead = false
	poison_damage_per_second = 0.0
	poison_timer = 0.0
	_update_visual()

func _physics_process(_delta: float) -> void:
	_update_poison(_delta)
	if is_dead:
		return
	if target == null:
		return

	_update_temporary_speed(_delta)
	_update_slow(_delta)
	_update_ability(_delta)
	var target_position := _next_move_target()
	var direction := global_position.direction_to(target_position)
	velocity = direction * enemy_data.move_speed * speed_multiplier * slow_multiplier
	move_and_slide()

func set_lane_path(points: Array[Vector3]) -> void:
	path_points = points.duplicate()
	path_index = 0

func _next_move_target() -> Vector3:
	if path_index < path_points.size():
		var waypoint := Vector3(path_points[path_index].x, global_position.y, path_points[path_index].z)
		if global_position.distance_to(waypoint) <= path_reach_distance:
			path_index += 1
			return _next_move_target()
		return waypoint
	return Vector3(target.global_position.x, global_position.y, target.global_position.z)

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0.0:
		is_dead = true
		died.emit(self, enemy_data.experience_value, enemy_data.gold_value, enemy_data.wood_value)
		queue_free()

func _on_damage_area_body_entered(body: Node) -> void:
	if body is Player:
		body.take_damage(enemy_data.contact_damage, self)
	elif body is Home:
		body.take_damage(enemy_data.home_damage)
		breached_home.emit(self)
		queue_free()
	elif body is RepairWorker:
		body.take_damage(enemy_data.contact_damage)

func apply_temporary_speed(multiplier: float, duration: float) -> void:
	speed_multiplier = max(speed_multiplier, multiplier)
	temporary_speed_timer = max(temporary_speed_timer, duration)

func apply_slow(multiplier: float, duration: float) -> void:
	slow_multiplier = min(slow_multiplier, multiplier)
	slow_timer = max(slow_timer, duration)

func apply_poison(damage_per_second: float, duration: float) -> void:
	poison_damage_per_second = max(poison_damage_per_second, damage_per_second)
	poison_timer = max(poison_timer, duration)

func _update_poison(delta: float) -> void:
	if poison_timer <= 0.0 or poison_damage_per_second <= 0.0:
		return

	poison_timer -= delta
	take_damage(poison_damage_per_second * delta)
	if poison_timer <= 0.0:
		poison_damage_per_second = 0.0

func _update_temporary_speed(delta: float) -> void:
	if temporary_speed_timer <= 0.0:
		speed_multiplier = _base_speed_multiplier()
		return

	temporary_speed_timer -= delta
	if temporary_speed_timer <= 0.0:
		speed_multiplier = _base_speed_multiplier()

func _base_speed_multiplier() -> float:
	if enemy_data.ability == "rush":
		var missing_health_ratio := 1.0 - (health / enemy_data.max_health)
		return 1.0 + missing_health_ratio * enemy_data.ability_value
	return 1.0

func _update_slow(delta: float) -> void:
	if slow_timer <= 0.0:
		slow_multiplier = 1.0
		return

	slow_timer -= delta
	if slow_timer <= 0.0:
		slow_multiplier = 1.0

func _update_ability(delta: float) -> void:
	if enemy_data.ability == "none" or enemy_data.ability == "rush":
		speed_multiplier = max(speed_multiplier, _base_speed_multiplier())
		return

	ability_cooldown -= delta
	if ability_cooldown > 0.0:
		return
	ability_cooldown = enemy_data.ability_interval

	match enemy_data.ability:
		"rally":
			_rally_nearby_enemies()
		"siege_aura":
			_damage_home_if_nearby()
		"summon_minion":
			_summon_minions()
		"arcane_pulse":
			_arcane_pulse()

func _rally_nearby_enemies() -> void:
	var parent := get_parent()
	if parent == null:
		return

	for child in parent.get_children():
		if child is Enemy and child != self:
			if global_position.distance_to(child.global_position) <= enemy_data.ability_radius:
				child.apply_temporary_speed(enemy_data.ability_value, enemy_data.ability_interval)

func _damage_home_if_nearby() -> void:
	if target is Home and global_position.distance_to(target.global_position) <= enemy_data.ability_radius:
		target.take_damage(enemy_data.ability_value)

func _summon_minions() -> void:
	if enemy_data.summon_data == null or enemy_data.summon_count <= 0:
		return
	var parent := get_parent()
	if parent == null:
		return

	for index in range(enemy_data.summon_count):
		var minion := duplicate() as Enemy
		parent.add_child(minion)
		minion.configure(enemy_data.summon_data, false)
		minion.target = target
		minion.set_meta("counts_for_wave", false)
		minion.global_position = global_position + Vector3((index - enemy_data.summon_count / 2.0) * 1.4, 0.0, 1.4)
		minion_summoned.emit(minion)

func _arcane_pulse() -> void:
	var parent := get_parent()
	if parent == null:
		return

	for child in parent.get_tree().get_nodes_in_group("players"):
		if child is Player and global_position.distance_to(child.global_position) <= enemy_data.ability_radius:
			child.take_damage(enemy_data.ability_value, self, "magic")

func _update_visual() -> void:
	if has_node("BasicVisual"):
		$BasicVisual.visible = not is_boss
	if has_node("BossVisual"):
		$BossVisual.visible = is_boss
