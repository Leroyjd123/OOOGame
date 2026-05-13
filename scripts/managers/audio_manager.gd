extends Node

@export var sfx_volume: float = 0.8
@export var music_volume: float = 0.5

var _sfx_streams: Dictionary = {}
var _music_player: AudioStreamPlayer

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)

func register_sfx(sfx_name: String, stream: AudioStream) -> void:
	_sfx_streams[sfx_name] = stream

func play_sfx(sfx_name: String) -> void:
	if not _sfx_streams.has(sfx_name):
		return
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = _sfx_streams[sfx_name]
	player.volume_db = linear_to_db(sfx_volume)
	player.play()
	player.finished.connect(player.queue_free)

func play_music(stream: AudioStream) -> void:
	_music_player.stream = stream
	_music_player.volume_db = linear_to_db(music_volume)
	_music_player.play()

func stop_music() -> void:
	_music_player.stop()
