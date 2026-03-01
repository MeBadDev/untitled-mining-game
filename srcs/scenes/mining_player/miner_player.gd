extends CharacterBody2D
@export var mining_layer : MiningLayer
const BASE_REACH = 300
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var mine_cooldown := 0.0
func _ready() -> void:
	assert(mining_layer, "Mining Layer is not assigned!")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_released("tp_to_mine_surface"):
		global_position = %SurfaceTPSpawn.global_position

func _process(delta: float) -> void:
	mine_cooldown -= delta
	mine_cooldown = max(0.0, mine_cooldown)

	var effective_reach := BASE_REACH + GlobalDatas.extra_reach

	if Input.is_action_just_pressed("place_tnt") and GlobalDatas.tnt_count > 0:
		var mouse_world_pos := to_global(get_local_mouse_position())
		if global_position.distance_to(mouse_world_pos) <= effective_reach:
			var mouse_map := mining_layer.local_to_map(mining_layer.to_local(mouse_world_pos))
			mining_layer.explode_area(mouse_map, 2)
			GlobalDatas.tnt_count -= 1

	if Input.is_action_just_pressed("drill_charge") and GlobalDatas.drill_charge_count > 0:
		var mouse_world_pos := to_global(get_local_mouse_position())
		if global_position.distance_to(mouse_world_pos) <= effective_reach:
			var mouse_map := mining_layer.local_to_map(mining_layer.to_local(mouse_world_pos))
			mining_layer.drill_down(mouse_map)
			GlobalDatas.drill_charge_count -= 1

	if Input.is_action_just_pressed("place_magnet") and GlobalDatas.magnet_count > 0:
		var mouse_world_pos := to_global(get_local_mouse_position())
		if global_position.distance_to(mouse_world_pos) <= effective_reach:
			mining_layer.magnet_mine(mouse_world_pos, 5)
			GlobalDatas.magnet_count -= 1

	if Input.is_action_pressed("break_block"):
		var raycast_target := get_local_mouse_position()
		$RayCast2D.target_position = raycast_target
		$RayCast2D.force_raycast_update()
		if $RayCast2D.is_colliding() and is_zero_approx(mine_cooldown):
			var ray_normal = $RayCast2D.get_collision_normal()
			var collision_point = mining_layer.to_local($RayCast2D.get_collision_point())
			mining_layer.mine_cell(mining_layer.local_to_map(collision_point - (ray_normal * 2)))
			mine_cooldown = GlobalDatas.block_mine_cooldown
			print(mine_cooldown)
