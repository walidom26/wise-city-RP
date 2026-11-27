extends Node
## V46: low-volume ambient city sound bed. Kept separate from vehicle audio.
const CITY_STREAM: AudioStream = preload("res://assets/audio/world/city_ambience_loop.wav")
var _player: AudioStreamPlayer

func _ready() -> void:
    _player = AudioStreamPlayer.new()
    _player.name = "CityAmbience"
    var loop_stream := CITY_STREAM.duplicate() as AudioStreamWAV
    loop_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    _player.stream = loop_stream
    _player.volume_db = -25.0
    add_child(_player)
    _player.play()
