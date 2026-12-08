extends GameMenuShell

class_name HowToPlayScene

@onready var scroller:ScrollContainer = $VBoxContainer/ScrollContainer
@onready var text_box:RichTextLabel = $VBoxContainer/ScrollContainer/VBoxContainer/bbcode

var scroll_pos:float = 0


func _ready() -> void:
	container = $VBoxContainer
	var text: = HowToPlayText.new()
	text_box.bbcode_enabled=true
	text_box.text=text.text
	menu_music()
	print(text_box.text)

func _physics_process(delta):
	if Input.is_action_pressed("up"):
		scroll_pos-=1000*delta

	if Input.is_action_pressed("down"):
		scroll_pos+=1000*delta

	scroller.scroll_vertical=scroll_pos
	scroll_pos = clamp(scroll_pos, 0, scroller.scroll_vertical+1)
	
	super._physics_process(delta)

func load_text()->void:
	
	return
