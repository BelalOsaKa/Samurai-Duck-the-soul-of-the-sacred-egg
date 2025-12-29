extends Control

@onready var play_button = $VBoxContainer/PlayButton
@onready var play_label = $VBoxContainer/PlayButton/Label
@onready var quit_button = $VBoxContainer/QuitButton
@onready var quit_label = $VBoxContainer/QuitButton/Label
@onready var title_label = $Label 
@onready var hover_sound = $HoverSound
@onready var fade_overlay = $FadeOverlay

var sword_normal = preload("res://Assets/UI/PNG/cursorSword_silver.png")
var sword_glow = preload("res://Assets/UI/PNG/cursorSword_gold.png")

func _ready():
	play_button.pivot_offset = play_button.size / 2
	quit_button.pivot_offset = quit_button.size / 2
	title_label.pivot_offset = title_label.size / 2
	play_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quit_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	Input.set_custom_mouse_cursor(sword_normal)
	
	var title_tween = create_tween().set_loops() 
	title_tween.tween_property(title_label, "scale", Vector2(1.05, 1.05), 1.5).set_trans(Tween.TRANS_SINE)
	title_tween.tween_property(title_label, "scale", Vector2(1.0, 1.0), 1.5).set_trans(Tween.TRANS_SINE)

func _on_play_button_pressed():
	play_button.disabled = true
	var fade_tween = create_tween()
	fade_tween.tween_property(fade_overlay, "modulate:a", 1.0, 1.0)
	
	fade_tween.tween_callback(func():
		var world_scene = "res://scenes/main.tscn" 
		if FileAccess.file_exists(world_scene):
			get_tree().change_scene_to_file(world_scene)
	)

func _on_play_button_down():
	play_label.position.y += 4

func _on_play_button_up():
	play_label.position.y -= 4

func _on_play_button_mouse_entered():
	Input.set_custom_mouse_cursor(sword_glow)
	if hover_sound: hover_sound.play()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(play_button, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(play_button, "self_modulate", Color(1.5, 1.5, 1.5), 0.1)

func _on_play_button_mouse_exited():
	Input.set_custom_mouse_cursor(sword_normal)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(play_button, "scale", Vector2(1, 1), 0.1)
	tween.tween_property(play_button, "self_modulate", Color(1, 1, 1), 0.1)

func _on_quit_button_pressed():
	get_tree().quit()

func _on_quit_button_down():
	quit_label.position.y += 4

func _on_quit_button_up():
	quit_label.position.y -= 4

func _on_quit_button_mouse_entered():
	Input.set_custom_mouse_cursor(sword_glow)
	if hover_sound: hover_sound.play()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(quit_button, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(quit_button, "self_modulate", Color(1.5, 1.5, 1.5), 0.1)

func _on_quit_button_mouse_exited():
	Input.set_custom_mouse_cursor(sword_normal)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(quit_button, "scale", Vector2(1, 1), 0.1)
	tween.tween_property(quit_button, "self_modulate", Color(1, 1, 1), 0.1)
