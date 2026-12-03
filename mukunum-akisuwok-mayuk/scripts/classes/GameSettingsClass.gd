extends Object

class_name GameSettings

@export var folder:String = "user://"

var volume_master:int
var volume_fx:int
var volume_music:int

var keys:Array = ["volume_master", "volume_fx", "volume_music"]

func _init() -> void:
	self.load()

func file()->String:
	return folder+"/global-settings.json"
	
func save()->void:
	var f := FileAccess.open(file(), FileAccess.WRITE)
	if f == null:
		return
	f.store_line(JSON.new().stringify(self._dictionary()))
	f.close()
	
func load()->void:
	volume_master = 100
	volume_fx = 75
	volume_music = 10
	if not FileAccess.file_exists(file()):
		save()
		return
	var f := FileAccess.open(file(), FileAccess.READ)
	if f == null:
		push_warning("BLANK SAVE FILE")
		save()
		return
	if f.eof_reached():
		f.close()
		push_warning("BLANK SAVE FILE")
		save()
		return
	var test_json_conv = JSON.new()
	test_json_conv.parse(f.get_line())
	var json = test_json_conv.get_data()
	f.close()
	if typeof(json) != TYPE_DICTIONARY:
		push_warning("BAD SAVE FILE")
		save()
		return
	for key in json.keys():
		if key in self:
			self[key]=json[key]
			
	volume_master = clamp(volume_master, 0, 100)
	volume_fx = clamp(volume_fx, 0, 100)
	volume_music = clamp(volume_music, 0, 100)

func _dictionary() -> Dictionary:
	var d: = Dictionary()
	for key in keys:
		d[key]=self.get(key)
	return d
