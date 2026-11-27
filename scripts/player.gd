extends CharacterBody3D

@export var camera_pivot: Node3D
var mobile_input := Vector2.ZERO
var run_held := false
var jump_requested := false
var is_sprinting := false
var gravity: float = 9.8
var walk_speed := 4.4
var run_speed := 7.2
var ground_acceleration := 22.0
var ground_deceleration := 28.0
var air_control := 0.42
var jump_velocity := 5.6
var stamina := 100.0
var stamina_max := 100.0
var stamina_drain_per_second := 19.0
var stamina_regen_per_second := 13.0
var _sprint_recovery_delay := 0.0

func _physics_process(delta: float) -> void:
    var input_vec := mobile_input
    var keys := Vector2(
        float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
        float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    )
    if keys.length() > 0.01:
        input_vec = keys
    input_vec = input_vec.limit_length(1.0)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
        if jump_requested:
            velocity.y = jump_velocity
            jump_requested = false
    if not is_on_floor() and jump_requested:
        jump_requested = false

    var basis := global_basis
    if camera_pivot:
        basis = camera_pivot.global_basis
    var dir := basis * Vector3(input_vec.x, 0, input_vec.y)
    dir.y = 0
    dir = dir.normalized()
    var wants_sprint := run_held or Input.is_key_pressed(KEY_SHIFT)
    var sprinting := wants_sprint and stamina > 0.5 and dir.length_squared() > 0.01
    is_sprinting = sprinting
    if sprinting:
        stamina = maxf(0.0, stamina - stamina_drain_per_second * delta)
        _sprint_recovery_delay = 0.8
    else:
        _sprint_recovery_delay = maxf(0.0, _sprint_recovery_delay - delta)
        if _sprint_recovery_delay <= 0.0:
            stamina = minf(stamina_max, stamina + stamina_regen_per_second * delta)
    var speed := run_speed if sprinting else walk_speed
    var target_horizontal := dir * speed
    var horizontal := Vector3(velocity.x, 0.0, velocity.z)
    var control := ground_acceleration if dir.length_squared() > 0.01 else ground_deceleration
    if not is_on_floor():
        control *= air_control
    horizontal = horizontal.move_toward(target_horizontal, control * delta)
    velocity.x = horizontal.x
    velocity.z = horizontal.z
    if dir.length() > 0.01:
        rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), delta * 8.0)
    move_and_slide()
