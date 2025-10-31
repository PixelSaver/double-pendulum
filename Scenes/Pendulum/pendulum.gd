extends Node2D

# Pendulum parameters
var l1 := 125.0
var l2 := 125.0
var m1 := 10.0
var m2 := 10.0
var g := 9.81

# State variables
var theta1 := PI / 2
var theta2 := PI / 4
var omega1 := 0.0
var omega2 := 0.0

func _process(delta: float) -> void:
	# --- Physics update for double pendulum ---
	var num1 = -g * (2 * m1 + m2) * sin(theta1)
	var num2 = -m2 * g * sin(theta1 - 2 * theta2)
	var num3 = -2 * sin(theta1 - theta2) * m2
	var num4 = omega2 * omega2 * l2 + omega1 * omega1 * l1 * cos(theta1 - theta2)
	var den = l1 * (2 * m1 + m2 - m2 * cos(2 * theta1 - 2 * theta2))
	var a1 = (num1 + num2 + num3 * num4) / den

	num1 = 2 * sin(theta1 - theta2)
	num2 = omega1 * omega1 * l1 * (m1 + m2)
	num3 = g * (m1 + m2) * cos(theta1)
	num4 = omega2 * omega2 * l2 * m2 * cos(theta1 - theta2)
	den = l2 * (2 * m1 + m2 - m2 * cos(2 * theta1 - 2 * theta2))
	var a2 = (num1 * (num2 + num3 + num4)) / den

	omega1 += a1 * delta
	omega2 += a2 * delta
	theta1 += omega1 * delta
	theta2 += omega2 * delta

	queue_redraw()


func _draw() -> void:
	var origin = Vector2(300, 200)

	var p1 = origin + Vector2(l1 * sin(theta1), l1 * cos(theta1))
	var p2 = p1 + Vector2(l2 * sin(theta2), l2 * cos(theta2))

	draw_line(origin, p1, Color.WHITE, 2)
	draw_line(p1, p2, Color.WHITE, 2)
	draw_circle(p1, 6, Color.RED)
	draw_circle(p2, 6, Color.BLUE)
