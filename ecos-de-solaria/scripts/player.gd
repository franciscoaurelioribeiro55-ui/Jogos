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
var backpack: Node3D
var head_node: Node3D
var sword_sound: AudioStreamPlayer
var look_touch_id := -1
var last_look_position := Vector2.ZERO
var virtual_move := Vector2.ZERO
var power_cooldowns := [0.0, 0.0]
var speed_boost_timer := 0.0
var run_timer := 0.0
var run_cooldown := 0.0
var run_active := false
var max_health := 700
var health := 700
var sword_ready_position := Vector3(0.62, 1.18, -0.06)
var sword_sheathed_position := Vector3(0.62, 0.64, 0.28)
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso_node: Node3D
var hips_node: Node3D
var neck_node: Node3D
var left_boot: Node3D
var right_boot: Node3D
var animation_time := 0.0
var attack_anim_timer := 0.0
var idle_timer := 0.0
var idle_voice_played := false
var is_mounted := false
var mount_target: Node3D
var player_collision: CollisionShape3D

func _ready() -> void:
	_collision()
	_build_visual()
	_build_camera()
	_build_audio()
	set_physics_process(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > 260.0:
			look_touch_id = event.index
			last_look_position = event.position
		elif not event.pressed and event.index == look_touch_id:
			look_touch_id = -1
	elif event is InputEventScreenDrag and event.index == look_touch_id:
		look(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		look(event.relative)

func _collision() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	shape.shape = capsule
	shape.position.y = 0.90
	add_child(shape)
	player_collision = shape

func _mat(color: Color, metallic := 0.0, roughness := 0.72) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	return m

func _mesh(mesh: Mesh, color: Color, parent: Node3D, pos := Vector3.ZERO, metallic := 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _mat(color, metallic)
	node.position = pos
	parent.add_child(node)
	return node

func _build_visual() -> void:
	visual = Node3D.new()
	visual.name = "AventureiroHumanoOriginal"
	visual.scale = Vector3(0.88, 0.88, 0.88)
	add_child(visual)
	var hips := CapsuleMesh.new()
	hips.radius = 0.38
	hips.height = 0.42
	hips_node = _mesh(hips, Color("#594536"), visual, Vector3(0, 0.70, 0))
	var torso := CapsuleMesh.new()
	torso.radius = 0.42
	torso.height = 1.18
	torso_node = _mesh(torso, Color("#4d806e"), visual, Vector3(0, 1.22, 0))
	var shoulder := BoxMesh.new()
	shoulder.size = Vector3(1.08, 0.28, 0.56)
	_mesh(shoulder, Color("#5d927d"), visual, Vector3(0, 1.53, 0))
	var belt := TorusMesh.new()
	belt.inner_radius = 0.34
	belt.outer_radius = 0.39
	belt.rings = 12
	belt.ring_segments = 18
	var belt_node := _mesh(belt, Color("#35251f"), visual, Vector3(0, 0.82, 0))
	belt_node.rotation_degrees.x = 90.0
	head_node = Node3D.new()
	head_node.name = "CabecaAcompanhaCamera"
	head_node.position = Vector3(0, 2.10, 0)
	visual.add_child(head_node)
	var head := SphereMesh.new()
	head.radius = 0.37
	head.height = 0.74
	var head_mesh := _mesh(head, Color("#bd876c"), head_node)
	head_mesh.scale = Vector3(0.96, 1.06, 0.94)
	var neck := CylinderMesh.new()
	neck.top_radius = 0.14
	neck.bottom_radius = 0.17
	neck.height = 0.28
	neck_node = _mesh(neck, Color("#a96f59"), visual, Vector3(0, 1.78, 0))
	var leg := CapsuleMesh.new()
	leg.radius = 0.14
	leg.height = 0.92
	left_leg = _mesh(leg, Color("#394b59"), visual, Vector3(-0.22, 0.38, 0))
	right_leg = _mesh(leg, Color("#394b59"), visual, Vector3(0.22, 0.38, 0))
	var boot := BoxMesh.new()
	boot.size = Vector3(0.32, 0.18, 0.56)
	left_boot = _mesh(boot, Color("#2d2421"), visual, Vector3(-0.22, 0.08, -0.08))
	right_boot = _mesh(boot, Color("#2d2421"), visual, Vector3(0.22, 0.08, -0.08))
	var arm := CapsuleMesh.new()
	arm.radius = 0.125
	arm.height = 0.84
	left_arm = _mesh(arm, Color("#4d806e"), visual, Vector3(-0.55, 1.12, 0))
	right_arm = _mesh(arm, Color("#4d806e"), visual, Vector3(0.55, 1.12, 0))
	left_arm.rotation_degrees.z = -8.0
	right_arm.rotation_degrees.z = 8.0
	var hand := SphereMesh.new()
	hand.radius = 0.14
	hand.height = 0.28
	_mesh(hand, Color("#bd876c"), visual, Vector3(-0.60, 0.68, 0))
	_mesh(hand, Color("#bd876c"), visual, Vector3(0.60, 0.68, 0))
	var eye := SphereMesh.new()
	eye.radius = 0.045
	eye.height = 0.09
	_mesh(eye, Color("#172126"), head_node, Vector3(-0.13, 0.02, -0.34))
	_mesh(eye, Color("#172126"), head_node, Vector3(0.13, 0.02, -0.34))
	var nose := SphereMesh.new()
	nose.radius = 0.045
	nose.height = 0.09
	_mesh(nose, Color("#a96f59"), head_node, Vector3(0, -0.03, -0.36))
	# Chapéu de viajante original, sem copiar personagens existentes.
	var hat_brim := CylinderMesh.new()
	hat_brim.top_radius = 0.55
	hat_brim.bottom_radius = 0.62
	hat_brim.height = 0.08
	_mesh(hat_brim, Color("#302a28"), head_node, Vector3(0, 0.42, 0))
	var hat_crown := CylinderMesh.new()
	hat_crown.top_radius = 0.36
	hat_crown.bottom_radius = 0.40
	hat_crown.height = 0.34
	_mesh(hat_crown, Color("#403633"), head_node, Vector3(0, 0.61, 0))
	# Bolsa atrás, com alças e balanço independente do corpo.
	backpack = Node3D.new()
	backpack.name = "BolsaDeViagem"
	backpack.position = Vector3(0, 1.05, 0.42)
	visual.add_child(backpack)
	var pack := BoxMesh.new()
	pack.size = Vector3(0.62, 0.78, 0.28)
	_mesh(pack, Color("#8a5a35"), backpack)
	var strap := TorusMesh.new()
	strap.inner_radius = 0.06
	strap.outer_radius = 0.09
	strap.rings = 8
	strap.ring_segments = 10
	_mesh(strap, Color("#d4a45e"), backpack, Vector3(-0.28, 0.05, -0.18))
	_mesh(strap, Color("#d4a45e"), backpack, Vector3(0.28, 0.05, -0.18))
	# Espada com guarda, cabo e lâmina metálica.
	var blade := BoxMesh.new()
	blade.size = Vector3(0.12, 1.55, 0.18)
	sword = _mesh(blade, Color("#e9f6ff"), visual, Vector3(0.62, 1.18, -0.06), 0.85)
	sword.rotation_degrees = Vector3(0, 0, -35)
	var guard := BoxMesh.new()
	guard.size = Vector3(0.7, 0.1, 0.16)
	_mesh(guard, Color("#d6a348"), visual, Vector3(0.62, 0.47, -0.06), 0.55)
	var handle := CylinderMesh.new()
	handle.top_radius = 0.08
	handle.bottom_radius = 0.08
	handle.height = 0.46
	_mesh(handle, Color("#4b2b24"), visual, Vector3(0.62, 0.18, -0.06))

func _build_camera() -> void:
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 3.15
	spring_arm.margin = 0.30
	spring_arm.collision_mask = 1
	spring_arm.rotation = Vector3(pitch, yaw, 0)
	add_child(spring_arm)
	camera = Camera3D.new()
	camera.name = "CameraOmbro"
	camera.position = Vector3(0.82, 1.42, 0)
	camera.fov = 64.0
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
	elif action == "power1" and pressed:
		use_power(1)
	elif action == "power2" and pressed:
		use_power(2)
	elif action == "attack" and pressed:
		attack()
	elif action == "run" and pressed:
		toggle_run()
	elif action == "mount" and pressed:
		if get_parent().has_method("interact_mount"):
			get_parent().interact_mount()

func set_virtual_move(value: Vector2) -> void:
	virtual_move = value

func look(delta: Vector2) -> void:
	yaw -= delta.x * 0.006
	# Limite firme: a câmera nunca aponta para baixo do horizonte do terreno.
	pitch = clamp(pitch - delta.y * 0.004, -0.34, 0.20)
	spring_arm.rotation = Vector3(pitch, yaw, 0)
	if camera and camera.global_position.y < 0.72:
		camera.global_position.y = 0.72

func toggle_run() -> void:
	if run_cooldown > 0.0:
		dialogue_feedback("Aguarde %.0f segundos para correr novamente." % run_cooldown)
		return
	if run_active:
		return
	run_active = true
	run_timer = 12.0
	dialogue_feedback("Corrida ativada por 12 segundos.")

func _physics_process(delta: float) -> void:
	animation_time += delta
	attack_anim_timer = max(attack_anim_timer - delta, 0.0)
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	for i in range(power_cooldowns.size()): power_cooldowns[i] = max(power_cooldowns[i] - delta, 0.0)
	speed_boost_timer = max(speed_boost_timer - delta, 0.0)
	if run_active:
		run_timer = max(run_timer - delta, 0.0)
		if run_timer <= 0.0:
			run_active = false
			run_cooldown = 30.0
	if run_cooldown > 0.0:
		run_cooldown = max(run_cooldown - delta, 0.0)
	var x := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var z := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	x += virtual_move.x
	z += virtual_move.y
	if input_state.left: x -= 1.0
	if input_state.right: x += 1.0
	if input_state.forward: z -= 1.0
	if input_state.back: z += 1.0
	var direction := Vector3(x, 0, z).limit_length(1.0)
	if direction.length() > 0.05 or velocity.length() > 0.35:
		idle_timer = 0.0
		idle_voice_played = false
	else:
		idle_timer += delta
		if idle_timer >= 40.0 and not idle_voice_played:
			idle_voice_played = true
			if get_parent().has_method("play_idle_voice"):
				get_parent().play_idle_voice()
	var basis := Basis(Vector3.UP, yaw)
	var current_speed := speed * (2.35 if run_active else (1.8 if speed_boost_timer > 0.0 else 1.0))
	var desired := (basis * Vector3(direction.x, 0, direction.z)) * current_speed
	if is_mounted:
		if get_parent().has_method("move_mounted_donkey"):
			get_parent().move_mounted_donkey(direction, run_active or speed_boost_timer > 0.0, delta)
		_animate_mounted_body(direction.length() > 0.05, run_active, delta)
		if head_node:
			head_node.rotation.y = lerp_angle(head_node.rotation.y, clamp(yaw - visual.rotation.y, -0.9, 0.9), delta * 7.0)
			head_node.rotation.x = lerp(head_node.rotation.x, clamp(pitch * 0.65, -0.5, 0.35), delta * 7.0)
		return
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)
	if not is_on_floor(): velocity.y -= gravity * delta
	if (Input.is_key_pressed(KEY_SPACE) or jump_pressed) and is_on_floor():
		velocity.y = jump_velocity
		jump_pressed = false
	if direction.length() > 0.05:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-desired.x, -desired.z), delta * 8.0)
		backpack.rotation.z = sin(Time.get_ticks_msec() * 0.012) * 0.08
		backpack.position.y = 1.05 + sin(Time.get_ticks_msec() * 0.018) * 0.035
	else:
		backpack.rotation.z = lerp(backpack.rotation.z, 0.0, delta * 5.0)
	var moving := direction.length() > 0.05
	var running := moving and (run_active or current_speed > speed * 1.12)
	_animate_body(moving, running, delta)
	# A cabeça acompanha suavemente o rumo da câmera, sem girar o tronco inteiro.
	if head_node:
		head_node.rotation.y = lerp_angle(head_node.rotation.y, clamp(yaw - visual.rotation.y, -0.9, 0.9), delta * 7.0)
		head_node.rotation.x = lerp(head_node.rotation.x, clamp(pitch * 0.65, -0.5, 0.35), delta * 7.0)
	if Input.is_key_pressed(KEY_1): use_power(1)
	if Input.is_key_pressed(KEY_2): use_power(2)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and attack_cooldown <= 0.0:
		attack()
	move_and_slide()
	global_position.y = max(global_position.y, 0.62)
	if camera and camera.global_position.y < 0.72:
		camera.global_position.y = 0.72

func attack() -> void:
	attack_cooldown = 0.48
	attack_anim_timer = 0.42
	sword_sound.play()
	# Saque rápido da cintura: a lâmina começa baixa e avança para a frente durante o golpe.
	var start := sword.rotation
	sword.position = sword_sheathed_position
	sword.rotation_degrees = Vector3(-18, 0, -55)
	var tween := create_tween()
	tween.set_parallel(false)
	tween.tween_property(sword, "position", sword_ready_position + Vector3(0, 0.0, -0.55), 0.10)
	tween.tween_property(sword, "rotation", start * Quaternion(Vector3.UP, -1.8), 0.12)
	tween.tween_property(sword, "rotation", start, 0.25)
	tween.tween_property(sword, "position", sword_ready_position, 0.12)
	var hit := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 1.8, 2.4)
	shape.shape = box
	hit.add_child(shape)
	hit.position = Vector3(0, 1.0, -1.0)
	add_child(hit)
	await get_tree().create_timer(0.08).timeout
	for body in hit.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(10)
	for area in hit.get_overlapping_areas():
		if area.has_method("take_damage"):
			area.take_damage(10)
	hit.queue_free()

func _animate_body(moving: bool, running: bool, delta: float) -> void:
	var breath := sin(animation_time * 2.2)
	if moving:
		var stride := sin(animation_time * (10.5 if running else 7.2))
		var leg_swing := 0.64 if running else 0.42
		var arm_swing := 0.38 if running else 0.24
		left_leg.rotation.x = lerp(left_leg.rotation.x, stride * leg_swing, delta * 12.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, -stride * leg_swing, delta * 12.0)
		left_arm.rotation.x = lerp(left_arm.rotation.x, -stride * arm_swing, delta * 10.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, stride * arm_swing, delta * 10.0)
		hips_node.rotation.y = lerp(hips_node.rotation.y, sin(animation_time * 5.2) * (0.045 if running else 0.025), delta * 8.0)
		torso_node.rotation.x = lerp(torso_node.rotation.x, -0.055 if running else -0.018, delta * 7.0)
		visual.rotation.z = lerp(visual.rotation.z, sin(animation_time * 5.8) * (0.045 if running else 0.025), delta * 8.0)
		visual.position.y = lerp(visual.position.y, abs(stride) * (0.055 if running else 0.028), delta * 10.0)
	else:
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, delta * 7.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, delta * 7.0)
		left_arm.rotation.x = lerp(left_arm.rotation.x, breath * 0.045, delta * 5.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -breath * 0.045, delta * 5.0)
		torso_node.scale.y = lerp(torso_node.scale.y, 1.0 + breath * 0.018, delta * 4.0)
		hips_node.rotation.y = lerp(hips_node.rotation.y, 0.0, delta * 5.0)
		torso_node.rotation.x = lerp(torso_node.rotation.x, 0.0, delta * 5.0)
		visual.rotation.z = lerp(visual.rotation.z, 0.0, delta * 5.0)
		visual.position.y = lerp(visual.position.y, breath * 0.012, delta * 4.0)
	if attack_anim_timer > 0.0:
		# Estocada: o braço empurra a espada para a frente.
			right_arm.rotation.x = lerp(right_arm.rotation.x, -0.72, delta * 18.0)

func _animate_mounted_body(moving: bool, running: bool, delta: float) -> void:
	var stride := sin(animation_time * (12.5 if running else 7.5)) if moving else 0.0
	left_leg.rotation.x = lerp(left_leg.rotation.x, 0.35 + stride * 0.18, delta * 8.0)
	right_leg.rotation.x = lerp(right_leg.rotation.x, 0.35 - stride * 0.18, delta * 8.0)
	left_arm.rotation.x = lerp(left_arm.rotation.x, -0.30, delta * 8.0)
	right_arm.rotation.x = lerp(right_arm.rotation.x, -0.30, delta * 8.0)
	torso_node.rotation.x = lerp(torso_node.rotation.x, -0.08, delta * 6.0)
	backpack.rotation.z = lerp(backpack.rotation.z, sin(animation_time * 5.0) * 0.04, delta * 6.0)

func mount_donkey(target: Node3D) -> void:
	if is_mounted:
		return
	is_mounted = true
	mount_target = target
	velocity = Vector3.ZERO
	if player_collision:
		player_collision.disabled = true
	collision_layer = 0
	collision_mask = 0
	visual.rotation.y = target.rotation.y

func dismount_donkey(exit_position: Vector3) -> void:
	if not is_mounted:
		return
	is_mounted = false
	mount_target = null
	global_position = exit_position
	velocity = Vector3.ZERO
	if player_collision:
		player_collision.disabled = false
	collision_layer = 1
	collision_mask = 1
	visual.rotation = Vector3.ZERO
	visual.position = Vector3.ZERO
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO
	left_arm.rotation = Vector3(0, 0, -8.0)
	right_arm.rotation = Vector3(0, 0, 8.0)
	torso_node.rotation = Vector3.ZERO

func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	dialogue_feedback("Você recebeu %d de dano. Vida: %d/%d" % [amount, health, max_health])
	if health <= 0:
		health = max_health
		global_position = Vector3(0, 0.7, 5)
		dialogue_feedback("Você caiu, mas a luz de Solária o trouxe de volta.")

func use_power(which: int) -> void:
	if which < 1 or which > 2 or power_cooldowns[which - 1] > 0.0: return
	power_cooldowns[which - 1] = [2.5, 8.0, 12.0][which - 1]
	if which == 1:
		# Dash cortador: avanço rápido acompanhado do golpe da espada.
		velocity += -visual.global_transform.basis.z * 13.0
		sword.position = sword_sheathed_position
		sword.rotation_degrees = Vector3(-22, 0, -55)
		attack()
		sword.modulate = Color("#fff1a8")
		create_tween().tween_property(sword, "modulate", Color.WHITE, 0.35)
	elif which == 2:
		# Velocidade muito grande por seis minutos.
		speed_boost_timer = 360.0
		power_cooldowns[which - 1] = 365.0
		dialogue_feedback("Velocidade solar ativada por 6 minutos!")
	else:
		return

func dialogue_feedback(text: String) -> void:
	var world := get_parent()
	if world.has_method("_update_status"):
		var label := world.get("dialogue") as Label
		if label: label.text = text
