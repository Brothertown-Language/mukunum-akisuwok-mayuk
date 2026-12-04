extends Node

class_name Music

# Per-level track cycling is game-owned; playback and the bus relationship
# ride the template's ProjectMusicController (#33 R-5).
var list: = Array()

var volume_db:float = 0.0

var ix: = 0

func _ready() -> void:
	pass

func play():
	var count:int = list.size()
	if (count<1):
		print_debug("NO MUSIC TO PLAY")
		return
	_play_track(load(list[ix]) as AudioStream)
	ix = (ix+1)%count

func _play_track(stream:AudioStream)->void:
	if stream == null:
		return
	ProjectMusicController.play_stream(stream)
	var player:AudioStreamPlayer = ProjectMusicController.music_stream_player
	if player != null and is_instance_valid(player):
		player.volume_db = volume_db

func stop():
	ProjectMusicController.stop()

func _on_Channel_1_finished():
	pass
