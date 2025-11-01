extends Node
class_name SimulationState

static var time_scale_range : Vector2 = Vector2(1.,10.)
static var length_1_range : Vector2 = Vector2(10.,500.)
static var length_2_range : Vector2 = Vector2(10.,500.)
static var mass_1_range : Vector2 = Vector2(0.1,100.)
static var mass_2_range : Vector2 = Vector2(0.1,100.)
static var theta_1_range : Vector2 = Vector2(0., 2*PI)
static var theta_2_range : Vector2 = Vector2(0., 2*PI)
static var omega_1_range : Vector2 = Vector2(0., 2*PI)
static var omega_2_range : Vector2 = Vector2(0., 2*PI)
static var gravity_range : Vector2 = Vector2(0.,9.81*10.)
static var damping_range : Vector2 = Vector2(0., 1.)
static var trail_width_range : Vector2 = Vector2(1., 20.)
static var max_trail_range : Vector2 = Vector2(1, 1000)
var values := {}

func set_value(name: String, value):
	values[name] = value

func get_value(name: String, default=null):
	if name in values:
		return values[name]
		print(values[name])
	return default

func apply_state(pend: Pendulum):
	for name in values.keys():
		pend.set(name, values[name])

func read_state(pend: Pendulum):
	values.clear()
	for name in [
		"time_scale", "length_1", "length_2", "mass_1", "mass_2",
		"theta_1", "theta_2", "omega_1", "omega_2",
		"gravity", "damping", "trail_width", "max_trail"
	]:
		values[name] = pend.get(name)
