extends Area3D
class_name Arrow

@export var damage := 10.0
@export var speed := 18.0
@export var lifetime := 1.2
@export var crit_chance := 0.0
@export var crit_multiplier := 1.8
@export var on_hit_damage := 0.0
@export var poison_damage_per_second := 0.0
@export var poison_duration := 0.0
@export var slow_multiplier := 1.0
@export var slow_duration := 0.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	global_position += -global_transform.basis.z * speed * delta

func _on_body_entered(body: Node) -> void:
	if body is Enemy:
		var final_damage := damage + on_hit_damage
		if rng.randf() < crit_chance:
			final_damage *= crit_multiplier
		body.take_damage(final_damage)
		if poison_damage_per_second > 0.0 and poison_duration > 0.0:
			body.apply_poison(poison_damage_per_second, poison_duration)
		if slow_duration > 0.0:
			body.apply_slow(slow_multiplier, slow_duration)
		queue_free()
