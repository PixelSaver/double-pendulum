extends Control
class_name PendulumPhaseSpace

@export_category("Simulation Parameters")
@export var canvas_size: int = 300
@export_range(0., 1., 0.00000001) var damping: float = 0.99
@export_range(0.1, 10.0) var time_step: float = 1.0
@export var use_delta_time: bool = true

@export_category("Physics Parameters")
@export var gravity: float = 9.81
@export var length_1: float = 200.0
@export var length_2: float = 150.0
@export var mass_1: float = 1.0
@export var mass_2: float = 1.0
@export var angular_velocity_1: float = 0.0
@export var angular_velocity_2: float = 0.0

@export_category("Rendering")
@export var color_mode: Array[String] = ["angle1", "angle2", "full", "full"]
@export var texture_rect: TextureRect
@export var show_initial_conditions: bool = true

@export_category("Pendulum Scene")
@export var pendulum_scene: PackedScene

# Data structures
var penduli: Array = []
var divergences: Array = []
var a1_divergences: Array = []
var a2_divergences: Array = []

# Image for rendering
var img: Image
var texture: ImageTexture
var sim_fps: float = 60.0
var fixed_dt: float = 1.0 / 60.0

func _ready():
	fixed_dt = 1.0 / sim_fps
	setup()
	print("Phase space initialized with ", penduli.size(), "x", penduli[0].size() if penduli.size() > 0 else 0, " pendulums")

func setup():
	# Create image
	img = Image.create(canvas_size, canvas_size, false, Image.FORMAT_RGBA8)
	texture = ImageTexture.create_from_image(img)
	
	if texture_rect:
		texture_rect.texture = texture
		texture_rect.custom_minimum_size = Vector2(canvas_size, canvas_size)
	
	# Initialize arrays
	penduli.clear()
	divergences.clear()
	a1_divergences.clear()
	a2_divergences.clear()
	
	for i in range(canvas_size + 1):
		penduli.append([])
		divergences.append([])
		a1_divergences.append([])
		a2_divergences.append([])
		
		for j in range(canvas_size + 1):
			divergences[i].append(0.0)
			a1_divergences[i].append(0.0)
			a2_divergences[i].append(0.0)
			
			# Map from pixel coords to angle range [-PI, PI]
			var theta1 = remap(i, 0, canvas_size, -PI, PI)
			var theta2 = remap(j, 0, canvas_size, -PI, PI)
			
			penduli[i].append({
				"theta_1": theta1,
				"theta_2": theta2,
				"omega_1": angular_velocity_1,
				"omega_2": angular_velocity_2,
			})

func _process(delta: float):
	draw_phase_space(delta)

func draw_phase_space(delta: float):
	# If showing initial conditions, just color by angle
	if show_initial_conditions:
		for x in range(min(canvas_size, penduli.size())):
			for y in range(min(canvas_size, penduli[0].size())):
				var p = penduli[x][y]
				# Map angles to colors
				var r = remap(p.theta_1, -PI, PI, 0, 255)
				var g = remap(p.theta_2, -PI, PI, 0, 255)
				var b = 128.0
				img.set_pixel(x, y, Color(r/255.0, g/255.0, b/255.0))
		texture.update(img)
		return
	
	# Calculate divergences
	for x in range(penduli.size() - 1):
		for y in range(penduli[x].size() - 1):
			var p = penduli[x][y]
			var p_next_x = penduli[x + 1][y] if x + 1 < penduli.size() else p
			var p_next_y = penduli[x][y + 1] if y + 1 < penduli[x].size() else p
			
			# Average divergence
			var div = (abs(p.theta_1 - p_next_x.theta_1) + abs(p.theta_2 - p_next_y.theta_2)) / 2.0
			divergences[x][y] = div
			
			# Individual angle divergences
			a1_divergences[x][y] = abs(p.theta_1 - p_next_x.theta_1)
			a2_divergences[x][y] = abs(p.theta_2 - p_next_y.theta_2)
	
	# Render to image
	var max_div = 0.0
	for x in range(min(canvas_size, divergences.size())):
		for y in range(min(canvas_size, divergences[x].size())):
			max_div = max(max_div, divergences[x][y])
	
	# If we haven't simulated yet, divergences will be near zero, so render initial state
	var clamp_max = max(max_div, 0.1)
	
	for x in range(min(canvas_size, divergences.size())):
		for y in range(min(canvas_size, divergences[x].size())):
			var div = divergences[x][y]
			var bright = remap(div, 0, clamp_max, 0, 255)
			var a1_div = remap(a1_divergences[x][y], 0, clamp_max, 0, 255)
			var a2_div = remap(a2_divergences[x][y], 0, clamp_max, 255, 0)
			
			var p = penduli[x][y]
			var color = get_channel_value(bright, a1_div, a2_div, p.theta_1, p.theta_2)
			img.set_pixel(x, y, color)
	
	# Update texture
	texture.update(img)
	
	# Step simulation
	var dt = get_stepping_time(delta)
	for x in range(penduli.size()):
		for y in range(penduli[x].size()):
			penduli[x][y] = step_pendulum_rk4(penduli[x][y], dt)

func get_stepping_time(delta: float) -> float:
	if use_delta_time:
		return time_step * delta
	else:
		return time_step * fixed_dt

func get_derivatives(t1: float, t2: float, w1: float, w2: float) -> Array:
	var delta_angle = t2 - t1
	var den1 = (mass_1 + mass_2) * length_1 - mass_2 * length_1 * cos(delta_angle) * cos(delta_angle)
	var den2 = (length_2 / length_1) * den1
	
	# Angular accelerations
	var alpha1 = (mass_2 * length_1 * w1 * w1 * sin(delta_angle) * cos(delta_angle) +
				  mass_2 * gravity * sin(t2) * cos(delta_angle) +
				  mass_2 * length_2 * w2 * w2 * sin(delta_angle) -
				  (mass_1 + mass_2) * gravity * sin(t1)) / den1
	
	var alpha2 = (-mass_2 * length_2 * w2 * w2 * sin(delta_angle) * cos(delta_angle) +
				  (mass_1 + mass_2) * gravity * sin(t1) * cos(delta_angle) -
				  (mass_1 + mass_2) * length_1 * w1 * w1 * sin(delta_angle) -
				  (mass_1 + mass_2) * gravity * sin(t2)) / den2
	
	return [w1, w2, alpha1, alpha2]

func step_pendulum_rk4(state: Dictionary, dt: float) -> Dictionary:
	var t1 = state.theta_1
	var t2 = state.theta_2
	var w1 = state.omega_1
	var w2 = state.omega_2
	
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
	var new_w1 = (w1 + (dt / 6.0) * (k1[2] + 2*k2[2] + 2*k3[2] + k4[2])) * damping
	var new_w2 = (w2 + (dt / 6.0) * (k1[3] + 2*k2[3] + 2*k3[3] + k4[3])) * damping
	
	return {
		"theta_1": new_t1,
		"theta_2": new_t2,
		"omega_1": new_w1,
		"omega_2": new_w2,
	}

func get_channel_value(avg: float, a1: float, a2: float, angle1: float, angle2: float) -> Color:
	if color_mode.size() > 0 and color_mode[0] == "hsv":
		return get_hsv_color(avg, a1, a2, angle1, angle2)
	else:
		return get_rgb_color(avg, a1, a2, angle1, angle2)

func get_rgb_color(avg: float, a1: float, a2: float, angle1: float, angle2: float) -> Color:
	var channels = []
	for i in range(min(4, color_mode.size())):
		channels.append(parse_color_component(color_mode[i], avg, a1, a2, angle1, angle2, false))
	
	while channels.size() < 4:
		channels.append(255.0)
	
	return Color(channels[0] / 255.0, channels[1] / 255.0, channels[2] / 255.0, channels[3] / 255.0)

func get_hsv_color(avg: float, a1: float, a2: float, angle1: float, angle2: float) -> Color:
	var h = parse_color_component(color_mode[1] if color_mode.size() > 1 else "avg", avg, a1, a2, angle1, angle2, true, 0)
	var s = parse_color_component(color_mode[2] if color_mode.size() > 2 else "avg", avg, a1, a2, angle1, angle2, true, 1)
	var v = parse_color_component(color_mode[3] if color_mode.size() > 3 else "full", avg, a1, a2, angle1, angle2, true, 2)
	
	return Color.from_hsv(h / 360.0, s / 100.0, v / 100.0)

func parse_color_component(mode: String, avg: float, a1: float, a2: float, angle1: float, angle2: float, is_hsv: bool, hsv_component: int = 0) -> float:
	match mode:
		"avg": return avg if not is_hsv else (avg if hsv_component == 2 else (avg * 360.0 / 255.0 if hsv_component == 0 else avg * 100.0 / 255.0))
		"zero": return 0.0
		"full": return 360.0 if (is_hsv and hsv_component == 0) else (100.0 if is_hsv else 255.0)
		"max": return max(a1, a2)
		"min": return min(a1, a2)
		"a1": return a1
		"a2": return a2
		"angle1": return (angle1 * 360.0 / TAU) if (is_hsv and hsv_component == 0) else ((angle1 * 100.0 / TAU) if is_hsv else (angle1 * 255.0 / TAU))
		"angle2": return (angle2 * 360.0 / TAU) if (is_hsv and hsv_component == 0) else ((angle2 * 100.0 / TAU) if is_hsv else (angle2 * 255.0 / TAU))
		_:
			if mode.is_valid_int():
				return float(mode.to_int())
			return avg

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.double_click and event.pressed:
		var local_pos = event.position
		if texture_rect:
			local_pos = texture_rect.get_local_mouse_position()
		
		var x = int(local_pos.x * canvas_size / texture_rect.size.x)
		var y = int(local_pos.y * canvas_size / texture_rect.size.y)
		
		if x >= 0 and x < penduli.size() and y >= 0 and y < penduli[0].size():
			spawn_pendulum(x, y)

func spawn_pendulum(x: int, y: int):
	if not pendulum_scene:
		push_warning("No pendulum scene assigned!")
		return
	
	var p = penduli[x][y]
	var pendulum = pendulum_scene.instantiate() as Pendulum
	
	if pendulum:
		# Set initial conditions from the phase space point
		pendulum.theta_1 = p.theta_1
		pendulum.theta_2 = p.theta_2
		pendulum.omega_1 = p.omega_1
		pendulum.omega_2 = p.omega_2
		
		# Copy physics parameters
		pendulum.mass_1 = mass_1
		pendulum.mass_2 = mass_2
		pendulum.length_1 = length_1
		pendulum.length_2 = length_2
		pendulum.gravity = gravity
		pendulum.damping = damping
		
		# Add to scene tree
		get_tree().root.add_child(pendulum)
		
		# Position the window if it's in a window
		if pendulum.get_parent() is Window:
			var window = pendulum.get_parent() as Window
			window.position = DisplayServer.mouse_get_position()
