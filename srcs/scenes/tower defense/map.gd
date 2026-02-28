extends Sprite2D
var summonableenemies ={
	"flight" =  {0:preload("res://srcs/scenes/tower defense/enemy.tscn"),1:5,2:250}
}
var summonabletower = {
	"test" = {0:preload("res://srcs/scenes/tower defense/tower.tscn"),1:5,2:200,3:0.8}
}
var alltowers = []
var allenemies = []
#enemy stat formatting = {0:enemy itself,1:damage,2:speed}
var health = 100
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var enemylist = {
		{
		0:"flight",
		1:5,
		2:1.0
		}:[1]
		,{
		0:"flight",
		1:10,
		2:0.5
		}:[2]
		}
	summontower(summonabletower["test"],Vector2(0,0))
	spawnenemywave(enemylist)
	#while health >= 100:
	pass
#enemylist format {{0:enemy(string),1:amount to summon(integer),2:timer between(float)}:[wavenumber]}
#}
func spawnenemywave(enemylist):
	print(enemylist)
	for enemytosummon in enemylist:
		print(enemytosummon)
		var enemyname = enemytosummon[0]
		var amount =  enemytosummon[1]
		var timer =  enemytosummon[2]
		for i in range(amount):
			await get_tree().create_timer(timer).timeout
			summonenemy(summonableenemies[enemyname])	
	pass

func summonenemy(enemya):
	var enemy = enemya[0].instantiate()
	var waypointnum = 0
	var tween
	add_child(enemy)
	allenemies.insert(allenemies.size(),enemy)
	print(allenemies)
	enemy.position = $"../Waypoints/1".position
	for waypoint in $"../Waypoints".get_children():	
		if tween:
			tween.kill()
			#kills previous movement anim prevents errors
		waypointnum +=1
		tween = create_tween()
		if waypointnum <= $"../Waypoints".get_children().size():
			var distancebetween = enemy.position.distance_to($"../Waypoints".find_child(str(waypointnum)).position)
			#distance between enemy and next waypoint
			var speed = enemya[2]
			#Enemy speed
			var time = distancebetween/speed
			tween.tween_property(enemy,"position",$"../Waypoints".find_child(str(waypointnum)).position,time)
			#moves enemy
		#enemy.position = $"../Waypoints".find_child(str(waypointnum)).position
			await get_tree().create_timer(time).timeout
	var enemydamage = enemya[1]
	#amount of damage enemy does to base
	health -=enemydamage
	print(health)
	allenemies.erase(enemy)
	print(allenemies)
	enemy.queue_free()
	
func summontower(towera,towerposition):
	var tower = towera[0].instantiate()
	add_child(tower)
	tower.position = towerposition
	alltowers.insert(alltowers.size(),tower)
	print(alltowers)

func _process(delta: float) -> void:
	pass
