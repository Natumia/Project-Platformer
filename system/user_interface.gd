extends CanvasLayer

@onready var full_hearts: TextureRect = $FullHearts
@onready var empty_hearts: TextureRect = $EmptyHearts


func _ready() -> void:
	var player_node = get_tree().get_first_node_in_group("Player")
	if player_node:
		for node in player_node.get_children():
			if node is Health:
				empty_hearts.size.x = node.max_health * 18
				node.health_changed.connect(update_health)


func update_health(amount) -> void:
	full_hearts.size.x = amount * 18
