extends HBoxContainer
class_name SimulationVariable

signal change_sim_state(var_name_changed:String, new_value:float)
@export var label : RichTextLabel
@export var text_edit : LineEdit
@export var slider : HSlider
var var_name : String
var var_range : Vector2
var main : Main

func _ready():
	await get_tree().process_frame
	text_edit.text_submitted.connect(_on_text_changed)
	slider.value_changed.connect(_on_slider_changed)

func init(name_var:String, sim_state_read:SimulationState):
	var_name = name_var
	label.text = var_name.replace("_", " ").to_pascal_case()
	var range : Vector2 = sim_state_read.get(name_var+"_range")
	if range:
		var_range = range
		slider.min_value = range.x
		slider.max_value = range.y
		slider.step = (range.y - range.x)/1000.
	else:
		assert("Variable range is not valid: %s" % range)
	var val = sim_state_read.get_value(var_name)
	if val:
		update_val(val)

func update_val(val:float):
	text_edit.text = str(val)
	slider.value = val
	call_deferred("update_sim_state")
func _on_text_changed(new_text):
	if float(new_text):
		var val := float(new_text)
		val = clamp(val, slider.min_value, slider.max_value)
		if str(val) != text_edit.text:
			text_edit.text = str(val)
		slider.value = val
		call_deferred("update_sim_state")
	else:
		text_edit.text = str(slider.value)
func _on_slider_changed(new_val):
	print(new_val)
	text_edit.text = str(new_val)
	call_deferred("update_sim_state")
func update_sim_state():
	change_sim_state.emit(var_name, slider.value)
