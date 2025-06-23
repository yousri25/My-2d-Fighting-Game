extends Control

@onready var volume_slider = $VBoxContainer/VolumeSlider
@onready var p1_input_container = $VBoxContainer/P1InputContainer
@onready var p2_input_container = $VBoxContainer/P2InputContainer
@onready var back: Button = $Back

var p1_actions = ["p1left", "p1right", "p1jump", "p1attack1", "p1attack2", "p1dash", "p1special"]
var p2_actions = ["p2left", "p2right", "p2jump", "p2attack1", "p2attack2", "p2dash", "p2special"]
var currently_rebinding = null

func _ready():
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_slider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	
	# Create player 1 input mapping
	var p1_label = Label.new()
	p1_label.text = "Player 1 Controls:"
	p1_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p1_input_container.add_child(p1_label)
	
	for action in p1_actions:
		_create_input_button(action, p1_input_container)
	
	# Create player 2 input mapping
	var p2_label = Label.new()
	p2_label.text = "Player 2 Controls:"
	p2_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p2_input_container.add_child(p2_label)
	
	for action in p2_actions:
		_create_input_button(action, p2_input_container)

func _create_input_button(action, container):
	var hbox = HBoxContainer.new()
	var label = Label.new()
	var button = Button.new()
	
	# Format the action name for display (remove 'p1/'p2' and capitalize)
	var display_name = action.substr(2).capitalize()
	label.text = display_name + ":"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# Get the first input event for this action
	var events = InputMap.action_get_events(action)
	button.text = events[0].as_text() if events.size() > 0 else "Unbound"
	button.pressed.connect(_start_rebinding.bind(action, button))
	
	hbox.add_child(label)
	hbox.add_child(button)
	container.add_child(hbox)

func _on_volume_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), value)

func _start_rebinding(action, button):
	currently_rebinding = {"action": action, "button": button}
	button.text = "Press any key..."
	button.release_focus()

func _input(event):
	if currently_rebinding and (event is InputEventKey or event is InputEventJoypadButton):
		# Clear existing inputs for this action
		InputMap.action_erase_events(currently_rebinding["action"])
		# Add new input
		InputMap.action_add_event(currently_rebinding["action"], event)
		# Update button text
		currently_rebinding["button"].text = event.as_text()
		currently_rebinding = null
		accept_event()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
