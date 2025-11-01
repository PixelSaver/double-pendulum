extends Panel

const VARS_TO_CONTROL = ["time_scale", "length_1", "length_2", "mass_1", "mass_2", "theta_1", "theta_2", "omega_1", "omega_2", "gravity", "damping", "trail_width", "max_trail"]
@export var vbox : VBoxContainer
const SIM_VAR_SCENE = preload("res://Scenes/Main/sim_var.tscn")
@onready var main = get_parent() as Main
var sim_state 

func _ready():
	await get_tree().process_frame
	if main.pend_list.size() > 0:
		var pend = main.pend_list[0] 
		sim_state = SimulationState.new()
		sim_state.read_state(pend)
		for var_name in VARS_TO_CONTROL:
			var hbox = HBoxContainer.new()
			hbox.alignment = BoxContainer.ALIGNMENT_CENTER
			
			var inst = SIM_VAR_SCENE.instantiate() as SimulationVariable
			inst.init(var_name, sim_state)
			
			#slider.connect("value_changed", Callable(self, "_on_ui_slider_changed").bind([var_name]))
			#hbox.add_child(slider)
			#
			#line_edit.connect("text_changed", Callable(self, "_on_ui_text_changed").bind([var_name, slider]))
			
			
			vbox.add_child(inst)

func _on_ui_slider_changed(value, var_name):
	sim_state.set(var_name, value)
	main.update_pend_states(sim_state)

func _on_ui_text_changed(text, var_name, slider):
	var value = float(text)
	sim_state.set(var_name, value)
	slider.value = value
	main.update_pend_states(sim_state)
