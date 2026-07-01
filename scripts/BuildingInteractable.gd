extends Area3D
class_name BuildingInteractable

signal player_entered(building: BuildingInteractable)
signal player_exited(building: BuildingInteractable)

@export var data: BuildingData
@export_enum("skill_roll", "elite_summon", "equipment_upgrade", "repair", "home_upgrade", "talent_training", "pet_upgrade") var building_type := "skill_roll"
@export var display_name := "Building"
@export var gold_cost := 0
@export var wood_cost := 0

func _ready() -> void:
	if data != null:
		building_type = data.building_type
		display_name = data.display_name
		gold_cost = data.gold_cost
		wood_cost = data.wood_cost
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func prompt_text() -> String:
	var costs: Array[String] = []
	if gold_cost > 0:
		costs.append("%s gold" % gold_cost)
	if wood_cost > 0:
		costs.append("%s wood" % wood_cost)
	var cost_text := ""
	if costs.size() > 0:
		cost_text = " (%s)" % ", ".join(costs)
	return "Press E: %s%s" % [display_name, cost_text]

func _on_body_entered(body: Node) -> void:
	if body is Player:
		player_entered.emit(self)

func _on_body_exited(body: Node) -> void:
	if body is Player:
		player_exited.emit(self)
