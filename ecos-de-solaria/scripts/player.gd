extends CharacterBody3D
class_name SolariaPlayer

var speed := 5.2
var acceleration := 18.0
var gravity := 18.0
var jump_velocity := 7.0
var input_state := {"forward": false, "back": false, "left": false, "right": false}
var jump_pressed := false
var yaw := 0.0
var pitch := -0.22
var attack_cooldown := 0.0
var sword: MeshInstance3D
var camera: Camera3D
var spring_arm: SpringArm3D
var visual: Node3D
var sword_sound: AudioStreamPlayer

func _ready() -> void:
	_collision()
	_build_visual()
	_build_camera()
	_build_audio()

func _collision() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 1.0
	add_child(shape)

func _mat(color: Color, metallic := 0.0, roughness := 0.72) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _mesh(mesh: Mesh, color: Color, parent: Node3D, pos := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _mat(color)
	node.position = pos
	parent.add_child(node)
	return node

func _build_visual() -> void:
	visual = Node3D.new()
	visual.name = "Aventureiro"
	add_child(visual)
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.05
	_mesh(body, Color("#2b6f68"), visual, Vector3(0, 1.05, 0))
	var head := SphereMesh.new()
	head.radius = 0.34
	head.height = 0.68
	_mesh(head, Color("#d9a67c"), visual, Vector3(0, 1.82, 0))
	var cloak := CylinderMesh.new()
	cloak.top_radius = 0.33
	cloak.bottom_radius = 0.55
	cloak.height = 0.85
	_mesh(cloak, Color("#cf8b3d"), visual, Vector3(0, 0.65, 0))
	var eye := SphereMesh.new()
	eye.radius = 0.045
	eye.height = 0.09
	_mesh(eye, Color("#102a35"), visual, Vector3(-0.12, 1.86, -0.3))
	_mesh(eye, Color("#102a35"), visual, Vector3(0.12, 1.86, -0.3))
	var blade := BoxMesh.new()
	blade.size = Vector3(0.1, 1.35, 0.14)
	sword = _mesh(blade, Color("#d9ecf2"), visual, Vector3(0.58, 1.08, -0.04))
	sword.rotation_degrees = Vector3(0, 0, -35)

func _build_camera() -> void:
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 4.2
	spring_arm.margin = 0.25
	spring_arm.rotation = Vector3(pitch, yaw, 0)
	add_child(spring_arm)
	camera = Camera3D.new()
	camera.name = "CameraOmbro"
	camera.position = Vector3(0.85, 1.9, 0)
	camera.fov = 68.0
	spring_arm.add_child(camera)
	camera.current = true

func _build_audio() -> void:
	sword_sound = AudioStreamPlayer.new()
	sword_sound.stream = _tone(540.0, 0.11)
	add_child(sword_sound)

func _tone(freq: float, duration: float) -> AudioStreamWAV:
	var rate := 22050
	var bytes := PackedByteArray()
	for i in range(int(rate * duration)):
		var env := 1.0 - float(i) / float(rate * duration)
		var value := int(sin(TAU * freq * float(i) / rate) * env * 11000.0)
		bytes.append(value & 255)
		bytes.append((value >> 8) & 255)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav

func set_touch(action: String, pressed: bool) -> void:
	if input_state.has(action):
		input_state[action] = pressed
	elif action == "jump" and pressed:
		jump_pressed = true

func look(delta: Vector2) -> void:
	yaw -= delta.x * 0.006
	pitch = clamp(pitch - delta.y * 0.004, -0.75, 0.18)
	spring_arm.rotation = Vector3(pitch, yaw, 0)

func _physics_process(delta: float) -> void:
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	var x := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var z := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	if input_state.left: x -= 1.0
	if input_state.right: x += 1.0
	if input_state.forward: z -= 1.0
	if input_state.back: z += 1.0
	var direction := Vector3(x, 0, z).limit_length(1.0)
	var basis := Basis(Vector3.UP, yaw)
	var desired := (basis * Vector3(direction.x, 0, direction.z)) * speed
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)
	if not is_on_floor(): velocity.y -= gravity * delta
	if (Input.is_key_pressed(KEY_SPACE) or jump_pressed) and is_on_floor():
		velocity.y = jump_velocity
		jump_pressed = false
	if direction.length() > 0.05:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-desired.x, -desired.z), delta * 8.0)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and attack_cooldown <= 0.0:
		attack()
	move_and_slide()
	global_position.y = max(global_position.y, 0.65)

func attack() -> void:
	attack_cooldown = 0.48
	sword_sound.play()
	var start := sword.rotation
	var tween := create_tween()
	sword.rotation = start
	tween.tween_property(sword, "rotation", start * Quaternion(Vector3.UP, -1.8), 0.12)
	tween.tween_property(sword, "rotation", start, 0.25)
	var hit := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 1.7, 2.2)
	shape.shape = box
	hit.add_child(shape)
	hit.position = Vector3(0, 1.0, -1.0)
	add_child(hit)
	await get_tree().create_timer(0.08).timeout
	for body in hit.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(1)
	hit.queue_free()
