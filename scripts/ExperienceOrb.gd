extends Area3D
class_name ExperienceOrb

@export var value := 1
@export var magnet_speed := 9.0
@export var magnet_distance := 4.0

var target: Player

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if target == null:
		return

	var target_position := Vector3(target.global_position.x, global_position.y, target.global_position.z)
	var distance := global_position.distance_to(target_position)
	if distance <= magnet_distance:
		global_position = global_position.move_toward(target_position, magnet_speed * delta)

func _on_body_entered(body: Node) -> void:
	if body is Player:
		body.gain_experience(value)
		queue_free()
