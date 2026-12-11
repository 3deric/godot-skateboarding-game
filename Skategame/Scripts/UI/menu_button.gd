class_name SkategameMenuButton
extends Button

@export var color_default : Color
@export var color_hover : Color
@export var color_active : Color

@onready var panel: Panel = $Panel

@export var rot_angle : float = 5.0

var current_color : Color
var style : StyleBox
var tween : Tween

func _ready() -> void:
	style = StyleBoxFlat.new()
	style.bg_color = color_default
	panel.pivot_offset = panel.size / 2
	panel.add_theme_stylebox_override("panel", style)
		
func _on_mouse_entered() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	tween.parallel().tween_property(panel, "scale", Vector2(1.2, 1.2), 0.1)
	tween.parallel().tween_property(panel, "rotation_degrees", [-1.0, 1.0].pick_random() * rot_angle * randf(), 0.1)
	
	
	style.bg_color = color_hover

func _on_mouse_exited() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	tween.parallel().tween_property(panel, "scale", Vector2(1.0, 1.0), 0.1)
	tween.parallel().tween_property(panel, "rotation_degrees", 0.0, 0.1)

	style.bg_color = color_default
	
func _on_pressed() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(panel, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(panel, "scale", Vector2(1.2, 1.2), 0.1)


func _on_button_down() -> void:
	style.bg_color = color_hover.lightened(0.1)


func _on_button_up() -> void:
	style.bg_color = color_hover
