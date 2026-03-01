extends CharacterBody2D
@export var mining_layer : MiningLayer
const MAX_REACH = 300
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
