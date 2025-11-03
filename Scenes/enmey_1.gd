extends CharacterBody3D

@export_group("Enemy Settings")
@export var target_node: Node3D  # 玩家节点
@export var move_speed: float = 3.0
@export var rotation_speed: float = 5.0
@export var detection_range: float = 10.0
@export var attack_range: float = 2.0

# 冲击波参数
@export var slam_impact_radius: float = 3.0       # 冲击波半径
@export var slam_force: float = 5.0               # 冲击波力度

@onready var nav_agent = $NavigationAgent3D  # 可选：使用导航系统

var is_knocked_back: bool = false
var knockback_timer: float = 0.0
var gravity: float = 9.8
var is_chasing: bool = false

func _ready():
	# 震荡波开始计时
	$WaveTimer.start()
	## 如果没有指定目标，自动查找玩家
	#if target_node == null:
		#find_player()

func _physics_process(delta):
	# 重力
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0

	# 处理击飞
	if is_knocked_back:
		knockback_timer -= delta
	if knockback_timer <= 0:
		is_knocked_back = false
		velocity.x = 0
		velocity.z = 0
	#else:
		## 追踪逻辑
		#handle_chasing(delta)

	move_and_slide()

#func find_player():
	## 自动查找标记为"player"的节点
	#var players = get_tree().get_nodes_in_group("player")
	#if players.size() > 0:
		#target_node = players[0]
		#print("找到玩家: ", target_node.name)
	#else:
		#print("警告：未找到玩家节点")
#
#func handle_chasing(delta):
	#if target_node == null:
		#return
	#
	#var distance_to_target = global_position.distance_to(target_node.global_position)
	#
	## 检测范围内开始追踪
	#if distance_to_target <= detection_range:
		#is_chasing = true
		#
		#if distance_to_target > attack_range:
			## 向玩家移动
			#move_towards_player(delta)
		#else:
			## 在攻击范围内，停止移动准备攻击
			#velocity.x = 0
			#velocity.z = 0
			#
	#else:
		#is_chasing = false
		## 巡逻或闲置行为
		#idle_behavior()
#
#func move_towards_player(delta):
	#if target_node == null:
		#return
	#
	## 计算移动方向
	#var direction = (target_node.global_position - global_position).normalized()
	#direction.y = 0  # 保持水平移动
	#
	## 平滑旋转朝向玩家
	#rotate_towards_target(direction, delta)
	#
	## 设置水平速度
	#velocity.x = direction.x * move_speed
	#velocity.z = direction.z * move_speed
#
#func rotate_towards_target(direction: Vector3, delta):
	## 计算目标角度
	#var target_angle = atan2(direction.x, direction.z)
	#
	## 平滑旋转
	#var current_angle = rotation.y
	#var new_rotation = lerp_angle(current_angle, target_angle, rotation_speed * delta)
	#rotation.y = new_rotation
#
#func idle_behavior():
	## 闲置行为 - 可以重写为巡逻等
	#velocity.x = 0
	#velocity.z = 0
#
#
# 被击飞时调用
func take_knockback(force: Vector3, duration: float = 1.0):
	print("1")
	is_knocked_back = true
	knockback_timer = duration
	velocity += force


func _on_wave_timer_timeout() -> void:
	create_shockwave_visual()


func create_shockwave_visual():
	# 加载冲击波场景
	var shockwave_scene = preload("res://Scenes/EnemyWave.tscn")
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
