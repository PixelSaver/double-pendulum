extends Control
class_name Main

const PENDULUM = preload("res://Scenes/Pendulum/pendulum.tscn")
var pend_list : Array[Pendulum]= []
@export var pause_play_but : Button

func _ready() -> void:
	for i in range(-50, 0):
		spawn_pendulum(i)
	await get_tree().process_frame
	Simulation.step_simulation()
	grab_focus()
	
	pause_play_but.toggled.connect(_on_play_toggled)

func spawn_pendulum(idx:int):
	var sub_view_cont := Control.new()
	add_child(sub_view_cont)
	sub_view_cont.name = "PendulumContainer_%d" % idx
	sub_view_cont.set_anchors_preset(Control.PRESET_CENTER)
	sub_view_cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_view_cont.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_view_cont.custom_minimum_size = get_viewport_rect().size
	sub_view_cont.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	sub_view_cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var sub_view := SubViewport.new()
	sub_view.size = get_viewport_rect().size
	sub_view.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	sub_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sub_view.disable_3d = true
	sub_view.transparent_bg = true
	sub_view_cont.add_child(sub_view)
	
	var inst := PENDULUM.instantiate() as Pendulum
	sub_view.add_child(inst)
	inst.theta_2 += float(idx) * .001
	pend_list.append(inst)
	
	var tex_rect := TextureRect.new()
	tex_rect.texture = sub_view.get_texture()
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	tex_rect.size = get_viewport_rect().size
	var alpha : float = ease(lerp(1., .2, float(-idx)/50.), 3.)
	tex_rect.modulate.a = alpha
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	add_child(tex_rect)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Simulation.pause_play()
	if event.is_action_pressed("ui_accept"):
		Simulation.step_simulation()

func update_pend_states(sim_state:SimulationState):
	for pend in pend_list:
		sim_state.apply_state(pend)
	if Simulation.playing == false:
		Simulation.step_simulation()

func _on_play_toggled(play:bool):
	Simulation.playing = play
	if play:
		pause_play_but.text = "Playing"
	else:
		pause_play_but.text = "Paused"
