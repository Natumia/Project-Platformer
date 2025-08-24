extends Node
class_name Score

signal score_changed

static var current_score: float = 0.0:
	set(input):
		current_score = input
		print_rich("[color=yellow]Current Score: [/color]", current_score)

@export var destructible: Destructible

@export var score_gained: float = 20.0


func _ready() -> void:
	score_changed.connect(UserInterface.update_score)
	if destructible:
		destructible.destroying_object.connect(gain_score)


func gain_score() -> void:
	current_score += score_gained
	score_changed.emit()
