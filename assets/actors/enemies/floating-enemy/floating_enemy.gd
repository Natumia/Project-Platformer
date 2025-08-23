extends HitBox

@export var speed: float = 100.0

var start_position: Vector2
var patrol_points: Array[Marker2D] = []


func _ready() -> void:
	start_position = global_position
	
	for node in get_children():
		if node is not Marker2D:
			continue
		
		var marker_position = node.get_global_position()
		node.top_level = true
		node.set_global_position(marker_position)
		
		patrol_points.append(node)
	
	if not patrol_points.is_empty():
		start_movement()


func parse_speed(destination: Vector2) -> float:
	var eta: float = 1.0
	
	var distance_to_location = global_position.distance_to(destination)
	eta = distance_to_location / speed
	
	return eta


func start_movement() -> void:
	for marker in patrol_points:
		var marker_global_position = marker.get_global_position()
		var tween = create_tween()
		tween.tween_property(self, "global_position", marker_global_position, parse_speed(marker_global_position))
		await tween.finished
	
	return_home()


func return_home() -> void:
	var tween = create_tween()
	tween.connect("finished", _on_tween_finished)
	tween.tween_property(self, "global_position", start_position, parse_speed(start_position))


func _on_tween_finished() -> void:
	if global_position == start_position:
		start_movement()
