extends Object

class_name HowToPlayText

@export var folder:String = "res://text"

var text:String = ""

func _init() -> void:
	self.load()

func load()->void:
	append_file("how-to-play.bbcode")

func append_file(file:String)->void:
	file = folder + "/" + file
	if not FileAccess.file_exists(file):
		push_warning("MISSING TEXT FILE: "+file)
		return
	var f := FileAccess.open(file, FileAccess.READ)
	if f == null:
		push_warning("BLANK TEXT FILE: "+file)
		return
	if f.eof_reached():
		f.close()
		push_warning("BLANK TEXT FILE: "+file)
		return
	var tmp = f.get_as_text()
	f.close()

	text += tmp
	text += "\n\n"
	
	while text.ends_with("\n\n\n"):
		text = text.substr(0, text.length()-1)
