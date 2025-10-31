extends Node2D
class_name Pendulum

@export_category("Pendulum Tweaks")
## Initial Angle
@export var angle = PI / 4 
@export var angular_velocity = 0.0
@export var length = 200.0
@export var gravity = 9.81
@export var damping = 0.99
@export_category("Pendulum Misc")
@export var pend_point : Marker2D 

func _ready():
	print("Simple Euler Pendulum - FPS dependent")

func _process(delta):
	var angular_acceleration = -(gravity / length) * sin(angle)
	
	angular_velocity += angular_acceleration * delta
	angular_velocity *= damping
	angle += angular_velocity * delta
	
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
