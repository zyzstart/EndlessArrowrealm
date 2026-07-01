extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var home_bar: ProgressBar = %HomeBar
@onready var experience_bar: ProgressBar = %ExperienceBar
@onready var level_label: Label = %LevelLabel
@onready var time_label: Label = %TimeLabel
@onready var wallet_label: Label = %WalletLabel
@onready var wave_label: Label = %WaveLabel
@onready var home_shield_label: Label = %HomeShieldLabel
@onready var prompt_label: Label = %PromptLabel
@onready var message_label: Label = %MessageLabel

func set_health(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current

func set_home_health(current: float, maximum: float) -> void:
	home_bar.max_value = maximum
	home_bar.value = current

func set_home_shield(current: float) -> void:
	home_shield_label.text = "Home shield %s" % int(current)
	home_shield_label.visible = current > 0.0

func set_experience(current: int, needed: int, level: int) -> void:
	experience_bar.max_value = needed
	experience_bar.value = current
	level_label.text = "Level %s" % level

func set_time(seconds: int) -> void:
	var minutes := int(seconds / 60)
	var remainder := seconds % 60
	time_label.text = "%02d:%02d" % [minutes, remainder]

func set_wallet(gold: int, wood: int) -> void:
	wallet_label.text = "Gold %s | Wood %s" % [gold, wood]

func set_wave(text: String) -> void:
	wave_label.text = text

func set_prompt(text: String) -> void:
	prompt_label.text = text
	prompt_label.visible = text != ""

func set_message(text: String) -> void:
	message_label.text = text
	message_label.visible = text != ""
