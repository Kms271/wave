extends CharacterBody3D

@export var camera: Camera3D

const SPEED = 0.85
const GRAVITY = -9.8
const JUMP_VELOCITY = 3

# 砸地攻击参数
@export_group("Ground Slam Settings")
@export var slam_gravity_multiplier: float = 3.0  # 砸地下落重力倍数
@export var slam_impact_radius: float = 3.0       # 冲击波半径
@export var slam_force: float = 5.0               # 冲击波力度

# 砸地状态变量
var is_slamming: bool = false
var can_slam: bool = true
var is_knocked_back: bool = false
var knockback_timer: float = 0.0

enum State { MOVE, KNOCKBACK, DIE }
var current_state = State.MOVE

func _physics_process(delta: float) -> void:
	match current_state:
		State.MOVE:
			handle_move_state(delta)
		State.KNOCKBACK:
			handle_knockback_state(delta)
		State.DIE:
			handle_die_state(delta)
	
	move_and_slide()
	
func handle_move_state(delta):
	# 处理砸地攻击输入
	handle_slam_input()
	
	# 应用重力（根据是否砸地调整重力大小）
	var current_gravity = GRAVITY
	if is_slamming:
		current_gravity *= slam_gravity_multiplier
	
	if not is_on_floor():
		velocity.y += current_gravity * delta
	else:
		# 落地时重置砸地能力并结束砸地状态
		if not can_slam:
			can_slam = true
		
		if is_slamming:
			on_slam_land()
			
		velocity.y = 0  # 确保在地面上时垂直速度为0
		
	if Input.is_action_just_pressed("jump") and is_on_floor():
		$AnimationPlayer.play("jump")
		velocity.y = JUMP_VELOCITY

	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_axis("left", "right")
	input_dir.y = Input.get_axis("down", "up")
	
	if camera and not is_slamming:
		var camera_basis = camera.global_transform.basis
		var move_direction = Vector3.ZERO
		move_direction += camera_basis.z * -input_dir.y
		move_direction += camera_basis.x * input_dir.x
		
		move_direction.y = 0
		move_direction = move_direction.normalized()
		
		velocity.x = move_direction.x * SPEED
		velocity.z = move_direction.z * SPEED
	else:
		# 砸地时限制水平移动
		velocity.x = move_toward(velocity.x, 0, SPEED * delta)
		velocity.z = move_toward(velocity.z, 0, SPEED * delta)
	
func handle_knockback_state(delta):
	# 处理击飞
	if is_knocked_back:
		knockback_timer -= delta
	if knockback_timer <= 0:
		is_knocked_back = false
		velocity.x = 0
		velocity.z = 0
		current_state = State.MOVE
	
	
func handle_die_state(delta):
	pass

   

func handle_slam_input():
	# 检测鼠标左键砸地输入
	if Input.is_action_just_pressed("dash") and not is_on_floor() and can_slam and not is_slamming:
		start_ground_slam()

func start_ground_slam():
	is_slamming = true
	can_slam = false
	
	# 播放砸地动画
	if $AnimationPlayer.has_animation("slam_start"):
		$AnimationPlayer.play("slam_start")
	
	# 立即增加向下的速度
	velocity.y = min(velocity.y, -JUMP_VELOCITY * 0.5)
	
	print("开始砸地攻击!")

func on_slam_land():
	if is_slamming:
		# 创建冲击波效果
		create_shockwave()
		
		# 播放落地动画
		if $AnimationPlayer.has_animation("slam_land"):
			$AnimationPlayer.play("slam_land")
		else:
			$AnimationPlayer.play("RESET")
		
		# 重置状态
		is_slamming = false


func create_shockwave():
	# 1. 视觉效果：冲击波环
	create_shockwave_visual()

	# 2. 屏幕震动效果
	apply_screen_shake()

func create_shockwave_visual():
	# 加载冲击波场景
	var shockwave_scene = preload("res://Scenes/PlayerWave.tscn")
	var shockwave = shockwave_scene.instantiate()
	
	# 设置冲击波位置
	shockwave.global_position = Vector3(global_position.x, global_position.y + 0.1, global_position.z)
	
	# 使用安全的参数传递方法
	set_shockwave_params(shockwave)

	get_parent().add_child(shockwave)

func set_shockwave_params(shockwave):
	# 方法1：使用set方法
	shockwave.set("max_scale", slam_impact_radius)
	shockwave.set("knockback_force", slam_force)


func apply_screen_shake():
	# 发送屏幕震动信号
	if camera and camera is Camera3D:
		# 简单的屏幕震动
		var shake_tween = create_tween()
		var original_position = camera.position
		
		shake_tween.tween_property(camera, "position", original_position + Vector3(0.1, 0, 0.1), 0.05)
		shake_tween.tween_property(camera, "position", original_position + Vector3(-0.1, 0, -0.1), 0.05)
		shake_tween.tween_property(camera, "position", original_position, 0.05)

func take_knockback(force: Vector3, duration: float = 1.0):
	print("2")
	current_state = State.KNOCKBACK
	is_knocked_back = true
	knockback_timer = duration
	velocity += force
