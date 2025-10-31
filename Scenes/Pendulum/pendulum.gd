extends Node2D
class_name Pendulum

@export_category("Pendulum Tweaks")
## Initial Angle
@export var angle = PI / 4 
@export var mass_1 = 1.
@export var mass_2 = 1.
@export var length_1 = 200.0
@export var length_2 = 200.0
@export var angular_velocity = 0.0
@export var gravity = 9.81
@export_range(0., 1., 0.00000001) var damping : float = 0.99
@export_category("Simulation Tweaks")
@export_range(.5, 10.) var time_scale : float = 1.
@export_range(30., 244.) var sim_fps : float = 60.
@export_category("Pendulum Misc")
@export var pend_point : Marker2D 

# Physics state
var theta_1 = PI / 2
var theta_2 = PI / 2
var omega_1 = 0.0
var omega_2 = 0.0

var FIXED_DT = 1.0 / sim_fps
var accumulator = 0.0
#Trail
@onready var trail : Line2D = Line2D.new()
var trail_points = []
const MAX_TRAIL = 500

func _ready():
	print("Simple Euler Pendulum - FPS dependent")

func get_derivatives(t1, t2, w1, w2):
	var delta = t2 - t1
	var den1 = (mass_1 + mass_2) * length_1 - mass_2 * length_1 * cos(delta) * cos(delta)
	var den2 = (length_2 / length_1) * den1
	
	# Angular accelerations
	var alpha1 = (mass_2 * length_1 * w1 * w1 * sin(delta) * cos(delta) +
				  mass_2 * gravity * sin(t2) * cos(delta) +
				  mass_2 * length_2 * w2 * w2 * sin(delta) -
				  (mass_1 + mass_2) * gravity * sin(t1)) / den1
	
	var alpha2 = (-mass_2 * length_2 * w2 * w2 * sin(delta) * cos(delta) +
				  (mass_1 + mass_2) * gravity * sin(t1) * cos(delta) -
				  (mass_1 + mass_2) * length_1 * w1 * w1 * sin(delta) -
				  (mass_1 + mass_2) * gravity * sin(t2)) / den2
	
	return [w1, w2, alpha1, alpha2]

func rk4_step(t1, t2, w1, w2, dt):
	var k1 = get_derivatives(t1, t2, w1, w2)
	var k2 = get_derivatives(
		t1 + 0.5 * dt * k1[0],
		t2 + 0.5 * dt * k1[1],
		w1 + 0.5 * dt * k1[2],
		w2 + 0.5 * dt * k1[3]
	)
	var k3 = get_derivatives(
		t1 + 0.5 * dt * k2[0],
		t2 + 0.5 * dt * k2[1],
		w1 + 0.5 * dt * k2[2],
		w2 + 0.5 * dt * k2[3]
	)
	var k4 = get_derivatives(
		t1 + dt * k3[0],
		t2 + dt * k3[1],
		w1 + dt * k3[2],
		w2 + dt * k3[3]
	)
	
	var new_t1 = t1 + (dt / 6.0) * (k1[0] + 2*k2[0] + 2*k3[0] + k4[0])
	var new_t2 = t2 + (dt / 6.0) * (k1[1] + 2*k2[1] + 2*k3[1] + k4[1])
	var new_w1 = w1 + (dt / 6.0) * (k1[2] + 2*k2[2] + 2*k3[2] + k4[2])
	var new_w2 = w2 + (dt / 6.0) * (k1[3] + 2*k2[3] + 2*k3[3] + k4[3])
	
	return [new_t1, new_t2, new_w1, new_w2]

func _process(delta):
	accumulator += delta * time_scale
	
	while accumulator >= FIXED_DT:
		var result = rk4_step(theta_1, theta_2, omega_1, omega_2, FIXED_DT)
		theta_1 = result[0]
		theta_2 = result[1]
		omega_1 = result[2]
		omega_2 = result[3]
		accumulator -= FIXED_DT
	
	queue_redraw()

func _draw():
	var pivot = pend_point.global_position
	var x1 = length_1 * sin(theta_1)
	var y1 = length_1 * cos(theta_1)
	var pos1 = pivot + Vector2(x1, y1)
	
	var x2 = x1 + length_2 * sin(theta_2)
	var y2 = y1 + length_2 * cos(theta_2)
	var pos2 = pivot + Vector2(x2, y2)
	
	trail.add_point(pos2)
	if trail_points.size() > MAX_TRAIL:
		trail.remove_point(0)
	
	draw_line(pivot, pos1, Color.WHITE, 3)
	draw_line(pos1, pos2, Color.WHITE, 3)
	
	draw_circle(pivot, 8, Color.RED)
	
	draw_circle(pos1, 12, Color(1, 0.5, 0))
	draw_circle(pos2, 12, Color.CYAN)
	
	draw_string(ThemeDB.fallback_font, Vector2(10, 30), 
		"DETERMINISTIC DOUBLE PENDULUM", 16)
	draw_string(ThemeDB.fallback_font, Vector2(10, 50), 
		"Render FPS: " + str(Engine.get_frames_per_second()), 16)
	draw_string(ThemeDB.fallback_font, Vector2(10, 70), 
		"Physics: Fixed 240 Hz with RK4", 16)
	draw_string(ThemeDB.fallback_font, Vector2(10, 90), 
		"Result: Same every time!", 16)
	
	# Info
	draw_string(ThemeDB.fallback_font, Vector2(10, 30), 
		"Euler Integration (inaccurate)", 16)
	draw_string(ThemeDB.fallback_font, Vector2(10, 50), 
		"FPS: " + str(Engine.get_frames_per_second()), 16)
