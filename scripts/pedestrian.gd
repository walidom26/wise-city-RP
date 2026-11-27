extends CharacterBody3D
## Lightweight city pedestrian controller. Movement is local presentation only;
## networked players continue to use the authoritative multiplayer path.

var waypoints: Array[Vector3] = []
var waypoint_index := 0
var walk_speed := 1.6
var pause_timer := 0.0
var character_visual: Node3D

func configure(points: Array[Vector3], speed: float, variant: int) -> void:
    waypoints = points
    walk_speed = speed
    if not waypoints.is_empty():
        global_position = waypoints[0]
    character_visual = get_node_or_null("CharacterVisual")
    if character_visual and character_visual.has_method("set_variant"):
        character_visual.call("set_variant", variant)

func _physics_process(delta: float) -> void:
    if waypoints.size() < 2:
        return
    if pause_timer > 0.0:
        pause_timer -= delta
        velocity = Vector3.ZERO
        _set_motion(0.0)
        return
    var target := waypoints[waypoint_index]
    var flat_target := Vector3(target.x, global_position.y, target.z)
    var offset := flat_target - global_position
    if offset.length() < 0.7:
        waypoint_index = (waypoint_index + 1) % waypoints.size()
        pause_timer = 0.25 if waypoint_index % 2 == 0 else 0.0
        return
    var direction := offset.normalized()
    velocity.x = direction.x * walk_speed
    velocity.z = direction.z * walk_speed
    velocity.y = 0.0
    rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 5.0)
    move_and_slide()
    _set_motion(Vector2(velocity.x, velocity.z).length())

func _set_motion(speed: float) -> void:
    if character_visual and character_visual.has_method("set_motion"):
        character_visual.call("set_motion", speed, true)
