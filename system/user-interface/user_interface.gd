extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

@onready var full_hearts: TextureRect = $FullHearts
@onready var empty_hearts: TextureRect = $EmptyHearts

@onready var score_container: HBoxContainer = $ScoreContainer
var path = "res://system/user-interface/numbers/"
@onready var score: Score = $Score


func _ready() -> void:
	var player_node = get_tree().get_first_node_in_group("Player")
	if player_node:
		for node in player_node.get_children():
			if node is Health:
				empty_hearts.size.x = node.max_health * 18
				node.health_changed.connect(update_health)


func update_health(amount) -> void:
	full_hearts.size.x = amount * 18


func update_score() -> void:
	for child in score_container.get_children():
		child.queue_free()
	for i in str(int(score.current_score)):
		var number = TextureRect.new()
		score_container.add_child(number)
		number.texture = load(path + i + ".png")


func fade_in() -> void:
	var tween = create_tween()
	tween.tween_property(color_rect, "color", Color.TRANSPARENT, 0.25)
	await tween.finished


func fade_out() -> void:
	var tween = create_tween()
	tween.tween_property(color_rect, "color", Color.BLACK, 0.25)
	await tween.finished
