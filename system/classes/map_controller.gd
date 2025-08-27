extends Node2D
class_name MapController

const PLAYER = preload("res://assets/actors/player/player.tscn")

var current_player: CharacterBody2D = null

@export var camera: Camera2D

@export var death_area: Area2D
@export var respawn_point: Marker2D

@export var level_clear_area: Area2D
@export var next_level: PackedScene

@export var checkpoint_area: Area2D
var has_checkpoint: bool = false


func _ready() -> void:
	current_player = get_tree().get_first_node_in_group("Player")
	if current_player:
		current_player.health.health_empty.connect(respawn_player)
	else:
		respawn_player()
	
	if death_area:
		death_area.body_entered.connect(death_area_respawn)
	
	if checkpoint_area:
		checkpoint_area.body_entered.connect(obtain_checkpoint)
	
	if level_clear_area:
		level_clear_area.body_entered.connect(clear_level)


func respawn_player() -> void:
	if current_player:
		current_player.queue_free()
	
	var target_position: Vector2 = Vector2.ZERO
	if has_checkpoint:
		target_position = checkpoint_area.global_position
	elif respawn_point:
		target_position = respawn_point.global_position
	
	spawn_player.call_deferred(target_position)


func spawn_player(target_position: Vector2 = Vector2.ZERO) -> void:
	var new_player = PLAYER.instantiate()
	add_child(new_player)
	new_player.global_position = target_position
	current_player = new_player
	current_player.health.health_empty.connect(respawn_player)
	current_player.health.health_changed.connect(UserInterface.update_health)
	current_player.health.health_changed.emit(current_player.health.current_health)
	if camera:
		var new_remote = RemoteTransform2D.new()
		new_player.add_child(new_remote)
		new_remote.set_remote_node(camera.get_path())


func obtain_checkpoint(_body) -> void:
	if not has_checkpoint:
		has_checkpoint = true
		print_rich("[color=aqua]Checkpoint obtained![/color]")


func clear_level(_body) -> void:
	if next_level == null:
		printerr("No next level selected.")
		return
	
	get_tree().change_scene_to_packed.call_deferred(next_level)


func death_area_respawn(_body) -> void:
	respawn_player()
