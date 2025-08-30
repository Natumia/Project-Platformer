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
	pulse_ui_element(full_hearts)
	pulse_ui_element(empty_hearts)


func update_score() -> void:
	for child in score_container.get_children():
		child.queue_free()
	for i in str(int(score.current_score)):
		var number = TextureRect.new()
		score_container.add_child(number)
		number.texture = load(path + i + ".png")
	pulse_ui_element(score_container)


func fade_in() -> void:
	var tween = create_tween()
	tween.tween_property(color_rect, "color", Color.TRANSPARENT, 0.25)
	await tween.finished


func fade_out() -> void:
	var tween = create_tween()
	tween.tween_property(color_rect, "color", Color.BLACK, 0.25)
	await tween.finished


func pulse_ui_element(control_node: Control) -> void:
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE) # Use a sine transition for smooth pulsing
	tween.set_ease(Tween.EASE_IN_OUT) # Ease in and out for a natural feel

	# Scale up
	tween.tween_property(control_node, "scale", Vector2(1.08, 1.08), 0.06) # Scale to 120% in 0.5 seconds
	# Scale down
	tween.tween_property(control_node, "scale", Vector2(1.0, 1.0), 0.06) # Scale back to 100% in 0.5 seconds
