extends Node2D
class_name Pendulum

@export_category("Pendulum Tweaks")
## Initial Angle
@export var angle = PI / 4 
@export var angular_velocity = 0.0
@export var length = 200.0
@export var gravity = 9.81
@export_range(0., 1., 0.00000001) var damping : float = 0.99
@export_category("Simulation Tweaks")
@export_range(.5, 10.) var time_scale : float = 1.
@export_range(30., 244.) var sim_fps : float = 60.
@export_category("Pendulum Misc")
@export var pend_point : Marker2D 

var FIXED_DT = 1.0 / sim_fps
var accumulator = 0.0

func _ready():
	print("Simple Euler Pendulum - FPS dependent")

func angular_acceleration(theta):
	return -(gravity / length) * sin(theta)

func rk4_step(theta, omega, dt) -> Array[float]:
	var k1_theta = omega
	var k1_omega = angular_acceleration(theta)
	
	var k2_theta = omega + 0.5 * dt * k1_omega
	var k2_omega = angular_acceleration(theta + 0.5 * dt * k1_theta)
	
	var k3_theta = omega + 0.5 * dt * k2_omega
	var k3_omega = angular_acceleration(theta + 0.5 * dt * k2_theta)
	
	var k4_theta = omega + dt * k3_omega
	var k4_omega = angular_acceleration(theta + dt * k3_theta)
	
	var new_theta = theta + (dt / 6.0) * (k1_theta + 2*k2_theta + 2*k3_theta + k4_theta)
	var new_omega = omega + (dt / 6.0) * (k1_omega + 2*k2_omega + 2*k3_omega + k4_omega)
	
	return [new_theta, new_omega]

func _process(delta):
	accumulator += delta * time_scale
	
	while accumulator >= FIXED_DT:
		var result = rk4_step(angle, angular_velocity, FIXED_DT)
		angle = result[0]
		angular_velocity = result[1]
		accumulator -= FIXED_DT
	
	queue_redraw()

func _draw():
	var pivot = pend_point.global_position
	var bob_pos = pivot + Vector2(sin(angle), cos(angle)) * length
	
	draw_line(pivot, bob_pos, Color.WHITE, 2)
	draw_circle(pivot, 5, Color.RED)
	draw_circle(bob_pos, 15, Color.CYAN)
	
	# Info
	draw_string(ThemeDB.fallback_font, Vector2(10, 30), 
		"Euler Integration (inaccurate)", 16)
	draw_string(ThemeDB.fallback_font, Vector2(10, 50), 
		"FPS: " + str(Engine.get_frames_per_second()), 16)
