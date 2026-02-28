extends Sprite2D
var scene = preload("res://srcs/scenes/tower defense/enemy.tscn")
var waypointnum = 0
var tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var instance = scene.instantiate()
	add_child(instance)
	for waypoint in $"../Waypoints".get_children():
		if tween:
			tween.kill()
		waypointnum +=1
		tween = create_tween()
		var distancebetween = instance.position.distance_to($"../Waypoints".find_child(str(waypointnum)).position)
		print(distancebetween)
		var time = distancebetween/250
		tween.tween_property(instance,"position",$"../Waypoints".find_child(str(waypointnum)).position,time)
		#instance.position = $"../Waypoints".find_child(str(waypointnum)).position
		await get_tree().create_timer(time).timeout
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
