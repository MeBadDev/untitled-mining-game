extends Sprite2D
var summonableenemies ={
	"flight" =  {0:preload("res://srcs/scenes/tower defense/enemy.tscn"),1:5,2:100}
}
var summonabletower = {
	"test" = {0:preload("res://srcs/scenes/tower defense/tower.tscn"),1:5,2:300,3:0.8}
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
		1:30,
		2:0.2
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
	allenemies.insert(allenemies.size(),[enemy,0])
	enemy.position = $"../Waypoints/1".position
	for waypoint in $"../Waypoints".get_children():	
		if tween:
			tween.kill()
			#kills previous movement anim prevents errors
		waypointnum +=1
		for i in range(allenemies.size()):
			if allenemies[i][0] == enemy:
				allenemies.set(i,[enemy,waypointnum])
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
	for i in range(allenemies.size()-1):
		print(allenemies,"   ",i)
		if allenemies[i][0] == enemy:
			allenemies.remove_at(i)
	print(allenemies)
	enemy.queue_free()
	
func summontower(towera,towerposition):
	var tower = towera[0].instantiate()
	add_child(tower)
	tower.position = towerposition
	alltowers.insert(alltowers.size(),tower)
	var range = towera[2]
	var firerate = towera[3]
	while tower:
		target(tower,range)
		await get_tree().create_timer(firerate).timeout
func target(tower,range):
	var besttarget
	var bestvalue
	var bestvalue2
	for enem in allenemies:
		if enem[0] != null:
			if bestvalue == null: 
				bestvalue = enem[1]
				#print(bestvalue, " ",enem[1])
			if enem[1] >= bestvalue:
				bestvalue = enem[1]
				var distancebetween = enem[0].position.distance_to($"../Waypoints".find_child(str(enem[1])).position)
				if bestvalue2 == null:
					bestvalue2 = distancebetween
				if distancebetween<=bestvalue2:
					bestvalue2 = distancebetween
					besttarget = enem[0]
					#print(bestvalue, "  ",bestvalue2,"  ",besttarget)
	if besttarget != null:
		tower.look_at(besttarget.position)
func _process(delta: float) -> void:
	pass
