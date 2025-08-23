extends Node
class_name Destructible

signal destroying_object

@export var parent_node: Node2D
@export var hurt_box: HurtBox

@export var debris_scene: PackedScene


func _ready() -> void:
	if hurt_box:
		hurt_box.connect("area_entered", destroy_asset)


func destroy_asset(_hit_box = null) -> void:
	destroying_object.emit()
	
	if parent_node == null:
		printerr("No parent node set to destroy asset!")
		return
	
	parent_node.queue_free()
