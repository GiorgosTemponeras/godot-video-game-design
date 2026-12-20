extends CanvasLayer

@export var open_sound: AudioStream
@export var close_sound: AudioStream
@export_file("*.tscn") var next_level_scene: String = "res://scenes/level_2.tscn"

@onready var dimmer: ColorRect = $Dimmer
@onready var main_panel: PanelContainer = $MainPausePanel
@onready var help_panel: PanelContainer = $HelpPanel
@onready var metrics_label: Label = $MainPausePanel/VBoxContainer/MetricsLabel
@onready var music_slider: HSlider = $MainPausePanel/VBoxContainer/MusicBox/MusicSlider
@onready var sfx_slider: HSlider = $MainPausePanel/VBoxContainer/SfxBox/SFXSlider
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var menu_sfx: AudioStreamPlayer = $MenuSfx

var is_open: bool = false

func _ready() -> void:
	dimmer.visible = false
	main_panel.visible = false
	help_panel.visible = false
	music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")))
	sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")))
	GameState.stats_updated.connect(_update_metrics)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P):
		if is_open:
			close_menu()
		else:
			open_menu()

func open_menu() -> void:
	is_open = true
	get_tree().paused = true
	_update_metrics()
	dimmer.visible = true
	help_panel.visible = false
	main_panel.visible = true
	_play_menu_sound(open_sound)
	anim_player.play("open_menu")

func close_menu() -> void:
	is_open = false
	_play_menu_sound(close_sound)
	if main_panel.visible:
		anim_player.play("close_menu")
		await anim_player.animation_finished
	main_panel.visible = false
	help_panel.visible = false
	dimmer.visible = false
	get_tree().paused = false

func _play_menu_sound(stream: AudioStream) -> void:
	if stream and menu_sfx:
		menu_sfx.stream = stream
		menu_sfx.play()

func _update_metrics() -> void:
	metrics_label.text = "Εχθροί που νικήθηκαν: %d | Μήλα: %d | Δυσκολία: %s" % [
		GameState.enemies_defeated,
		GameState.total_apples_collected,
		GameState.difficulty.to_upper()
	]

# --- Sliders Έντασης Ήχου (Άσκηση 2α) ---
func _on_music_slider_value_changed(value: float) -> void:
	var idx := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(idx, linear_to_db(value))
	AudioServer.set_bus_mute(idx, value <= 0.01)

func _on_sfx_slider_value_changed(value: float) -> void:
	var idx := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(idx, linear_to_db(value))
	AudioServer.set_bus_mute(idx, value <= 0.01)

# --- Help Menu (Άσκηση 2β) ---
func _on_help_btn_pressed() -> void:
	_play_menu_sound(close_sound)
	anim_player.play("close_menu")
	await anim_player.animation_finished
	main_panel.visible = false
	help_panel.visible = true
	_play_menu_sound(open_sound)

func _on_back_from_help_btn_pressed() -> void:
	_play_menu_sound(close_sound)
	help_panel.visible = false
	main_panel.visible = true
	_play_menu_sound(open_sound)
	anim_player.play("open_menu")

# --- Next Level (Άσκηση 2γ) ---
func _on_next_level_btn_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(next_level_scene)

func _on_resume_btn_pressed() -> void:
	close_menu()

# --- Δυσκολία (Άσκηση 3γ) ---
func _on_easy_btn_pressed() -> void:
	GameState.set_difficulty("easy")
	_update_metrics()

func _on_normal_btn_pressed() -> void:
	GameState.set_difficulty("normal")
	_update_metrics()

func _on_hard_btn_pressed() -> void:
	GameState.set_difficulty("hard")
	_update_metrics()

# --- Cheats (Άσκηση 3δ) ---
func _on_inf_health_btn_toggled(toggled_on: bool) -> void:
	GameState.cheat_infinite_health = toggled_on

func _on_inf_jump_btn_toggled(toggled_on: bool) -> void:
	GameState.cheat_infinite_jumps = toggled_on

func _on_fly_btn_toggled(toggled_on: bool) -> void:
	GameState.cheat_fly = toggled_on
