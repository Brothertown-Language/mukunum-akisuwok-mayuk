extends Node2D

"""
I exist solely to stop issues with the dreaded 'already loaded' packed scene errors
"""

class_name PackedScenesScript

const FadeOutIn:PackedScene = preload("res://nodes/FadeOutIn.tscn")

const SelectGameSlot:PackedScene = preload("res://scenes/menus/slot_select/slot_select.tscn")
const HowToPlay:PackedScene = preload("res://scenes/menus/how_to_play/how_to_play.tscn")
const OptionsMenu:PackedScene = preload("res://scenes/menus/options/options_menu.tscn")
const AboutMenu:PackedScene = preload("res://scenes/menus/about/about_menu.tscn")

const PlayerFireball:PackedScene = preload("res://player/PlayerFireball.tscn")
const DieExplosion:PackedScene = preload("res://nodes/DieExplosion.tscn")

const DieNode:PackedScene =  preload("res://nodes/DieNode.tscn")

const LevelMap:PackedScene = preload("res://levels/LevelMap.tscn")
const Player:PackedScene = preload("res://player/Player.tscn")

const FloorPortal:PackedScene = preload("res://nodes/FloorPortal.tscn")
const WarpInAreaDetect:PackedScene = preload("res://nodes/WarpInAreaDetect.tscn")
const EnemySparklingFireball:PackedScene = preload("res://enemies/EnemySparklingFireball.tscn")

const SoundFx:PackedScene = preload("res://audio/SoundFx.tscn")
