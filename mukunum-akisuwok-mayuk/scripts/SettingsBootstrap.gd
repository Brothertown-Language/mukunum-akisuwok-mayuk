extends Node
## SettingsBootstrap (#46 R-7): the app-entry settings apply. The source's
## application entry (Main.gd) applied the stored settings to the audio
## buses at boot; the port's boot scene is the menu framework, so an
## autoload carries the same semantics: every app start reads the stored
## global-settings.json and drives Master/Music/Fx before any playback.

func _ready() -> void:
	var gs := GameSettings.new()
	Utils.setMasterVolume(gs.volume_master)
	Utils.setMusicVolume(gs.volume_music)
	Utils.setFxVolume(gs.volume_fx)
	print("SettingsBootstrap: master=", gs.volume_master, " music=", gs.volume_music, " fx=", gs.volume_fx, " applied")
