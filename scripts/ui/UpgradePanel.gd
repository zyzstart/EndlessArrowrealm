extends Control

signal upgrade_selected(upgrade: UpgradeData)

@onready var title_label: Label = %TitleLabel
@onready var buttons: Array[Button] = [%OptionA, %OptionB, %OptionC]

var current_options: Array[UpgradeData] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	for index in buttons.size():
		buttons[index].pressed.connect(func() -> void: _choose(index))

func show_options(options: Array[UpgradeData]) -> void:
	current_options = options
	title_label.text = "Choose an upgrade"
	for index in buttons.size():
		var button := buttons[index]
		if index < current_options.size():
			var upgrade := current_options[index]
			button.text = "[%s]\n%s\n%s" % [upgrade.school.capitalize(), upgrade.title, upgrade.description]
			button.show()
		else:
			button.hide()
	show()

func _choose(index: int) -> void:
	if index >= current_options.size():
		return
	upgrade_selected.emit(current_options[index])
