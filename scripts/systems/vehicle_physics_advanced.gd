extends Node
class_name VehiclePhysicsAdvanced

signal vehicle_damaged(vehicle_id: int, damage_amount: float, damage_type: String, position: Vector3)
signal tire_burst(vehicle_id: int, tire_index: int)
signal engine_failed(vehicle_id: int)
signal vehicle_flipped(vehicle_id: int)

## Vehicle class configurations
const VEHICLE_CLASSES: Dictionary = {
	"sports": {
		"mass": 1400.0,
		"max_speed": 85.0,
		"engine_torque": 450.0,
		"gear_ratios": [3.5, 2.2, 1.5, 1.1, 0.9, 0.75],
		"final_drive": 3.8,
		"drag_coefficient": 0.28,
		"frontal_area": 2.1,
		"wheelbase": 2.65,
		"track_width": 1.6,
		"cg_height": 0.45,
		"weight_distribution": 0.52, # front bias
		"suspension": {
			"spring_rate": 45000.0,
			"damper_rate": 4500.0,
			"travel": 0.12,
			"anti_roll_bar": 25000.0,
		},
		"tires": {
			"grip_factor": 1.15,
			"load_sensitivity": 0.85,
			"optimal_slip": 0.08,
			"peak_mu": 1.1,
			"slide_mu": 0.75,
		},
		"brake_bias": 0.65,
		"brake_force": 18000.0,
		"steering_lock": 0.65,
		"steering_ratio": 14.0,
		"aero_downforce": 1200.0,
		"diff_type": "lsd",
		"diff_lock": 0.35,
	},
	"sedan": {
		"mass": 1600.0,
		"max_speed": 55.0,
		"engine_torque": 320.0,
		"gear_ratios": [3.8, 2.4, 1.6, 1.2, 1.0, 0.85],
		"final_drive": 4.1,
		"drag_coefficient": 0.32,
		"frontal_area": 2.3,
		"wheelbase": 2.85,
		"track_width": 1.55,
		"cg_height": 0.55,
		"weight_distribution": 0.58,
		"suspension": {
			"spring_rate": 35000.0,
			"damper_rate": 3800.0,
			"travel": 0.15,
			"anti_roll_bar": 18000.0,
		},
		"tires": {
			"grip_factor": 1.0,
			"load_sensitivity": 0.9,
			"optimal_slip": 0.1,
			"peak_mu": 0.95,
			"slide_mu": 0.65,
		},
		"brake_bias": 0.7,
		"brake_force": 15000.0,
		"steering_lock": 0.7,
		"steering_ratio": 16.0,
		"aero_downforce": 0.0,
		"diff_type": "open",
		"diff_lock": 0.0,
	},
	"suv": {
		"mass": 2100.0,
		"max_speed": 50.0,
		"engine_torque": 420.0,
		"gear_ratios": [4.0, 2.5, 1.7, 1.3, 1.0, 0.8],
		"final_drive": 3.9,
		"drag_coefficient": 0.38,
		"frontal_area": 2.8,
		"wheelbase": 2.95,
		"track_width": 1.65,
		"cg_height": 0.75,
		"weight_distribution": 0.55,
		"suspension": {
			"spring_rate": 40000.0,
			"damper_rate": 4200.0,
			"travel": 0.22,
			"anti_roll_bar": 22000.0,
		},
		"tires": {
			"grip_factor": 0.95,
			"load_sensitivity": 0.95,
			"optimal_slip": 0.12,
			"peak_mu": 0.9,
			"slide_mu": 0.6,
		},
		"brake_bias": 0.65,
		"brake_force": 16000.0,
		"steering_lock": 0.75,
		"steering_ratio": 18.0,
		"aero_downforce": 0.0,
		"diff_type": "awd_viscous",
		"diff_lock": 0.15,
	},
	"offroad": {
		"mass": 2300.0,
		"max_speed": 45.0,
		"engine_torque": 480.0,
		"gear_ratios": [4.5, 2.8, 1.9, 1.4, 1.1, 0.85],
		"final_drive": 4.3,
		"drag_coefficient": 0.42,
		"frontal_area": 3.0,
		"wheelbase": 3.0,
		"track_width": 1.7,
		"cg_height": 0.85,
		"weight_distribution": 0.53,
		"suspension": {
			"spring_rate": 30000.0,
			"damper_rate": 3200.0,
			"travel": 0.3,
			"anti_roll_bar": 15000.0,
		},
		"tires": {
			"grip_factor": 0.85,
			"load_sensitivity": 1.0,
			"optimal_slip": 0.15,
			"peak_mu": 0.85,
			"slide_mu": 0.65,
		},
		"brake_bias": 0.6,
		"brake_force": 14000.0,
		"steering_lock": 0.8,
		"steering_ratio": 20.0,
		"aero_downforce": 0.0,
		"diff_type": "awd_locking",
		"diff_lock": 0.5,
	},
	"motorcycle": {
		"mass": 220.0,
		"max_speed": 75.0,
		"engine_torque": 120.0,
		"gear_ratios": [2.8, 1.9, 1.4, 1.1, 0.95, 0.85],
		"final_drive": 3.2,
		"drag_coefficient": 0.35,
		"frontal_area": 0.8,
		"wheelbase": 1.45,
		"track_width": 0.3,
		"cg_height": 0.55,
		"weight_distribution": 0.5,
		"suspension": {
			"spring_rate": 18000.0,
			"damper_rate": 1800.0,
			"travel": 0.12,
			"anti_roll_bar": 0.0,
		},
		"tires": {
			"grip_factor": 1.2,
			"load_sensitivity": 0.8,
			"optimal_slip": 0.06,
			"peak_mu": 1.15,
			"slide_mu": 0.8,
		},
		"brake_bias": 0.7,
		"brake_force": 8000.0,
		"steering_lock": 0.5,
		"steering_ratio": 1.0,
		"aero_downforce": 0.0,
		"diff_type": "chain",
		"diff_lock": 1.0,
	},
	"truck": {
		"mass": 3500.0,
		"max_speed": 40.0,
		"engine_torque": 650.0,
		"gear_ratios": [5.0, 3.0, 2.0, 1.5, 1.2, 1.0],
		"final_drive": 4.5,
		"drag_coefficient": 0.55,
		"frontal_area": 4.0,
		"wheelbase": 3.5,
		"track_width": 1.8,
		"cg_height": 1.1,
		"weight_distribution": 0.6,
		"suspension": {
			"spring_rate": 60000.0,
			"damper_rate": 5500.0,
			"travel": 0.25,
			"anti_roll_bar": 30000.0,
		},
		"tires": {
			"grip_factor": 0.8,
			"load_sensitivity": 1.05,
			"optimal_slip": 0.15,
			"peak_mu": 0.8,
			"slide_mu": 0.55,
		},
		"brake_bias": 0.55,
		"brake_force": 20000.0,
		"steering_lock": 0.6,
		"steering_ratio": 22.0,
		"aero_downforce": 0.0,
		"diff_type": "open",
		"diff_lock": 0.0,
	},
	"emergency": {
		"mass": 1800.0,
		"max_speed": 65.0,
		"engine_torque": 400.0,
		"gear_ratios": [3.6, 2.3, 1.5, 1.15, 0.95, 0.8],
		"final_drive": 3.7,
		"drag_coefficient": 0.33,
		"frontal_area": 2.4,
		"wheelbase": 2.9,
		"track_width": 1.6,
		"cg_height": 0.55,
		"weight_distribution": 0.55,
		"suspension": {
			"spring_rate": 38000.0,
			"damper_rate": 4000.0,
			"travel": 0.16,
			"anti_roll_bar": 20000.0,
		},
		"tires": {
			"grip_factor": 1.05,
			"load_sensitivity": 0.88,
			"optimal_slip": 0.09,
			"peak_mu": 1.0,
			"slide_mu": 0.7,
		},
		"brake_bias": 0.68,
		"brake_force": 17000.0,
		"steering_lock": 0.72,
		"steering_ratio": 15.5,
		"aero_downforce": 100.0,
		"diff_type": "lsd",
		"diff_lock": 0.3,
	},
}

const SURFACE_PROPERTIES: Dictionary = {
	"asphalt": {"grip": 1.0, "rolling_resistance": 0.015, "deformation": 0.0},
	"asphalt_wet": {"grip": 0.65, "rolling_resistance": 0.02, "deformation": 0.0},
	"concrete": {"grip": 0.95, "rolling_resistance": 0.013, "deformation": 0.0},
	"dirt": {"grip": 0.55, "rolling_resistance": 0.04, "deformation": 0.02},
	"dirt_wet": {"grip": 0.35, "rolling_resistance": 0.06, "deformation": 0.04},
	"sand": {"grip": 0.3, "rolling_resistance": 0.08, "deformation": 0.06},
	"gravel": {"grip": 0.5, "rolling_resistance": 0.05, "deformation": 0.03},
	"grass": {"grip": 0.45, "rolling_resistance": 0.05, "deformation": 0.02},
	"grass_wet": {"grip": 0.3, "rolling_resistance": 0.07, "deformation": 0.04},
	"snow": {"grip": 0.2, "rolling_resistance": 0.06, "deformation": 0.03},
	"ice": {"grip": 0.1, "rolling_resistance": 0.01, "deformation": 0.0},
	"metal": {"grip": 0.4, "rolling_resistance": 0.012, "deformation": 0.0},
}

const DAMAGE_THRESHOLDS: Dictionary = {
	"engine": {"minor": 0.2, "major": 0.5, "destroyed": 0.85},
	"transmission": {"minor": 0.15, "major": 0.4, "destroyed": 0.8},
	"suspension": {"minor": 0.25, "major": 0.6, "destroyed": 0.9},
	"tires": {"minor": 0.1, "major": 0.3, "destroyed": 0.5},
	"brakes": {"minor": 0.2, "major": 0.5, "destroyed": 0.85},
	"body": {"minor": 0.1, "major": 0.4, "destroyed": 0.75},
	"aero": {"minor": 0.15, "major": 0.4, "destroyed": 0.8},
}

var _vehicles: Dictionary = {} # vehicle_id -> vehicle_state
var _space_state: PhysicsDirectSpaceState3D

func _ready() -> void:
	_space_state = PhysicsServer.space_get_direct_state(get_world_3d().space)

## Public API

func initialize_vehicle(vehicle_id: int, vehicle_class: String, config_override: Dictionary = {}) -> bool:
	if not VEHICLE_CLASSES.has(vehicle_class):
		push_error("Unknown vehicle class: " + vehicle_class)
		return false
	
	var class_data = VEHICLE_CLASSES[vehicle_class].duplicate(true)
	
	# Apply upgrades
	var engine_level = config_override.get("engine_level", 0)
	var brake_level = config_override.get("brake_level", 0)
	var suspension_level = config_override.get("suspension_level", 0)
	var performance_level = config_override.get("performance_level", 0)
	
	class_data.engine_torque *= 1.0 + engine_level * 0.08 + performance_level * 0.05
	class_data.max_speed *= 1.0 + engine_level * 0.05 + performance_level * 0.04
	class_data.brake_force *= 1.0 + brake_level * 0.1
	class_data.suspension.spring_rate *= 1.0 + suspension_level * 0.06
	class_data.suspension.damper_rate *= 1.0 + suspension_level * 0.05
	class_data.suspension.travel *= 1.0 + suspension_level * 0.03
	class_data.tires.grip_factor *= 1.0 + performance_level * 0.03
	class_data.tires.peak_mu *= 1.0 + performance_level * 0.02
	
	var state: Dictionary = {
		"class": vehicle_class,
		"config": class_data,
		"position": Vector3.ZERO,
		"rotation": Quaternion.IDENTITY,
		"velocity": Vector3.ZERO,
		"angular_velocity": Vector3.ZERO,
		"current_gear": 0,
		"engine_rpm": 0.0,
		"throttle": 0.0,
		"brake": 0.0,
		"handbrake": 0.0,
		"steering": 0.0,
		"wheel_rotation": [0.0, 0.0, 0.0, 0.0], # FL, FR, RL, RR
		"wheel_velocity": [0.0, 0.0, 0.0, 0.0],
		"wheel_slip": [0.0, 0.0, 0.0, 0.0],
		"wheel_load": [0.0, 0.0, 0.0, 0.0],
		"wheel_on_ground": [false, false, false, false],
		"wheel_surface": ["asphalt", "asphalt", "asphalt", "asphalt"],
		"suspension_compression": [0.0, 0.0, 0.0, 0.0],
		"suspension_velocity": [0.0, 0.0, 0.0, 0.0],
		"damage": {
			"engine": 0.0,
			"transmission": 0.0,
			"suspension": 0.0,
			"tires": [0.0, 0.0, 0.0, 0.0],
			"brakes": 0.0,
			"body": 0.0,
			"aero": 0.0,
		},
		"tire_pressure": [1.0, 1.0, 1.0, 1.0],
		"tire_temperature": [20.0, 20.0, 20.0, 20.0],
		"tire_wear": [0.0, 0.0, 0.0, 0.0],
		"abs_active": [false, false, false, false],
		"tcs_active": false,
		"esc_active": false,
		"speed": 0.0,
		"fuel": 100.0,
		"oil_temp": 90.0,
		"water_temp": 90.0,
		"last_update": Time.get_unix_time_from_system(),
	}
	
	_vehicles[vehicle_id] = state
	return true

func update_vehicle(vehicle_id: int, inputs: Dictionary, delta: float) -> Dictionary:
	var state = _vehicles.get(vehicle_id)
	if not state:
		return {"error": "vehicle_not_found"}
	
	var config = state.config
	
	# Inputs
	state.throttle = clampf(inputs.get("throttle", 0.0), 0.0, 1.0)
	state.brake = clampf(inputs.get("brake", 0.0), 0.0, 1.0)
	state.handbrake = clampf(inputs.get("handbrake", 0.0), 0.0, 1.0)
	state.steering = clampf(inputs.get("steering", 0.0), -1.0, 1.0)
	
	# Raycast suspension for each wheel
	_update_suspension(state, delta)
	
	# Calculate wheel loads
	_calculate_wheel_loads(state)
	
	# Engine and drivetrain
	_update_engine_and_drivetrain(state, delta)
	
	# Tire forces (Pacejka simplified)
	_calculate_tire_forces(state, delta)
	
	# Apply forces to vehicle body
	_apply_forces(state, delta)
	
	# Aerodynamics
	_apply_aerodynamics(state, delta)
	
	# Update speed
	state.speed = state.velocity.length()
	
	# Damage simulation
	_update_damage(state, delta)
	
	# Electronic aids (ABS, TCS, ESC)
	_update_electronic_aids(state, delta)
	
	# Tire wear and temperature
	_update_tire_physics(state, delta)
	
	# Fuel consumption
	state.fuel = max(0.0, state.fuel - state.engine_rpm * state.throttle * 0.000001 * delta)
	
	state.last_update = Time.get_unix_time_from_system()
	
	return _get_vehicle_output_state(state)

func _update_suspension(state: Dictionary, delta: float) -> void:
	var config = state.config
	var chassis_transform = Transform3D(state.rotation, state.position)
	
	var wheel_positions = _get_wheel_positions(config)
	var wheel_directions = _get_wheel_directions(config)
	var wheel_radius = _get_wheel_radius(config)
	
	for i in range(4):
		var wheel_pos = chassis_transform * wheel_positions[i]
		var ray_origin = wheel_pos + Vector3(0, config.suspension.travel * 0.5, 0)
		var ray_direction = -Vector3.UP
		var ray_length = config.suspension.travel + wheel_radius
		
		var params = PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * ray_length)
		params.collision_mask = 1 # Ground layer
		params.exclude = [] # Should exclude vehicle body
		
		var result = _space_state.intersect_ray(params)
		
		if result:
			var hit_point = result.position
			var hit_normal = result.normal
			var surface_name = "asphalt"
			if result.collider and result.collider.has_method("get_surface_type"):
				surface_name = result.collider.get_surface_type()
			
			var spring_length = (wheel_pos - hit_point).length()
			var compression = 1.0 - (spring_length / (config.suspension.travel + wheel_radius))
			compression = clampf(compression, 0.0, 1.0)
			
			var prev_compression = state.suspension_compression[i]
			state.suspension_velocity[i] = (compression - prev_compression) / delta
			state.suspension_compression[i] = compression
			state.wheel_on_ground[i] = true
			state.wheel_surface[i] = surface_name
			
			# Store hit point for force application
			state["wheel_hit_point_" + str(i)] = hit_point
			state["wheel_hit_normal_" + str(i)] = hit_normal
		else:
			state.suspension_compression[i] = 0.0
			state.suspension_velocity[i] = 0.0
			state.wheel_on_ground[i] = false
			state.wheel_surface[i] = "air"
			state["wheel_hit_point_" + str(i)] = Vector3.ZERO
			state["wheel_hit_normal_" + str(i)] = Vector3.UP

func _calculate_wheel_loads(state: Dictionary) -> void:
	var config = state.config
	var mass = config.mass
	var g = 9.81
	
	# Static weight distribution
	var front_weight = mass * g * (1.0 - config.weight_distribution) * 0.5
	var rear_weight = mass * g * config.weight_distribution * 0.5
	
	# Weight transfer from acceleration
	var accel_forward = state.velocity.dot(state.rotation * Vector3(0, 0, -1))
	var accel_lateral = state.velocity.dot(state.rotation * Vector3(-1, 0, 0))
	
	var weight_transfer_long = mass * accel_forward * config.cg_height / config.wheelbase
	var weight_transfer_lat = mass * accel_lateral * config.cg_height / config.track_width
	
	state.wheel_load[0] = front_weight - weight_transfer_long * 0.5 - weight_transfer_lat * 0.5 # FL
	state.wheel_load[1] = front_weight - weight_transfer_long * 0.5 + weight_transfer_lat * 0.5 # FR
	state.wheel_load[2] = rear_weight + weight_transfer_long * 0.5 - weight_transfer_lat * 0.5 # RL
	state.wheel_load[3] = rear_weight + weight_transfer_long * 0.5 + weight_transfer_lat * 0.5 # RR
	
	# Suspension forces add to load
	for i in range(4):
		if state.wheel_on_ground[i]:
			var spring_force = config.suspension.spring_rate * state.suspension_compression[i]
			var damper_force = config.suspension.damper_rate * state.suspension_velocity[i]
			state.wheel_load[i] += spring_force + damper_force
	
	# Anti-roll bar
	var roll_diff_front = state.suspension_compression[0] - state.suspension_compression[1]
	var roll_diff_rear = state.suspension_compression[2] - state.suspension_compression[3]
	var anti_roll_front = config.suspension.anti_roll_bar * roll_diff_front
	var anti_roll_rear = config.suspension.anti_roll_bar * roll_diff_rear
	
	state.wheel_load[0] += anti_roll_front * 0.5
	state.wheel_load[1] -= anti_roll_front * 0.5
	state.wheel_load[2] += anti_roll_rear * 0.5
	state.wheel_load[3] -= anti_roll_rear * 0.5
	
	# Clamp to positive
	for i in range(4):
		state.wheel_load[i] = max(100.0, state.wheel_load[i])

func _update_engine_and_drivetrain(state: Dictionary, delta: float) -> void:
	var config = state.config
	
	# Engine RPM from wheel speed (simplified)
	var wheel_radius = _get_wheel_radius(config)[0]
	var avg_wheel_speed = 0.0
	var grounded_wheels = 0
	for i in range(4):
		if state.wheel_on_ground[i]:
			avg_wheel_speed += abs(state.wheel_velocity[i])
			grounded_wheels += 1
	if grounded_wheels > 0:
		avg_wheel_speed /= grounded_wheels
	
	var gear_ratio = config.gear_ratios[clamp(state.current_gear, 0, config.gear_ratios.size() - 1)]
	var final_drive = config.final_drive
	
	var engine_rpm_wheel = (avg_wheel_speed / wheel_radius) * gear_ratio * final_drive * 60.0 / (2.0 * PI)
	
	# Clutch simulation
	if state.throttle > 0.05:
		state.engine_rpm = lerp(state.engine_rpm, max(engine_rpm_wheel, 800.0 + state.throttle * 6000.0), delta * 8.0)
	else:
		state.engine_rpm = lerp(state.engine_rpm, 800.0, delta * 4.0)
	
	# Engine torque curve (simplified)
	var rpm_normalized = clampf((state.engine_rpm - 800.0) / 6200.0, 0.0, 1.0)
	var torque_curve = -4.0 * pow(rpm_normalized - 0.5, 2) + 1.0 # Parabolic peak at 50%
	torque_curve = max(0.15, torque_curve)
	
	var engine_torque = config.engine_torque * torque_curve * state.throttle
	
	# Engine braking
	if state.throttle < 0.05 and state.speed > 1.0:
		engine_torque -= config.engine_torque * 0.15 * (1.0 - state.throttle)
	
	# Damage effects on engine
	var engine_damage = state.damage.engine
	if engine_damage > DAMAGE_THRESHOLDS.engine.minor:
		engine_torque *= 1.0 - engine_damage * 0.6
	if engine_damage > DAMAGE_THRESHOLDS.engine.destroyed:
		engine_torque = 0.0
		engine_failed.emit(vehicle_id)
	
	# Transmission damage
	var trans_damage = state.damage.transmission
	if trans_damage > DAMAGE_THRESHOLDS.transmission.major:
		engine_torque *= 0.7
	
	# Wheel torque distribution based on diff type
	var wheel_torques = [0.0, 0.0, 0.0, 0.0]
	var diff_type = config.diff_type
	var diff_lock = config.diff_lock
	
	if diff_type == "fwd" or diff_type == "open":
		# Front wheel drive
		wheel_torques[0] = engine_torque * 0.5
		wheel_torques[1] = engine_torque * 0.5
	elif diff_type == "rwd":
		wheel_torques[2] = engine_torque * 0.5
		wheel_torques[3] = engine_torque * 0.5
	elif diff_type == "awd_viscous":
		wheel_torques[0] = engine_torque * 0.3
		wheel_torques[1] = engine_torque * 0.3
		wheel_torques[2] = engine_torque * 0.2
		wheel_torques[3] = engine_torque * 0.2
	elif diff_type == "awd_locking":
		var total_torque = engine_torque
		var front_bias = 0.5
		wheel_torques[0] = total_torque * front_bias * 0.5
		wheel_torques[1] = total_torque * front_bias * 0.5
		wheel_torques[2] = total_torque * (1.0 - front_bias) * 0.5
		wheel_torques[3] = total_torque * (1.0 - front_bias) * 0.5
		
		# Locking diff - transfer torque to wheels with grip
		var front_slip = max(state.wheel_slip[0], state.wheel_slip[1])
		var rear_slip = max(state.wheel_slip[2], state.wheel_slip[3])
		if front_slip > rear_slip + 0.1:
			# Transfer to rear
			var transfer = (front_slip - rear_slip) * diff_lock * total_torque * 0.2
			wheel_torques[0] -= transfer * 0.5
			wheel_torques[1] -= transfer * 0.5
			wheel_torques[2] += transfer * 0.5
			wheel_torques[3] += transfer * 0.5
		elif rear_slip > front_slip + 0.1:
			var transfer = (rear_slip - front_slip) * diff_lock * total_torque * 0.2
			wheel_torques[2] -= transfer * 0.5
			wheel_torques[3] -= transfer * 0.5
			wheel_torques[0] += transfer * 0.5
			wheel_torques[1] += transfer * 0.5
	elif diff_type == "lsd":
		# Limited slip differential
		wheel_torques[0] = engine_torque * 0.5
		wheel_torques[1] = engine_torque * 0.5
		# Bias torque to wheel with more grip
		var slip_diff = state.wheel_slip[0] - state.wheel_slip[1]
		if abs(slip_diff) > 0.05:
			var bias = diff_lock * abs(slip_diff) * engine_torque * 0.3
			if slip_diff > 0:
				wheel_torques[0] -= bias
				wheel_torques[1] += bias
			else:
				wheel_torques[0] += bias
				wheel_torques[1] -= bias
	
	# Apply brake torque
	var brake_force = config.brake_force * state.brake
	var brake_bias = config.brake_bias
	
	if state.handbrake > 0.5:
		# Handbrake only on rear
		wheel_torques[2] -= brake_force * state.handbrake
		wheel_torques[3] -= brake_force * state.handbrake
	else:
		wheel_torques[0] -= brake_force * brake_bias * 0.5
		wheel_torques[1] -= brake_force * brake_bias * 0.5
		wheel_torques[2] -= brake_force * (1.0 - brake_bias) * 0.5
		wheel_torques[3] -= brake_force * (1.0 - brake_bias) * 0.5
	
	# Damage effects on brakes
	var brake_damage = state.damage.brakes
	if brake_damage > DAMAGE_THRESHOLDS.brakes.minor:
		for i in range(4):
			wheel_torques[i] *= 1.0 - brake_damage * 0.5
	
	# Store for tire force calculation
	state.wheel_torque = wheel_torques

func _calculate_tire_forces(state: Dictionary, delta: float) -> void:
	var config = state.config
	var wheel_radius = _get_wheel_radius(config)
	
	for i in range(4):
		if not state.wheel_on_ground[i]:
			state.wheel_slip[i] = 0.0
			state.wheel_velocity[i] = 0.0
			continue
		
		var surface_props = SURFACE_PROPERTIES.get(state.wheel_surface[i], SURFACE_PROPERTIES.asphalt)
		var tire_config = config.tires
		
		# Wheel velocity in vehicle space
		var wheel_vel_vehicle = state.velocity.length() * cos(state.steering * config.steering_lock * (i < 2 ? 1.0 : 0.0))
		
		# Longitudinal slip
		var wheel_omega = state.wheel_velocity[i] / wheel_radius[i]
		var vehicle_speed = state.velocity.length()
		var slip_ratio = 0.0
		
		if vehicle_speed > 0.1:
			slip_ratio = (wheel_omega * wheel_radius[i] - vehicle_speed) / vehicle_speed
		elif wheel_omega > 0.1:
			slip_ratio = 1.0
		
		# Lateral slip (simplified)
		var slip_angle = 0.0
		if i < 2: # Front wheels
			slip_angle = state.steering * config.steering_lock - atan2(state.angular_velocity.y * config.wheelbase * 0.5, max(vehicle_speed, 0.1))
		else:
			slip_angle = -atan2(state.angular_velocity.y * config.wheelbase * 0.5, max(vehicle_speed, 0.1))
		
		# Combined slip
		var total_slip = sqrt(slip_ratio * slip_ratio + slip_angle * slip_angle)
		state.wheel_slip[i] = total_slip
		
		# Pacejka simplified: F = D * sin(C * arctan(B * slip - E * (B * slip - arctan(B * slip))))
		# Simplified to: F = peak_mu * sin(1.5 * arctan(optimal_slip * slip / peak_mu))
		
		var load = state.wheel_load[i]
		var load_factor = pow(load / (config.mass * 9.81 * 0.25), tire_config.load_sensitivity)
		var peak_mu = tire_config.peak_mu * load_factor * surface_props.grip * state.tire_pressure[i] * (1.0 - state.damage.tires[i] * 0.8)
		var slide_mu = tire_config.slide_mu * load_factor * surface_props.grip * state.tire_pressure[i] * (1.0 - state.damage.tires[i] * 0.8)
		var optimal_slip = tire_config.optimal_slip
		
		# Longitudinal force
		var Fx = 0.0
		if abs(slip_ratio) < optimal_slip:
			Fx = peak_mu * load * sin(1.5 * atan(slip_ratio / optimal_slip * PI))
		else:
			Fx = slide_mu * load * sign(slip_ratio) * (1.0 - (abs(slip_ratio) - optimal_slip) * 0.5)
		
		# Lateral force
		var Fy = 0.0
		if abs(slip_angle) < optimal_slip:
			Fy = peak_mu * load * sin(1.5 * atan(slip_angle / optimal_slip * PI))
		else:
			Fy = slide_mu * load * sign(slip_angle) * (1.0 - (abs(slip_angle) - optimal_slip) * 0.5)
		
		# Combine forces (friction circle)
		var total_force = sqrt(Fx * Fx + Fy * Fy)
		var max_force = peak_mu * load
		if total_force > max_force:
			var scale = max_force / total_force
			Fx *= scale
			Fy *= scale
		
		# Apply tire damage effects
		if state.damage.tires[i] > DAMAGE_THRESHOLDS.tires.destroyed:
			# Tire burst
			Fx = 0.0
			Fy = 0.0
			if not state.tire_burst_emitted:
				tire_burst.emit(vehicle_id, i)
				state.tire_burst_emitted = true
		
		# Convert to world forces
		var wheel_forward = state.rotation * Vector3(0, 0, -1)
		var wheel_right = state.rotation * Vector3(-1, 0, 0)
		
		if i < 2: # Front wheels steer
			var steer_angle = state.steering * config.steering_lock
			wheel_forward = wheel_forward.rotated(Vector3.UP, steer_angle)
			wheel_right = wheel_right.rotated(Vector3.UP, steer_angle)
		
		var force_world = wheel_forward * Fx + wheel_right * Fy
		
		# Add suspension force
		var suspension_force = Vector3.UP * (config.suspension.spring_rate * state.suspension_compression[i] + config.suspension.damper_rate * state.suspension_velocity[i])
		
		# Rolling resistance
		var rolling_resistance = -state.velocity.normalized() * load * surface_props.rolling_resistance * wheel_radius[i]
		if state.velocity.length() < 0.1:
			rolling_resistance = Vector3.ZERO
		
		state["tire_force_" + str(i)] = force_world + suspension_force + rolling_resistance
		state["tire_force_point_" + str(i)] = state["wheel_hit_point_" + str(i)]
		
		# Update wheel angular velocity
		var torque = state.wheel_torque[i] - Fx * wheel_radius[i] - sign(state.wheel_velocity[i]) * load * surface_props.rolling_resistance * wheel_radius[i]
		var wheel_inertia = 2.0 # kg*m^2 approximate
		state.wheel_velocity[i] += torque / wheel_inertia * delta
		
		# Clamp wheel speed
		var max_wheel_speed = config.max_speed * 1.2 / wheel_radius[i]
		state.wheel_velocity[i] = clampf(state.wheel_velocity[i], -max_wheel_speed, max_wheel_speed)

func _apply_forces(state: Dictionary, delta: float) -> void:
	var total_force = Vector3.ZERO
	var total_torque = Vector3.ZERO
	var com = state.position + state.rotation * Vector3(0, state.config.cg_height, 0)
	
	for i in range(4):
		if state.wheel_on_ground[i]:
			var force = state["tire_force_" + str(i)]
			var point = state["tire_force_point_" + str(i)]
			
			total_force += force
			total_torque += (point - com).cross(force)
	
	# Apply to velocity (simplified integration)
	var mass = state.config.mass
	state.velocity += total_force / mass * delta
	
	# Angular acceleration
	var inertia_tensor = _calculate_inertia_tensor(state.config)
	var angular_accel = inertia_tensor.inverse() * total_torque
	state.angular_velocity += angular_accel * delta
	
	# Damping
	state.velocity *= 0.999
	state.angular_velocity *= 0.98
	
	# Update position and rotation
	state.position += state.velocity * delta
	var rot_quat = Quaternion(state.angular_velocity * delta)
	state.rotation = (rot_quat * state.rotation).normalized()
	
	# Ground collision - prevent sinking
	if state.position.y < state.config.cg_height:
		state.position.y = state.config.cg_height
		if state.velocity.y < 0:
			state.velocity.y = 0

func _apply_aerodynamics(state: Dictionary, delta: float) -> void:
	var config = state.config
	var speed = state.velocity.length()
	if speed < 5.0:
		return
	
	var drag_force = 0.5 * 1.225 * config.drag_coefficient * config.frontal_area * speed * speed
	var drag_direction = -state.velocity.normalized()
	state.velocity += drag_direction * drag_force / config.mass * delta
	
	# Downforce
	var downforce = 0.5 * 1.225 * config.aero_downforce * speed * speed / config.mass * 9.81
	state.velocity.y -= downforce * delta
	
	# Aero damage
	if state.damage.aero > DAMAGE_THRESHOLDS.aero.major:
		drag_force *= 1.5 # Damaged aero creates more drag

func _update_damage(state: Dictionary, delta: float) -> void:
	# Engine wear from high RPM
	if state.engine_rpm > 6000.0:
		state.damage.engine += (state.engine_rpm - 6000.0) / 10000.0 * delta * 0.001
	
	# Transmission wear from aggressive shifting
	# Would need shift events
	
	# Brake wear
	if state.brake > 0.5 and state.speed > 10.0:
		state.damage.brakes += state.brake * delta * 0.0001
	
	# Tire wear from slip
	for i in range(4):
		if state.wheel_on_ground[i] and state.wheel_slip[i] > 0.15:
			state.damage.tires[i] += state.wheel_slip[i] * delta * 0.0002
			state.tire_wear[i] += state.wheel_slip[i] * delta * 0.00005
	
	# Clamp damage
	for key in state.damage:
		if key == "tires":
			for j in range(4):
				state.damage.tires[j] = clampf(state.damage.tires[j], 0.0, 1.0)
		else:
			state.damage[key] = clampf(state.damage[key], 0.0, 1.0)

func _update_electronic_aids(state: Dictionary, delta: float) -> void:
	var config = state.config
	
	# ABS
	for i in range(4):
		if state.wheel_on_ground[i] and state.brake > 0.3:
			if state.wheel_slip[i] > 0.4 && state.wheel_velocity[i] < 5.0:
				# Wheel locking - reduce brake pressure
				state.abs_active[i] = true
				# In real implementation, this would modulate brake pressure
			else:
				state.abs_active[i] = false
		else:
			state.abs_active[i] = false
	
	# TCS (Traction Control)
	if state.throttle > 0.5 && max(state.wheel_slip[0], state.wheel_slip[1]) > 0.3:
		state.tcs_active = true
		# Would reduce engine torque
	else:
		state.tcs_active = false
	
	# ESC (Electronic Stability Control)
	var target_yaw_rate = state.steering * config.steering_lock * state.speed / config.wheelbase
	var yaw_error = state.angular_velocity.y - target_yaw_rate
	if abs(yaw_error) > 0.5 && state.speed > 10.0:
		state.esc_active = true
		# Would apply selective braking
	else:
		state.esc_active = false

func _update_tire_physics(state: Dictionary, delta: float) -> void:
	for i in range(4):
		if state.wheel_on_ground[i]:
			# Tire temperature increases with slip and load
			var slip_heat = state.wheel_slip[i] * state.wheel_load[i] * 0.001
			var brake_heat = state.brake * 0.5 if i >= 2 else 0.0 # Rear brakes
			state.tire_temperature[i] += (slip_heat + brake_heat) * delta
			
			# Cooling
			state.tire_temperature[i] = lerp(state.tire_temperature[i], 20.0, delta * 0.02)
			
			# Optimal temperature range
			var temp_factor = 1.0 - abs(state.tire_temperature[i] - 80.0) / 100.0
			temp_factor = clampf(temp_factor, 0.7, 1.0)
			# This would multiply grip
			state.tire_temp_factor = temp_factor
		else:
			state.tire_temperature[i] = lerp(state.tire_temperature[i], 20.0, delta * 0.05)

func apply_collision_damage(vehicle_id: int, impact_velocity: Vector3, impact_point: Vector3, impact_normal: Vector3, other_mass: float) -> void:
	var state = _vehicles.get(vehicle_id)
	if not state:
		return
	
	var config = state.config
	var impact_speed = impact_velocity.length()
	
	if impact_speed < 5.0:
		return
	
	# Damage based on kinetic energy
	var kinetic_energy = 0.5 * config.mass * impact_speed * impact_speed
	var damage_factor = kinetic_energy / 500000.0 # Normalize
	
	# Distribute damage based on impact point
	var local_impact = state.rotation.inverse() * (impact_point - state.position)
	
	# Front/rear
	if local_impact.z < -config.wheelbase * 0.3:
		# Front impact
		state.damage.engine += damage_factor * 0.4
		state.damage.body += damage_factor * 0.6
		state.damage.aero += damage_factor * 0.3
		state.damage.suspension += damage_factor * 0.3
		state.damage.tires[0] += damage_factor * 0.2
		state.damage.tires[1] += damage_factor * 0.2
	elif local_impact.z > config.wheelbase * 0.3:
		# Rear impact
		state.damage.transmission += damage_factor * 0.3
		state.damage.body += damage_factor * 0.5
		state.damage.tires[2] += damage_factor * 0.15
		state.damage.tires[3] += damage_factor * 0.15
	else:
		# Side impact
		state.damage.body += damage_factor * 0.7
		state.damage.suspension += damage_factor * 0.4
		if local_impact.x < 0:
			state.damage.tires[0] += damage_factor * 0.25
			state.damage.tires[2] += damage_factor * 0.25
		else:
			state.damage.tires[1] += damage_factor * 0.25
			state.damage.tires[3] += damage_factor * 0.25
	
	# Check for flip
	if abs(state.rotation.x) > 1.2 || abs(state.rotation.z) > 1.2:
		vehicle_flipped.emit(vehicle_id)
	
	vehicle_damaged.emit(vehicle_id, damage_factor, "collision", impact_point)

func repair_vehicle(vehicle_id: int, repair_type: String = "full") -> void:
	var state = _vehicles.get(vehicle_id)
	if not state:
		return
	
	if repair_type == "full" or repair_type == "engine":
		state.damage.engine = 0.0
	if repair_type == "full" or repair_type == "transmission":
		state.damage.transmission = 0.0
	if repair_type == "full" or repair_type == "suspension":
		state.damage.suspension = 0.0
	if repair_type == "full" or repair_type == "tires":
		for i in range(4):
			state.damage.tires[i] = 0.0
			state.tire_wear[i] = 0.0
			state.tire_pressure[i] = 1.0
	if repair_type == "full" or repair_type == "brakes":
		state.damage.brakes = 0.0
	if repair_type == "full" or repair_type == "body":
		state.damage.body = 0.0
	if repair_type == "full" or repair_type == "aero":
		state.damage.aero = 0.0

func get_vehicle_state(vehicle_id: int) -> Dictionary:
	var state = _vehicles.get(vehicle_id)
	if not state:
		return {}
	return _get_vehicle_output_state(state)

func _get_vehicle_output_state(state: Dictionary) -> Dictionary:
	return {
		"position": state.position,
		"rotation": state.rotation,
		"velocity": state.velocity,
		"angular_velocity": state.angular_velocity,
		"speed": state.speed,
		"engine_rpm": state.engine_rpm,
		"current_gear": state.current_gear,
		"throttle": state.throttle,
		"brake": state.brake,
		"handbrake": state.handbrake,
		"steering": state.steering,
		"wheel_slip": state.wheel_slip.duplicate(),
		"wheel_on_ground": state.wheel_on_ground.duplicate(),
		"wheel_surface": state.wheel_surface.duplicate(),
		"suspension_compression": state.suspension_compression.duplicate(),
		"damage": state.damage.duplicate(true),
		"tire_pressure": state.tire_pressure.duplicate(),
		"tire_temperature": state.tire_temperature.duplicate(),
		"tire_wear": state.tire_wear.duplicate(),
		"abs_active": state.abs_active.duplicate(),
		"tcs_active": state.tcs_active,
		"esc_active": state.esc_active,
		"fuel": state.fuel,
		"oil_temp": state.oil_temp,
		"water_temp": state.water_temp,
	}

func _get_wheel_positions(config: Dictionary) -> Array[Vector3]:
	var wb = config.wheelbase
	var tw = config.track_width
	return [
		Vector3(-tw * 0.5, 0, wb * 0.5),  # FL
		Vector3(tw * 0.5, 0, wb * 0.5),   # FR
		Vector3(-tw * 0.5, 0, -wb * 0.5), # RL
		Vector3(tw * 0.5, 0, -wb * 0.5),  # RR
	]

func _get_wheel_directions(config: Dictionary) -> Array[Vector3]:
	return [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN]

func _get_wheel_radius(config: Dictionary) -> Array[float]:
	# Different radius per vehicle class
	match config.class:
		"motorcycle": return [0.32, 0.32, 0.3, 0.3]
		"truck": return [0.5, 0.5, 0.5, 0.5]
		"offroad": return [0.4, 0.4, 0.4, 0.4]
		_: return [0.34, 0.34, 0.34, 0.34]

func _calculate_inertia_tensor(config: Dictionary) -> Basis:
	var m = config.mass
	var wb = config.wheelbase
	var tw = config.track_width
	var h = config.cg_height
	
	# Simplified inertia tensor for rectangular prism
	var Ixx = m * (tw * tw + h * h) / 12.0
	var Iyy = m * (wb * wb + tw * tw) / 12.0
	var Izz = m * (wb * wb + h * h) / 12.0
	
	return Basis(Vector3(Ixx, 0, 0), Vector3(0, Iyy, 0), Vector3(0, 0, Izz))

func set_vehicle_position(vehicle_id: int, position: Vector3, rotation: Quaternion) -> void:
	var state = _vehicles.get(vehicle_id)
	if state:
		state.position = position
		state.rotation = rotation
		state.velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO

func remove_vehicle(vehicle_id: int) -> void:
	_vehicles.erase(vehicle_id)
