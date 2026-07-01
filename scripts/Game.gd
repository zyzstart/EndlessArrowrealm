extends Node3D

@export var stage_data: StageData = preload("res://resources/stages/single_lane_mvp.tres")
@export var economy_data: EconomyData = preload("res://resources/economy/mvp_economy.tres")
@export var enemy_scene: PackedScene = preload("res://scenes/enemies/Enemy.tscn")
@export var experience_orb_scene: PackedScene = preload("res://scenes/pickups/ExperienceOrb.tscn")
@export var repair_worker_scene: PackedScene = preload("res://scenes/repair/RepairWorker.tscn")
@export var wild_enemy_data: EnemyData = preload("res://resources/enemies/wild_forager.tres")
@export var waves: Array[WaveData] = [
	preload("res://resources/waves/wave_01.tres"),
	preload("res://resources/waves/wave_02.tres"),
	preload("res://resources/waves/wave_03_boss.tres"),
]
@export var elite_enemy_pool: Array[EnemyData] = [
	preload("res://resources/enemies/elite_early.tres"),
	preload("res://resources/enemies/elite_mid.tres"),
	preload("res://resources/enemies/elite_late.tres"),
]
@export var upgrade_pool: Array[UpgradeData] = [
	preload("res://resources/upgrades/sharpened_arrow.tres"),
	preload("res://resources/upgrades/quick_draw.tres"),
	preload("res://resources/upgrades/wind_stride.tres"),
	preload("res://resources/upgrades/heartwood.tres"),
	preload("res://resources/upgrades/flight_feathers.tres"),
	preload("res://resources/upgrades/multishot.tres"),
	preload("res://resources/upgrades/eagle_eye.tres"),
	preload("res://resources/upgrades/hunter_focus.tres"),
	preload("res://resources/upgrades/venom_tips.tres"),
	preload("res://resources/upgrades/toxic_fletching.tres"),
	preload("res://resources/upgrades/spirit_call.tres"),
	preload("res://resources/upgrades/thornmail_stance.tres"),
]
@export var pet_roster: Array[PetData] = [
	preload("res://resources/pets/sprout_wisp.tres"),
	preload("res://resources/pets/stone_cub.tres"),
]
@export var equipment_sequence: Array[EquipmentData] = [
	preload("res://resources/equipment/weapon_bowstring.tres"),
	preload("res://resources/equipment/armor_hide.tres"),
	preload("res://resources/equipment/helmet_scout.tres"),
	preload("res://resources/equipment/shoes_trail.tres"),
	preload("res://resources/equipment/accessory_hawk_eye.tres"),
	preload("res://resources/equipment/pet_bond_charm.tres"),
]
@export var talent_sequence: Array[TalentData] = [
	preload("res://resources/talents/attack.tres"),
	preload("res://resources/talents/health.tres"),
	preload("res://resources/talents/gold_income.tres"),
	preload("res://resources/talents/armor.tres"),
	preload("res://resources/talents/attack_speed.tres"),
	preload("res://resources/talents/pet_damage.tres"),
]
@export var stat_purchase_sequence: Array[StatPurchaseData] = [
	preload("res://resources/stat_purchases/crit_chance.tres"),
	preload("res://resources/stat_purchases/crit_damage.tres"),
	preload("res://resources/stat_purchases/gold_income.tres"),
	preload("res://resources/stat_purchases/armor.tres"),
	preload("res://resources/stat_purchases/magic_resist.tres"),
	preload("res://resources/stat_purchases/attack_speed.tres"),
	preload("res://resources/stat_purchases/range.tres"),
	preload("res://resources/stat_purchases/max_health.tres"),
	preload("res://resources/stat_purchases/health_regen.tres"),
]
@export var home_ward_skill: HomeSkillData = preload("res://resources/home_skills/guardian_ward.tres")
@export var spawn_radius := 22.0
@export var max_enemies := 60
@export var victory_talent_points := 1
@export var base_respawn_seconds := 4.0
@export var respawn_seconds_per_level := 1.5
@export var max_respawn_seconds := 18.0

@onready var player: Player = $Player
@onready var home: Home = $World/HomeCastle
@onready var enemy_container: Node3D = $Enemies
@onready var pickup_container: Node3D = $Pickups
@onready var repair_worker_container: Node3D = $RepairWorkers
@onready var spawn_point: Marker3D = $World/SpawnLane/SpawnPoint
@onready var lane_waypoints: Node3D = $World/SpawnLane/Waypoints
@onready var wild_camps: Node3D = $World/WildCamps
@onready var run_timer: Timer = $RunTimer
@onready var wild_spawn_timer: Timer = $WildSpawnTimer
@onready var ui: CanvasLayer = $GameUI
@onready var upgrade_panel: Control = $UpgradePanel
@onready var building_panel: BuildingPanel = $BuildingPanel
@onready var death_panel: Control = $DeathPanel
@onready var buildings: Node3D = $World/Buildings
@onready var starter_pet: Pet = $StarterPet

var elapsed_seconds := 0
var gold := 0
var wood := 0
var wave_index := 0
var active_wave: WaveData
var active_wave_spawned := 0
var active_wave_alive := 0
var active_wave_cleared := false
var run_finished := false
var player_respawning := false
var active_building: BuildingInteractable
var wild_spawn_index := 0
var max_wild_enemies := 4
var wild_min_player_level := 2
var nearby_building: BuildingInteractable
var skill_roll_cost := 8
var stat_purchase_cost := 10
var skill_roll_cost_step := 4
var stat_purchase_cost_step := 5
var next_gold_building_action := "skill_roll"
var stat_purchase_index := 0
var repair_cost := 6
var repair_cost_step := 3
var home_upgrade_cost := 10
var home_upgrade_cost_step := 8
var home_upgrade_health_bonus := 35.0
var home_ward_cost := 10
var home_ward_shield := 45.0
var home_ward_cap := 120.0
var equipment_upgrade_cost := 8
var equipment_upgrade_cost_step := 5
var pet_upgrade_cost := 6
var pet_upgrade_cost_step := 5
var next_pet_building_action := "upgrade"
var pet_roster_index := 0
var talent_train_index := 0
var elite_summon_cost := 12
var elite_summon_cost_step := 8
var elite_summon_count := 0
var equipment_upgrade_count := 0
var meta_state := {}
var rng := RandomNumberGenerator.new()
var equipment_ranks := {
	"weapon": 0,
	"armor": 0,
	"helmet": 0,
	"shoes": 0,
	"accessory": 0,
	"pet_bond": 0,
}
func _ready() -> void:
	rng.randomize()
	get_tree().paused = false
	_apply_stage_data()
	player.health_changed.connect(ui.set_health)
	player.experience_changed.connect(ui.set_experience)
	player.level_up_ready.connect(_show_level_up)
	player.passive_income_tick.connect(_on_passive_income_tick)
	player.died.connect(_on_player_died)
	_apply_meta_progression()
	home.health_changed.connect(ui.set_home_health)
	home.shield_changed.connect(ui.set_home_shield)
	home.destroyed.connect(_on_home_destroyed)
	run_timer.timeout.connect(_tick_run_timer)
	wild_spawn_timer.timeout.connect(_try_spawn_wild_enemy)
	upgrade_panel.upgrade_selected.connect(_apply_upgrade)
	building_panel.action_selected.connect(_on_building_action_selected)
	building_panel.closed.connect(_close_building_panel)
	death_panel.restart_requested.connect(_restart_run)
	upgrade_panel.hide()
	building_panel.hide()
	death_panel.hide()
	_connect_buildings()
	_sync_building_start_costs()
	_apply_economy_data()
	ui.set_time(elapsed_seconds)
	ui.set_wallet(gold, wood)
	ui.set_wave("Wave pending")
	ui.set_prompt("")
	ui.set_message("")

func _apply_stage_data() -> void:
	if stage_data == null:
		return
	if stage_data.active_lane_count != 1 or stage_data.multiplayer_enabled:
		push_warning("Current MVP expects one active lane and single-player stage data.")
	max_enemies = stage_data.max_enemies
	victory_talent_points = stage_data.victory_talent_points
	base_respawn_seconds = stage_data.base_respawn_seconds
	respawn_seconds_per_level = stage_data.respawn_seconds_per_level
	max_respawn_seconds = stage_data.max_respawn_seconds
	wild_min_player_level = stage_data.wild_min_player_level
	max_wild_enemies = stage_data.max_wild_enemies
	wild_spawn_timer.wait_time = stage_data.wild_spawn_interval

func _apply_meta_progression() -> void:
	meta_state = MetaProgression.load_state()
	var applied := PackedStringArray()
	for talent in talent_sequence:
		if talent == null:
			continue
		var rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
		if rank <= 0:
			continue
		_apply_talent_bonus(talent.key, talent.value, rank)
		applied.append("%s %s" % [talent.label, rank])
	if not applied.is_empty():
		ui.set_message("Talent bonuses: %s" % ", ".join(applied))

func _input(event: InputEvent) -> void:
	if run_finished or get_tree().paused:
		return
	if event.is_action_pressed("interact") and nearby_building != null:
		_open_building_panel(nearby_building)

func _connect_buildings() -> void:
	for child in buildings.get_children():
		if child is BuildingInteractable:
			child.player_entered.connect(_on_building_entered)
			child.player_exited.connect(_on_building_exited)

func _sync_building_start_costs() -> void:
	for child in buildings.get_children():
		if not (child is BuildingInteractable):
			continue
		var building := child as BuildingInteractable
		match building.building_type:
			"skill_roll":
				skill_roll_cost = building.gold_cost
			"elite_summon":
				elite_summon_cost = building.gold_cost
			"equipment_upgrade":
				equipment_upgrade_cost = building.wood_cost
			"repair":
				repair_cost = building.gold_cost
			"home_upgrade":
				home_upgrade_cost = building.wood_cost
			"pet_upgrade":
				pet_upgrade_cost = building.wood_cost
	if home_ward_skill != null:
		home_ward_cost = home_ward_skill.gold_cost
		home_ward_shield = home_ward_skill.shield_amount
		home_ward_cap = home_ward_skill.shield_cap

func _apply_economy_data() -> void:
	if economy_data == null:
		return
	skill_roll_cost_step = economy_data.skill_roll_cost_step
	stat_purchase_cost = economy_data.stat_purchase_start_cost
	stat_purchase_cost_step = economy_data.stat_purchase_cost_step
	repair_cost_step = economy_data.repair_cost_step
	home_upgrade_cost_step = economy_data.home_upgrade_cost_step
	home_upgrade_health_bonus = economy_data.home_upgrade_health_bonus
	equipment_upgrade_cost_step = economy_data.equipment_upgrade_cost_step
	pet_upgrade_cost_step = economy_data.pet_upgrade_cost_step
	elite_summon_cost_step = economy_data.elite_summon_cost_step

func _on_building_entered(building: BuildingInteractable) -> void:
	nearby_building = building
	if building.building_type == "talent_training":
		meta_state = MetaProgression.load_state()
		_refresh_talent_building_prompt()
		return
	ui.set_prompt(building.prompt_text())

func _on_building_exited(building: BuildingInteractable) -> void:
	if nearby_building == building:
		nearby_building = null
		ui.set_prompt("")

func _spawn_enemy(enemy_data: EnemyData, is_boss_wave := false) -> void:
	if enemy_container.get_child_count() >= max_enemies:
		return

	var enemy: Enemy = enemy_scene.instantiate()
	var lane_jitter := rng.randf_range(-2.0, 2.0)
	enemy.configure(enemy_data, is_boss_wave)
	enemy.target = home
	enemy.set_lane_path(_lane_path_points())
	enemy.set_meta("counts_for_wave", true)
	_connect_enemy_signals(enemy)
	enemy_container.add_child(enemy)
	enemy.global_position = spawn_point.global_position + Vector3(lane_jitter, 0.0, 0.0)

func _lane_path_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	if lane_waypoints == null:
		return points
	for child in lane_waypoints.get_children():
		if child is Marker3D:
			points.append(child.global_position)
	return points

func _connect_enemy_signals(enemy: Enemy) -> void:
	if not enemy.died.is_connected(_on_enemy_died):
		enemy.died.connect(_on_enemy_died)
	if not enemy.breached_home.is_connected(_on_enemy_breached_home):
		enemy.breached_home.connect(_on_enemy_breached_home)
	if not enemy.minion_summoned.is_connected(_on_enemy_minion_summoned):
		enemy.minion_summoned.connect(_on_enemy_minion_summoned)

func _on_enemy_died(enemy: Enemy, experience_value: int, gold_value: int, wood_value: int) -> void:
	var orb: ExperienceOrb = experience_orb_scene.instantiate()
	orb.value = experience_value
	orb.target = player
	pickup_container.add_child(orb)
	orb.global_position = Vector3(enemy.global_position.x, 0.0, enemy.global_position.z)
	gold += gold_value
	wood += wood_value
	ui.set_wallet(gold, wood)
	if active_wave != null and bool(enemy.get_meta("counts_for_wave", true)):
		active_wave_alive = max(active_wave_alive - 1, 0)
		_check_wave_clear()

func _on_enemy_breached_home(_enemy: Enemy) -> void:
	if active_wave != null and bool(_enemy.get_meta("counts_for_wave", true)):
		active_wave_alive = max(active_wave_alive - 1, 0)
		_check_wave_clear()

func _on_enemy_minion_summoned(minion: Enemy) -> void:
	_connect_enemy_signals(minion)

func _show_level_up() -> void:
	get_tree().paused = true
	upgrade_panel.show_options(_roll_upgrades())

func _roll_upgrades() -> Array[UpgradeData]:
	var options: Array[UpgradeData] = []
	for upgrade in upgrade_pool:
		if upgrade.min_level <= player.level:
			options.append(upgrade)
	if options.is_empty():
		for upgrade in upgrade_pool:
			options.append(upgrade)
	options.shuffle()
	var result: Array[UpgradeData] = []
	for index in range(min(3, options.size())):
		result.append(options[index])
	return result

func _apply_upgrade(upgrade: UpgradeData) -> void:
	player.apply_upgrade(upgrade)
	upgrade_panel.hide()
	get_tree().paused = false
	ui.set_message("Learned %s" % upgrade.title)

func _open_building_panel(building: BuildingInteractable) -> void:
	active_building = building
	get_tree().paused = true
	building_panel.show_actions(building.display_name, _building_detail(building), _building_actions(building))

func _on_building_action_selected(action_id: String) -> void:
	if active_building == null:
		_close_building_panel()
		return
	var building := active_building
	_close_building_panel()
	_use_building_action(building, action_id)

func _close_building_panel() -> void:
	building_panel.hide()
	active_building = null
	if not run_finished:
		get_tree().paused = false

func _use_building_action(building: BuildingInteractable, action_id: String) -> void:
	match action_id:
		"skill_roll":
			_roll_skill_from_building()
		"stat_purchase":
			_buy_next_gold_stat()
		"repair":
			_repair_home_from_building()
		"home_upgrade":
			_upgrade_home_from_building()
		"home_ward":
			_activate_home_ward_from_building()
		"meta_status":
			_show_meta_status()
		"equipment_upgrade":
			_upgrade_equipment_from_building()
		"elite_summon":
			_summon_elite_from_building()
		"talent_training":
			_train_next_talent()
		"pet_upgrade":
			_upgrade_pet_from_building()
		"pet_switch":
			_switch_pet_from_building()

func _building_actions(building: BuildingInteractable) -> Array:
	match building.building_type:
		"skill_roll":
			return [
				{
					"id": "skill_roll",
					"label": "Roll passive skills",
					"description": "Spend %s gold to choose one of three level-gated passive upgrades." % skill_roll_cost,
					"disabled": next_gold_building_action != "skill_roll",
				},
				{
					"id": "stat_purchase",
					"label": _next_stat_prompt(),
					"description": "Spend %s gold for the next escalating stat purchase." % stat_purchase_cost,
					"disabled": next_gold_building_action != "stat_purchase",
				},
			]
		"repair":
			return [{
				"id": "repair",
				"label": "Hire repair worker",
				"description": "Spend %s gold after a wave to repair the home over time." % repair_cost,
				"disabled": active_wave != null,
			}]
		"home_upgrade":
			return [
				{
					"id": "home_upgrade",
					"label": "Upgrade durability",
					"description": "Spend %s wood to increase home max health." % home_upgrade_cost,
				},
				{
					"id": "home_ward",
					"label": "Cast %s" % _home_ward_name(),
					"description": "Spend %s gold to add %s temporary home shield." % [home_ward_cost, home_ward_shield],
				},
				{
					"id": "meta_status",
					"label": "View saved progress",
					"description": "Check saved wins, stored rewards, talent points, and trained talent ranks.",
				},
			]
		"equipment_upgrade":
			var equipment_entry := _next_equipment_entry()
			return [{
				"id": "equipment_upgrade",
				"label": _next_equipment_prompt(),
				"description": "Spend %s wood to forge the next equipment rank." % equipment_upgrade_cost,
				"disabled": equipment_entry == null,
			}]
		"elite_summon":
			return [{
				"id": "elite_summon",
				"label": "Summon %s" % _next_elite_data().display_name,
				"description": "Spend %s gold for a high-risk optional reward enemy." % elite_summon_cost,
				"disabled": active_wave != null,
			}]
		"talent_training":
			meta_state = MetaProgression.load_state()
			var talent := _next_trainable_talent()
			var detail := "All talent branches have reached their current caps."
			if talent != null:
				var rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
				detail = "Spend %s talent point(s) to train %s %s/%s." % [_talent_cost(talent, rank), talent.label, rank + 1, talent.max_rank]
			return [{
				"id": "talent_training",
				"label": "Train next talent",
				"description": detail,
				"disabled": talent == null,
			}]
		"pet_upgrade":
			return [
				{
					"id": "pet_upgrade",
					"label": "Upgrade current pet",
					"description": "Spend %s wood to improve or evolve the current pet." % pet_upgrade_cost,
					"disabled": next_pet_building_action != "upgrade",
				},
				{
					"id": "pet_switch",
					"label": "Switch pet",
					"description": "Swap to the next pet in the current roster.",
					"disabled": next_pet_building_action != "switch",
				},
			]
	return [{
		"id": building.building_type,
		"label": building.display_name,
		"description": building.prompt_text(),
	}]

func _building_detail(building: BuildingInteractable) -> String:
	match building.building_type:
		"skill_roll":
			return "Gold building: learn passive attack upgrades or buy basic stats."
		"repair":
			return "Repair workers are vulnerable, so hire them only when the lane is clear."
		"home_upgrade":
			return "Home upgrades make the castle survive longer pressure spikes."
		"equipment_upgrade":
			return "Equipment is forged with wood and each slot has three ranks."
		"elite_summon":
			return "Optional elites trade danger for extra growth rewards."
		"talent_training":
			return "Spend saved talent points on capped meta progression branches."
		"pet_upgrade":
			return "Pets can be upgraded, evolved, and switched from the home area."
	return ""

func _spend(gold_cost: int, wood_cost: int) -> bool:
	if gold < gold_cost or wood < wood_cost:
		ui.set_message("Not enough resources")
		return false

	gold -= gold_cost
	wood -= wood_cost
	ui.set_wallet(gold, wood)
	return true

func _roll_skill_from_building() -> void:
	if next_gold_building_action == "stat_purchase":
		_buy_next_gold_stat()
		return

	if not _spend(skill_roll_cost, 0):
		return
	skill_roll_cost += skill_roll_cost_step
	if nearby_building != null:
		nearby_building.gold_cost = stat_purchase_cost
		nearby_building.display_name = _next_stat_prompt()
		ui.set_prompt(nearby_building.prompt_text())
	get_tree().paused = true
	upgrade_panel.show_options(_roll_upgrades())
	next_gold_building_action = "stat_purchase"
	ui.set_message("Choose a passive skill")

func _buy_next_gold_stat() -> void:
	var entry := _next_stat_purchase()
	if entry == null:
		ui.set_message("No stat purchases configured")
		return
	if not _spend(stat_purchase_cost, 0):
		return

	player.buy_stat(entry.stat, entry.value)
	stat_purchase_index += 1
	stat_purchase_cost += stat_purchase_cost_step
	next_gold_building_action = "skill_roll"
	if nearby_building != null:
		nearby_building.gold_cost = skill_roll_cost
		nearby_building.display_name = "Roll passive skills"
		ui.set_prompt(nearby_building.prompt_text())
	ui.set_message("Bought %s" % entry.label)

func _next_stat_prompt() -> String:
	var entry := _next_stat_purchase()
	if entry == null:
		return "Stats unavailable"
	return "Buy %s" % entry.label

func _next_stat_purchase() -> StatPurchaseData:
	if stat_purchase_sequence.is_empty():
		return null
	return stat_purchase_sequence[stat_purchase_index % stat_purchase_sequence.size()]

func _on_passive_income_tick(amount: int) -> void:
	gold += amount
	ui.set_wallet(gold, wood)

func _on_repair_worker_finished(_worker: RepairWorker) -> void:
	ui.set_message("Repair worker finished")

func _on_repair_worker_killed(_worker: RepairWorker) -> void:
	ui.set_message("Repair worker was interrupted")

func _repair_home_from_building() -> void:
	if active_wave != null:
		ui.set_message("Clear the wave before hiring repairs")
		return
	if repair_worker_scene == null:
		ui.set_message("No repair worker scene")
		return
	if not _spend(repair_cost, 0):
		return
	repair_cost += repair_cost_step
	if nearby_building != null:
		nearby_building.gold_cost = repair_cost
		ui.set_prompt(nearby_building.prompt_text())
	var worker: RepairWorker = repair_worker_scene.instantiate()
	worker.home = home
	worker.finished.connect(_on_repair_worker_finished)
	worker.killed.connect(_on_repair_worker_killed)
	repair_worker_container.add_child(worker)
	worker.global_position = home.global_position + Vector3(2.2, -0.7, 0.0)
	ui.set_message("Repair worker hired")

func _upgrade_home_from_building() -> void:
	if not _spend(0, home_upgrade_cost):
		return
	home.upgrade_max_health(home_upgrade_health_bonus)
	home_upgrade_cost += home_upgrade_cost_step
	if nearby_building != null:
		nearby_building.wood_cost = home_upgrade_cost
		ui.set_prompt(nearby_building.prompt_text())
	ui.set_message("Home durability upgraded")

func _activate_home_ward_from_building() -> void:
	if not _spend(home_ward_cost, 0):
		return
	home.add_shield(home_ward_shield, home_ward_cap)
	home_ward_cost += _home_ward_cost_step()
	ui.set_message("%s +%s shield" % [_home_ward_name(), home_ward_shield])

func _home_ward_name() -> String:
	if home_ward_skill == null or home_ward_skill.display_name.is_empty():
		return "Guardian Ward"
	return home_ward_skill.display_name

func _home_ward_cost_step() -> int:
	if home_ward_skill == null:
		return 5
	return home_ward_skill.cost_step

func _show_meta_status() -> void:
	meta_state = MetaProgression.load_state()
	var talent_summary := PackedStringArray()
	for talent in talent_sequence:
		if talent == null:
			continue
		var rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
		if rank > 0:
			talent_summary.append("%s %s" % [talent.label, rank])
	if talent_summary.is_empty():
		talent_summary.append("No talents trained")
	ui.set_message("Save: %s wins | %s gold | %s wood | %s talent\n%s" % [
		meta_state["wins"],
		meta_state["stored_gold"],
		meta_state["stored_wood"],
		meta_state["talent_points"],
		", ".join(talent_summary),
	])

func _upgrade_equipment_from_building() -> void:
	var entry := _next_equipment_entry()
	if entry == null:
		ui.set_message("All equipment maxed")
		return

	if not _spend(0, equipment_upgrade_cost):
		return
	var slot := entry.slot
	equipment_ranks[slot] = int(equipment_ranks[slot]) + 1
	equipment_upgrade_count += 1
	_apply_equipment_entry(entry)
	equipment_upgrade_cost += equipment_upgrade_cost_step
	if nearby_building != null:
		nearby_building.wood_cost = equipment_upgrade_cost
		nearby_building.display_name = _next_equipment_prompt()
		ui.set_prompt(nearby_building.prompt_text())
	ui.set_message("%s %s/%s forged" % [entry.label, equipment_ranks[slot], entry.max_rank])

func _next_equipment_entry() -> EquipmentData:
	for entry in equipment_sequence:
		if entry != null and int(equipment_ranks.get(entry.slot, 0)) < entry.max_rank:
			return entry
	return null

func _next_equipment_prompt() -> String:
	var entry := _next_equipment_entry()
	if entry == null:
		return "Equipment maxed"
	return "Forge %s %s/%s" % [entry.label, int(equipment_ranks.get(entry.slot, 0)) + 1, entry.max_rank]

func _apply_equipment_entry(entry: EquipmentData) -> void:
	match entry.stat:
		"damage":
			player.damage_bonus += entry.value
		"pet_damage":
			starter_pet.add_damage_bonus(entry.value)
		_:
			player.buy_stat(entry.stat, entry.value)

func _upgrade_pet_from_building() -> void:
	if next_pet_building_action == "switch":
		_switch_pet_from_building()
		return

	if not _spend(0, pet_upgrade_cost):
		return
	pet_upgrade_cost += pet_upgrade_cost_step
	next_pet_building_action = "switch"
	if nearby_building != null:
		nearby_building.wood_cost = 0
		nearby_building.display_name = "Switch pet"
		ui.set_prompt(nearby_building.prompt_text())
	ui.set_message(starter_pet.upgrade())

func _switch_pet_from_building() -> void:
	if pet_roster.is_empty():
		ui.set_message("No pets available")
		return

	pet_roster_index = (pet_roster_index + 1) % pet_roster.size()
	var message := starter_pet.switch_pet(pet_roster[pet_roster_index])
	next_pet_building_action = "upgrade"
	if nearby_building != null:
		nearby_building.wood_cost = pet_upgrade_cost
		nearby_building.display_name = "Upgrade pet"
		ui.set_prompt(nearby_building.prompt_text())
	ui.set_message(message)

func _summon_elite_from_building() -> void:
	if active_wave != null:
		ui.set_message("Clear the current wave first")
		return
	if not _spend(elite_summon_cost, 0):
		return
	elite_summon_cost += elite_summon_cost_step
	var elite_data := _next_elite_data()
	elite_summon_count += 1
	if nearby_building != null:
		nearby_building.gold_cost = elite_summon_cost
		nearby_building.display_name = "Summon %s" % _next_elite_data().display_name
		ui.set_prompt(nearby_building.prompt_text())
	_spawn_enemy(elite_data, true)
	ui.set_message("%s summoned | %s" % [elite_data.display_name, elite_data.ability])

func _next_elite_data() -> EnemyData:
	var index := min(elite_summon_count, elite_enemy_pool.size() - 1)
	return elite_enemy_pool[index]

func _train_next_talent() -> void:
	meta_state = MetaProgression.load_state()
	var talent := _next_trainable_talent()
	if talent == null:
		ui.set_message("All talents maxed")
		return

	var current_rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
	var cost := _talent_cost(talent, current_rank)
	if int(meta_state.get("talent_points", 0)) < cost:
		ui.set_message("No talent points")
		return

	meta_state = MetaProgression.spend_talent_point(talent.key, cost, talent.max_rank)
	var rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
	_apply_talent_bonus(talent.key, talent.value, 1)
	talent_train_index += 1
	_refresh_talent_building_prompt()
	ui.set_message("%s talent rank %s/%s | Cost %s | Talent left %s" % [talent.label, rank, talent.max_rank, cost, meta_state["talent_points"]])

func _apply_talent_bonus(talent_key: String, value: float, rank: int) -> void:
	match talent_key:
		"attack":
			player.damage_bonus += value * rank
		"health":
			player.buy_stat("max_health", value * rank)
		"gold_income":
			player.buy_stat("gold_income", value * rank)
		"armor":
			player.buy_stat("armor", value * rank)
		"attack_speed":
			for index in range(rank):
				player.buy_stat("fire_rate", value)
		"pet_damage":
			if starter_pet != null:
				starter_pet.add_damage_bonus(value * rank)

func _refresh_talent_building_prompt() -> void:
	if nearby_building == null:
		return
	var next_talent := _next_trainable_talent()
	if next_talent == null:
		nearby_building.display_name = "Talents maxed"
	else:
		var rank := int(meta_state.get(_talent_rank_key(next_talent.key), 0))
		nearby_building.display_name = "Train %s talent (%s)" % [next_talent.label, _talent_cost(next_talent, rank)]
	ui.set_prompt(nearby_building.prompt_text())

func _talent_rank_key(talent_key: String) -> String:
	return "%s_talent_rank" % talent_key

func _next_trainable_talent() -> TalentData:
	for offset in range(talent_sequence.size()):
		var index := (talent_train_index + offset) % talent_sequence.size()
		var talent := talent_sequence[index]
		if talent == null:
			continue
		var rank := int(meta_state.get(_talent_rank_key(talent.key), 0))
		if rank < talent.max_rank:
			talent_train_index = index
			return talent
	return null

func _talent_cost(talent: TalentData, current_rank: int) -> int:
	return talent.base_cost + current_rank * talent.cost_step

func _tick_run_timer() -> void:
	if run_finished:
		return

	elapsed_seconds += 1
	ui.set_time(elapsed_seconds)
	_try_start_next_wave()

func _try_spawn_wild_enemy() -> void:
	if run_finished or player.level < wild_min_player_level:
		return
	if _wild_enemy_count() >= max_wild_enemies:
		return
	if wild_camps.get_child_count() == 0:
		return

	var marker := wild_camps.get_child(wild_spawn_index % wild_camps.get_child_count()) as Marker3D
	wild_spawn_index += 1
	if marker == null:
		return

	var enemy: Enemy = enemy_scene.instantiate()
	enemy.configure(wild_enemy_data, false)
	enemy.target = player
	enemy.set_meta("counts_for_wave", false)
	enemy.set_meta("wild_enemy", true)
	_connect_enemy_signals(enemy)
	enemy_container.add_child(enemy)
	enemy.global_position = marker.global_position
	ui.set_message("Wild camp stirred")

func _wild_enemy_count() -> int:
	var count := 0
	for child in enemy_container.get_children():
		if child is Enemy and bool(child.get_meta("wild_enemy", false)):
			count += 1
	return count

func _try_start_next_wave() -> void:
	if active_wave != null or wave_index >= waves.size():
		return

	var next_wave := waves[wave_index]
	if elapsed_seconds < next_wave.start_time:
		return

	active_wave = next_wave
	active_wave_spawned = 0
	active_wave_alive = 0
	active_wave_cleared = false
	ui.set_wave(active_wave.display_name)
	_spawn_active_wave()

func _spawn_active_wave() -> void:
	if active_wave == null:
		return

	while active_wave_spawned < active_wave.enemy_count:
		_spawn_enemy(_enemy_data_for_active_wave(active_wave_spawned), active_wave.is_boss_wave)
		active_wave_spawned += 1
		active_wave_alive += 1
		if active_wave.spawn_interval > 0.0:
			await get_tree().create_timer(active_wave.spawn_interval).timeout
	_check_wave_clear()

func _enemy_data_for_active_wave(spawn_index: int) -> EnemyData:
	if active_wave.enemy_pool.size() > 0:
		return active_wave.enemy_pool[spawn_index % active_wave.enemy_pool.size()]
	return active_wave.enemy_data

func _check_wave_clear() -> void:
	if active_wave == null or active_wave_cleared:
		return
	if active_wave_spawned < active_wave.enemy_count or active_wave_alive > 0:
		return

	active_wave_cleared = true
	gold += active_wave.gold_clear_bonus
	wood += active_wave.wood_clear_bonus
	ui.set_wallet(gold, wood)
	var cleared_boss := active_wave.is_boss_wave
	active_wave = null
	wave_index += 1
	if cleared_boss and wave_index >= waves.size():
		_on_run_won()
	elif wave_index < waves.size():
		ui.set_wave("Next: %s" % waves[wave_index].display_name)
	else:
		ui.set_wave("Lane clear")

func _on_player_died() -> void:
	if run_finished or player_respawning:
		return
	player_respawning = true
	var delay := _respawn_delay()
	ui.set_message("Player down | Reviving in %ss" % int(delay))
	await get_tree().create_timer(delay).timeout
	if run_finished:
		return
	player.respawn(Vector3(0.0, 0.8, 6.0), 0.6)
	player_respawning = false
	ui.set_message("Player revived")

func _respawn_delay() -> float:
	return min(base_respawn_seconds + max(player.level - 1, 0) * respawn_seconds_per_level, max_respawn_seconds)

func _on_home_destroyed() -> void:
	if run_finished:
		return
	run_finished = true
	get_tree().paused = true
	death_panel.show_result(elapsed_seconds, player.level, "The home has fallen", "No rewards saved")

func _on_run_won() -> void:
	run_finished = true
	ui.set_wave("Boss defeated")
	var saved_state := MetaProgression.add_victory_rewards(gold, wood, victory_talent_points)
	var details := "Saved: +%s gold, +%s wood, +%s talent\nTotals: %s wins, %s gold, %s wood, %s talent" % [
		gold,
		wood,
		victory_talent_points,
		saved_state["wins"],
		saved_state["stored_gold"],
		saved_state["stored_wood"],
		saved_state["talent_points"],
	]
	get_tree().paused = true
	death_panel.show_result(elapsed_seconds, player.level, "Home defended", details)

func _restart_run() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
