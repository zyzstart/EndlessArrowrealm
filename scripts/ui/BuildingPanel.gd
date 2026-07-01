extends Control
class_name BuildingPanel

signal action_selected(action_id: String)
signal closed

@onready var title_label: Label = %TitleLabel
@onready var detail_label: Label = %DetailLabel
@onready var close_button: Button = %CloseButton
@onready var buttons: Array[Button] = [%OptionA, %OptionB, %OptionC]

var current_actions: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	close_button.pressed.connect(func() -> void: closed.emit())
	for index in buttons.size():
		buttons[index].pressed.connect(func() -> void: _choose(index))

func show_actions(title: String, detail: String, actions: Array) -> void:
	current_actions = actions
	title_label.text = title
	detail_label.text = detail
	detail_label.visible = detail != ""
	for index in buttons.size():
		var button := buttons[index]
		if index < current_actions.size():
			var action := current_actions[index]
			button.text = "%s\n%s" % [action.get("label", ""), action.get("description", "")]
			button.disabled = bool(action.get("disabled", false))
			button.show()
		else:
			button.hide()
	show()

func _choose(index: int) -> void:
	if index >= current_actions.size():
		return
	var action := current_actions[index]
	if bool(action.get("disabled", false)):
		return
	action_selected.emit(String(action.get("id", "")))
