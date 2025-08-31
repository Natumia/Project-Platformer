extends Node2D
class_name Effect

@export var destructible: Destructible

@export var effect_scene: PackedScene


func _ready() -> void:
	if destructible:
		destructible.destroying_object.connect(emit_effect)


func emit_effect() -> void:
	if effect_scene:
		var new_effect = effect_scene.instantiate()
		get_tree().get_root().add_child(new_effect)
		new_effect.set_global_position(global_position)
		new_effect.finished.connect(new_effect.queue_free)
		new_effect.restart()
