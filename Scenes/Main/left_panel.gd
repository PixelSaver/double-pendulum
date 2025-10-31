extends Panel

@export var vars_to_control = ["length_1", "length_2", "mass_1", "mass_2", "theta_1", "theta_2"]
@onready var main = get_parent() as Main
var sim_state 

func _ready():
	await get_tree().process_frame
	if main.pend_list.size() > 0:
		var pend = main.pend_list[0] 
		sim_state = SimulationState.new()
		sim_state.read_state(pend)
	for var_name in vars_to_control:
		var hbox = HBoxContainer.new()
		
		var label = RichTextLabel.new()
		label.text = var_name.capitalize()
		hbox.add_child(label)
		
		var slider = HSlider.new()
		slider.min_value = 0
		slider.max_value = 500
		slider.value = sim_state.get(var_name)
		slider.connect("value_changed", Callable(self, "_on_ui_slider_changed").bind([var_name]))
		hbox.add_child(slider)
		
		var line_edit = LineEdit.new()
		line_edit.text = str(sim_state.get(var_name))
		line_edit.connect("text_changed", Callable(self, "_on_ui_text_changed").bind([var_name, slider]))
		hbox.add_child(line_edit)
		
		add_child(hbox)

func _on_ui_slider_changed(value, var_name):
	sim_state.set(var_name, value)
	main.update_pend_states(sim_state)

func _on_ui_text_changed(text, var_name, slider):
	var value = float(text)
	sim_state.set(var_name, value)
	slider.value = value
	main.update_pend_states(sim_state)
