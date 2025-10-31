extends Control
class_name Main

const PENDULUM = preload("res://Scenes/Pendulum/pendulum.tscn")

func _ready() -> void:
	for i in range(5):
		spawn_pendulum(i-4)

func spawn_pendulum(idx:int):
	var sub_view_cont := SubViewportContainer.new()
	add_child(sub_view_cont)
	sub_view_cont.name = "PendulumContainer_%d" % idx
	sub_view_cont.set_anchors_preset(Control.PRESET_CENTER)
	sub_view_cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_view_cont.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_view_cont.custom_minimum_size = get_viewport_rect().size
	sub_view_cont.modulate = Color(1, 1, 1, 1. + float(idx)/4.5)

	var sub_view := SubViewport.new()
	sub_view_cont.add_child(sub_view)
	sub_view.size = get_viewport_rect().size
	sub_view.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	sub_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sub_view.disable_3d = true
	
	var inst := PENDULUM.instantiate() as Pendulum
	sub_view.add_child(inst)
	inst.length_2 += float(idx) * 30.0
