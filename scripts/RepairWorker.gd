extends StaticBody3D
class_name RepairWorker

signal finished(worker: RepairWorker)
signal killed(worker: RepairWorker)

@export var home_path: NodePath
@export var data: RepairWorkerData = preload("res://resources/repair_workers/basic_repair_worker.tres")
@export var repair_amount := 8.0
@export var repair_interval := 1.0
@export var lifetime := 10.0
@export var max_health := 1.0

@onready var repair_timer: Timer = $RepairTimer
@onready var lifetime_timer: Timer = $LifetimeTimer

var home: Home
var health := max_health
var was_killed := false

func _ready() -> void:
	if home == null:
		home = get_node_or_null(home_path) as Home
	_apply_data()
	health = max_health
	repair_timer.wait_time = repair_interval
	lifetime_timer.wait_time = lifetime
	repair_timer.timeout.connect(_repair_home)
	lifetime_timer.timeout.connect(_finish)
	repair_timer.start()
	lifetime_timer.start()

func _apply_data() -> void:
	if data == null:
		return
	repair_amount = data.repair_amount
	repair_interval = data.repair_interval
	lifetime = data.lifetime
	max_health = data.max_health

func take_damage(amount: float) -> void:
	if was_killed:
		return

	health -= amount
	if health <= 0.0:
		was_killed = true
		killed.emit(self)
		queue_free()

func _repair_home() -> void:
	if home == null:
		return
	home.repair(repair_amount)

func _finish() -> void:
	if was_killed:
		return
	finished.emit(self)
	queue_free()
