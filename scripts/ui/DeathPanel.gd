extends Control

signal restart_requested

@onready var result_label: Label = %ResultLabel
@onready var restart_button: Button = %RestartButton
@onready var title_label: Label = %TitleLabel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	restart_button.pressed.connect(func() -> void: restart_requested.emit())

func show_result(seconds: int, level: int, title := "The realm claims you", details := "") -> void:
	var minutes := int(seconds / 60)
	var remainder := seconds % 60
	title_label.text = title
	result_label.text = "Run ended at %02d:%02d | Level %s" % [minutes, remainder, level]
	if details != "":
		result_label.text += "\n%s" % details
	show()
