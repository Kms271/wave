extends Node3D

@export var max_scale: float = 10.0  # 最大缩放值
@export var duration: float = 0.8
@export var knockback_force: float = 6.0
@onready var mesh_instance = $MeshInstance3D
@onready var area_3d = $Area3D

func _ready():
	setup_shockwave()
	start_expansion()

func setup_shockwave():
	# 设置圆环网格 - 固定半径，通过缩放控制大小
	var torus_mesh = TorusMesh.new()
	torus_mesh.outer_radius = 0.8    # 固定外半径
	torus_mesh.inner_radius = 0.75    # 固定内半径（保持细圆环）
	mesh_instance.mesh = torus_mesh
	
	# 设置材质
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.642, 0.0, 0.113, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.983, 0.0, 0.01, 1.0)
	material.emission_energy = 2.0
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh_instance.material_override = material
	
	# 初始缩放：XZ轴很小，Y轴正常
	mesh_instance.scale = Vector3(0.01, 1.0, 0.01)  # XZ从0.01开始，Y保持1.0
	area_3d.scale = Vector3(0.01, 1.0, 0.01)        # 碰撞区域同步缩放

func start_expansion():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# 1. 缩放MeshInstance3D的XZ轴（视觉扩展）
	var target_scale = Vector3(max_scale, 1.0, max_scale)  # Y轴保持1.0不变
	tween.tween_property(mesh_instance, "scale", target_scale, duration)
	
	# 2. 缩放Area3D的XZ轴（碰撞范围扩展）
	tween.tween_property(area_3d, "scale", target_scale, duration)
	
	# 3. 淡出效果
	tween.tween_property(mesh_instance.material_override, "albedo_color:a", 0.0, duration)
	tween.tween_property(mesh_instance.material_override, "emission:a", 0.0, duration)
	
	tween.tween_callback(queue_free).set_delay(duration)

func _on_area_3d_body_entered(body: Node3D):
	if body == get_parent():
		return

	var direction = (body.global_position - global_position).normalized()
	var force = direction * knockback_force * 1.2  # 加倍力度

	if body is RigidBody3D:
		body.apply_central_impulse(force)
	elif body.has_method("take_knockback"):
		body.take_knockback(force, 0.5)  # 1.5秒击飞时间
