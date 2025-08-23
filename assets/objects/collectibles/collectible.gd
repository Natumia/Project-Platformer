extends Area2D
class_name Collectible

@onready var destructible: Destructible = $Destructible


func collect() -> void:
	destructible.destroy_asset()
