extends CanvasLayer

@onready var diff_dropdown: OptionButton = $PanelContainer/MarginContainer/VBoxContainer/DiffRow/OptionButton
@onready var rooms_label: Label = $PanelContainer/MarginContainer/VBoxContainer/RoomsRow/Label
@onready var rooms_slider: HSlider = $PanelContainer/MarginContainer/VBoxContainer/RoomsRow/HSlider
@onready var auto_time_check: CheckBox = $PanelContainer/MarginContainer/VBoxContainer/AutoTimeCheck
@onready var time_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TimeRow/Label
@onready var time_slider: HSlider = $PanelContainer/MarginContainer/VBoxContainer/TimeRow/HSlider
@onready var apply_btn: Button = $PanelContainer/MarginContainer/VBoxContainer/ApplyBtn

signal config_applied(new_config: Config)

var presets: Dictionary = {}
var current_config: Config

func _ready() -> void:
	hide()
	_init_presets()
	_setup_ui_elements()
	
	diff_dropdown.item_selected.connect(_on_difficulty_selected)
	rooms_slider.value_changed.connect(_on_rooms_changed)
	auto_time_check.toggled.connect(_on_auto_time_toggled)
	time_slider.value_changed.connect(_on_time_changed)
	apply_btn.pressed.connect(_on_apply_pressed)
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_load_preset(Config.Difficulty.MEDIUM)

func _unhandled_input(event: InputEvent) -> void:
	#nu se inchide meniul si l am pus pe chat sa vad dc nu merge si mi a pus acel echo dar nu stiu ce face si nu a ajutat!
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			visible = not visible
			get_tree().paused = visible

func _init_presets() -> void:
	presets[Config.Difficulty.EASY] = _create_cfg(Config.Difficulty.EASY, 10, true, 3.0)
	presets[Config.Difficulty.MEDIUM] = _create_cfg(Config.Difficulty.MEDIUM, 15, true, 2.0)
	presets[Config.Difficulty.HARD] = _create_cfg(Config.Difficulty.HARD, 25, true, 1.5)
	presets[Config.Difficulty.ENDLESS] = _create_cfg(Config.Difficulty.ENDLESS, 999, false, 9999.0)
	presets[Config.Difficulty.CUSTOM] = _create_cfg(Config.Difficulty.CUSTOM, 15, false, 30.0)

func _create_cfg(diff: Config.Difficulty, r: int, auto_t: bool, sec_per_room: float) -> Config:
	var cfg := Config.new()
	cfg.difficulty_preset = diff
	cfg.rooms = r
	cfg.auto_calculate_time = auto_t
	cfg.seconds_per_room = sec_per_room
	cfg.total_time = r * sec_per_room if auto_t else sec_per_room
	return cfg

func _setup_ui_elements() -> void:
	for diff_name in Config.Difficulty.keys():
		diff_dropdown.add_item(diff_name)

func _load_preset(diff: Config.Difficulty) -> void:
	current_config = presets[diff].duplicate()
	
	diff_dropdown.selected = diff
	rooms_slider.value = current_config.rooms
	auto_time_check.button_pressed = current_config.auto_calculate_time
	_recalculate_and_refresh_ui()

func _on_difficulty_selected(index: int) -> void:
	_load_preset(index as Config.Difficulty)

func _on_rooms_changed(new_value: float) -> void:
	current_config.rooms = int(new_value)
	if current_config.difficulty_preset != Config.Difficulty.CUSTOM:
		current_config.difficulty_preset = Config.Difficulty.CUSTOM
		diff_dropdown.selected = Config.Difficulty.CUSTOM
	_recalculate_and_refresh_ui()

func _on_auto_time_toggled(is_auto: bool) -> void:
	current_config.auto_calculate_time = is_auto
	time_slider.editable = not is_auto
	_recalculate_and_refresh_ui()

func _on_time_changed(new_value: float) -> void:
	if not current_config.auto_calculate_time:
		current_config.total_time = new_value
		time_label.text = "Time: %.0fs" % current_config.total_time

func _recalculate_and_refresh_ui() -> void:
	rooms_label.text = "Rooms: %d" % current_config.rooms
	
	if current_config.auto_calculate_time:
		current_config.total_time = current_config.rooms * current_config.seconds_per_room
		time_slider.value = current_config.total_time
		time_slider.editable = false
	else:
		time_slider.editable = true
		
	time_label.text = "Time: %.0fs" % current_config.total_time

func _on_apply_pressed() -> void:
	config_applied.emit(current_config)
	hide()
	get_tree().paused = false
