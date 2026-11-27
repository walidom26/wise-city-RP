extends Node3D
## WISE CITY RP — world weather presentation layer.
## Lightweight GPU precipitation that follows the local player/camera.
## Gameplay weather remains server-authoritative; this script only renders it.

var follow_target: Node3D
var world_environment: WorldEnvironment
var rain_particles: GPUParticles3D
var snow_particles: GPUParticles3D
var mist_particles: GPUParticles3D
var _base_fog_density := 0.0
var _effects_enabled := true
var _current_weather := "clear"

func configure(target: Node3D, environment_node: WorldEnvironment) -> void:
	follow_target = target
	world_environment = environment_node
	if is_instance_valid(world_environment) and world_environment.environment:
		_base_fog_density = world_environment.environment.fog_density
	_build_precipitation()

func _build_precipitation() -> void:
	rain_particles = _make_particles("Rain", 1800, 1.25, Vector3(24.0, 12.0, 24.0), Vector3(0.0, -1.0, 0.0), 22.0, 30.0, Vector3(0.035, 0.62, 0.0), Color(0.66, 0.77, 0.92, 0.52))
	snow_particles = _make_particles("Snow", 850, 5.0, Vector3(24.0, 12.0, 24.0), Vector3(0.0, -1.0, 0.0), 1.4, 3.2, Vector3(0.12, 0.12, 0.12), Color(0.91, 0.96, 1.0, 0.94))
	mist_particles = _make_particles("StormMist", 160, 7.0, Vector3(22.0, 5.0, 22.0), Vector3(-0.3, -0.15, 0.0), 0.25, 0.8, Vector3(0.65, 0.65, 0.65), Color(0.63, 0.70, 0.77, 0.16))

func _make_particles(label: String, count: int, lifetime_seconds: float, extents: Vector3, direction_vector: Vector3, speed_min: float, speed_max: float, quad_size: Vector3, tint: Color) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = label
	particles.amount = count
	particles.lifetime = lifetime_seconds
	particles.explosiveness = 0.0
	particles.randomness = 0.35
	particles.local_coords = true
	particles.emitting = false
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = extents
	process.direction = direction_vector
	process.spread = 7.0 if label == "Rain" else 24.0
	process.initial_velocity_min = speed_min
	process.initial_velocity_max = speed_max
	process.gravity = Vector3(0.0, -1.0 if label == "Rain" else -0.25, 0.0)
	process.scale_min = 0.75
	process.scale_max = 1.25
	particles.process_material = process
	var quad := QuadMesh.new()
	quad.size = Vector2(quad_size.x, quad_size.y)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = tint
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.no_depth_test = false
	quad.material = material
	particles.draw_pass_1 = quad
	add_child(particles)
	return particles

func set_weather(weather: String, effects_enabled: bool = true) -> void:
	_current_weather = weather.to_lower()
	_effects_enabled = effects_enabled
	var rain_on := _effects_enabled and _current_weather in ["rain", "storm"]
	var snow_on := _effects_enabled and _current_weather == "snow"
	var mist_on := _effects_enabled and _current_weather in ["fog", "storm"]
	if is_instance_valid(rain_particles):
		rain_particles.emitting = rain_on
	if is_instance_valid(snow_particles):
		snow_particles.emitting = snow_on
	if is_instance_valid(mist_particles):
		mist_particles.emitting = mist_on
	if is_instance_valid(world_environment) and world_environment.environment:
		var env := world_environment.environment
		env.fog_enabled = _effects_enabled and _current_weather in ["fog", "storm"]
		match _current_weather:
			"fog":
				env.fog_density = 0.028
				env.fog_light_color = Color(0.66, 0.72, 0.75)
			"storm":
				env.fog_density = 0.012
				env.fog_light_color = Color(0.40, 0.47, 0.56)
			_:
				env.fog_density = _base_fog_density

func _process(_delta: float) -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position + Vector3(0.0, 7.0, 0.0)
