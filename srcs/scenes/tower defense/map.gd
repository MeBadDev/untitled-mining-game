extends Sprite2D
var scene = preload("res://srcs/scenes/tower defense/enemy.tscn")

var health = 100
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#while health >= 100:
	pass
func spawn_enemy():
	summonenemy(scene)
	# Called every frame. 'delta' is the elapsed time since the previous frame.
func summonenemy(enemya):
	var enemy = enemya.instantiate()
	var waypointnum = 0
	var tween
	add_child(enemy)
	enemy.position = $"../Waypoints/1".position
	for waypoint in $"../Waypoints".get_children():	
		if tween:
			tween.kill()
		waypointnum +=1
		tween = create_tween()
		if waypointnum <= $"../Waypoints".get_children().size():
			var distancebetween = enemy.position.distance_to($"../Waypoints".find_child(str(waypointnum)).position)
			print(distancebetween)
			var time = distancebetween/250
			tween.tween_property(enemy,"position",$"../Waypoints".find_child(str(waypointnum)).position,time)
		#enemy.position = $"../Waypoints".find_child(str(waypointnum)).position
			await get_tree().create_timer(time).timeout
	health -=5
	print(health)
	enemy.queue_free()
	
func _process(delta: float) -> void:
	pass
