extends Node3D

var camera: Camera3D
var yaw := 0.0
var pitch := -0.05
var gyro_enabled := false
var vr_box_mode := false
var screen_z := -5.0
var room_brightness := 0.38
var gaze_target: Node3D
var gaze_time := 0.0
var notice: Label
var gaze_ring: ColorRect
var launcher_root: Node3D
var room_light: OmniLight3D
var touch_look_id := -1
var touch_last := Vector2.ZERO

const APPS := [
	{"id": "google", "title": "Google", "subtitle": "Pesquisar na web", "icon": "G", "color": Color("#4285f4")},
	{"id": "youtube", "title": "YouTube", "subtitle": "Abrir vídeos", "icon": "▶", "color": Color("#ff3348")},
	{"id": "pydroid", "title": "Pydroid 3", "subtitle": "Programar em Python", "icon": "Py", "color": Color("#eac44c")}
]

func _ready() -> void:
	_build_environment()
	_build_room()
	_build_camera()
	_build_launcher()
	_build_control_panel()
	_build_hud()
	_show_notice("Olhe para um botão por 2 segundos para ativá-lo.")

func _mat(color: Color, roughness := 0.75, emission := Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = 1.2
	return material

func _mesh(mesh: Mesh, color: Color, parent: Node3D, pos := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _mat(color)
	node.position = pos
	parent.add_child(node)
	return node

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, collision := false) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if collision else Node3D.new()
	holder.position = pos
	parent.add_child(holder)
	var mesh := BoxMesh.new()
	mesh.size = size
	_mesh(mesh, color, holder)
	if collision:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		holder.add_child(shape)
	return holder

func _build_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#030711")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9bb8dc")
	env.ambient_light_energy = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.18
	env_node.environment = env
	add_child(env_node)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-42, -30, 0)
	moon.light_color = Color("#8ba9d6")
	moon.light_energy = 0.28
	moon.shadow_enabled = true
	add_child(moon)
	room_light = OmniLight3D.new()
	room_light.position = Vector3(-3.5, 2.6, -0.4)
	room_light.light_color = Color("#ef9d62")
	room_light.light_energy = 1.25
	room_light.omni_range = 9.0
	add_child(room_light)
	var blue := OmniLight3D.new()
	blue.position = Vector3(4.0, 2.2, -4.0)
	blue.light_color = Color("#578dcc")
	blue.light_energy = 1.15
	blue.omni_range = 7.0
	add_child(blue)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 2.8, 2.5)
	fill.light_color = Color("#c7d9f2")
	fill.light_energy = 0.85
	fill.omni_range = 10.0
	add_child(fill)

func _build_room() -> void:
	_box(self, Vector3(0, -0.1, 0), Vector3(14, 0.2, 12), Color("#171827"))
	_box(self, Vector3(0, 3.8, -5.8), Vector3(14, 7.6, 0.2), Color("#101827"))
	_box(self, Vector3(-6.9, 2, 0), Vector3(0.2, 4, 12), Color("#0d1624"))
	_box(self, Vector3(6.9, 2, 0), Vector3(0.2, 4, 12), Color("#0d1624"))
	_box(self, Vector3(0, 4, 0), Vector3(14, 0.2, 12), Color("#080d18"))
	# Sofá central, com assento na altura da câmera.
	_box(self, Vector3(0, 0.20, 2.6), Vector3(5.6, 0.65, 1.6), Color("#49362f"))
	_box(self, Vector3(0, 1.05, 3.15), Vector3(5.6, 1.7, 0.55), Color("#5d4034"))
	_box(self, Vector3(-2.35, 0.55, 2.6), Vector3(0.45, 1.35, 1.6), Color("#5d4034"))
	_box(self, Vector3(2.35, 0.55, 2.6), Vector3(0.45, 1.35, 1.6), Color("#5d4034"))
	# Tela curva visual aproximada por cinco painéis angulados.
	for i in range(5):
		var x := float(i - 2) * 1.35
		var panel := _box(self, Vector3(x, 1.82, screen_z + abs(x) * 0.08), Vector3(1.42, 2.55, 0.12), Color("#071522"), false)
		panel.rotation_degrees.y = float(i - 2) * -5.0
	var frame := _box(self, Vector3(0, 1.82, screen_z + 0.14), Vector3(7.3, 2.9, 0.08), Color("#273b4b"), false)
	frame.scale = Vector3(1, 1, 1)
	# Tapete e luminária decorativa.
	_box(self, Vector3(0, 0.02, 0.8), Vector3(6.5, 0.04, 3.2), Color("#263044"))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-4.0, 2.0, 1.0)
	lamp.light_color = Color("#e5a16b")
	lamp.light_energy = 0.45
	lamp.omni_range = 4.0
	add_child(lamp)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "CameraSentado"
	# Altura dos olhos de uma pessoa sentada, olhando para o centro da tela.
	camera.position = Vector3(0, 1.35, 2.5)
	camera.rotation = Vector3(pitch, yaw, 0)
	camera.fov = 72.0
	add_child(camera)
	camera.current = true
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.012
	torus.outer_radius = 0.021
	ring.mesh = torus
	ring.material_override = _mat(Color("#9cecff"), 0.25, Color("#9cecff"))
	ring.position = Vector3(0, 0, -1.0)
	camera.add_child(ring)

func _button_3d(title: String, action: String, pos: Vector3, size := Vector3(1.1, 0.42, 0.08), color := Color("#102d43"), parent: Node3D = null) -> Node3D:
	var root := StaticBody3D.new()
	root.name = "GazeButton_" + action
	root.position = pos
	root.set_meta("gaze_action", action)
	if parent == null: add_child(root)
	else: parent.add_child(root)
	var mesh := BoxMesh.new()
	mesh.size = size
	_mesh(mesh, color, root)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	root.add_child(shape)
	var label := Label3D.new()
	label.text = title
	label.font_size = 32
	label.modulate = Color("#e9f8ff")
	label.outline_size = 8
	label.outline_modulate = Color("#071522")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, -0.02, 0.07)
	root.add_child(label)
	return root

func _build_launcher() -> void:
	launcher_root = Node3D.new()
	launcher_root.name = "SmartTVLauncher"
	launcher_root.position = Vector3(0, 1.8, screen_z - 0.16)
	add_child(launcher_root)
	var title := Label3D.new()
	title.text = "SMART LIVING ROOM"
	title.font_size = 42
	title.modulate = Color("#ccefff")
	title.position = Vector3(0, 1.1, 0)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	launcher_root.add_child(title)
	for i in range(APPS.size()):
		var app: Dictionary = APPS[i]
		var x := float(i - 1) * 1.65
		var button := _button_3d("%s\n%s" % [app.icon, app.title], "app_" + str(app.id), Vector3(x, 0, 0), Vector3(1.35, 1.35, 0.10), app.color, launcher_root)
		button.get_child(2).set("font_size", 25)
	var hint := Label3D.new()
	hint.text = "Olhe por 2 segundos para selecionar"
	hint.font_size = 25
	hint.modulate = Color("#a8c7d7")
	hint.position = Vector3(0, -1.15, 0)
	hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	launcher_root.add_child(hint)

func _build_control_panel() -> void:
	var panel := Node3D.new()
	panel.position = Vector3(3.15, 1.75, 1.6)
	panel.rotation_degrees.y = -18.0
	add_child(panel)
	_box(panel, Vector3.ZERO, Vector3(2.2, 2.0, 0.12), Color("#081927"))
	var title := Label3D.new()
	title.text = "CONTROLE"
	title.font_size = 30
	title.modulate = Color("#f4c879")
	title.position = Vector3(0, 0.72, 0.09)
	panel.add_child(title)
	_button_3d("MAIS PERTO", "closer", Vector3(-0.52, 0.30, 0.10), Vector3(0.82, 0.4, 0.08), Color("#102d43"), panel)
	_button_3d("AFASTAR", "farther", Vector3(0.52, 0.30, 0.10), Vector3(0.82, 0.4, 0.08), Color("#102d43"), panel)
	_button_3d("MODO VR", "vr", Vector3(-0.52, -0.22, 0.10), Vector3(0.82, 0.4, 0.08), Color("#102d43"), panel)
	_button_3d("BRILHO", "bright", Vector3(0.52, -0.22, 0.10), Vector3(0.82, 0.4, 0.08), Color("#102d43"), panel)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	notice = Label.new()
	notice.position = Vector2(0, 660)
	notice.size = Vector2(1280, 42)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size", 20)
	notice.add_theme_color_override("font_color", Color("#e9f8ff"))
	layer.add_child(notice)
	var info := Label.new()
	info.text = "VR BOX LIVING ROOM  •  Arraste a tela para olhar  •  Mire por 2 segundos para selecionar"
	info.position = Vector2(20, 18)
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", Color("#a8c7d7"))
	layer.add_child(info)
	var gyro_button := _hud_button("ATIVAR GIROSCÓPIO", Vector2(24, 610), Vector2(240, 56))
	gyro_button.pressed.connect(_activate_gyro)
	var vr_button := _hud_button("ENTRAR NO MODO VR (TELA DIVIDIDA)", Vector2(278, 610), Vector2(360, 56))
	vr_button.pressed.connect(_toggle_vr_box)
	var center_button := _hud_button("RECENTRALIZAR VISÃO", Vector2(650, 610), Vector2(250, 56))
	center_button.pressed.connect(_recenter_view)

func _hud_button(text: String, pos: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#f1fbff"))
	button.add_theme_color_override("font_hover_color", Color("#ffe0a1"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#0c3046", 0.94)
	style.border_color = Color("#76c9e8")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", style)
	layer_add_control(button)
	return button

func layer_add_control(control: Control) -> void:
	var hud := get_node_or_null("HUD") as CanvasLayer
	if hud:
		hud.add_child(control)

func _activate_gyro() -> void:
	gyro_enabled = true
	_show_notice("Giroscópio ativado. Mova o celular para olhar ao redor.")

func _recenter_view() -> void:
	yaw = 0.0
	pitch = -0.05
	camera.rotation = Vector3(pitch, yaw, 0)
	_show_notice("Visão recentralizada para a tela de cinema.")

func _show_notice(text: String) -> void:
	if notice:
		notice.text = text
		var tween := create_tween()
		tween.tween_interval(4.0)
		tween.tween_callback(func(): notice.text = "")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * 0.004
		pitch = clamp(pitch - event.relative.y * 0.003, -0.45, 0.35)
		camera.rotation = Vector3(pitch, yaw, 0)
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_look_id = event.index
			touch_last = event.position
		else:
			if event.index == touch_look_id:
				touch_look_id = -1
	if event is InputEventScreenDrag and event.index == touch_look_id:
		yaw -= event.relative.x * 0.006
		pitch = clamp(pitch - event.relative.y * 0.004, -0.45, 0.35)
		camera.rotation = Vector3(pitch, yaw, 0)
		touch_last = event.position
	if event.is_action_pressed("interact"):
		_activate_gaze()
	if event.is_action_pressed("vr_toggle"):
		_toggle_vr_box()

func _process(delta: float) -> void:
	_update_gyro(delta)
	_update_gaze(delta)
	if Input.is_action_just_pressed("interact"):
		_activate_gaze()
	if Input.is_action_just_pressed("vr_toggle"):
		_toggle_vr_box()

func _update_gyro(delta: float) -> void:
	if not gyro_enabled: return
	var gyro := Input.get_gyroscope()
	if gyro.length() > 0.001:
		yaw -= gyro.y * delta * 0.52
		pitch = clamp(pitch - gyro.x * delta * 0.52, -0.45, 0.35)
		camera.rotation = Vector3(pitch, yaw, 0)

func _update_gaze(delta: float) -> void:
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * 30.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var next: Node3D = hit.get("collider") as Node3D if hit else null
	if next and next.has_meta("gaze_action"):
		if next == gaze_target:
			gaze_time += delta
		else:
			gaze_target = next
			gaze_time = 0.0
		if gaze_time >= 2.0:
			_activate_gaze()
			gaze_time = 0.0
	else:
		gaze_target = null
		gaze_time = 0.0

func _activate_gaze() -> void:
	if not is_instance_valid(gaze_target): return
	var action := str(gaze_target.get_meta("gaze_action", ""))
	if action == "closer": screen_z = clamp(screen_z + 0.7, -7.2, -2.8); _move_screen()
	elif action == "farther": screen_z = clamp(screen_z - 0.7, -7.2, -2.8); _move_screen()
	elif action == "bright":
		room_brightness += 0.18
		if room_brightness > 1.05:
			room_brightness = 0.15
		room_light.light_energy = room_brightness
		_show_notice("Brilho: %d%%" % int(room_brightness * 100.0))
	elif action == "vr": _toggle_vr_box()
	elif action.begins_with("app_"): _open_app(action.trim_prefix("app_"))

func _move_screen() -> void:
	for child in get_children():
		if child is MeshInstance3D and child.position.y > 1.0 and child.position.y < 3.8:
			pass
	launcher_root.position.z = screen_z - 0.16
	_show_notice("Tela ajustada")

func _toggle_vr_box() -> void:
	vr_box_mode = not vr_box_mode
	if vr_box_mode:
		_show_notice("Modo VR Box: coloque o celular no visor. Use V para sair.")
		camera.fov = 78.0
	else:
		_show_notice("Modo tela normal 360° ativado.")
		camera.fov = 72.0

func _open_app(id: String) -> void:
	if id == "google":
		OS.shell_open("https://www.google.com/")
		_show_notice("Google aberto no navegador")
	elif id == "youtube":
		OS.shell_open("https://m.youtube.com/")
		_show_notice("YouTube aberto no navegador")
	elif id == "pydroid":
		OS.shell_open("intent://#Intent;scheme=pydroid;package=ru.iiec.pydroid3;end;")
		_show_notice("Tentando abrir o Pydroid 3. Se bloqueado, abra-o manualmente.")
