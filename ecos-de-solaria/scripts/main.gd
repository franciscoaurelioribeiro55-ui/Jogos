extends Node3D

var player: SolariaPlayer
var dialogue: Label
var objective: Label
var prompt: Label
var crystal_active := false
var touch_layer: CanvasLayer
var intro_panel: Panel
var world_time := 0.0
var npc_nodes: Array[Node3D] = []
var hostile_nodes: Array[Node3D] = []
var voice_sound: AudioStreamPlayer
var prologue_audio: AudioStreamPlayer
var background_music: AudioStreamPlayer
var npc_female_voice: AudioStreamPlayer
var mist_voice: AudioStreamPlayer
var idle_voice: AudioStreamPlayer
var portal_surface: Area3D
var portal_depth: Area3D
var world_environment: WorldEnvironment
var fog_environment: Environment
var in_depth := false
var intro_open := true
var gold := 0
var evolution := 0
var chests_opened := 0
var portal_requirement := 3
var player_level := 1
var defeated_count := 0
var follower_npc: Node3D
var final_boss: SolariaNPC
var minimap: SolariaMinimap
var rain_particles: GPUParticles3D
var night_light: DirectionalLight3D
var goblin_voice_players: Array[AudioStreamPlayer] = []
var foliage_nodes: Array[Node3D] = []
var donkey: Node3D
var donkey_legs: Array[MeshInstance3D] = []
var donkey_ear_nodes: Array[MeshInstance3D] = []
var donkey_pack_nodes: Array[MeshInstance3D] = []
var donkey_body_node: MeshInstance3D
var donkey_velocity := Vector3.ZERO
var donkey_acceleration := 8.0
var donkey_braking := 11.0
var donkey_saddle: Node3D
var mount_trigger: Area3D
var mount_button: Button

func _ready() -> void:
	_build_environment()
	_build_world()
	_build_player()
	_build_ui()
	_build_chests()
	intro_open = false

func _tone(freq: float, duration: float) -> AudioStreamWAV:
	var rate := 22050
	var bytes := PackedByteArray()
	for i in range(int(rate * duration)):
		var envelope := 1.0 - float(i) / float(rate * duration)
		var value := int(sin(TAU * freq * float(i) / rate) * envelope * 8500.0)
		bytes.append(value & 255)
		bytes.append((value >> 8) & 255)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _build_audio() -> void:
	# O deserto atual não usa narração, música, vozes ou sons de inimigos.
	pass

func mat(color: Color, roughness := 0.8, emission := Color.BLACK, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	if emission != Color.BLACK:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 1.8
	return m

func box(pos: Vector3, size: Vector3, color: Color, collision := true) -> MeshInstance3D:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	mesh.material_override = mat(color)
	body.add_child(mesh)
	if collision:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
	return mesh

func _build_environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	world_environment = env
	fog_environment = e
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#5d82aa")
	sky_material.sky_horizon_color = Color("#e5b978")
	sky_material.ground_bottom_color = Color("#a86f43")
	sky_material.ground_horizon_color = Color("#d49a5d")
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.08
	sky.sky_material = sky_material
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#f5c98d")
	e.ambient_light_energy = 0.75
	e.glow_enabled = true
	e.glow_intensity = 0.22
	e.fog_enabled = true
	e.fog_light_color = Color("#d8a36d")
	e.fog_density = 0.0025
	e.fog_height = 2.2
	e.fog_height_density = 0.045
	e.fog_sky_affect = 0.28
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_color = Color("#ffe0a8")
	sun.light_energy = 1.05
	night_light = sun
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 125.0
	sun.shadow_bias = 0.04
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-2, 8, -4)
	fill.light_color = Color("#9fc7c8")
	fill.light_energy = 0.72
	fill.omni_range = 20.0
	add_child(fill)

func _build_night_rain() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "ChuvaNoturna"
	rain_particles.amount = 900
	rain_particles.lifetime = 1.25
	rain_particles.preprocess = 1.25
	rain_particles.local_coords = false
	rain_particles.position = Vector3(0, 15, 0)
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0, -1, 0)
	process_material.gravity = Vector3(0, -7, 0)
	process_material.initial_velocity_min = 15.0
	process_material.initial_velocity_max = 21.0
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(48, 2, 48)
	rain_particles.process_material = process_material
	var drop := QuadMesh.new()
	drop.size = Vector2(0.025, 1.2)
	var rain_mat := StandardMaterial3D.new()
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.albedo_color = Color(0.56, 0.72, 1.0, 0.46)
	rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = rain_mat
	rain_particles.draw_pass_1 = drop
	add_child(rain_particles)

func _build_world() -> void:
	# Mundo aberto de areia: uma área ampla e plana, sem vila, história ou NPCs.
	box(Vector3(0, -0.3, 0), Vector3(220, 0.5, 220), Color("#9b633c"))
	box(Vector3(0, -0.02, 0), Vector3(210, 0.12, 210), Color("#d9a15d"), false)
	for p in [Vector3(-72, 0.08, -62), Vector3(-42, 0.08, 48), Vector3(25, 0.08, -78), Vector3(70, 0.08, 55), Vector3(0, 0.08, 0)]:
		var dune := box(p, Vector3(24, 0.16, 5), Color("#e4b56d"), false)
		dune.rotation_degrees.y = -12.0
	for p in [Vector3(-88, 0.0, -72), Vector3(-70, 0.0, -20), Vector3(-54, 0.0, 42), Vector3(-22, 0.0, -64), Vector3(5, 0.0, -35), Vector3(30, 0.0, 72), Vector3(56, 0.0, -48), Vector3(78, 0.0, 10), Vector3(88, 0.0, 70), Vector3(12, 0.0, 36), Vector3(-82, 0.0, 65), Vector3(64, 0.0, 42), Vector3(-6, 0.0, 82), Vector3(42, 0.0, 84), Vector3(-42, 0.0, -84)]:
		_cactus(p)
	for chest_pos in [Vector3(-15, 0.35, -5), Vector3(32, 0.35, -28), Vector3(67, 0.35, 22), Vector3(-54, 0.35, 38), Vector3(18, 0.35, 55)]:
		_add_chest(chest_pos)
	_build_underground()

func _cactus(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.28
	trunk.bottom_radius = 0.38
	trunk.height = 2.8
	var body := _mesh_world(trunk, Color("#4f754b"), root, Vector3(0, 1.4, 0))
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = 0.16
	arm_mesh.bottom_radius = 0.22
	arm_mesh.height = 1.25
	for side in [-1.0, 1.0]:
		var arm := _mesh_world(arm_mesh, Color("#5d8650"), root, Vector3(0.48 * side, 1.35 + (0.25 if side > 0 else 0.0), 0))
		arm.rotation_degrees.z = -58.0 * side
	var flower := SphereMesh.new()
	flower.radius = 0.18
	flower.height = 0.25
	_mesh_world(flower, Color("#e9bd63"), root, Vector3(0, 2.9, 0))
	foliage_nodes.append(root)

func _mesh_world(mesh: Mesh, color: Color, parent: Node3D, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat(color)
	node.position = pos
	parent.add_child(node)
	return node

func _house(pos: Vector3, wall_color: Color, roof_color: Color) -> void:
	box(pos + Vector3(0, 1.0, 0), Vector3(4.5, 2.0, 4.0), wall_color)
	var roof_a := box(pos + Vector3(-1.0, 2.15, 0), Vector3(2.7, 0.28, 4.5), roof_color, false)
	var roof_b := box(pos + Vector3(1.0, 2.15, 0), Vector3(2.7, 0.28, 4.5), roof_color, false)
	roof_a.rotation_degrees.z = 26.0
	roof_b.rotation_degrees.z = -26.0
	box(pos + Vector3(0, 0.76, -2.06), Vector3(0.82, 1.55, 0.10), Color("#4b3029"), false)
	box(pos + Vector3(-1.30, 1.22, -2.08), Vector3(0.72, 0.62, 0.08), Color("#9ec2c2"), false)
	box(pos + Vector3(1.30, 1.22, -2.08), Vector3(0.72, 0.62, 0.08), Color("#9ec2c2"), false)
	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(0, 1.55, -2.22)
	lamp.light_color = Color("#ffd38a")
	lamp.light_energy = 1.15
	lamp.omni_range = 6.0
	add_child(lamp)
	var lamp_mesh := MeshInstance3D.new()
	var lamp_sphere := SphereMesh.new()
	lamp_sphere.radius = 0.10
	lamp_sphere.height = 0.20
	lamp_mesh.mesh = lamp_sphere
	lamp_mesh.material_override = mat(Color("#ffd98f"), 0.25, Color("#ffb84d"))
	lamp_mesh.position = lamp.position
	add_child(lamp_mesh)

func _add_ground_details() -> void:
	for p in [Vector3(-14, 0.075, 4), Vector3(11, 0.078, -4), Vector3(19, 0.08, -7), Vector3(-2, 0.078, 18)]:
		var puddle := box(p, Vector3(2.4, 0.025, 0.9), Color("#3c5960"), false)
		puddle.rotation_degrees.y = 18.0
	for p in [Vector3(-16, 0.08, -4), Vector3(4, 0.08, -14), Vector3(17, 0.08, 7), Vector3(-10, 0.08, 13)]:
		var grass_root := Node3D.new()
		grass_root.position = p
		add_child(grass_root)
		for side in [-1.0, 0.0, 1.0]:
			var blade := box(Vector3(side * 0.18, 0.30, 0), Vector3(0.08, 0.62, 0.08), Color("#66815c"), false)
			blade.rotation_degrees.z = side * 16.0
			blade.reparent(grass_root)
			blade.position = Vector3(side * 0.18, 0.30, 0)
		foliage_nodes.append(grass_root)

func _tree(pos: Vector3) -> void:
	box(pos + Vector3(0, 1.45, 0), Vector3(0.62, 2.9, 0.62), Color("#564238"))
	var branch_a := box(pos + Vector3(-0.34, 2.05, 0), Vector3(0.18, 1.5, 0.18), Color("#5d4738"), false)
	branch_a.rotation_degrees.z = -34.0
	var branch_b := box(pos + Vector3(0.36, 2.35, 0.05), Vector3(0.16, 1.25, 0.16), Color("#5d4738"), false)
	branch_b.rotation_degrees.z = 38.0
	var crown_root := Node3D.new()
	crown_root.position = pos + Vector3(0, 3.0, 0)
	add_child(crown_root)
	for offset in [Vector3(0, 0.45, 0), Vector3(-0.72, 0.05, 0.08), Vector3(0.72, 0.12, -0.05), Vector3(0, 0.05, 0.65)]:
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.05
		sphere.height = 2.15
		crown.mesh = sphere
		crown.material_override = mat(Color("#315d49"), 0.92)
		crown.position = offset
		crown.scale = Vector3(1.0, 0.82, 1.0)
		crown_root.add_child(crown)
	foliage_nodes.append(crown_root)

func _add_npc(pos: Vector3, name_text: String, line: String) -> void:
	var npc := StaticBody3D.new()
	npc.position = pos
	npc.set_meta("npc_name", name_text)
	npc.set_meta("npc_line", line)
	add_child(npc)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	npc.add_child(cs)
	var body := MeshInstance3D.new()
	var torso := CapsuleMesh.new()
	torso.radius = 0.35
	torso.height = 1.18
	body.mesh = torso
	body.material_override = mat(Color("#657d85"), 0.82)
	body.position = Vector3(0, 1.08, 0)
	npc.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.31
	head_mesh.height = 0.62
	head.mesh = head_mesh
	head.material_override = mat(Color("#b98569"), 0.92)
	head.position = Vector3(0, 1.92, 0)
	npc.add_child(head)
	var limb := CapsuleMesh.new()
	limb.radius = 0.10
	limb.height = 0.75
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		arm.mesh = limb
		arm.material_override = mat(Color("#536a73"), 0.86)
		arm.position = Vector3(0.46 * side, 1.08, 0)
		arm.rotation_degrees.z = -8.0 * side
		npc.add_child(arm)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.13
		leg_mesh.height = 0.84
		leg.mesh = leg_mesh
		leg.material_override = mat(Color("#3e4b52"), 0.9)
		leg.position = Vector3(0.19 * side, 0.37, 0)
		npc.add_child(leg)
		box(pos + Vector3(0.19 * side, 0.10, -0.04), Vector3(0.28, 0.16, 0.52), Color("#302c2b"), false)
	npc_nodes.append(npc)

func _add_female_npc(pos: Vector3) -> Node3D:
	var npc := StaticBody3D.new()
	npc.position = pos
	npc.set_meta("npc_name", "Dona Kaka")
	npc.set_meta("npc_line", "Você é o nosso salvador? Kakakkak! É uma peladinha, né? Cadê as câmeras?")
	npc.set_meta("female_voice", true)
	add_child(npc)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	npc.add_child(cs)
	var body := MeshInstance3D.new()
	var dress := CapsuleMesh.new()
	dress.radius = 0.4
	dress.height = 1.35
	body.mesh = dress
	body.material_override = mat(Color("#b75b85"))
	body.position.y = 0.85
	npc.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.32
	head_mesh.height = 0.64
	head.mesh = head_mesh
	head.material_override = mat(Color("#d9a67c"))
	head.position.y = 1.85
	npc.add_child(head)
	# Braços dobrados, formando a pose de mão na cintura.
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.1
		arm_mesh.height = 0.55
		arm.mesh = arm_mesh
		arm.material_override = mat(Color("#d9a67c"))
		arm.position = Vector3(0.34 * side, 1.05, -0.08)
		arm.rotation_degrees = Vector3(0, 0, -55.0 * side)
		npc.add_child(arm)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.11
		leg_mesh.height = 0.62
		leg.mesh = leg_mesh
		leg.material_override = mat(Color("#4d3b4e"), 0.88)
		leg.position = Vector3(0.18 * side, 0.28, 0)
		npc.add_child(leg)
	npc_nodes.append(npc)
	return npc

func _add_chest(pos: Vector3) -> void:
	var chest := TreasureChest.new()
	chest.position = pos
	chest.set_meta("chest", true)
	add_child(chest)
	chest.setup(self)

func _build_chests() -> void:
	# Os baús são criados durante a construção do mapa; esta função mantém o ponto de extensão.
	pass

func _build_hostiles() -> void:
	# O novo modo é exploração livre e pacífica: não há inimigos hostis nem dano.
	pass

func _spawn_cave_enemy(pos: Vector3, enemy_level: int, cave_name: String, index: int) -> void:
	var enemy := SolariaNPC.new()
	enemy.position = pos
	enemy.cave_enemy = true
	enemy.set_meta("cave_name", cave_name)
	add_child(enemy)
	enemy.setup(player, true)
	enemy.setup_level(enemy_level)
	var kind := "rato"
	var line := ""
	var audio_path := ""
	if index >= 10 and index < 17:
		kind = "morcego"
	elif index >= 17 and index < 20:
		kind = "goblin"
		line = ["Sem cor... sem brilho... o chefe levou tudo!", "O Cristal foi pra baixo... mais fundo...", "Ele quebrou a luz... agora tudo é cinza..."][index - 17]
		audio_path = "res://assets/audio/goblin_%d_%s.wav" % [index - 16, ["cinza", "fundo", "luz"][index - 17]]
	enemy.configure_type(kind, line, audio_path)
	hostile_nodes.append(enemy)

func _build_underground() -> void:
	# Duas cavernas amplas ligadas por uma galeria subterrânea.
	box(Vector3(0, -5.2, 10), Vector3(76, 0.4, 42), Color("#252628"))
	box(Vector3(-24, -3.2, 10), Vector3(0.5, 4.0, 42), Color("#494b4d"))
	box(Vector3(24, -3.2, 10), Vector3(0.5, 4.0, 42), Color("#494b4d"))
	box(Vector3(0, -3.2, -3), Vector3(32, 4.0, 0.5), Color("#494b4d"))
	box(Vector3(0, -3.2, 31), Vector3(76, 4.0, 0.5), Color("#494b4d"))
	_build_cave_art()
	_add_sign("CAVERNA NORTE\nNíveis 1-5", Vector3(-15, -2.1, 1), Color("#b5d6d1"))
	_add_sign("CAVERNA LESTE\nNíveis 1-5", Vector3(14, -2.1, 1), Color("#b5d6d1"))
	for p in [Vector3(-8, -4.0, 7), Vector3(0, -4.0, 14), Vector3(8, -4.0, 9)]:
		var crystal := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(1.0, 2.6, 1.0)
		crystal.mesh = prism
		crystal.material_override = mat(Color("#9a9a9a"), 0.2, Color("#4d4d4d"))
		crystal.position = p
		add_child(crystal)
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = Color("#777777")
		light.light_energy = 0.35
		light.omni_range = 8.0
		add_child(light)
	portal_surface = _portal(Vector3(20, 0.5, 18), false)
	portal_depth = _portal(Vector3(0, -4.6, 20), true)
	_add_crystal(Vector3(0, -3.7, 18))

func _build_cave_art() -> void:
	# Entrada grande e escura na superfície: um buraco visual que aponta para o subterrâneo.
	var pit := MeshInstance3D.new()
	var pit_mesh := CylinderMesh.new()
	pit_mesh.top_radius = 8.0
	pit_mesh.bottom_radius = 6.4
	pit_mesh.height = 0.32
	pit.mesh = pit_mesh
	pit.position = Vector3(20, 0.10, 18)
	pit.material_override = mat(Color("#090a0b"), 0.95)
	add_child(pit)
	var rim := MeshInstance3D.new()
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 6.8
	rim_mesh.outer_radius = 8.2
	rim.mesh = rim_mesh
	rim.position = Vector3(20, 0.22, 18)
	rim.material_override = mat(Color("#55575a"))
	add_child(rim)
	for p in [Vector3(14, 0.35, 18), Vector3(26, 0.4, 18), Vector3(18, 0.35, 12), Vector3(22, 0.3, 24), Vector3(15.2, 0.28, 22.5), Vector3(24.5, 0.28, 13.5)]:
		box(p, Vector3(1.8, 0.7, 1.1), Color("#686a6d"), false)
	# Pedras rachadas estilizadas em preto, branco e cinza; sem cores saturadas na caverna.
	for p in [Vector3(-18, -4.55, 5), Vector3(-13, -4.5, 12), Vector3(-5, -4.55, 18), Vector3(5, -4.5, 8), Vector3(13, -4.55, 15), Vector3(19, -4.45, 25)]:
		var rock := box(p, Vector3(2.4, 0.8, 1.5), Color("#77797b"), false)
		rock.rotation_degrees = Vector3(0, 27.0, -12.0)

func _add_sign(text: String, pos: Vector3, color: Color) -> void:
	box(pos + Vector3(0, -0.8, 0), Vector3(0.16, 1.6, 0.16), Color("#66432f"))
	var board := Label3D.new()
	board.text = text
	board.position = pos
	board.font_size = 32
	board.modulate = color
	board.outline_size = 8
	board.outline_modulate = Color("#17252a")
	board.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(board)

func _portal(pos: Vector3, depth: bool) -> Area3D:
	var portal := Area3D.new()
	portal.position = pos
	portal.set_meta("depth_portal", depth)
	portal.set_meta("locked", depth)
	add_child(portal)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.2
	shape.shape = sphere
	portal.add_child(shape)
	var mesh := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 1.3
	ring.outer_radius = 1.5
	mesh.mesh = ring
	mesh.material_override = mat(Color("#5de3d4"), 0.3, Color("#43cfc4"))
	mesh.rotation_degrees.x = 90
	mesh.position.y = 1.2
	portal.add_child(mesh)
	return portal

func _add_crystal(pos: Vector3) -> void:
	var crystal := Area3D.new()
	crystal.position = pos
	crystal.set_meta("crystal", true)
	add_child(crystal)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.0
	collision.shape = sphere
	crystal.add_child(collision)
	var mesh := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(1.2, 2.8, 1.2)
	mesh.mesh = prism
	mesh.material_override = mat(Color("#73f2e6"), 0.3, Color("#3be5d4"))
	mesh.position.y = 1.4
	crystal.add_child(mesh)
	var light := OmniLight3D.new()
	light.light_color = Color("#50e8dc")
	light.light_energy = 2.0
	light.omni_range = 7.0
	crystal.add_child(light)

func _build_player() -> void:
	player = SolariaPlayer.new()
	player.position = Vector3(0, 0.7, 5)
	add_child(player)
	_build_donkey()

func _build_donkey() -> void:
	donkey = Node3D.new()
	donkey.name = "JumentoCompanheiro"
	donkey.position = player.position + Vector3(-2.0, 0.0, 1.4)
	add_child(donkey)
	# Corpo adulto de carga: mais alto, largo e alongado que o protótipo anterior.
	var body := CapsuleMesh.new()
	body.radius = 0.55
	body.height = 2.28
	body.radial_segments = 20
	body.rings = 8
	donkey_body_node = _mesh_world(body, Color("#8b5f49"), donkey, Vector3(0, 1.34, 0.04))
	var body_node := donkey_body_node
	body_node.scale = Vector3(1.02, 0.80, 1.78)
	var shoulder := SphereMesh.new()
	shoulder.radius = 0.56
	shoulder.height = 1.28
	shoulder.radial_segments = 20
	shoulder.rings = 12
	var shoulder_node := _mesh_world(shoulder, Color("#93654d"), donkey, Vector3(0, 1.42, -0.62))
	shoulder_node.scale = Vector3(1.00, 0.96, 0.88)
	var neck := CapsuleMesh.new()
	neck.radius = 0.30
	neck.height = 1.54
	neck.radial_segments = 18
	neck.rings = 7
	var neck_node := _mesh_world(neck, Color("#875b46"), donkey, Vector3(0, 2.10, -0.62))
	neck_node.rotation_degrees.x = -22.0
	var head := CapsuleMesh.new()
	head.radius = 0.32
	head.height = 0.96
	head.radial_segments = 18
	head.rings = 7
	var head_node := _mesh_world(head, Color("#9b6b50"), donkey, Vector3(0, 2.70, -1.12))
	head_node.rotation_degrees.x = 90.0
	head_node.scale = Vector3(0.92, 1.0, 1.18)
	var muzzle := CapsuleMesh.new()
	muzzle.radius = 0.22
	muzzle.height = 0.48
	muzzle.radial_segments = 16
	muzzle.rings = 6
	var muzzle_node := _mesh_world(muzzle, Color("#d7b39a"), donkey, Vector3(0, 2.52, -1.66))
	muzzle_node.rotation_degrees.x = 90.0
	var nostril := SphereMesh.new()
	nostril.radius = 0.055
	nostril.height = 0.11
	_mesh_world(nostril, Color("#35251f"), donkey, Vector3(-0.12, 2.57, -1.89))
	_mesh_world(nostril, Color("#35251f"), donkey, Vector3(0.12, 2.57, -1.89))
	var ear := CapsuleMesh.new()
	ear.radius = 0.12
	ear.height = 0.98
	ear.radial_segments = 16
	for side in [-1.0, 1.0]:
		var ear_node := _mesh_world(ear, Color("#704a3c"), donkey, Vector3(0.23 * side, 3.34, -1.08))
		ear_node.rotation_degrees.z = -10.0 * side
		donkey_ear_nodes.append(ear_node)
	var inner_ear := CapsuleMesh.new()
	inner_ear.radius = 0.055
	inner_ear.height = 0.66
	for side in [-1.0, 1.0]:
		var inner_node := _mesh_world(inner_ear, Color("#c78f7d"), donkey, Vector3(0.23 * side, 3.34, -1.12))
		inner_node.rotation_degrees.z = -10.0 * side
	var leg := CapsuleMesh.new()
	leg.radius = 0.16
	leg.height = 1.52
	leg.radial_segments = 16
	for side in [-1.0, 1.0]:
		for fore in [-1.0, 1.0]:
			donkey_legs.append(_mesh_world(leg, Color("#805644"), donkey, Vector3(0.39 * side, 0.90, 0.48 * fore)))
			var fetlock := BoxMesh.new()
			fetlock.size = Vector3(0.30, 0.34, 0.32)
			_mesh_world(fetlock, Color("#443834"), donkey, Vector3(0.39 * side, 0.18, 0.48 * fore))
			var hoof := BoxMesh.new()
			hoof.size = Vector3(0.34, 0.15, 0.43)
			_mesh_world(hoof, Color("#282323"), donkey, Vector3(0.39 * side, 0.04, 0.45 * fore))
	var tail := CapsuleMesh.new()
	tail.radius = 0.11
	tail.height = 1.15
	var tail_node := _mesh_world(tail, Color("#3b302c"), donkey, Vector3(0, 1.38, 1.22))
	tail_node.rotation_degrees.x = -42.0
	var mane := CapsuleMesh.new()
	mane.radius = 0.10
	mane.height = 1.45
	var mane_node := _mesh_world(mane, Color("#3f302c"), donkey, Vector3(0, 2.05, 0.38))
	mane_node.rotation_degrees.x = -18.0
	var eye := SphereMesh.new()
	eye.radius = 0.07
	eye.height = 0.14
	eye.radial_segments = 16
	eye.rings = 8
	_mesh_world(eye, Color("#181615"), donkey, Vector3(-0.25, 2.84, -1.50))
	_mesh_world(eye, Color("#181615"), donkey, Vector3(0.25, 2.84, -1.50))
	# Equipamentos de carga: manta, sela de couro, alforjes, estribos e cabeçada.
	donkey_saddle = Node3D.new()
	donkey_saddle.name = "SelaCouroComEstribos"
	donkey.add_child(donkey_saddle)
	var blanket := BoxMesh.new()
	blanket.size = Vector3(1.48, 0.16, 1.64)
	_mesh_world(blanket, Color("#a66f43"), donkey_saddle, Vector3(0, 2.14, 0.04))
	var seat := CapsuleMesh.new()
	seat.radius = 0.40
	seat.height = 1.08
	var seat_node := _mesh_world(seat, Color("#4a2b1f"), donkey_saddle, Vector3(0, 2.28, 0.0))
	seat_node.rotation_degrees.x = 90.0
	var pack := BoxMesh.new()
	pack.size = Vector3(0.62, 0.78, 1.02)
	for side in [-1.0, 1.0]:
		var pack_node := _mesh_world(pack, Color("#c29b6d"), donkey_saddle, Vector3(0.62 * side, 1.80, 0.10))
		pack_node.rotation_degrees.z = 5.0 * side
		donkey_pack_nodes.append(pack_node)
		var pack_strap := BoxMesh.new()
		pack_strap.size = Vector3(0.08, 0.88, 1.08)
		_mesh_world(pack_strap, Color("#4d3022"), donkey_saddle, Vector3(0.62 * side, 1.81, 0.10))
	var horn := CylinderMesh.new()
	horn.bottom_radius = 0.17
	horn.top_radius = 0.06
	horn.height = 0.40
	_mesh_world(horn, Color("#5c3827"), donkey_saddle, Vector3(0, 2.54, -0.38))
	var stirrup := TorusMesh.new()
	stirrup.inner_radius = 0.18
	stirrup.outer_radius = 0.25
	stirrup.rings = 10
	stirrup.ring_segments = 16
	for side in [-1.0, 1.0]:
		var ring := _mesh_world(stirrup, Color("#b88b43"), donkey_saddle, Vector3(0.72 * side, 1.35, 0.10))
		ring.rotation_degrees.x = 90.0
	var bridle := TorusMesh.new()
	bridle.inner_radius = 0.34
	bridle.outer_radius = 0.40
	bridle.rings = 12
	bridle.ring_segments = 18
	var bridle_node := _mesh_world(bridle, Color("#43261c"), donkey, Vector3(0, 2.48, -1.35))
	bridle_node.rotation_degrees.x = 90.0
	var rein := BoxMesh.new()
	rein.size = Vector3(0.06, 0.06, 1.65)
	for side in [-1.0, 1.0]:
		_mesh_world(rein, Color("#4a2a1e"), donkey, Vector3(0.28 * side, 2.28, -0.76))
	mount_trigger = Area3D.new()
	mount_trigger.name = "AreaMontaria"
	mount_trigger.position = Vector3.ZERO
	var trigger_shape := CollisionShape3D.new()
	var trigger_sphere := SphereShape3D.new()
	trigger_sphere.radius = 3.3
	trigger_shape.shape = trigger_sphere
	mount_trigger.add_child(trigger_shape)
	donkey.add_child(mount_trigger)

func _label(text: String, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	touch_layer.add_child(l)
	return l

func _button(text: String, pos: Vector2, size: Vector2, action: String) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", 19)
	b.modulate = Color(1, 1, 1, 0.88)
	b.button_down.connect(func(): player.set_touch(action, true))
	b.button_up.connect(func(): player.set_touch(action, false))
	touch_layer.add_child(b)
	return b

func _build_ui() -> void:
	touch_layer = CanvasLayer.new()
	add_child(touch_layer)
	var top := ColorRect.new()
	top.color = Color(0.03, 0.08, 0.1, 0.78)
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 78)
	touch_layer.add_child(top)
	_label("ECOS DE SOLÁRIA", Vector2(28, 14), 27, Color("#f4d28c"))
	objective = _label("DESERTO ABERTO • JUMENTO COMPANHEIRO", Vector2(34, 48), 15, Color("#d5ebe4"))
	var status := _label("OURO: 0   EVOLUÇÃO: 0/%d" % portal_requirement, Vector2(850, 18), 17, Color("#ffe49a"))
	status.name = "Status"
	minimap = SolariaMinimap.new()
	minimap.name = "MinimapaGPS"
	minimap.position = Vector2(1060, 82)
	minimap.size = Vector2(200, 158)
	minimap.setup(player)
	touch_layer.add_child(minimap)
	dialogue = _label("", Vector2(300, 590), 22, Color("#fff1c2"))
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.size = Vector2(680, 70)
	prompt = _label("Arraste a tela para olhar ao redor", Vector2(360, 94), 17, Color("#d5ebe4"))
	var joystick := SolariaVirtualJoystick.new()
	joystick.name = "AnalógicoVirtual"
	joystick.position = Vector2(24, 520)
	joystick.size = Vector2(190, 190)
	joystick.value_changed.connect(player.set_virtual_move)
	touch_layer.add_child(joystick)
	var jump_button := _button("PULAR", Vector2(1010, 535), Vector2(110, 52), "jump")
	jump_button.tooltip_text = "Pular"
	var attack_button := _button("ESPADA", Vector2(1140, 600), Vector2(118, 58), "attack")
	attack_button.tooltip_text = "Atacar"
	_button("CORRER", Vector2(860, 535), Vector2(105, 52), "run")
	mount_button = _button("MONTAR", Vector2(860, 598), Vector2(105, 52), "mount")
	mount_button.visible = false
	var fullscreen := Button.new()
	fullscreen.text = "TELA CHEIA"
	fullscreen.position = Vector2(968, 200)
	fullscreen.size = Vector2(240, 44)
	fullscreen.add_theme_font_size_override("font_size", 16)
	fullscreen.pressed.connect(toggle_fullscreen)
	touch_layer.add_child(fullscreen)
	var lute := Button.new()
	lute.text = "INTERAGIR"
	lute.position = Vector2(968, 92)
	lute.size = Vector2(240, 48)
	lute.add_theme_font_size_override("font_size", 17)
	lute.pressed.connect(_use_lute)
	touch_layer.add_child(lute)
	var portal_button := Button.new()
	portal_button.text = "DESCER / SUBIR"
	portal_button.position = Vector2(968, 146)
	portal_button.size = Vector2(240, 44)
	portal_button.add_theme_font_size_override("font_size", 16)
	portal_button.pressed.connect(_use_portal)
	touch_layer.add_child(portal_button)
	# Sem prólogo, história ou tela de introdução: o jogador começa direto no deserto.

func _build_intro() -> void:
	intro_panel = Panel.new()
	intro_panel.position = Vector2(235, 105)
	intro_panel.size = Vector2(810, 455)
	touch_layer.add_child(intro_panel)
	var title := _label("ECOS DE SOLÁRIA", Vector2(0, 28), 40, Color("#f4d28c"))
	title.reparent(intro_panel)
	title.position = Vector2(120, 28)
	var story := _label("HISTÓRIA\n\nO Sol de Solária foi selado nas profundezas. Explore a vila, atravesse as ruínas e desça às câmaras subterrâneas para despertar o cristal.\n\nOBJETIVO\nEncontrar o cristal, sobreviver aos perseguidores e devolver a luz ao reino.", Vector2(0, 0), 22, Color("#e4f1eb"))
	story.reparent(intro_panel)
	story.position = Vector2(70, 100)
	story.size = Vector2(670, 230)
	var start := Button.new()
	start.text = "COMEÇAR A AVENTURA"
	start.position = Vector2(260, 360)
	start.size = Vector2(290, 58)
	start.add_theme_font_size_override("font_size", 22)
	start.pressed.connect(_start_game)
	intro_panel.add_child(start)

func _start_game() -> void:
	intro_open = false
	intro_panel.hide()
	player.set_physics_process(true)
	objective.text = "Explore o deserto aberto"

func _use_lute() -> void:
	if intro_open: return
	var nearest := _nearest_interactable()
	if nearest == null:
		dialogue.text = "O alaúde ecoa suavemente..."
		return
	if nearest.has_meta("npc_name"):
		if nearest == follower_npc:
			nearest.set_meta("following_player", true)
			dialogue.text = "Dona Kaka: kakakak... vou atrás de você até o fim da aventura!"
		if nearest.has_meta("female_voice"):
			npc_female_voice.play()
		else:
			voice_sound.pitch_scale = 0.9 + fmod(float(nearest.get_instance_id()), 5.0) * 0.05
			voice_sound.play()
		if nearest != follower_npc:
			dialogue.text = "%s: %s" % [nearest.get_meta("npc_name"), nearest.get_meta("npc_line")]
	elif nearest.has_meta("crystal"):
		voice_sound.pitch_scale = 1.35
		voice_sound.play()
		crystal_active = true
		objective.text = "O cristal despertou — a luz voltou a Solária!"
		dialogue.text = "O cristal responde ao alaúde com uma nota dourada."

func _use_portal() -> void:
	if intro_open: return
	if not in_depth and player.global_position.distance_to(portal_surface.global_position) < 5.0:
		if evolution < portal_requirement:
			dialogue.text = "O portal está selado. Abra %d baús para evoluir." % portal_requirement
			return
		player.global_position = Vector3(0, -4.0, 6)
		in_depth = true
		objective.text = "Fase subterrânea: encontre o eco violeta"
	elif in_depth and player.global_position.distance_to(portal_depth.global_position) < 5.0:
		player.global_position = Vector3(18, 0.8, 17)
		in_depth = false
		objective.text = "Você voltou à superfície"

func _nearest_interactable() -> Node3D:
	var best: Node3D = null
	var distance := 4.5
	for n in npc_nodes:
		if is_instance_valid(n):
			var d: float = player.global_position.distance_to(n.global_position)
			if d < distance: distance = d; best = n
	for n in get_children():
		if n is Area3D and n.has_meta("chest") and not bool(n.get("opened")):
			var d: float = player.global_position.distance_to(n.global_position)
			if d < distance: distance = d; best = n
	for n in get_children():
		if n is Area3D and n.has_meta("crystal"):
			var d: float = player.global_position.distance_to(n.global_position)
			if d < distance: best = n
	return best

func _process(delta: float) -> void:
	world_time += delta
	for index in range(foliage_nodes.size()):
		var foliage := foliage_nodes[index]
		if is_instance_valid(foliage):
			foliage.rotation.z = sin(world_time * 0.9 + float(index) * 0.7) * 0.018
			foliage.rotation.y = sin(world_time * 0.55 + float(index)) * 0.012
	if intro_open:
		return
	_update_donkey(delta)
	_update_follower(delta)
	var near := _nearest_interactable()
	_update_status()
	var donkey_near := donkey != null and player.global_position.distance_to(donkey.global_position) <= 3.5
	if donkey_near or player.is_mounted:
		mount_button.visible = true
		mount_button.text = "DESMONTAR" if player.is_mounted else "MONTAR"
		prompt.text = "Toque em %s para %s" % [mount_button.text, "sair da sela" if player.is_mounted else "montar no jumento"]
	elif near != null and near.has_meta("npc_name"):
		mount_button.visible = false
		prompt.text = "Toque em INTERAGIR para falar com %s" % near.get_meta("npc_name")
	elif near != null and near.has_meta("chest"):
		mount_button.visible = false
		prompt.text = "Ataque o baú com ESPADA para ganhar ouro"
	elif near != null and near.has_meta("crystal"):
		mount_button.visible = false
		prompt.text = "Toque em INTERAGIR para ativar o cristal"
	elif in_depth and player.global_position.distance_to(portal_depth.global_position) < 5.0:
		mount_button.visible = false
		prompt.text = "Toque em DESCER / SUBIR para voltar"
	elif not in_depth and player.global_position.distance_to(portal_surface.global_position) < 5.0:
		mount_button.visible = false
		prompt.text = "Portal bloqueado: abra %d baús para evoluir" % portal_requirement
	else:
		mount_button.visible = false
		prompt.text = "Arraste a tela para olhar para os lados"

func _update_donkey(delta: float) -> void:
	if donkey == null or player == null:
		return
	if player.is_mounted:
		return
	var target := player.global_position - player.global_transform.basis.z * 1.8 + player.global_transform.basis.x * -1.5
	target.y = 0.05
	var travel := target - donkey.global_position
	travel.y = 0.0
	var distance := travel.length()
	var desired_velocity := Vector3.ZERO
	if distance > 0.35:
		var follow_speed := 5.0 if distance < 5.0 else 7.0
		desired_velocity = travel.normalized() * min(follow_speed, distance * 2.4)
	var response := donkey_acceleration if desired_velocity.length() > donkey_velocity.length() else donkey_braking
	donkey_velocity = donkey_velocity.move_toward(desired_velocity, response * delta)
	donkey.global_position += donkey_velocity * delta
	donkey.global_position.y = 0.05
	var moving := donkey_velocity.length() > 0.18
	if moving:
		donkey.rotation.y = lerp_angle(donkey.rotation.y, atan2(-donkey_velocity.x, -donkey_velocity.z), delta * 5.5)
		var gait_speed := 8.5 if donkey_velocity.length() > 5.5 else 6.0
		var stride := sin(world_time * gait_speed)
		for index in range(donkey_legs.size()):
			donkey_legs[index].rotation.x = lerp(donkey_legs[index].rotation.x, stride * (0.32 if index % 2 == 0 else -0.32), delta * 9.0)
		for index in range(donkey_ear_nodes.size()):
			donkey_ear_nodes[index].rotation.x = lerp(donkey_ear_nodes[index].rotation.x, sin(world_time * 4.0 + index) * 0.06, delta * 7.0)
		for index in range(donkey_pack_nodes.size()):
			donkey_pack_nodes[index].rotation.z = lerp(donkey_pack_nodes[index].rotation.z, 0.06 * sin(world_time * gait_speed + index), delta * 5.0)
		if donkey_body_node:
			donkey_body_node.rotation.z = lerp(donkey_body_node.rotation.z, sin(world_time * gait_speed * 0.5) * 0.025, delta * 6.0)
	else:
		for leg in donkey_legs:
			leg.rotation.x = lerp(leg.rotation.x, 0.0, delta * 7.0)
		for ear in donkey_ear_nodes:
			ear.rotation.x = lerp(ear.rotation.x, 0.0, delta * 5.0)
		for pack_node in donkey_pack_nodes:
			pack_node.rotation.z = lerp(pack_node.rotation.z, 0.0, delta * 5.0)
		if donkey_body_node:
			donkey_body_node.rotation.z = lerp(donkey_body_node.rotation.z, sin(world_time * 2.0) * 0.012, delta * 3.0)

func mount_donkey() -> void:
	if player.is_mounted:
		dismount_donkey()
		return
	if player.global_position.distance_to(donkey.global_position) > 3.5:
		return
	player.mount_donkey(donkey)
	dialogue.text = "Você montou no jumento. Use o analógico para guiá-lo."

func dismount_donkey() -> void:
	var side := donkey.global_transform.basis.x.normalized()
	player.dismount_donkey(donkey.global_position + side * 1.35 + Vector3(0, 0.65, 0))
	dialogue.text = "Você desmontou ao lado do jumento."

func move_mounted_donkey(direction: Vector3, running: bool, delta: float) -> void:
	if donkey == null:
		return
	var mount_speed := 8.8 if running else 4.2
	var desired := (Basis(Vector3.UP, player.yaw) * direction) * mount_speed
	var response := donkey_acceleration * (1.35 if running else 1.0)
	donkey_velocity = donkey_velocity.move_toward(desired, response * delta)
	donkey.global_position += donkey_velocity * delta
	donkey.global_position.y = 0.05
	if donkey_velocity.length() > 0.18:
		donkey.rotation.y = lerp_angle(donkey.rotation.y, atan2(-donkey_velocity.x, -donkey_velocity.z), delta * 7.0)
		var stride := sin(world_time * (12.5 if running else 7.5))
		for index in range(donkey_legs.size()):
			donkey_legs[index].rotation.x = lerp(donkey_legs[index].rotation.x, stride * (0.58 if index % 2 == 0 else -0.58), delta * 10.0)
		for index in range(donkey_ear_nodes.size()):
			donkey_ear_nodes[index].rotation.x = lerp(donkey_ear_nodes[index].rotation.x, sin(world_time * 5.0 + index) * 0.10, delta * 8.0)
		for index in range(donkey_pack_nodes.size()):
			donkey_pack_nodes[index].rotation.z = lerp(donkey_pack_nodes[index].rotation.z, sin(world_time * (12.5 if running else 7.5) + index) * 0.10, delta * 8.0)
		if donkey_body_node:
			donkey_body_node.rotation.z = lerp(donkey_body_node.rotation.z, sin(world_time * (12.5 if running else 7.5)) * 0.045, delta * 8.0)
	else:
		for leg in donkey_legs:
			leg.rotation.x = lerp(leg.rotation.x, 0.0, delta * 7.0)
		for ear in donkey_ear_nodes:
			ear.rotation.x = lerp(ear.rotation.x, 0.0, delta * 6.0)
		for pack_node in donkey_pack_nodes:
			pack_node.rotation.z = lerp(pack_node.rotation.z, 0.0, delta * 6.0)
		if donkey_body_node:
			donkey_body_node.rotation.z = lerp(donkey_body_node.rotation.z, 0.0, delta * 6.0)
	player.global_position = donkey.global_position + Vector3(0, 1.55, 0)
	player.visual.rotation.y = donkey.rotation.y

func interact_mount() -> void:
	mount_donkey()

func toggle_fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		dialogue.text = "Tela cheia desativada."
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		dialogue.text = "Tela cheia ativada."

func _update_status() -> void:
	var status := touch_layer.get_node_or_null("Status") as Label
	if status:
		status.text = "VIDA: %d/%d   NÍVEL: %d   OURO: %d" % [player.health, player.max_health, player_level, gold]

func collect_treasure(_pos: Vector3) -> void:
	gold += 100
	chests_opened += 1
	evolution = min(chests_opened, portal_requirement)
	dialogue.text = "Baú aberto! Você ganhou 100 de ouro. Evolução %d/%d." % [evolution, portal_requirement]
	_update_status()
	if evolution >= portal_requirement:
		objective.text = "O portal foi desbloqueado — desça ao subterrâneo"

func activate_mist() -> void:
	mist_voice.play()
	dialogue.text = "Névoa total! Só é possível enxergar o que está bem perto."
	if fog_environment:
		fog_environment.fog_enabled = true
		fog_environment.fog_light_color = Color("#8797a1")
		fog_environment.fog_density = 0.24
		fog_environment.fog_height = 1.2
		fog_environment.fog_height_density = 0.45
		var fog_tween := create_tween()
		fog_tween.tween_interval(6.0)
		fog_tween.tween_callback(func(): fog_environment.fog_enabled = false)
	for enemy in hostile_nodes:
		if is_instance_valid(enemy) and enemy.has_method("set_stunned"):
			enemy.set_stunned(4.0)

func _update_follower(delta: float) -> void:
	if not is_instance_valid(follower_npc) or not bool(follower_npc.get_meta("following_player", false)):
		return
	var target_pos := player.global_position + Vector3(2.0, 0, 1.8)
	var offset := target_pos - follower_npc.global_position
	offset.y = 0
	if offset.length() > 2.4:
		follower_npc.global_position += offset.normalized() * min(offset.length(), delta * 3.4)
		follower_npc.rotation.y = lerp_angle(follower_npc.rotation.y, atan2(-offset.x, -offset.z), delta * 5.0)

func is_player_in_same_layer(enemy: Node3D) -> bool:
	if not is_instance_valid(player):
		return false
	var is_cave := bool(enemy.get_meta("cave_enemy", false))
	return is_cave == in_depth

func goblin_near(goblin: Node3D) -> void:
	var line := str(goblin.get_meta("dialogue_line", ""))
	if line == "":
		return
	dialogue.text = "Goblin desbotado: %s" % line
	var path := str(goblin.get_meta("dialogue_audio", ""))
	var index := ["res://assets/audio/goblin_1_cinza.wav", "res://assets/audio/goblin_2_fundo.wav", "res://assets/audio/goblin_3_luz.wav"].find(path)
	if index >= 0 and index < goblin_voice_players.size():
		goblin_voice_players[index].play()

func play_idle_voice() -> void:
	idle_voice.play()
	dialogue.text = "E aí, você desistiu de jogar? Tô esperando!"

func enemy_defeated(enemy_level: int, boss: bool) -> void:
	defeated_count += 1
	player_level += 5
	if boss:
		objective.text = "Boss final derrotado! O Cristal do Sol foi libertado!"
		dialogue.text = "A aventura terminou: Solária está salva!"
	else:
		dialogue.text = "Inimigo derrotado! Você subiu 5 níveis. Nível %d." % player_level
