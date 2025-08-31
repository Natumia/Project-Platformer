@tool
extends Node2D
class_name MapController

const PLAYER = preload("res://assets/actors/player/player.tscn")
const CHECKPOINT_SOUND = preload("res://assets/objects/checkpoint/Power_up_22.wav")
const CHECKPOINT = preload("res://assets/objects/checkpoint/checkpoint.tscn")
const CLEAR_FANFARE = preload("res://assets/objects/finish-flag/Repeating Scifi Beam_2.wav")
const FINISH_FLAG = preload("res://assets/objects/finish-flag/finish_flag.tscn")

@export var editor_initialized: bool = false # BUG: I want this to not be an export. It shouldn't be an option.

var current_player: CharacterBody2D = null

@export var level_bgm: AudioStream
@export_range(0.0, 1.0, 0.01) var bgm_volume: float = 1.0

@export var next_level: PackedScene
@export var respawn_point: Marker2D

@export var finish_flag: Area2D
@export var death_area: Area2D

@export var checkpoint: Area2D
var has_checkpoint: bool = false

@export var camera: Camera2D


func editor_build() -> void:
	respawn_point = editor_spawn_node(Marker2D.new(), "RespawnPoint")
	camera = editor_spawn_node(Camera2D.new(), "Camera")
	death_area = editor_spawn_node(Area2D.new(), "DeathArea")
	editor_set_collision(death_area)
	
	finish_flag = FINISH_FLAG.instantiate()
	editor_spawn_node(finish_flag, "Checkpoint")
	editor_set_collision(finish_flag)
	
	checkpoint = CHECKPOINT.instantiate()
	editor_spawn_node(checkpoint, "Checkpoint")
	editor_set_collision(checkpoint)
	
	editor_spawn_node(TileMapLayer.new(), "TileMapLayer")
	editor_spawn_node(Node2D.new(), "Collectibles")
	editor_spawn_node(Node2D.new(), "Blocks")
	editor_spawn_node(Node2D.new(), "Enemies")
	
	editor_initialized = true


func editor_set_collision(input_node: Node) -> void:
	input_node.set_collision_layer_value(1, false)
	input_node.set_collision_mask_value(1, false)
	input_node.set_collision_mask_value(2, true)


func editor_spawn_node(input_node: Node, input_name: String) -> Node:
	add_child(input_node)
	input_node.owner = self
	input_node.name = input_name
	return input_node


func _ready() -> void:
	if Engine.is_editor_hint():
		if editor_initialized:
			return
		
		editor_build()
	else:
		MusicPlayer.play_song(level_bgm, bgm_volume)
		current_player = get_tree().get_first_node_in_group("Player")
		if current_player:
			current_player.player_died.connect(respawn_player) # TODO: Replace with a respawn signal from death anim
		else:
			respawn_player()
		
		if death_area:
			death_area.body_entered.connect(death_area_respawn)
		
		if checkpoint:
			checkpoint.body_entered.connect(obtain_checkpoint)
		
		if finish_flag:
			finish_flag.body_entered.connect(clear_level)


func respawn_player() -> void:
	if current_player:
		current_player.queue_free()
	
	var target_position: Vector2 = Vector2.ZERO
	if has_checkpoint:
		target_position = checkpoint.global_position
	elif respawn_point:
		target_position = respawn_point.global_position
	
	spawn_player.call_deferred(target_position)


func spawn_player(target_position: Vector2 = Vector2.ZERO) -> void:
	var new_player = PLAYER.instantiate()
	add_child(new_player)
	new_player.global_position = target_position
	current_player = new_player
	current_player.player_died.connect(respawn_player)
	current_player.health.health_changed.connect(UserInterface.update_health)
	current_player.health.health_changed.emit(current_player.health.current_health)
	if camera:
		var new_remote = RemoteTransform2D.new()
		new_player.add_child(new_remote)
		new_remote.set_remote_node(camera.get_path())


func obtain_checkpoint(_body) -> void:
	if not has_checkpoint:
		var sound_effect = AudioStreamPlayer.new()
		sound_effect.set_stream(CHECKPOINT_SOUND)
		sound_effect.finished.connect(sound_effect.queue_free)
		sound_effect.volume_linear = 0.1
		get_tree().get_root().add_child(sound_effect)
		checkpoint.get_node("AnimatedSprite2D").speed_scale = 3.5
		sound_effect.play()
		
		has_checkpoint = true
		print_rich("[color=aqua]Checkpoint obtained![/color]")


func clear_level(_body) -> void:
	if next_level == null:
		printerr("No next level selected.")
		return
	
	print_rich("[color=aqua]Level cleared![/color]")
	
	var sound_effect = AudioStreamPlayer.new()
	sound_effect.set_stream(CLEAR_FANFARE)
	sound_effect.finished.connect(sound_effect.queue_free)
	sound_effect.volume_linear = 0.15
	get_tree().get_root().add_child(sound_effect)
	finish_flag.get_node("AnimatedSprite2D").speed_scale = 4.5
	finish_flag.get_node("AnimatedSprite2D2").speed_scale = 4.5
	sound_effect.play()
	
	await get_tree().create_timer(0.5).timeout
	
	# NOTE: Hacky but I don't care lmao, It serves its purpose
	await UserInterface.fade_out()
	get_tree().change_scene_to_packed(next_level)
	current_player.can_input = false
	await UserInterface.fade_in()
	current_player.can_input = true


func death_area_respawn(_body) -> void:
	respawn_player()
