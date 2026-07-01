extends CharacterBody3D
class_name Player

signal health_changed(current: float, maximum: float)
signal experience_changed(current: int, needed: int, level: int)
signal level_up_ready
signal died
signal passive_income_tick(gold_amount: int)

@export var player_data: PlayerData = preload("res://resources/players/base_archer.tres")
@export var weapon_data: WeaponData = preload("res://resources/weapons/basic_bow.tres")
@export var spirit_sentinel_data: SummonData = preload("res://resources/summons/spirit_sentinel.tres")
@export var arrow_scene: PackedScene = preload("res://scenes/projectiles/Arrow.tscn")
@export var summon_scene: PackedScene = preload("res://scenes/summons/SpiritSentinel.tscn")
@export var move_speed := 6.2
@export var max_health := 100.0

@onready var weapon_pivot: Marker3D = $WeaponPivot
@onready var body_mesh: Node3D = $Visual
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var shoot_timer: Timer = $ShootTimer
@onready var regen_timer: Timer = $RegenTimer
@onready var income_timer: Timer = $IncomeTimer

var health := max_health
var level := 1
var experience := 0
var experience_needed := 10
var damage_bonus := 0.0
var projectile_speed_bonus := 0.0
var multishot_count := 0
var crit_chance := 0.0
var crit_multiplier := 1.8
var on_hit_damage := 0.0
var poison_damage_per_second := 0.0
var poison_duration := 0.0
var summon_chance := 0.0
var counter_damage := 0.0
var armor := 0.0
var magic_resist := 0.0
var health_regen := 0.0
var gold_per_second := 0
var is_dead := false
var rng := RandomNumberGenerator.new()
var default_collision_layer := 1
var default_collision_mask := 2
var experience_growth_multiplier := 1.35
var experience_growth_flat := 5

func _ready() -> void:
	rng.randomize()
	_apply_player_data()
	default_collision_layer = collision_layer
	default_collision_mask = collision_mask
	health = max_health
	shoot_timer.wait_time = weapon_data.cooldown
	shoot_timer.timeout.connect(_shoot)
	shoot_timer.start()
	regen_timer.timeout.connect(_regenerate_health)
	regen_timer.start()
	income_timer.timeout.connect(_emit_passive_income)
	income_timer.start()
	_emit_stats()

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := Vector3(input_direction.x, 0.0, input_direction.y).normalized()
	velocity = direction * move_speed
	move_and_slide()
	_aim_at_ground_cursor()

func take_damage(amount: float, attacker: Enemy = null, damage_type := "physical") -> void:
	if is_dead:
		return

	var mitigation := armor
	if damage_type == "magic":
		mitigation = magic_resist
	var final_amount := max(amount - mitigation, 1.0)
	health = max(health - final_amount, 0.0)
	health_changed.emit(health, max_health)
	if attacker != null and counter_damage > 0.0:
		attacker.take_damage(counter_damage)
	if health <= 0.0:
		is_dead = true
		shoot_timer.stop()
		collision_layer = 0
		collision_mask = 0
		collision_shape.disabled = true
		body_mesh.visible = false
		weapon_pivot.visible = false
		died.emit()

func respawn(spawn_position: Vector3, health_ratio := 0.6) -> void:
	is_dead = false
	global_position = spawn_position
	health = max(max_health * health_ratio, 1.0)
	collision_layer = default_collision_layer
	collision_mask = default_collision_mask
	collision_shape.disabled = false
	body_mesh.visible = true
	weapon_pivot.visible = true
	shoot_timer.start()
	health_changed.emit(health, max_health)

func gain_experience(amount: int) -> void:
	experience += amount
	while experience >= experience_needed:
		experience -= experience_needed
		level += 1
		experience_needed = int(round(experience_needed * experience_growth_multiplier + experience_growth_flat))
		experience_changed.emit(experience, experience_needed, level)
		level_up_ready.emit()
		return
	experience_changed.emit(experience, experience_needed, level)

func _apply_player_data() -> void:
	if player_data == null:
		return
	move_speed = player_data.move_speed
	max_health = player_data.max_health
	level = player_data.starting_level
	experience = player_data.starting_experience
	experience_needed = player_data.starting_experience_needed
	experience_growth_multiplier = player_data.experience_growth_multiplier
	experience_growth_flat = player_data.experience_growth_flat
	crit_multiplier = player_data.base_crit_multiplier

func apply_upgrade(upgrade: UpgradeData) -> void:
	match upgrade.stat:
		"damage":
			damage_bonus += upgrade.value
		"fire_rate":
			shoot_timer.wait_time = max(shoot_timer.wait_time * upgrade.value, 0.12)
		"move_speed":
			move_speed += upgrade.value
		"max_health":
			max_health += upgrade.value
			health = min(health + upgrade.value, max_health)
			health_changed.emit(health, max_health)
		"projectile_speed":
			projectile_speed_bonus += upgrade.value
		"multishot":
			multishot_count += int(upgrade.value)
		"crit_chance":
			crit_chance = min(crit_chance + upgrade.value, 0.85)
		"crit_damage":
			crit_multiplier += upgrade.value
		"on_hit_damage":
			on_hit_damage += upgrade.value
		"poison_damage":
			poison_damage_per_second += upgrade.value
			poison_duration = max(poison_duration, 3.0)
		"summon_chance":
			summon_chance = min(summon_chance + upgrade.value, 0.75)
		"counter_damage":
			counter_damage += upgrade.value

func buy_stat(stat: String, value: float) -> void:
	match stat:
		"crit_chance":
			crit_chance = min(crit_chance + value, 0.85)
		"crit_damage":
			crit_multiplier += value
		"gold_income":
			gold_per_second += int(value)
		"armor":
			armor += value
		"magic_resist":
			magic_resist += value
		"fire_rate":
			shoot_timer.wait_time = max(shoot_timer.wait_time * value, 0.12)
		"move_speed":
			move_speed += value
		"projectile_speed":
			projectile_speed_bonus += value
		"max_health":
			max_health += value
			health = min(health + value, max_health)
			health_changed.emit(health, max_health)
		"health_regen":
			health_regen += value

func _shoot() -> void:
	if arrow_scene == null or weapon_data == null:
		return

	_spawn_arrow(weapon_pivot.global_transform)
	for index in range(multishot_count):
		var side_angle := deg_to_rad(8.0 * (index + 1))
		_spawn_arrow(weapon_pivot.global_transform.rotated_local(Vector3.UP, side_angle))
		_spawn_arrow(weapon_pivot.global_transform.rotated_local(Vector3.UP, -side_angle))
	if rng.randf() < summon_chance:
		_summon_spirit()

func _spawn_arrow(spawn_transform: Transform3D, damage_scale := 1.0) -> void:
	var arrow := arrow_scene.instantiate()
	arrow.damage = (weapon_data.damage + damage_bonus) * damage_scale
	arrow.speed = weapon_data.projectile_speed + projectile_speed_bonus
	arrow.lifetime = weapon_data.projectile_lifetime
	arrow.crit_chance = crit_chance
	arrow.crit_multiplier = crit_multiplier
	arrow.on_hit_damage = on_hit_damage
	arrow.poison_damage_per_second = poison_damage_per_second
	arrow.poison_duration = poison_duration
	get_tree().current_scene.add_child(arrow)
	arrow.global_transform = spawn_transform

func _summon_spirit() -> void:
	if summon_scene == null:
		return
	var spirit: SpiritSentinel = summon_scene.instantiate()
	spirit.enemy_container_path = NodePath("../Enemies")
	spirit.summon_data = spirit_sentinel_data
	get_tree().current_scene.add_child(spirit)
	spirit.attack_damage = max((weapon_data.damage + damage_bonus) * _spirit_damage_multiplier(), 1.0)
	var side_offset := Vector3(rng.randf_range(-1.5, 1.5), 0.0, rng.randf_range(-1.5, 1.5))
	spirit.global_position = global_position + side_offset

func _spirit_damage_multiplier() -> float:
	if spirit_sentinel_data == null:
		return 0.55
	return spirit_sentinel_data.owner_damage_multiplier

func _aim_at_ground_cursor() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return

	var mouse_position := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_direction := camera.project_ray_normal(mouse_position)
	var ground_plane := Plane(Vector3.UP, global_position.y)
	var hit_position = ground_plane.intersects_ray(ray_origin, ray_direction)
	if hit_position == null:
		return

	weapon_pivot.look_at(hit_position, Vector3.UP)
	look_at(Vector3(hit_position.x, global_position.y, hit_position.z), Vector3.UP)

func _emit_stats() -> void:
	health_changed.emit(health, max_health)
	experience_changed.emit(experience, experience_needed, level)

func _regenerate_health() -> void:
	if is_dead or health_regen <= 0.0:
		return
	health = min(health + health_regen, max_health)
	health_changed.emit(health, max_health)

func _emit_passive_income() -> void:
	if is_dead or gold_per_second <= 0:
		return
	passive_income_tick.emit(gold_per_second)
