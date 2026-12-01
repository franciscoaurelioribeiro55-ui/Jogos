extends Node3D

var player: SolariaPlayer
var dialogue: Label
var objective: Label
var prompt: Label
var crystal_active := false
var touch_layer: CanvasLayer
var world_time := 0.0
var npc_nodes: Array[Node3D] = []
var voice_sound: AudioStreamPlayer

func _ready() -> void:
	_build_environment()
	_build_world()
	_build_player()
	_build_ui()
	voice_sound = AudioStreamPlayer.new()
	voice_sound.stream = _tone(330.0, 0.08)
	add_child(voice_sound)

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

func mat(color: Color, roughness := 0.8, emission := Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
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
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#8ab7bf")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#b8e0d5")
	e.ambient_light_energy = 0.8
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_color = Color("#ffe2ae")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 7, 0)
	fill.light_color = Color("#78c5c2")
	fill.light_energy = 1.4
	fill.omni_range = 20.0
	add_child(fill)

func _build_world() -> void:
	box(Vector3(0, -0.3, 0), Vector3(54, 0.5, 54), Color("#426d55"))
	box(Vector3(0, -0.02, 0), Vector3(42, 0.12, 42), Color("#a8a16f"), false)
	# Vila
	for p in [Vector3(-8, 1.5, -7), Vector3(-2, 1.5, -9), Vector3(-7, 1.5, -1)]:
		box(p, Vector3(4.2, 3.0, 3.6), Color("#d7b27b"))
		box(p + Vector3(0, 2.3, 0), Vector3(4.8, 0.35, 4.2), Color("#7d463c"), false)
	# Ruínas
	for p in [Vector3(8, 1.8, 7), Vector3(12, 2.4, 4), Vector3(8, 1.2, 12), Vector3(14, 1.1, 11)]:
		box(p, Vector3(2.0, 3.6, 1.0), Color("#8d9690"))
		box(p + Vector3(1.2, 0.5, 0), Vector3(0.7, 1.0, 2.5), Color("#687d79"))
	# Caminhos e plataforma central
	box(Vector3(0, 0.08, -2), Vector3(3.2, 0.16, 35), Color("#c9b983"), false)
	box(Vector3(-4, 0.13, -2), Vector3(20, 0.16, 2.7), Color("#c9b983"), false)
	# árvores estilizadas
	for p in [Vector3(-16, 1.9, 10), Vector3(-13, 1.9, 15), Vector3(-17, 1.9, -10), Vector3(17, 1.9, -10), Vector3(16, 1.9, 16), Vector3(3, 1.9, 16), Vector3(-20, 1.9, 0)]:
		_tree(p)
	_add_npc(Vector3(-4, 0.5, -4), "Mira, a guardiã", "O cristal dorme sob as ruínas. Toque o alaúde e desperte a luz.")
	_add_npc(Vector3(10, 0.5, 8), "Téo, o cartógrafo", "A vila é segura, mas as pedras antigas ainda guardam ecos.")
	_add_crystal(Vector3(9, 1.0, 9))

func _tree(pos: Vector3) -> void:
	var trunk := box(pos + Vector3(0, 1.3, 0), Vector3(0.55, 2.6, 0.55), Color("#684b35"))
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.55
	sphere.height = 3.0
	crown.mesh = sphere
	crown.material_override = mat(Color("#2f7756"), 0.95)
	crown.position = pos + Vector3(0, 3.0, 0)
	add_child(crown)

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
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.35
	capsule.height = 1.5
	body.mesh = capsule
	body.material_override = mat(Color("#b46a4d"))
	body.position.y = 0.9
	npc.add_child(body)
	npc_nodes.append(npc)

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
	objective = _label("Explore a vila e encontre as ruínas", Vector2(34, 48), 15, Color("#d5ebe4"))
	dialogue = _label("", Vector2(300, 590), 22, Color("#fff1c2"))
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.size = Vector2(680, 70)
	prompt = _label("Aproxime-se de alguém ou do cristal", Vector2(360, 94), 17, Color("#d5ebe4"))
	_button("◀", Vector2(30, 580), Vector2(64, 58), "left")
	_button("▶", Vector2(166, 580), Vector2(64, 58), "right")
	_button("▲", Vector2(98, 520), Vector2(64, 58), "forward")
	_button("▼", Vector2(98, 646), Vector2(64, 58), "back")
	_button("PULAR", Vector2(1010, 535), Vector2(110, 52), "jump")
	var attack_button := _button("ESPADA", Vector2(1140, 600), Vector2(118, 58), "attack")
	attack_button.pressed.connect(func(): player.attack())
	var lute := Button.new()
	lute.text = "TOCAR ALAÚDE"
	lute.position = Vector2(968, 92)
	lute.size = Vector2(240, 48)
	lute.add_theme_font_size_override("font_size", 17)
	lute.pressed.connect(_use_lute)
	touch_layer.add_child(lute)

func _use_lute() -> void:
	var nearest := _nearest_interactable()
	if nearest == null:
		dialogue.text = "O alaúde ecoa suavemente..."
		return
	if nearest.has_meta("npc_name"):
		voice_sound.pitch_scale = 0.9 + fmod(float(nearest.get_instance_id()), 5.0) * 0.05
		voice_sound.play()
		dialogue.text = "%s: %s" % [nearest.get_meta("npc_name"), nearest.get_meta("npc_line")]
	elif nearest.has_meta("crystal"):
		voice_sound.pitch_scale = 1.35
		voice_sound.play()
		crystal_active = true
		objective.text = "O cristal despertou — a luz voltou a Solária!"
		dialogue.text = "O cristal responde ao alaúde com uma nota dourada."
		for child in nearest.get_children():
			if child is OmniLight3D: child.light_energy = 7.0

func _nearest_interactable() -> Node3D:
	var best: Node3D = null
	var distance := 4.5
	for n in npc_nodes:
		var d := player.global_position.distance_to(n.global_position)
		if d < distance: distance = d; best = n
	for n in get_children():
		if n is Area3D and n.has_meta("crystal"):
			var d := player.global_position.distance_to(n.global_position)
			if d < distance: best = n
	return best

func _process(delta: float) -> void:
	world_time += delta
	for n in get_children():
		if n is MeshInstance3D and n.mesh is SphereMesh:
			n.rotation.y = sin(world_time * 0.35 + n.position.x) * 0.035
	var near := _nearest_interactable()
	if near != null and near.has_meta("npc_name"):
		prompt.text = "Toque em TOCAR ALAÚDE para falar com %s" % near.get_meta("npc_name")
	elif near != null and near.has_meta("crystal"):
		prompt.text = "Toque em TOCAR ALAÚDE para ativar o cristal"
	else:
		prompt.text = "Explore a vila e procure as ruínas ao leste"
