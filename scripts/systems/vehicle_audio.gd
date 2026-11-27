extends Node3D
## V46: original procedural audio playback for the active vehicle.
## Audio samples are generated specifically for WISE CITY RP and stored under assets/audio.
const ENGINE_STREAM: AudioStream = preload("res://assets/audio/vehicles/engine_loop.wav")
const BRAKE_STREAM: AudioStream = preload("res://assets/audio/vehicles/brake_squeal.wav")
const SKID_STREAM: AudioStream = preload("res://assets/audio/vehicles/tire_skid_loop.wav")

var _engine: AudioStreamPlayer3D
var _brake: AudioStreamPlayer3D
var _skid: AudioStreamPlayer3D
var _was_braking := false

func _ready() -> void:
    _engine = _make_player("EngineAudio", ENGINE_STREAM, -8.0, true)
    _brake = _make_player("BrakeAudio", BRAKE_STREAM, -13.0, false)
    _skid = _make_player("TireSkidAudio", SKID_STREAM, -10.0, true)

func _make_player(player_name: String, stream_value: AudioStream, volume: float, should_loop: bool) -> AudioStreamPlayer3D:
    var player := AudioStreamPlayer3D.new()
    player.name = player_name
    var configured_stream := stream_value.duplicate() as AudioStreamWAV
    if should_loop:
        configured_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    player.stream = configured_stream
    player.volume_db = volume
    player.max_distance = 55.0
    player.unit_size = 8.0
    add_child(player)
    return player

func _process(_delta: float) -> void:
    var vehicle := get_parent()
    if not is_instance_valid(vehicle):
        return
    var speed := absf(float(vehicle.get("speed")))
    var running := bool(vehicle.get("drive_enabled")) and float(vehicle.get("fuel_percent")) > 0.0
    if running:
        if not _engine.playing:
            _engine.play()
        _engine.pitch_scale = clampf(0.78 + speed / 52.0, 0.78, 1.75)
        _engine.volume_db = lerpf(-15.0, -5.0, clampf(speed / 38.0, 0.0, 1.0))
    elif _engine.playing:
        _engine.stop()

    var braking := (bool(vehicle.get("brake_held")) or bool(vehicle.get("handbrake_held"))) and speed > 7.0
    if braking and not _was_braking and not _brake.playing:
        _brake.play()
    _was_braking = braking

    var skidding := bool(vehicle.get("handbrake_held")) and speed > 9.0
    if skidding:
        if not _skid.playing:
            _skid.play()
        _skid.pitch_scale = clampf(0.82 + speed / 65.0, 0.82, 1.35)
        _skid.volume_db = lerpf(-18.0, -7.0, clampf(speed / 32.0, 0.0, 1.0))
    elif _skid.playing:
        _skid.stop()
