extends Area2D
class_name Collectible

signal collecting

@onready var destructible: Destructible = $Destructible


func collect() -> void:
	collecting.emit()
	var tween = create_tween()
	tween.finished.connect(shrink_collect)
	tween.tween_property(self, "global_position", Vector2(global_position.x, global_position.y - 10), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func shrink_collect() -> void:
	var tween = create_tween()
	tween.finished.connect(destroy_collect)
	tween.tween_property(self, "scale", Vector2.ZERO, .1)


func destroy_collect() -> void:
	destructible.destroy_asset()
