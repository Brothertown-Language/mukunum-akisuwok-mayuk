extends Node2D

class_name LevelMap

const path="res://audio/music"

# tile-id vocabulary — the recorded mapping (P2: painter id -> [source_id, atlas_coords, alternative_tile])
# onto the delivered TileSet's sources/atlas-coords/alternatives; every id the
# paint flow uses (wall bitmask 0-15, borders 16-19, corners 20-23).
const TILE_ID_MAPPING:Dictionary = {
	0: [0, Vector2i(0, 0), 0],
	1: [1, Vector2i(0, 0), 0],
	2: [2, Vector2i(0, 0), 0],
	3: [3, Vector2i(0, 0), 0],
	4: [4, Vector2i(0, 0), 0],
	5: [5, Vector2i(0, 0), 0],
	6: [6, Vector2i(0, 0), 0],
	7: [7, Vector2i(0, 0), 0],
	8: [8, Vector2i(0, 0), 0],
	9: [9, Vector2i(0, 0), 0],
	10: [10, Vector2i(0, 0), 0],
	11: [11, Vector2i(0, 0), 0],
	12: [12, Vector2i(0, 0), 0],
	13: [13, Vector2i(0, 0), 0],
	14: [14, Vector2i(0, 0), 0],
	15: [15, Vector2i(0, 0), 0],
	16: [16, Vector2i(0, 0), 0],
	17: [17, Vector2i(0, 0), 0],
	18: [18, Vector2i(0, 0), 0],
	19: [19, Vector2i(0, 0), 0],
	20: [20, Vector2i(0, 0), 0],
	21: [21, Vector2i(0, 0), 0],
	22: [22, Vector2i(0, 0), 0],
	23: [23, Vector2i(0, 0), 0],
}

func _paint(cell:Vector2i, id:int)->void:
	var t:Array = TILE_ID_MAPPING[id]
	map.set_cell(cell, t[0], t[1], t[2])

@onready var die_ps:PackedScene = PackedScenes.DieNode
@onready var portal_ps:PackedScene = PackedScenes.FloorPortal
@onready var warpin_ps:PackedScene = PackedScenes.WarpInAreaDetect
@onready var EnemySparklingFireball:PackedScene = PackedScenes.EnemySparklingFireball

@onready var map:TileMapLayer = $TileMap
@onready var backdrop:TextureRect = $Backdrop
@onready var music:Music = $Music
@onready var repeatTimer:Timer = $AudioRepeatTimer
@onready var itemsGroup = $ItemsGroup
@onready var levelDoneAudio:AudioStreamPlayer = $LevelDone

@onready var enemyTimer:Timer = $EnemyTimer

var level:int = 1
var mg:MazeGenerator
var portals:Array
var randomPortals:Array=[]
var rng:RandomNumberGenerator
var size:Vector2 = Vector2.ZERO
var availableTracks:Array=[]
var challenges:Challenges
var currentChallenge:int=0: set = setCurrentChallenge
var pathFinder:PathFinder
var player:PlayerNode

signal challenge_changed(number)
signal score_add(number)
signal next_level(level)

func _ready():
	load_level_tracks()
	repeatTimer.wait_time=125
	repeatTimer.one_shot=false
	repeatTimer.autostart=true
	repeatTimer.start()

func _physics_process(_delta: float) -> void:
	if dieTracker.chain_completed():
		var inChain:int = dieTracker.in_chain()
		var inChainCount:int = dieTracker.chained_explosions.size()
		dieTracker.chained_explosions.clear()
		if currentChallenge == inChain:
			if dieTracker.endOfChallenges():
				placeExitPortal()
				levelDoneAudio.play()
			nextChallenge()
			emit_signal("score_add", inChainCount*inChain)
		else:
			dieTracker.remaining+=inChain
			add_enemy(true)

	if dieTracker.isDieTime(portals.size()):
		addDie()
		
func portal_path_set(node:Node2D, chase_player:bool=false)->void:
	if node == null:
		print("World path for node: NULL")
		return
	if not "world_path" in node:
		return
	var d:Vector2
	if chase_player:
		d = player.globalPosition
	else:
		d = randomPortal()
	while d == node.global_position:
		d = randomPortal()
	var path: = pathFinder.get_world_path(map, node.global_position, d)
	print("Path3D: "+str(path[0])+" ... "+str(path[-1]))
	node.call("set_world_path", path)
	return

func addDie()->void:
	var portal: = randomPortal()
	
	#make sure landing area is clear
	var warpin:WarpInAreaDetect = warpin_ps.instantiate()
	itemsGroup.add_child(warpin)
	warpin.global_position=portal
	if not warpin.is_empty():
		dieTracker.resetDieTime()
		return
	
	#auto calc value
	var value:int=dieTracker.nextDie(currentChallenge)
	#make sure is valid die request
	if value<1:
		dieTracker.resetDieTime()
		return
	#add die to board
	var die:DieNode = die_ps.instantiate()
	itemsGroup.add_child(die)
	die.add_to_group(Consts.GROUP_DICE)
	die.value=value
	die.global_position=portal
	return
	
func load_level_tracks()->void:
	var f := FileAccess.open(path+"/plist.txt", FileAccess.READ) #,"PLIST NOT FOUND: "+path+"/plist.txt")
		
	while not f.eof_reached():
		var name = f.get_line()
		if name.strip_edges().is_empty():
			continue
		availableTracks.append(path+"/"+name)
	
func randomPortal()->Vector2:
	if randomPortals.is_empty():
		randomPortals = Utils.shuffle(rng, portals)
	return randomPortals.pop_back()

func generate()->void:
	for child in itemsGroup.get_children():
		child.queue_free()
		
	#for random portal selections
	rng = RandomNumberGenerator.new()
	rng.seed=level
	
	#for procgen maze
	mg = MazeGenerator.new()
	mg.rseed=level
	mg.level=level
	mg.generate()
	
	_paint(Vector2i(-1, -1), 20)
	_paint(Vector2i(mg.width, -1), 21)
	_paint(Vector2i(-1, mg.height), 22)
	_paint(Vector2i(mg.width, mg.height), 23)
	
	pathFinder = PathFinder.new(mg.width, mg.height, map.tile_set.tile_size)

	for y in range(0, mg.height):
		for x in range(0, mg.width):
			var cell: = mg.maze[x][y] as MazeGenerator.MazeCell
			var wall: = cell.wall
			
			pathFinder.add_position(Vector2(x, y), not wall.s, not wall.w, not wall.n, not wall.e)
			
			var ix:int = 0			
			if wall.n:
				ix|=1
			if wall.e:
				ix|=2
			if wall.s:
				ix|=4
			if wall.w:
				ix|=8
			
			_paint(Vector2i(x, y), ix)
			
			if y==0:
				_paint(Vector2i(x, -1), 16)
			if y==mg.height-1:
				_paint(Vector2i(x, mg.height), 18)
			if x==0:
				_paint(Vector2i(-1, y), 19)
			if x==mg.width-1:
				_paint(Vector2i(mg.width, y), 17)
				
	for portal in mg.portals:
		if portal is Vector2:
			var world_portal:Vector2
			world_portal = map.map_to_local(portal) # cell center
			portals.append(world_portal)
			
	var floorNumber:int = level % 5
	backdrop.texture = load("res://graphics/floor-tiles/floor"+str(floorNumber)+".png")
	backdrop.global_position=Vector2.ZERO#(64,64)
	backdrop.size.x=map.tile_set.tile_size.x*mg.width
	backdrop.size.y=map.tile_set.tile_size.y*mg.height
	
	size=Vector2(backdrop.size.x, backdrop.size.y)

	music.list.clear()
	music.list.append(availableTracks[level % availableTracks.size()])
	music.play()

	challenges=Challenges.new(level)
	add_child(challenges)
	
	dieTracker.reset(level)
	dieTracker.remaining=challenges.challengeTotalValue
	dieTracker.max_die=challenges.challengeMax
	
	print("Challenge total: "+str(dieTracker.getChallengeTotal()))
	print("Challenges: "+str(challenges.challengeList))
	
	nextChallenge()
	
	for _ix in range(portals.size()/4):
		addDie()
	
func nextChallenge():
	if challenges.challengeList.is_empty():
		self.currentChallenge=0
	else:
		self.currentChallenge=challenges.challengeList.pop_front()
		
func setCurrentChallenge(number:int):
	currentChallenge=number
	emit_signal("challenge_changed", currentChallenge)
	if number<1:
		repeatTimer.stop()
	else:
		repeatTimer.start(0.25)
	numberAudio.stop()
	
func _on_AudioRepeatTimer_timeout() -> void:
	numberAudio.play(currentChallenge)
	repeatTimer.start(60)

func placeExitPortal():
	var random_position:=randomPortal()
	var portal:Node2D=portal_ps.instantiate()
	itemsGroup.add_child(portal)
	portal.global_position=random_position
# warning-ignore:return_value_discarded
	portal.connect("player_in_portal", Callable(self, "on_portal_entered"))

func on_portal_entered():
	emit_signal("next_level", level)
	levelDoneAudio.stop()

func _on_LevelDone_finished() -> void:
	levelDoneAudio.play()

func add_enemy(chase_player:bool=false)->void:
	var node:EnemySparklingFireball = EnemySparklingFireball.instantiate()
	node.hit_points=level/2+1
	node.impulse_scale=level/(level+10.0)*5+(1.0-1.0/(1.0+10.0))*5-4
	var p:Vector2 = randomPortal()
	node.global_position=p
	itemsGroup.add_child(node)
	# warning-ignore:return_value_discarded
	node.connect("need_new_path", Callable(self, "portal_path_set"))
	portal_path_set(node, chase_player)

func _on_EnemyTimer_timeout() -> void:
	if rng.randi()%4999 < min(level, 2000):
		add_enemy()
	enemyTimer.start(4)
