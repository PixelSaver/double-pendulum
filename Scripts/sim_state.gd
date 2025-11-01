extends Node
class_name SimulationState

var time_scale : float 
static var time_scale_range : Vector2 = Vector2(1.,10.)
var length_1 : float
static var length_1_range : Vector2 = Vector2(10.,500.)
var length_2 : float
static var length_2_range : Vector2 = Vector2(10.,500.)
var mass_1 : float
static var mass_1_range : Vector2 = Vector2(0.1,100.)
var mass_2 : float
static var mass_2_range : Vector2 = Vector2(0.1,100.)
var theta_1 : float
static var theta_1_range : Vector2 = Vector2(0., 2*PI)
var theta_2 : float
static var theta_2_range : Vector2 = Vector2(0., 2*PI)
var omega_1 : float
static var omega_1_range : Vector2 = Vector2(0., 2*PI)
var omega_2 : float
static var omega_2_range : Vector2 = Vector2(0., 2*PI)
var gravity : float
static var gravity_range : Vector2 = Vector2(0.,9.81*10.)
var damping : float
static var damping_range : Vector2 = Vector2(0., 1.)
var trail_width : float
static var trail_width_range : Vector2 = Vector2(1., 20.)
var max_trail : int
static var max_trail_range : Vector2 = Vector2(1, 1000)

func apply_state(pend: Pendulum):
	if time_scale != null: pend.time_scale = time_scale
	if length_1 != null: pend.length_1 = length_1
	if length_2 != null: pend.length_2 = length_2
	if mass_1 != null: pend.mass_1 = mass_1
	if mass_2 != null: pend.mass_2 = mass_2
	if theta_1 != null: pend.theta_1 = theta_1
	if theta_2 != null: pend.theta_2 = theta_2
	if omega_1 != null: pend.omega_1 = omega_1
	if omega_2 != null: pend.omega_2 = omega_2
	if gravity != null: pend.gravity = gravity
	if damping != null: pend.damping = damping
	if trail_width != null: pend.trail_width = trail_width
	if max_trail != null: pend.MAX_TRAIL = max_trail

func read_state(pend:Pendulum):
	if pend == null:
		return
	time_scale = pend.time_scale
	length_1 = pend.length_1
	length_2 = pend.length_2
	mass_1 = pend.mass_1
	mass_2 = pend.mass_2
	theta_1 = pend.theta_1
	theta_2 = pend.theta_2
	omega_1 = pend.omega_1
	omega_2 = pend.omega_2
	gravity = pend.gravity
	damping = pend.damping
	trail_width = pend.trail_width
	max_trail = pend.MAX_TRAIL
