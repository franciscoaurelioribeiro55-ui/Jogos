extends CharacterBody3D
class_name SolariaNPC

var target: Node3D
var hostile := false
var speed := 1.8
var health := 20
var body_visual: Node3D
var base_y := 0.0
var phase := 0.0
var stunned_timer := 0.0
var attack_timer := 0.0
var level := 1
var max_health := 20
var damage := 30
var is_boss := false

func setup(player: Node3D, is_hostile: bool) -> void:
	target = player
	hostile = is_hostile
	_collision()
	_build_visual()

func setup_level(enemy_level: int, boss := false) -> void:
	level = enemy_level
	is_boss = boss
	max_health = 180 if boss else 20 + max(enemy_level - 1, 0) * 5
	health = max_health
	damage = 50 if boss else 30 + max(enemy_level - 1, 0) * 3
	speed = 2.1 if boss else 1.8 + min(enemy_level, 10) * 0.04
	if body_visual:
		body_visual.scale = Vector3(1.45, 1.45, 1.45) if boss else Vector3.ONE

func _collision() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.9
	shape.shape = capsule
	shape.position.y = 1.05
	add_child(shape)

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.72
	return m

func _part(mesh: Mesh, color: Color, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _mat(color)
	node.position = pos
	body_visual.add_child(node)
	return node

func _build_visual() -> void:
	body_visual = Node3D.new()
	add_child(body_visual)
	var torso := CapsuleMesh.new()
	torso.radius = 0.42
	torso.height = 1.15
	_part(torso, Color("#252b3b") if hostile else Color("#b46a4d"), Vector3(0, 1.12, 0))
	var head := SphereMesh.new()
	head.radius = 0.38
	head.height = 0.76
	_part(head, Color("#c78e6f"), Vector3(0, 1.95, 0))
	var arm := CapsuleMesh.new()
	arm.radius = 0.11
	arm.height = 0.8
	_part(arm, Color("#30354d") if hostile else Color("#9d5e49"), Vector3(-0.5, 1.1, 0))
	_part(arm, Color("#30354d") if hostile else Color("#9d5e49"), Vector3(0.5, 1.1, 0))
	var eye := SphereMesh.new()
	eye.radius = 0.055
	eye.height = 0.11
	_part(eye, Color("#ffdb73"), Vector3(-0.14, 1.98, -0.34))
	_part(eye, Color("#ffdb73"), Vector3(0.14, 1.98, -0.34))
	base_y = position.y

func take_damage(amount: int) -> void:
	health -= amount
	body_visual.scale = Vector3(1.15, 0.8, 1.15)
	var tween := create_tween()
	tween.tween_property(body_visual, "scale", Vector3.ONE, 0.18)
	if health <= 0:
		var world := get_parent()
		if world.has_method("enemy_defeated"):
			world.enemy_defeated(level, is_boss)
		queue_free()

func set_stunned(duration: float) -> void:
	stunned_timer = max(stunned_timer, duration)
	body_visual.modulate = Color("#9b8fd6")
	create_tween().tween_property(body_visual, "modulate", Color.WHITE, duration)

func _physics_process(delta: float) -> void:
	phase += delta
	stunned_timer = max(stunned_timer - delta, 0.0)
	attack_timer = max(attack_timer - delta, 0.0)
	if stunned_timer > 0.0:
		velocity = Vector3.ZERO
		return
	if target != null and hostile and global_position.distance_to(target.global_position) < 20.0:
		var direction := (target.global_position - global_position)
		direction.y = 0
		if direction.length() > 2.0:
			velocity = direction.normalized() * speed
			rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), delta * 5.0)
		else:
			velocity = Vector3.ZERO
			if attack_timer <= 0.0 and target.has_method("take_damage"):
				target.take_damage(damage)
				attack_timer = 0.9
		move_and_slide()
		body_visual.position.y = sin(phase * 10.0) * 0.05
