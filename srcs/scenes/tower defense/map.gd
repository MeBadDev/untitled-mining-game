extends Sprite2D
var summonableenemies ={
	"Goblin" =  {0:preload("res://srcs/scenes/tower defense/goblin.tscn"),1:5,2:100,3:10},
	"Slime" = {0:preload("res://srcs/scenes/tower defense/slime.tscn"),1:2,2:175,3:5},
	"Knight" = {0:preload("res://srcs/scenes/tower defense/knight.tscn"),1:10,2:60,3:100},
	"Thief" = {0:preload("res://srcs/scenes/tower defense/thief.tscn"),1:25,2:225,3:50},
	"FlightBall" = {0:preload("res://srcs/scenes/tower defense/flight.tscn"),1:100,2:40,3:10000}
}
var summonabletower = {
	"Archer" = {0:preload("res://srcs/scenes/tower defense/archer.tscn"),1:5,2:160,3:0.75},
	"Mage" = {0:preload("res://srcs/scenes/tower defense/mage.tscn"),1:60,2:300,3:4},
	"Bomb" = {0:preload("res://srcs/scenes/tower defense/bomb.tscn"),1:150,2:100,3:2.5}
}
var alltowers = []
var allenemies = []
#enemy stat formatting = {0:enemy scene itself,1:damage,2:speed,3:health}
var health = 100
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var wavenum = 0
	while health > -1000000:
		wavenum +=1
		await get_tree().create_timer(20.0).timeout
		var enemylist = []
		#	[
		#	"Goblin",
		#	30,
		#	0.2
		#	]
		#	,[
		#	"Goblin",
		#	10,
		#	0.5
		#	]
		#	]
		if wavenum%2 == 1:
			enemylist.insert(enemylist.size(),["Goblin",clamp(wavenum*4*0.5,4,20),clamp(2/wavenum,0.4,1)])
		elif wavenum%2 == 0:
			enemylist.insert(enemylist.size(),["Slime",clamp(wavenum*5*0.5,5,25),clamp(1.5/wavenum,0.15,0.8)])
		if wavenum%5 == 0:
			enemylist.insert(enemylist.size(),["Knight",clamp(wavenum/5,1,10),clamp(10/wavenum,0.8,2)])
		if wavenum%8 == 0:
			enemylist.insert(enemylist.size(),["Thief",clamp(wavenum/8,1,5),clamp(15/wavenum,0.15,2)])
		if wavenum%10 == 0:
			enemylist.insert(enemylist.size(),["Knight",clamp(wavenum/5,1,10),clamp(20/wavenum,0.8,2)])
		if wavenum%16 == 0:
			enemylist.insert(enemylist.size(),["FlightBall",clamp(wavenum/16,1,1),clamp(30/wavenum,0.15,2)])
		#summontower(summonabletower["Bomb"],Vector2(0,0))
		await spawnenemywave(enemylist)
		
	#while health >= 100:
#enemylist format {{0:enemy(string),1:amount to summon(integer),2:timer between(float)}:[wavenumber]}
#}
func spawnenemywave(enemylist):
	for enemytosummon in enemylist:
		var enemyname = enemytosummon[0]
		var amount =  enemytosummon[1]
		var timer =  enemytosummon[2]
		for i in range(amount):
			await get_tree().create_timer(timer).timeout
			summonenemy(summonableenemies[enemyname])

func summonenemy(enemya):
	var enemy = enemya[0].instantiate()
	var waypointnum = 0
	var tween
	add_child(enemy)
	allenemies.insert(allenemies.size(),[enemy,0,enemya[2],enemya[3]])
	enemy.position = $"../Waypoints/1".position
	for waypoint in $"../Waypoints".get_children():	
		if tween:
			tween.kill()
			#kills previous movement anim prevents errors
		waypointnum +=1
		for i in range(allenemies.size()):
			if allenemies[i][0] == enemy:
				allenemies.set(i,[enemy,waypointnum,allenemies[i][2],allenemies[i][3]])
		tween = create_tween()
		if waypointnum <= $"../Waypoints".get_children().size() and enemy != null:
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
	var enemtokill
	for i in range(0,allenemies.size()):
		if allenemies[i][0] == enemy:
			enemtokill = i
	if enemy != null:
		health -=enemydamage
	#	print(health)
		allenemies.remove_at(enemtokill)
		enemy.queue_free()
	
func damageenemy(enemy,damage):
	var enemytokill
	for i in range(0,allenemies.size()):
		if allenemies[i][0] == enemy:
			allenemies[i][3] -= damage
			if allenemies[i][3] <= 0:
				enemytokill = i
				#print(allenemies[i][3])
	if enemytokill != null:
		allenemies[enemytokill][0].queue_free()
		allenemies.remove_at(enemytokill)
func summontower(towera,towerposition):
	var tower = towera[0].instantiate()
	add_child(tower)
	tower.position = towerposition
	alltowers.insert(alltowers.size(),[tower,towera[1],towera[2],towera[3]])
	var range = towera[2]
	var firerate = towera[3]
	while tower != null:
		target(tower,range)
		await get_tree().create_timer(firerate).timeout
func target(tower,range):
	var besttarget
	var bestvalue
	var bestvalue2
	var towerstats
	for i in range(alltowers.size()):
			if alltowers[i][0] == tower:
				towerstats = alltowers[i]
	for enem in allenemies:
		if enem[0] != null:
			var distancetotower = enem[0].position.distance_to(tower.position)
			if distancetotower <= towerstats[2]:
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
		#tower.look_at(besttarget.position)
		if tower.name == "Bomb":
			var killlist = []
			for enem in allenemies:
				var bombdistance = besttarget.position.distance_to(enem[0].position)
				if bombdistance <= 50:
					#damageenemy(enem[0],towerstats[1])
					enem[3]-=towerstats[1]
					if enem[3] <= 0:
						killlist.insert(killlist.size(),enem[0])
			for i in killlist:
				var kill
				for v in range(allenemies.size()):
					if allenemies[v][0] == i:
						kill = v
				if kill!= null:
					allenemies[kill][0].queue_free()
					allenemies.remove_at(kill)
		else:
			damageenemy(besttarget,towerstats[1])
func _process(delta: float) -> void:
	pass
 
