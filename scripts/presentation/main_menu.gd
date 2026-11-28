extends Control

var options_panel: PanelContainer
var fullscreen_check: CheckBox
var volume_slider: HSlider

func _ready() -> void:
	$Center/Stack/StartButton.pressed.connect(_on_start_pressed)
	$Center/Stack/StartButton.text = "CONTINUE JOURNEY" if GameState.has_campaign_save() else "ENTER THE FRONTIER"
	$Center/Stack/OptionsButton.pressed.connect(_toggle_options)
	$Center/Stack/QuitButton.pressed.connect(_on_quit_pressed)
	_build_options_panel()

func _build_options_panel() -> void:
	options_panel = PanelContainer.new()
	options_panel.name = "OptionsPanel"
	options_panel.visible = false
	options_panel.custom_minimum_size = Vector2(340, 190)
	options_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	options_panel.position = Vector2(-170, -95)
	add_child(options_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	options_panel.add_child(layout)

	var heading := Label.new()
	heading.text = "OPTIONS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(heading)

	fullscreen_check = CheckBox.new()
	fullscreen_check.text = "Fullscreen"
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	layout.add_child(fullscreen_check)

	var volume_row := HBoxContainer.new()
	layout.add_child(volume_row)
	var volume_label := Label.new()
	volume_label.text = "Master volume"
	volume_label.custom_minimum_size.x = 112
	volume_row.add_child(volume_label)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var master_bus := AudioServer.get_bus_index("Master")
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_bus))
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_row.add_child(volume_slider)

	var close_button := Button.new()
	close_button.text = "BACK"
	close_button.pressed.connect(_toggle_options)
	layout.add_child(close_button)

func _toggle_options() -> void:
	options_panel.visible = not options_panel.visible
	$Center/Stack.visible = not options_panel.visible

func _on_fullscreen_toggled(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)

func _on_volume_changed(value: float) -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(value, 0.001)))
	AudioServer.set_bus_mute(master_bus, value <= 0.001)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settlement.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
