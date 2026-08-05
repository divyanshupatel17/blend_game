extends Control
## Player-facing home screen: title, best score, character preview, PLAY.
## Debug keys (debug builds only): F9 opens the Phase 1 device test,
## F12 resets save data.

@onready var _title_label: Label = %TitleLabel
@onready var _tagline_label: Label = %TaglineLabel
@onready var _best_chip: PanelContainer = %BestChip
@onready var _best_label: Label = %BestLabel
@onready var _preview: Node2D = %PreviewCharacter
@onready var _play_button: Button = %PlayButton
@onready var _sound_button: Button = %SoundButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	_sound_button.pressed.connect(_on_sound_toggled)
	_best_chip.visible = Game.best_score > 0
	_best_label.text = "BEST %d" % Game.best_score
	_update_sound_button()
	_play_entrance()


func _on_play_pressed() -> void:
	Sfx.play("tap")
	Sfx.vibrate(15)
	_squash(_play_button)
	Game.goto_scene(Game.SCENE_BEDROOM)


func _on_sound_toggled() -> void:
	Game.sound_on = not Game.sound_on
	Game.save_game()
	Sfx.play("tap")
	_update_sound_button()


func _update_sound_button() -> void:
	_sound_button.text = "SOUND ON" if Game.sound_on else "SOUND OFF"


func _squash(button: Button) -> void:
	button.pivot_offset = button.size * 0.5
	var tween: Tween = create_tween()
	tween.tween_property(button, "scale", Vector2(1.06, 0.9), 0.07)
	tween.tween_property(button, "scale", Vector2.ONE, 0.28) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play_entrance() -> void:
	var faders: Array[CanvasItem] = [
		_title_label, _tagline_label, _play_button, _best_chip, _sound_button, _preview,
	]
	for item: CanvasItem in faders:
		item.modulate.a = 0.0
	await get_tree().process_frame
	_title_label.pivot_offset = _title_label.size * 0.5
	_title_label.scale = Vector2(1.07, 1.07)
	_play_button.pivot_offset = _play_button.size * 0.5
	_play_button.scale = Vector2(0.88, 0.88)

	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_title_label, "modulate:a", 1.0, 0.3)
	tween.tween_property(_title_label, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tagline_label, "modulate:a", 1.0, 0.3).set_delay(0.12)
	tween.tween_property(_preview, "modulate:a", 1.0, 0.35).set_delay(0.2)
	tween.tween_property(_play_button, "modulate:a", 1.0, 0.25).set_delay(0.3)
	tween.tween_property(_play_button, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3)
	tween.tween_property(_best_chip, "modulate:a", 1.0, 0.3).set_delay(0.4)
	tween.tween_property(_sound_button, "modulate:a", 1.0, 0.3).set_delay(0.4)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F9:
				Game.goto_scene(Game.SCENE_DEVICE_TEST)
			KEY_F12:
				Game.reset_save()
				_best_chip.visible = false
				_update_sound_button()
				print("Blend: save data reset")
