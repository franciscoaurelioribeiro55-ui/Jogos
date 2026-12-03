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
var dialogue_timer := 0.0
var level := 1
var max_health := 20
var damage := 30
var is_boss := false
var enemy_type := "sombra"
var dialogue_text := ""
var cave_enemy := false
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D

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

func configure_type(kind: String, line := "", audio_path := "") -> void:
	enemy_type = kind
	dialogue_text = line
	set_meta("enemy_type", kind)
	set_meta("cave_enemy", cave_enemy)
	if line != "": set_meta("dialogue_line", line)
	if audio_path != "": set_meta("dialogue_audio", audio_path)
	if kind == "rato":
		speed = 2.6
		max_health = 12
		health = max_health
		damage = 8
		body_visual.scale = Vector3(0.68, 0.58, 0.68)
	elif kind == "morcego":
		speed = 2.0
		max_health = 14
		health = max_health
		damage = 10
		body_visual.position.y = 1.55
		_add_wings()
	elif kind == "goblin":
		speed = 1.55
		max_health = 24
		health = max_health
		damage = 15
		body_visual.scale = Vector3(0.9, 0.95, 0.9)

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
	body_visual.name = "CorpoHumanoideOriginal"
	add_child(body_visual)
	var torso := CapsuleMesh.new()
	torso.radius = 0.42
	torso.height = 1.20
	_part(torso, Color("#252b3b") if hostile else Color("#657d85"), Vector3(0, 1.18, 0))
	var shoulders := BoxMesh.new()
	shoulders.size = Vector3(0.98, 0.24, 0.52)
	_part(shoulders, Color("#30384a") if hostile else Color("#708b8c"), Vector3(0, 1.53, 0))
	var head := SphereMesh.new()
	head.radius = 0.38
	head.height = 0.76
	_part(head, Color("#a97763") if hostile else Color("#bd876c"), Vector3(0, 2.02, 0))
	var arm := CapsuleMesh.new()
	arm.radius = 0.11
	arm.height = 0.8
	left_arm = _part(arm, Color("#30354d") if hostile else Color("#536f76"), Vector3(-0.5, 1.12, 0))
	right_arm = _part(arm, Color("#30354d") if hostile else Color("#536f76"), Vector3(0.5, 1.12, 0))
	left_arm.rotation_degrees.z = -8.0
	right_arm.rotation_degrees.z = 8.0
	var leg := CapsuleMesh.new()
	leg.radius = 0.13
	leg.height = 0.86
	left_leg = _part(leg, Color("#1d2632") if hostile else Color("#3e4d55"), Vector3(-0.21, 0.39, 0))
	right_leg = _part(leg, Color("#1d2632") if hostile else Color("#3e4d55"), Vector3(0.21, 0.39, 0))
	var eye := SphereMesh.new()
	eye.radius = 0.055
	eye.height = 0.11
	var eye_mat := Color("#9b6c3b") if hostile else Color("#d8c08b")
	_part(eye, eye_mat, Vector3(-0.14, 2.05, -0.34))
	_part(eye, eye_mat, Vector3(0.14, 2.05, -0.34))
	base_y = position.y

func _add_wings() -> void:
	var wing := BoxMesh.new()
	wing.size = Vector3(0.95, 0.08, 0.42)
	_part(wing, Color("#55555b"), Vector3(-0.55, 1.55, 0.12)).rotation_degrees.z = -22
	_part(wing, Color("#55555b"), Vector3(0.55, 1.55, 0.12)).rotation_degrees.z = 22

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
	dialogue_timer = max(dialogue_timer - delta, 0.0)
	if stunned_timer > 0.0:
		velocity = Vector3.ZERO
		return
	if target == null or not hostile:
		return
	# Inimigos de caverna nunca podem atacar através do teto/solo da superfície.
	if cave_enemy and (not get_parent().has_method("is_player_in_same_layer") or not get_parent().is_player_in_same_layer(self)):
		velocity = Vector3.ZERO
		return
	# Trava adicional contra dano de NPCs separados verticalmente por pisos.
	var vertical_gap: float = abs(global_position.y - target.global_position.y)
	if vertical_gap > (3.0 if enemy_type == "morcego" else 2.35):
		velocity = Vector3.ZERO
		return
	if enemy_type == "morcego":
		global_position.y = lerp(global_position.y, target.global_position.y + 1.7, delta * 1.5)
	if global_position.distance_to(target.global_position) < 20.0:
		var direction := target.global_position - global_position
		direction.y = 0
		var horizontal_distance := direction.length()
		if horizontal_distance > 2.0:
			velocity = direction.normalized() * speed
			rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), delta * 5.0)
		else:
			velocity = Vector3.ZERO
			if attack_timer <= 0.0 and horizontal_distance <= 2.05 and target.has_method("take_damage"):
				target.take_damage(damage)
				attack_timer = 1.1
			move_and_slide()
			var moving := velocity.length() > 0.1
			var stride := sin(phase * (10.0 if speed > 2.0 else 7.0))
			if moving and enemy_type != "morcego":
				left_leg.rotation.x = lerp(left_leg.rotation.x, stride * 0.48, delta * 10.0)
				right_leg.rotation.x = lerp(right_leg.rotation.x, -stride * 0.48, delta * 10.0)
				left_arm.rotation.x = lerp(left_arm.rotation.x, -stride * 0.25, delta * 9.0)
				right_arm.rotation.x = lerp(right_arm.rotation.x, stride * 0.25, delta * 9.0)
			else:
				left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, delta * 6.0)
				right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, delta * 6.0)
				left_arm.rotation.x = lerp(left_arm.rotation.x, 0.0, delta * 6.0)
				right_arm.rotation.x = lerp(right_arm.rotation.x, 0.0, delta * 6.0)
			body_visual.position.y = (sin(phase * 10.0) * 0.05) + (sin(phase * 2.2) * 0.06 if enemy_type == "morcego" else 0.0)
		if enemy_type == "goblin" and horizontal_distance < 5.0 and dialogue_timer <= 0.0 and dialogue_text != "":
			dialogue_timer = 9.0
			if get_parent().has_method("goblin_near"):
				get_parent().goblin_near(self)
