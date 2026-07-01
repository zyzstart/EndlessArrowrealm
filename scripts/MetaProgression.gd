extends RefCounted
class_name MetaProgression

const SAVE_PATH := "user://savegame.cfg"
const SECTION := "meta"

static func load_state() -> Dictionary:
	var config := ConfigFile.new()
	var state := {
		"wins": 0,
		"stored_gold": 0,
		"stored_wood": 0,
		"talent_points": 0,
		"attack_talent_rank": 0,
		"health_talent_rank": 0,
		"gold_income_talent_rank": 0,
		"armor_talent_rank": 0,
		"attack_speed_talent_rank": 0,
		"pet_damage_talent_rank": 0,
	}
	var error := config.load(SAVE_PATH)
	if error != OK:
		return state

	for key in state.keys():
		state[key] = int(config.get_value(SECTION, key, state[key]))
	return state

static func add_victory_rewards(gold_reward: int, wood_reward: int, talent_reward: int) -> Dictionary:
	var state := load_state()
	state["wins"] += 1
	state["stored_gold"] += gold_reward
	state["stored_wood"] += wood_reward
	state["talent_points"] += talent_reward
	_save_state(state)
	return state

static func spend_talent_point(stat_key: String, cost := 1, max_rank := 99) -> Dictionary:
	var state := load_state()
	var rank_key := "%s_talent_rank" % stat_key
	if state["talent_points"] < cost or int(state.get(rank_key, 0)) >= max_rank:
		return state

	state["talent_points"] -= cost
	state[rank_key] = int(state.get(rank_key, 0)) + 1
	_save_state(state)
	return state

static func _save_state(state: Dictionary) -> void:
	var config := ConfigFile.new()
	for key in state.keys():
		config.set_value(SECTION, key, state[key])
	config.save(SAVE_PATH)
