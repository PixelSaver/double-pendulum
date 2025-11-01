extends HBoxContainer
class_name SimulationVariable

signal change_sim_state
@export var label : RichTextLabel
@export var text_edit : LineEdit
@export var slider : HSlider
var var_name : String
var var_range : Vector2
var main : Main

func _ready():
	text_edit.text_changed.connect(_on_text_changed)
	slider.changed.connect(_on_slider_changed)

func init(name_var:String, sim_state_read:SimulationState):
	var_name = name_var
	label.text = var_name.replace("_", " ").to_pascal_case()
	var range : Vector2 = sim_state_read.get(name_var+"_range")
	print(range)
	if range:
		var_range = range
		slider.min_value = range.x
		slider.max_value = range.y
	else:
		assert("Variable range is not valid: %s" % range)
	var val = sim_state_read.get(var_name)
	update_val(val)

func update_val(val:float):
	text_edit.text = str(val)
	slider.value = val
func _on_text_changed():
	if float(text_edit.text):
		var val := float(text_edit.text)
		val = clamp(val, slider.min_value, slider.max_value)
		text_edit.text = str(val)
		slider.value = val
func _on_slider_changed():
	text_edit.text = str(slider.value)
