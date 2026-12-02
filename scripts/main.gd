extends Node3D
## One Piece RPG 3D - vertical slice mobile
## Mundo procedural para manter o projeto leve e sem assets externos.

const WORLD_SIZE := 520.0
const PLAYER_SPEED := 11.0
const GROUND_Y := 2.9
const ATTACK_RANGE := 5.2
const ATTACK_COOLDOWN := 0.55
const SAVE_PATH := "user://one_piece_rpg_save.json"

var player: CharacterBody3D
var player_mesh: MeshInstance3D
var player_head: MeshInstance3D
var player_left_arm: Node3D
var player_right_arm: Node3D
var player_left_leg: Node3D
var player_right_leg: Node3D
var visible_fist: MeshInstance3D
var hat_brim: MeshInstance3D
var equipped_weapon: Node3D
var camera: Camera3D
var enemies: Array[Dictionary] = []
var islands: Array[Vector3] = [Vector3(-120, 0, -105), Vector3(0, 0, -135), Vector3(125, 0, -100), Vector3(-175, 0, -5), Vector3(-70, 0, 0), Vector3(55, 0, 5), Vector3(175, 0, 0), Vector3(-165, 0, 105), Vector3(-60, 0, 115), Vector3(60, 0, 115), Vector3(170, 0, 120), Vector3(-5, 0, 195), Vector3(125, 0, 205)]
var island_names: Array[String] = ["Vila Foosha", "Shells Town", "Vila Orange", "Ilha LV.200", "Ilha LV.200", "Ilha LV.200", "Ilha LV.300", "Ilha LV.300", "Ilha LV.300", "Ilha LV.700", "Ilha LV.700", "Ilha LV.700", "Ilha LV.700"]
var island_required_level: Array[int] = [0, 0, 0, 200, 200, 200, 300, 300, 300, 700, 700, 700, 700]
var joystick := Vector2.ZERO
var touch_start := Vector2.ZERO
var attack_timer := 0.0
var attack_flash := 0.0
var coins := 15000
var level := 6
var kills := 0
var hp := 220
var max_hp := 220
var status_label: Label
var hp_bar: ProgressBar
var level_label: Label
var attack_button: Button
var toast: Label
var camera_shake := 0.0
var minimap: Control
var menu_layer: CanvasLayer
var gameplay_layer: CanvasLayer
var faction := "pirate"
var game_started := false
var marine_spawn := Vector3(-120, 0, -105)
var pirate_spawn := Vector3(0, 0, -135)
var boat: Node3D
var on_boat := false
var boat_owned := "none"
var boat_button: Button
var boat_menu: Panel
var save_button: Button
var load_button: Button
var autosave_timer := 0.0
var jump_button: Button
var dash_button: Button
var fly_button: Button
var fan_button: Button
var fruit_button: Button
var fruit_menu: Panel
var weapon_button: Button
var weapon_menu: Panel
var joystick_control: Control
var jumping := false
var jump_timer := 0.0
var jump_count := 0
var dash_timer := 0.0
var dash_cooldown := 0.0
var flying := false
var flight_time := 0.0
var fan_time := 0.0
var run_time := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.78
var camera_dragging := false
var camera_drag_start := Vector2.ZERO
var camera_last_pos := Vector2.ZERO
var current_fruit := "gomu"
var current_weapon := "punho"
var first_person := false
var view_button: Button
var grass_blades: Array[MeshInstance3D] = []
var grass_patches: Array[Sprite3D] = []
var tree_leaves: Array[MeshInstance3D] = []
var npc_alert_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var npc_voice_cooldown := 0.0
var blocked_areas: Array[Vector3] = []
var wind_time := 0.0
var inventory: Array[String] = []
var pending_fruit := ""
var fruit_choice_panel: Panel
var skills_panel: Panel
var skill_buttons: Array[Button] = []
var inventory_button: Button
var inventory_panel: Panel
var ice_slide_time := 0.0
var water_damage_timer := 0.0
var fruit_vendor_position := Vector3(28, 1.5, -124)
var boat_catalog := {
    "pequeno": {"name": "Barco Pequeno", "cost": 100, "scale": 0.72},
    "medio": {"name": "Barco Maior", "cost": 2000, "scale": 1.0},
    "grande": {"name": "Barco Grande", "cost": 4000, "scale": 1.35}
}
var fruit_catalog := {
    "fogo": {"name": "Mera Mera — Fogo", "cost": 1500, "mult": 2.5, "color": Color("#ff6a2a"), "skills": ["Bola de Fogo", "Sopro Ígneo", "Impulso Solar", "Pilar de Lava", "Escudo Ardente", "Meteoro"]},
    "gelo": {"name": "Hie Hie — Gelo", "cost": 1800, "mult": 3.0, "color": Color("#75dfff"), "skills": ["Lança Glacial", "Era do Gelo", "Patinação", "Muralha de Cristal", "Chuva de Granizo", "Espada Congelada"]},
    "magma": {"name": "Magu Magu — Magma", "cost": 3000, "mult": 4.0, "color": Color("#ef3b22"), "skills": ["Punho de Magma", "Cão de Magma", "Chuva Vulcânica", "Meteoro de Magma", "Armadura Magmática", "Erupção Suprema"]},
    "lava": {"name": "Lava — Vulcão", "cost": 4500, "mult": 5.0, "color": Color("#ffb51b"), "skills": ["Jato de Lava", "Ruptura Vulcânica", "Onda de Lava", "Vulcão Supremo", "Inferno", "Rei do Vulcão"]}
}
var weapon_catalog := {
    "espada_inicial": {"name": "Espada Inicial", "cost": 200, "skills": 1, "color": Color("#b9c4d0")},
    "tres_espadas": {"name": "3 Espadas do Zoro", "cost": 1700, "skills": 3, "color": Color("#55c2d9")},
    "mihawk": {"name": "Espada do Mihawk", "cost": 10000000, "skills": 9, "color": Color("#d9a441")},
    "estilingue": {"name": "Estilingue do Usopp", "cost": 100, "skills": 1, "color": Color("#9b6a3e")}
}

class Minimap extends Control:
    var world_islands: Array[Vector3] = []
    var player_ref: Node3D
    func _process(_delta: float) -> void:
        queue_redraw()
    func _draw() -> void:
        draw_style_box(_panel(), Rect2(Vector2.ZERO, size))
        var center := size / 2.0
        for i in world_islands.size():
            var p: Vector2 = center + Vector2(world_islands[i].x, world_islands[i].z) * 0.72
            var color := Color("#ff6b5e") if i >= 3 else Color("#68df9b")
            draw_circle(p, 5.0 if i < 3 else 4.0, color)
        if player_ref:
            var pp := center + Vector2(player_ref.position.x, player_ref.position.z) * 0.72
            draw_circle(pp, 6.0, Color("#ffe66d"))
            draw_arc(pp, 9.0, 0, TAU, 20, Color.WHITE, 1.5)
    func _panel() -> StyleBoxFlat:
        var panel := StyleBoxFlat.new()
        panel.bg_color = Color(0.02, 0.05, 0.12, 0.88)
        panel.border_color = Color("#63c4d0")
        panel.set_border_width_all(2)
        panel.set_corner_radius_all(12)
        return panel

class OPVirtualJoystick extends Control:
    signal vector_changed(value: Vector2)
    var active := false
    var value := Vector2.ZERO
    var knob_radius := 34.0
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        queue_redraw()
    func _draw() -> void:
        var c := size / 2.0
        draw_circle(c, 78.0, Color(0.02, 0.10, 0.16, 0.70))
        draw_arc(c, 78.0, 0, TAU, 48, Color("#72d6e6"), 4.0)
        draw_circle(c + value * 38.0, knob_radius, Color("#2d99b2") if active else Color("#1e6f86"))
        draw_arc(c + value * 38.0, knob_radius, 0, TAU, 32, Color.WHITE, 2.0)
    func _gui_input(event: InputEvent) -> void:
        if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            active = event.pressed
            if active: _update_value(event.position)
            else:
                value = Vector2.ZERO
                vector_changed.emit(value)
            queue_redraw()
        elif event is InputEventMouseMotion and active:
            _update_value(event.position)
        elif event is InputEventScreenTouch:
            active = event.pressed
            if active: _update_value(event.position)
            else:
                value = Vector2.ZERO
                vector_changed.emit(value)
            queue_redraw()
        elif event is InputEventScreenDrag and active:
            _update_value(event.position)
    func _update_value(pos: Vector2) -> void:
        var delta := pos - size / 2.0
        value = delta.limit_length(62.0) / 62.0
        vector_changed.emit(value)
        queue_redraw()

func _ready() -> void:
    _setup_environment()
    _build_world()
    _spawn_player()
    _spawn_enemies()
    _setup_camera()
    _setup_ui()
    npc_alert_player = AudioStreamPlayer.new()
    npc_alert_player.stream = load("res://assets/npc_alerta_raivoso.wav")
    add_child(npc_alert_player)
    action_sfx_player = AudioStreamPlayer.new()
    action_sfx_player.stream = load("res://assets/action_sfx.wav")
    add_child(action_sfx_player)
    _toast("Bem-vindo à Grand Line 3D!")

func _process(delta: float) -> void:
    if not game_started:
        _update_camera(delta)
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    dash_cooldown = maxf(0.0, dash_cooldown - delta)
    npc_voice_cooldown = maxf(0.0, npc_voice_cooldown - delta)
    attack_flash = maxf(0.0, attack_flash - delta)
    camera_shake = maxf(0.0, camera_shake - delta)
    autosave_timer -= delta
    if autosave_timer <= 0.0:
        _save_game()
        autosave_timer = 15.0
    if fan_time > 0.0:
        fan_time -= delta
        if attack_timer <= 0.0: _attack()
    if flying:
        flight_time -= delta
        player.position.y = 5.0
        if flight_time <= 0.0:
            flying = false
            player.position.y = GROUND_Y
            _toast("O voo acabou!")
    elif jumping:
        jump_timer -= delta
        player.position.y = GROUND_Y + sin((0.8 - jump_timer) / 0.8 * PI) * 3.2
        if jump_timer <= 0.0:
            jumping = false
            player.position.y = GROUND_Y
            jump_count = 0
    if ice_slide_time > 0.0:
        ice_slide_time -= delta
        if ice_slide_time <= 0.0:
            _toast("O deslize de gelo terminou.")
    _update_player(delta)
    _update_grass(delta)
    _update_wind(delta)
    _update_enemies(delta)
    _update_camera(delta)
    _update_ui()

func _setup_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color("#07192d")
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("#8bb8d5")
    e.ambient_light_energy = 0.7
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_color = Color("#ffe5b0")
    sun.light_energy = 1.4
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 0.75, emission := Color.TRANSPARENT) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    if emission != Color.TRANSPARENT:
        m.emission_enabled = true
        m.emission = emission
        m.emission_energy_multiplier = 1.8
    return m

func _mesh_box(size: Vector3, color: Color, pos: Vector3, parent: Node3D = self) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.material_override = _mat(color)
    n.position = pos
    parent.add_child(n)
    return n

func _mesh_cylinder(radius: float, height: float, color: Color, pos: Vector3, parent: Node3D = self) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius * 1.05
    mesh.height = height
    mesh.radial_segments = 32
    n.mesh = mesh
    n.material_override = _mat(color)
    n.position = pos
    parent.add_child(n)
    return n

func _mesh_sphere(radius: float, color: Color, pos: Vector3, parent: Node3D = self) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 24
    mesh.rings = 12
    n.mesh = mesh
    n.material_override = _mat(color)
    n.position = pos
    parent.add_child(n)
    return n

func _build_world() -> void:
    _mesh_box(Vector3(WORLD_SIZE, 0.35, WORLD_SIZE), Color("#1476a6"), Vector3(0, -1.0, 0))
    for x in range(-240, 241, 10):
        for z in range(-240, 241, 10):
            if (x + z) % 20 == 0:
                var foam := _mesh_box(Vector3(2.5, 0.08, 0.22), Color("#63c4d0"), Vector3(x, -0.76, z))
                foam.rotation_degrees.y = float((x * 7 + z * 3) % 35)
    for i in islands.size():
        var center: Vector3 = islands[i]
        var radius := 24.0 + float((i * 3) % 8)
        var strong := i >= 3
        var shore_color := Color("#8f969b") if strong else (Color("#b8c1c5") if i == 0 else Color("#aeb6ad"))
        var grass_color := Color("#2f8f4e") if strong else (Color("#3f9f5b") if i == 0 else (Color("#4daf65") if i == 1 else Color("#55b866")))
        _mesh_cylinder(radius, 1.5, shore_color, center + Vector3(0, -0.35, 0))
        _mesh_cylinder(radius * 0.84, 1.2, grass_color, center + Vector3(0, 0.45, 0))
        for grass_i in range(28 + i % 5 * 4):
            var grass_angle := float(grass_i) * 2.399 + i * 0.41
            var grass_dist := radius * (0.18 + float((grass_i * 17) % 65) / 100.0)
            var blade_pos := center + Vector3(cos(grass_angle) * grass_dist, 1.45, sin(grass_angle) * grass_dist)
            var blade := _mesh_cylinder(0.11, 0.72 + float(grass_i % 3) * 0.12, Color("#8de47d"), blade_pos)
            blade.rotation_degrees.z = float((grass_i * 17) % 22 - 11)
            grass_blades.append(blade)
        # A textura enviada pelo usuário cobre densamente toda a parte verde da ilha.
        # O espaçamento mantém boa leitura visual sem criar um tapete pesado demais no Android.
        for gx in range(-5, 6):
            for gz in range(-5, 6):
                var patch_pos := center + Vector3(gx * radius * 0.14, 1.05, gz * radius * 0.14)
                if Vector2(patch_pos.x - center.x, patch_pos.z - center.z).length() <= radius * 0.80:
                    var grass_patch := Sprite3D.new()
                    grass_patch.texture = load("res://assets/grass_patch.png")
                    grass_patch.pixel_size = 0.007
                    grass_patch.billboard = BaseMaterial3D.BILLBOARD_ENABLED
                    grass_patch.modulate = Color(0.82 + float((gx + gz + 10) % 3) * 0.04, 1.0, 0.82, 1.0)
                    grass_patch.position = patch_pos
                    grass_patch.rotation_degrees.y = float((gx * 17 + gz * 29) % 360)
                    add_child(grass_patch)
                    grass_patches.append(grass_patch)
        for tree_i in range(3 + i % 3):
            var angle := float(tree_i) * 2.1 + i
            var p := center + Vector3(cos(angle) * radius * 0.48, 2.2, sin(angle) * radius * 0.48)
            _mesh_cylinder(0.48, 3.6, Color("#6b3f25"), p)
            var leaves := _mesh_cylinder(2.05, 2.2, Color("#1d713d"), p + Vector3(0, 2.5, 0))
            tree_leaves.append(leaves)
        var house_pos := center + Vector3(radius * 0.72, 0.3, radius * 0.48)
        blocked_areas.append(house_pos)
        _mesh_box(Vector3(8.0, 0.45, 4.5), Color("#8c5a30"), house_pos)
        _mesh_box(Vector3(8.8, 0.18, 5.3), Color("#d9c28b"), house_pos + Vector3(0, 0.3, 0))
        _mesh_box(Vector3(0.22, 2.4, 0.22), Color("#5b371d"), center + Vector3(radius * 0.72, 1.4, radius * 0.48))
        _mesh_box(Vector3(2.0, 1.2, 0.12), Color("#f5dfad"), center + Vector3(radius * 0.72, 2.0, radius * 0.48))
        var title := Label3D.new()
        title.text = str(i + 1) + ". " + ("MARINHA" if i == 0 else ("PIRATAS  ☠" if i == 1 else island_names[i])) + ("  [LV." + str(island_required_level[i]) + "]" if strong else "")
        title.font_size = 32
        title.outline_size = 8
        title.modulate = Color("#fff0bd")
        title.position = center + Vector3(0, 5.0, 0)
        title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        add_child(title)
        if i == 0:
            _mesh_box(Vector3(0.35, 5.5, 0.35), Color("#d8e7f4"), center + Vector3(-radius * 0.35, 3.0, 0))
            _mesh_box(Vector3(3.0, 1.9, 0.16), Color("#3c86cf"), center + Vector3(-radius * 0.35, 4.4, 0))
            _mesh_box(Vector3(1.5, 0.75, 0.18), Color.WHITE, center + Vector3(-radius * 0.35, 4.4, -0.04))
        if i == 1:
            _mesh_box(Vector3(0.3, 5.0, 0.3), Color("#5b371d"), center + Vector3(radius * 0.35, 2.7, 0))
            _mesh_box(Vector3(3.4, 2.0, 0.14), Color("#262738"), center + Vector3(radius * 0.35, 4.0, 0))
        _build_house(center + Vector3(-radius * 0.48, 0, -radius * 0.48), i == 0)
    _mesh_cylinder(2.0, 0.25, Color("#e1c77e"), pirate_spawn + Vector3(14, 0.35, 9))
    _mesh_box(Vector3(4.0, 0.18, 0.35), Color("#f3e2b5"), pirate_spawn + Vector3(14, 0.55, 9))
    _build_fruit_vendor()
    _build_weapon_shop()
    _build_boats()

func _build_fruit_vendor() -> void:
    var vendor := Node3D.new()
    vendor.position = fruit_vendor_position
    add_child(vendor)
    _mesh_cylinder(0.65, 2.4, Color("#8640a8"), Vector3.ZERO, vendor)
    _mesh_sphere(0.55, Color("#d99b78"), Vector3(0, 1.55, 0), vendor)
    _mesh_box(Vector3(2.8, 1.3, 1.8), Color("#8f5229"), Vector3(0, -0.7, 0), vendor)
    var sign := Label3D.new()
    sign.text = "VENDEDOR DE FRUTAS"
    sign.font_size = 24
    sign.outline_size = 7
    sign.modulate = Color("#ffe36d")
    sign.position = Vector3(0, 3.0, 0)
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    vendor.add_child(sign)

func _build_weapon_shop() -> void:
    var shop := Node3D.new()
    shop.position = pirate_spawn + Vector3(-13, 1.5, -10)
    add_child(shop)
    _mesh_box(Vector3(5.0, 2.8, 4.0), Color("#51352b"), Vector3(0, -0.9, 0), shop)
    _mesh_box(Vector3(5.5, 0.45, 4.5), Color("#c43f35"), Vector3(0, 0.8, 0), shop)
    var sign := Label3D.new()
    sign.text = "LOJA DE ARMAS"
    sign.font_size = 28
    sign.outline_size = 8
    sign.modulate = Color("#ffe36d")
    sign.position = Vector3(0, 2.5, -2.0)
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    shop.add_child(sign)
    for i in range(3):
        var sword := _mesh_box(Vector3(0.12, 2.1, 0.12), Color("#d9e5ee"), Vector3(-1.4 + i * 1.4, 1.3, -2.0), shop)
        sword.rotation_degrees.z = -18.0 + i * 18.0

func _build_house(pos: Vector3, marine_house: bool) -> void:
    var house := Node3D.new()
    house.position = pos
    add_child(house)
    _mesh_box(Vector3(6.5, 4.3, 5.5), Color("#e9d5ad") if marine_house else Color("#b8784e"), Vector3(0, 2.2, 0), house)
    _mesh_box(Vector3(7.3, 0.45, 6.3), Color("#4b83b0") if marine_house else Color("#6f2936"), Vector3(0, 4.6, 0), house)
    _mesh_box(Vector3(1.35, 2.2, 0.18), Color("#4f2e28"), Vector3(0, 1.25, -2.82), house)
    _mesh_box(Vector3(1.0, 1.0, 0.18), Color("#8ed6ee") if marine_house else Color("#f5d28b"), Vector3(-2.0, 2.5, -2.84), house)
    var sign := Label3D.new()
    sign.text = "QUARTEL" if marine_house else "CASA DO CAPITÃO"
    sign.font_size = 22
    sign.outline_size = 6
    sign.modulate = Color("#d7ecff") if marine_house else Color("#ffe3a4")
    sign.position = Vector3(0, 5.8, -2.9)
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    house.add_child(sign)

func _build_boats() -> void:
    boat = Node3D.new()
    boat.name = "PlayerBoat"
    boat.position = pirate_spawn + Vector3(34, 0.2, 0)
    add_child(boat)
    _mesh_box(Vector3(7.0, 0.7, 3.0), Color("#70401f"), Vector3.ZERO, boat)
    _mesh_box(Vector3(5.8, 0.45, 2.3), Color("#bb7436"), Vector3(0, 0.42, 0), boat)
    _mesh_box(Vector3(0.25, 6.2, 0.25), Color("#4d2c1a"), Vector3(0, 3.2, 0), boat)
    _mesh_box(Vector3(3.8, 2.8, 0.15), Color("#f3dfb3"), Vector3(0, 3.5, 0), boat)
    var boat_label := Label3D.new()
    boat_label.text = "BARCO"
    boat_label.font_size = 18
    boat_label.outline_size = 5
    boat_label.position = Vector3(0, 6.5, 0)
    boat_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    boat.add_child(boat_label)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.position = islands[0] + Vector3(0, GROUND_Y, 0)
    player.visible = false
    add_child(player)
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.72
    capsule.height = 3.25
    shape.shape = capsule
    player.add_child(shape)
    player_mesh = _mesh_cylinder(0.82, 2.05, Color("#f2c52f"), Vector3(0, 0.45, 0), player)
    var neck := _mesh_cylinder(0.22, 0.3, Color("#d99470"), Vector3(0, 1.48, 0), player)
    player_head = _mesh_sphere(0.72, Color("#e0a078"), Vector3(0, 2.15, 0), player)
    var hat := _mesh_cylinder(0.95, 0.22, Color("#e3c24b"), Vector3(0, 2.88, 0), player)
    hat_brim = _mesh_cylinder(1.28, 0.12, Color("#e3c24b"), Vector3(0, 2.72, 0), player)
    _mesh_cylinder(0.98, 0.10, Color("#c92d35"), Vector3(0, 2.78, 0), player)
    _mesh_box(Vector3(0.10, 0.72, 0.10), Color("#5b371d"), Vector3(0, 2.43, 0.22), player)
    _mesh_sphere(0.12, Color("#17151b"), Vector3(-0.25, 2.25, -0.64), player)
    _mesh_sphere(0.12, Color("#17151b"), Vector3(0.25, 2.25, -0.64), player)
    _mesh_box(Vector3(0.08, 0.08, 0.16), Color("#b76d58"), Vector3(0, 2.06, -0.68), player)
    _mesh_box(Vector3(0.30, 0.07, 0.08), Color("#6c2530"), Vector3(0, 1.94, -0.67), player)
    _mesh_box(Vector3(1.35, 0.78, 0.95), Color("#d93431"), Vector3(0, -0.65, 0), player)
    _mesh_box(Vector3(0.95, 0.18, 0.95), Color("#f5e0b4"), Vector3(0, 0.98, -0.58), player)
    player_left_arm = Node3D.new()
    player_left_arm.position = Vector3(-0.98, 0.55, 0)
    player.add_child(player_left_arm)
    _mesh_cylinder(0.18, 1.35, Color("#e0a078"), Vector3(0, -0.45, 0), player_left_arm)
    _mesh_sphere(0.23, Color("#e0a078"), Vector3(0, -1.15, -0.02), player_left_arm)
    player_right_arm = Node3D.new()
    player_right_arm.position = Vector3(0.98, 0.55, 0)
    player.add_child(player_right_arm)
    _mesh_cylinder(0.18, 1.35, Color("#e0a078"), Vector3(0, -0.45, 0), player_right_arm)
    visible_fist = _mesh_sphere(0.25, Color("#e0a078"), Vector3(0, -1.15, -0.02), player_right_arm)
    player_left_leg = Node3D.new()
    player_left_leg.position = Vector3(-0.42, -1.05, 0)
    player.add_child(player_left_leg)
    _mesh_cylinder(0.22, 1.45, Color("#d93431"), Vector3(0, -0.65, 0), player_left_leg)
    _mesh_box(Vector3(0.42, 0.22, 0.75), Color("#f0b58f"), Vector3(0, -1.38, -0.16), player_left_leg)
    player_right_leg = Node3D.new()
    player_right_leg.position = Vector3(0.42, -1.05, 0)
    player.add_child(player_right_leg)
    _mesh_cylinder(0.22, 1.45, Color("#d93431"), Vector3(0, -0.65, 0), player_right_leg)
    _mesh_box(Vector3(0.42, 0.22, 0.75), Color("#f0b58f"), Vector3(0, -1.38, -0.16), player_right_leg)
    player.scale = Vector3(0.82, 0.82, 0.82)

func _spawn_enemies() -> void:
    for i in range(30):
        var island_index := 1 + i % (islands.size() - 1)
        var center: Vector3 = islands[island_index]
        var angle := float(i) * 1.93
        var enemy := CharacterBody3D.new()
        enemy.position = center + Vector3(cos(angle) * (4.0 + i % 6), 1.2, sin(angle) * (4.0 + i % 6))
        add_child(enemy)
        var shape := CollisionShape3D.new()
        var capsule := CapsuleShape3D.new()
        capsule.radius = 0.55
        capsule.height = 2.2
        shape.shape = capsule
        enemy.add_child(shape)
        var body := _mesh_cylinder(0.58, 2.2, Color("#b22d5a") if island_index >= 3 else (Color("#6c3da8") if i % 2 == 0 else Color("#263b70")), Vector3.ZERO, enemy)
        _mesh_sphere(0.5, Color("#b87962") if i % 2 == 0 else Color("#d09a79"), Vector3(0, 1.35, 0), enemy)
        var enemy_left_arm := _mesh_box(Vector3(0.22, 1.1, 0.22), Color("#b87962"), Vector3(-0.72, 0, 0), enemy)
        var enemy_right_arm := _mesh_box(Vector3(0.22, 1.1, 0.22), Color("#b87962"), Vector3(0.72, 0, 0), enemy)
        var enemy_left_leg := _mesh_box(Vector3(0.28, 1.15, 0.28), Color("#263b70"), Vector3(-0.3, -1.0, 0), enemy)
        var enemy_right_leg := _mesh_box(Vector3(0.28, 1.15, 0.28), Color("#263b70"), Vector3(0.3, -1.0, 0), enemy)
        _mesh_box(Vector3(0.38, 0.18, 0.65), Color("#1b2038"), Vector3(-0.3, -1.62, -0.15), enemy)
        _mesh_box(Vector3(0.38, 0.18, 0.65), Color("#1b2038"), Vector3(0.3, -1.62, -0.15), enemy)
        _mesh_sphere(0.1, Color("#18151b"), Vector3(-0.2, 1.42, -0.46), enemy)
        _mesh_sphere(0.1, Color("#18151b"), Vector3(0.2, 1.42, -0.46), enemy)
        var hp_node := Label3D.new()
        hp_node.text = "LV." + str(max(20 + island_index * 20, island_required_level[island_index]))
        hp_node.font_size = 22
        hp_node.modulate = Color("#ffb2a8")
        hp_node.position = Vector3(0, 1.8, 0)
        hp_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        enemy.add_child(hp_node)
        var enemy_hp := 60 + island_index * 30
        if island_index >= 3: enemy_hp = island_required_level[island_index] * 4
        enemies.append({"node": enemy, "hp": enemy_hp, "max_hp": enemy_hp, "cooldown": randf_range(0.4, 1.8), "home": center, "alive": true, "respawn": 0.0, "mesh": body, "required": island_required_level[island_index], "left_arm": enemy_left_arm, "right_arm": enemy_right_arm, "left_leg": enemy_left_leg, "right_leg": enemy_right_leg, "run": randf_range(0.0, 6.2), "frozen": 0.0})

func _setup_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 30, 28)
    camera.rotation_degrees = Vector3(-48, 0, 0)
    camera.current = true
    add_child(camera)

func _update_player(delta: float) -> void:
    if player == null: return
    var input_vec := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input_vec.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input_vec.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input_vec.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input_vec.y += 1.0
    if input_vec.length() < 0.1: input_vec = joystick
    if input_vec.length() > 1.0: input_vec = input_vec.normalized()
    var dir := Vector3(input_vec.x, 0, input_vec.y)
    var moving := dir.length() > 0.1
    if moving and not on_boat:
        run_time += delta * 11.0
        player_left_leg.rotation.x = sin(run_time) * 0.62
        player_right_leg.rotation.x = -sin(run_time) * 0.62
        player_left_arm.rotation.x = -sin(run_time) * 0.48
        player_right_arm.rotation.x = sin(run_time) * 0.48
        # Corrida elástica estilizada: tronco inclinado e braços lançados para trás.
        player_left_arm.rotation.z = -0.24
        player_right_arm.rotation.z = 0.24
        player_mesh.rotation.x = -0.14 - abs(sin(run_time * 0.5)) * 0.06
    elif not jumping and not flying:
        player_left_leg.rotation.x = lerp(player_left_leg.rotation.x, 0.0, delta * 8.0)
        player_right_leg.rotation.x = lerp(player_right_leg.rotation.x, 0.0, delta * 8.0)
        player_left_arm.rotation.x = lerp(player_left_arm.rotation.x, 0.0, delta * 8.0)
        player_right_arm.rotation.x = lerp(player_right_arm.rotation.x, 0.0, delta * 8.0)
        player_left_arm.rotation.z = lerp(player_left_arm.rotation.z, 0.0, delta * 8.0)
        player_right_arm.rotation.z = lerp(player_right_arm.rotation.z, 0.0, delta * 8.0)
        player_mesh.rotation.x = lerp(player_mesh.rotation.x, 0.0, delta * 8.0)
    if on_boat:
        var boat_next := boat.position + dir * PLAYER_SPEED * delta * 1.65
        if _is_water_position(boat_next):
            boat.position = boat_next
        else:
            _toast("O barco não pode entrar na ilha.")
        boat.position.x = clampf(boat.position.x, -WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        boat.position.z = clampf(boat.position.z, -WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        player.position = boat.position + Vector3(0, GROUND_Y, 0)
    else:
        var next_position := player.position + dir * PLAYER_SPEED * delta
        var on_land := _is_land_position(next_position)
        var move_speed := PLAYER_SPEED if on_land else PLAYER_SPEED * 0.58
        if ice_slide_time > 0.0:
            move_speed = PLAYER_SPEED * 1.35
        player.velocity = dir * move_speed
        player.move_and_slide()
        if _is_land_position(player.position) and not jumping and not flying:
            player.position.y = GROUND_Y
        elif not jumping and not flying:
            player.position.y = 1.15
            if dir.length() > 0.1: _toast("Nadando até a próxima ilha...")
        if not _is_land_position(player.position) and ice_slide_time <= 0.0:
            water_damage_timer -= delta
            player.position.y = move_toward(player.position.y, -1.8, delta * 0.28)
            if water_damage_timer <= 0.0:
                water_damage_timer = 0.5
                hp = max(0, hp - 8)
                _toast("A água do mar enfraquece e afunda você!")
                if hp <= 0:
                    hp = max_hp
                    player.position = pirate_spawn + Vector3(14, GROUND_Y, 9)
                    _toast("Você afundou. Voltou ao porto.")
    if dir.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-dir.x, -dir.z), delta * 12.0)
        player_mesh.rotation.z = sin(Time.get_ticks_msec() * 0.01) * 0.06
        if not jumping and not flying:
            player_mesh.position.y = sin(Time.get_ticks_msec() * 0.018) * 0.12
        player_mesh.rotation.z = sin(run_time * 0.9) * 0.07
    elif not jumping and not flying:
        player_mesh.position.y = move_toward(player_mesh.position.y, 0.0, delta * 0.8)

func _is_land_position(pos: Vector3) -> bool:
    for blocked in blocked_areas:
        if Vector2(pos.x - blocked.x, pos.z - blocked.z).length() < 5.0:
            return false
    for i in range(3):
        if Vector2(pos.x - islands[i].x, pos.z - islands[i].z).length() <= 28.0:
            return true
    for i in range(3, islands.size()):
        if Vector2(pos.x - islands[i].x, pos.z - islands[i].z).length() <= 34.0:
            return true
    return false

func _is_water_position(pos: Vector3) -> bool:
    for i in islands.size():
        var island_radius := 29.0 if i < 3 else 35.0
        if Vector2(pos.x - islands[i].x, pos.z - islands[i].z).length() <= island_radius:
            return false
    return true

func _update_grass(delta: float) -> void:
    if player == null: return
    for blade in grass_blades:
        if not is_instance_valid(blade): continue
        var distance := blade.global_position.distance_to(player.global_position)
        var target_bend := sin(wind_time + blade.global_position.x * 0.08 + blade.global_position.z * 0.05) * 4.0
        if distance < 2.5:
            target_bend = clampf((2.5 - distance) / 2.5, 0.0, 1.0) * 62.0
        blade.rotation_degrees.x = move_toward(blade.rotation_degrees.x, target_bend, delta * 120.0)
        blade.scale.y = move_toward(blade.scale.y, 1.0 - target_bend / 180.0, delta * 2.5)
    for patch in grass_patches:
        if not is_instance_valid(patch): continue
        var distance := patch.global_position.distance_to(player.global_position)
        var wind_bend := sin(wind_time + patch.global_position.x * 0.045 + patch.global_position.z * 0.04) * 3.0
        var step_bend := clampf((3.0 - distance) / 3.0, 0.0, 1.0) * 18.0
        patch.rotation_degrees.z = move_toward(patch.rotation_degrees.z, wind_bend + step_bend, delta * 35.0)
        patch.scale.y = move_toward(patch.scale.y, 1.0 - step_bend / 75.0, delta * 5.0)

func _update_wind(delta: float) -> void:
    wind_time += delta * 1.6
    for leaves in tree_leaves:
        if is_instance_valid(leaves):
            leaves.rotation_degrees.z = sin(wind_time + leaves.global_position.x * 0.03) * 5.0
            leaves.rotation_degrees.x = cos(wind_time * 0.7 + leaves.global_position.z * 0.02) * 3.0
    if hat_brim and player:
        var movement := player.velocity.length()
        hat_brim.rotation_degrees.z = sin(wind_time * 1.5) * 2.0 + movement * 0.35
        hat_brim.rotation_degrees.x = cos(wind_time * 1.1) * 1.5 + movement * 0.12

func _toggle_boat() -> void:
    if not game_started: return
    if on_boat:
        on_boat = false
        player.position = boat.position + Vector3(0, GROUND_Y, 4.0)
        _toast("Você desembarcou!")
    elif boat_owned != "none" and player.position.distance_to(boat.position) < 38.0:
        on_boat = true
        player.position = boat.position + Vector3(0, GROUND_Y, 0)
        _toast("Embarcou no %s! Use o joystick para navegar." % boat_catalog[boat_owned]["name"])
    elif player.position.distance_to(boat.position) < 38.0:
        if boat_menu: boat_menu.visible = true
        _toast("Compre um barco antes de embarcar.")
    else:
        _toast("Chegue perto da doca para comprar ou embarcar.")

func _setup_boat_menu(layer: CanvasLayer, vp: Vector2) -> void:
    boat_menu = Panel.new()
    boat_menu.position = Vector2(vp.x * 0.5 - 220, vp.y * 0.5 - 160)
    boat_menu.size = Vector2(440, 320)
    boat_menu.add_theme_stylebox_override("panel", _ui_box(Color(0.02, 0.08, 0.13, 0.98), Color("#65d6e5"), 22))
    boat_menu.visible = false
    layer.add_child(boat_menu)
    var title := Label.new()
    title.text = "LOJA DE BARCOS\nCompre para navegar entre as ilhas"
    title.position = Vector2(20, 18)
    title.size = Vector2(400, 58)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 21)
    title.add_theme_color_override("font_color", Color("#ffe36d"))
    boat_menu.add_child(title)
    var y := 92.0
    for boat_id in boat_catalog.keys():
        var item: Dictionary = boat_catalog[boat_id]
        var b := Button.new()
        b.text = str(item["name"]) + " — ฿" + str(item["cost"])
        b.position = Vector2(30, y)
        b.size = Vector2(380, 50)
        _style_button(b, Color("#175672"), Color("#2a9bb2"))
        b.pressed.connect(func(): _buy_boat(str(boat_id)))
        boat_menu.add_child(b)
        y += 60.0
    var close := Button.new()
    close.text = "FECHAR"
    close.position = Vector2(150, 270)
    close.size = Vector2(140, 38)
    _style_button(close, Color("#4f5260"), Color("#767b8c"))
    close.pressed.connect(func(): boat_menu.visible = false)
    boat_menu.add_child(close)

func _buy_boat(boat_id: String) -> void:
    var item: Dictionary = boat_catalog[boat_id]
    if boat_owned == boat_id:
        _toast("Você já possui esse barco.")
        return
    if coins < int(item["cost"]):
        _toast("Dinheiro insuficiente. Derrote NPCs para ganhar ฿.")
        return
    coins -= int(item["cost"])
    boat_owned = boat_id
    boat.scale = Vector3.ONE * float(item["scale"])
    boat_menu.visible = false
    _toast("Comprou %s por ฿%d. Agora toque em EMBARCAR." % [item["name"], item["cost"]])

func _jump() -> void:
    if not game_started or on_boat or flying: return
    if jumping and jump_count >= 2: return
    jumping = true
    jump_timer = 0.8
    jump_count += 1
    if action_sfx_player: action_sfx_player.play()
    _toast("Pulo duplo!" if jump_count == 2 else "Pulo!")

func _dash() -> void:
    if not game_started or on_boat or flying or dash_cooldown > 0.0: return
    var forward := -player.global_transform.basis.z
    player.position += forward * 12.0
    dash_cooldown = 1.25
    if action_sfx_player: action_sfx_player.play()
    camera_shake = 0.18
    var trail := _mesh_sphere(0.5, Color("#ffe66d"), player.position - forward * 4.0 + Vector3(0, 0.8, 0))
    trail.material_override = _mat(Color("#ff8d3b"), 0.2, Color("#ff4b24"))
    trail.scale = Vector3(2.0, 0.6, 2.0)
    get_tree().create_timer(0.22).timeout.connect(trail.queue_free)
    _toast("Dash!")

func _toggle_flight() -> void:
    if not game_started or on_boat: return
    if flying:
        flying = false
        player.position.y = GROUND_Y
        _toast("Você pousou.")
    else:
        flying = true
        flight_time = 4.0
        _toast("Voo elástico! 4 segundos.")

func _fan_attack() -> void:
    if not game_started or on_boat: return
    fan_time = 1.2
    _toast("Ventilador: vários tapas por segundo!")

func _update_enemies(delta: float) -> void:
    for e in enemies:
        var node: CharacterBody3D = e["node"]
        if not e["alive"]:
            e["respawn"] = float(e["respawn"]) - delta
            if e["respawn"] <= 0:
                node.position = e["home"] + Vector3(randf_range(-5, 5), 1.2, randf_range(-5, 5))
                e["hp"] = e["max_hp"]
                e["alive"] = true
                e["mesh"].visible = true
            continue
        if float(e["frozen"]) > 0.0:
            e["frozen"] = float(e["frozen"]) - delta
            node.velocity = Vector3.ZERO
            e["mesh"].material_override = _mat(Color("#8deaff"), 0.45, Color("#55dfff"))
            continue
        if int(e["required"]) > level:
            e["cooldown"] = 1.0
            continue
        e["cooldown"] = float(e["cooldown"]) - delta
        var dist := node.position.distance_to(player.position)
        if dist < 11.0 and dist > 2.4:
            var dir := (player.position - node.position).normalized()
            node.velocity = Vector3(dir.x, 0, dir.z) * 2.0
            node.move_and_slide()
            node.rotation.y = atan2(dir.x, dir.z)
            e["run"] = float(e["run"]) + delta * 8.0
            e["left_leg"].rotation.x = sin(float(e["run"])) * 0.55
            e["right_leg"].rotation.x = -sin(float(e["run"])) * 0.55
            e["left_arm"].rotation.x = -sin(float(e["run"])) * 0.35
            e["right_arm"].rotation.x = sin(float(e["run"])) * 0.35
        if dist < 2.7 and e["cooldown"] <= 0:
            e["cooldown"] = 1.5
            hp = max(0, hp - 6)
            if npc_alert_player and npc_voice_cooldown <= 0.0:
                npc_alert_player.play()
                npc_voice_cooldown = 4.5
            _toast("Você sofreu dano!")
            camera_shake = 0.15
            if hp == 0: hp = max_hp

func _attack() -> void:
    if attack_timer > 0: return
    attack_timer = 0.11 if fan_time > 0.0 else ATTACK_COOLDOWN
    attack_flash = 0.18
    if action_sfx_player: action_sfx_player.play()
    camera_shake = 0.12
    if player_right_arm:
        var punch_tween := create_tween()
        punch_tween.set_parallel(true)
        punch_tween.tween_property(player_right_arm, "rotation", Vector3(-0.42, 0, -1.18), 0.07)
        punch_tween.tween_property(player_mesh, "rotation", Vector3(-0.24, 0, 0), 0.07)
        punch_tween.tween_property(visible_fist, "scale", Vector3(1.35, 1.35, 1.35), 0.07)
        punch_tween.chain().set_parallel(true)
        punch_tween.tween_property(player_right_arm, "rotation", Vector3.ZERO, 0.18)
        punch_tween.tween_property(player_mesh, "rotation", Vector3.ZERO, 0.18)
        punch_tween.tween_property(visible_fist, "scale", Vector3.ONE, 0.18)
    var hit := false
    var power_name := "Gomu Gomu"
    var forward := -player.global_transform.basis.z
    _skill_effect(forward)
    for e in enemies:
        if not e["alive"]: continue
        var node: Node3D = e["node"]
        var offset: Vector3 = node.global_position - player.global_position
        var distance := offset.length()
        if distance <= ATTACK_RANGE and (distance < 2.0 or forward.dot(offset.normalized()) > 0.1):
            var power_mult := 1.0
            if fruit_catalog.has(current_fruit):
                power_mult = float(fruit_catalog[current_fruit]["mult"])
                power_name = str(fruit_catalog[current_fruit]["name"])
            var hit_damage := int(35.0 * power_mult)
            e["hp"] = int(e["hp"]) - hit_damage
            hit = true
            var flash: MeshInstance3D = e["mesh"]
            flash.material_override = _mat(Color("#ffd54a"), 0.5, Color("#ff8427"))
            get_tree().create_timer(0.12).timeout.connect(func(): if is_instance_valid(flash): flash.material_override = _mat(Color("#6c3da8")))
            if e["hp"] <= 0:
                e["alive"] = false
                e["respawn"] = 4.0
                e["mesh"].visible = false
                kills += 1
                coins += 250 + int(e["required"]) * 2
                level = 6 + kills / 3
                max_hp = 220 + level * 16
                hp = min(max_hp, hp + 40)
    if fan_time > 0.0:
        _toast("Ventilador de tapas!")
        _play_power_callout("Ventilador de tapas")
    else:
        _toast((power_name + "!") if hit else "Ataque!")
        _play_power_callout(power_name if hit else "Gomu Gomu no Pistol")

func _play_power_callout(power_name: String) -> void:
    # Cada nome pode ter um WAV próprio; se ainda não existir, o golpe mantém o SFX físico.
    var safe_name := power_name.to_lower().replace("á", "a").replace("ã", "a").replace("â", "a").replace("é", "e").replace("ê", "e").replace("í", "i").replace("ó", "o").replace("ô", "o").replace("ú", "u").replace("ç", "c").replace(" ", "_").replace("—", "").replace("-", "")
    var path := "res://assets/power_calls/" + safe_name + ".wav"
    if ResourceLoader.exists(path):
        var voice := AudioStreamPlayer.new()
        voice.stream = load(path)
        voice.volume_db = -1.0
        add_child(voice)
        voice.finished.connect(voice.queue_free)
        voice.play()
    elif action_sfx_player:
        action_sfx_player.pitch_scale = 1.0 + float(power_name.length() % 5) * 0.04
        action_sfx_player.play()

func _skill_effect(forward: Vector3) -> void:
    var effect_color := Color("#ffe66d")
    if fruit_catalog.has(current_fruit):
        effect_color = fruit_catalog[current_fruit]["color"]
    var effect := _mesh_sphere(0.48 if fan_time <= 0.0 else 0.32, effect_color, player.global_position + forward * 1.8 + Vector3(0, 1.0, 0))
    effect.material_override = _mat(effect_color, 0.25, effect_color)
    effect.scale = Vector3(0.5, 0.5, 0.5)
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(effect, "scale", Vector3(2.8, 2.8, 2.8), 0.22)
    tween.tween_property(effect, "position", effect.position + forward * 2.8, 0.22)
    tween.chain().tween_callback(effect.queue_free)

func _update_camera(delta: float) -> void:
    if camera == null: return
    if first_person:
        var eye := player.global_position + Vector3(0, 1.35, 0)
        camera.position = camera.position.lerp(eye, delta * 8.0)
        var look_dir := Vector3(sin(camera_yaw) * cos(camera_pitch), -sin(camera_pitch), -cos(camera_yaw) * cos(camera_pitch)).normalized()
        camera.look_at(eye + look_dir * 18.0)
        return
    var distance := 31.0
    var offset := Vector3(sin(camera_yaw) * distance, 27.0 + sin(camera_pitch + 0.78) * 12.0, cos(camera_yaw) * distance)
    var target := player.position + offset
    camera.position = camera.position.lerp(target, delta * 4.0)
    camera.look_at(player.position + Vector3(0, 0.5, 0))
    if camera_shake > 0:
        camera.position += Vector3(randf_range(-camera_shake, camera_shake), randf_range(-camera_shake, camera_shake), 0)

func _setup_ui() -> void:
    var vp := get_viewport().get_visible_rect().size
    gameplay_layer = CanvasLayer.new()
    add_child(gameplay_layer)
    var layer := gameplay_layer
    var panel := ColorRect.new()
    panel.color = Color(0.02, 0.05, 0.12, 0.82)
    panel.position = Vector2(18, 18)
    panel.size = Vector2(minf(360.0, vp.x * 0.72), 105)
    layer.add_child(panel)
    level_label = Label.new()
    level_label.position = Vector2(32, 28)
    level_label.add_theme_font_size_override("font_size", 22)
    layer.add_child(level_label)
    hp_bar = ProgressBar.new()
    hp_bar.position = Vector2(32, 62)
    hp_bar.size = Vector2(290, 20)
    hp_bar.show_percentage = false
    hp_bar.add_theme_stylebox_override("background", _ui_box(Color("#351d2c"), Color("#7c3e53"), 10))
    hp_bar.add_theme_stylebox_override("fill", _ui_box(Color("#e43d5b"), Color("#ff9b6b"), 10))
    layer.add_child(hp_bar)
    status_label = Label.new()
    status_label.position = Vector2(32, 135)
    status_label.add_theme_color_override("font_color", Color("#ffe8a0"))
    status_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(status_label)
    toast = Label.new()
    toast.position = Vector2(0, 24)
    toast.size = Vector2(vp.x, 50)
    toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast.add_theme_font_size_override("font_size", 26)
    toast.add_theme_color_override("font_color", Color("#fff1a3"))
    layer.add_child(toast)
    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.position = Vector2(vp.x * 0.5 - 18, vp.y * 0.5 - 28)
    crosshair.size = Vector2(36, 56)
    crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    crosshair.add_theme_font_size_override("font_size", 38)
    crosshair.add_theme_color_override("font_color", Color(1, 1, 1, 0.82))
    crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(crosshair)
    var hint := Label.new()
    hint.text = "WASD / joystick  •  Espaço / ATACAR"
    hint.position = Vector2(22, vp.y - 30)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
    layer.add_child(hint)
    attack_button = Button.new()
    attack_button.text = "ATACAR"
    attack_button.position = Vector2(vp.x - 178, vp.y - 145)
    attack_button.size = Vector2(155, 105)
    attack_button.add_theme_font_size_override("font_size", 24)
    _style_button(attack_button, Color("#b52b45"), Color("#ef5d57"))
    attack_button.pressed.connect(_attack)
    layer.add_child(attack_button)
    _make_direction_button(layer, "◀", Vector2(25, vp.y - 180), Vector2(-1, 0))
    _make_direction_button(layer, "▶", Vector2(175, vp.y - 180), Vector2(1, 0))
    _make_direction_button(layer, "▲", Vector2(100, vp.y - 255), Vector2(0, -1))
    _make_direction_button(layer, "▼", Vector2(100, vp.y - 105), Vector2(0, 1))
    jump_button = Button.new()
    jump_button.text = "PULO"
    jump_button.position = Vector2(vp.x - 390, vp.y - 132)
    jump_button.size = Vector2(86, 86)
    jump_button.add_theme_font_size_override("font_size", 16)
    _style_button(jump_button, Color("#1d7292"), Color("#42b7d3"))
    jump_button.pressed.connect(_jump)
    layer.add_child(jump_button)
    dash_button = Button.new()
    dash_button.text = "DASH"
    dash_button.position = Vector2(vp.x - 390, vp.y - 232)
    dash_button.size = Vector2(86, 86)
    dash_button.add_theme_font_size_override("font_size", 16)
    _style_button(dash_button, Color("#8e3b2b"), Color("#e56b3c"))
    dash_button.pressed.connect(_dash)
    layer.add_child(dash_button)
    fly_button = Button.new()
    fly_button.text = "VOAR\n4s"
    fly_button.position = Vector2(vp.x - 290, vp.y - 232)
    fly_button.size = Vector2(86, 86)
    fly_button.add_theme_font_size_override("font_size", 16)
    _style_button(fly_button, Color("#99702b"), Color("#d7ad46"))
    fly_button.pressed.connect(_toggle_flight)
    layer.add_child(fly_button)
    minimap = Minimap.new()
    minimap.position = Vector2(vp.x - 190, 18)
    minimap.size = Vector2(165, 165)
    minimap.world_islands = islands
    minimap.player_ref = player
    layer.add_child(minimap)
    boat_button = Button.new()
    boat_button.text = "BARCO"
    boat_button.position = Vector2(vp.x - 190, 195)
    boat_button.size = Vector2(165, 42)
    _style_button(boat_button, Color("#17677c"), Color("#2e9bb2"))
    boat_button.pressed.connect(_toggle_boat)
    layer.add_child(boat_button)
    _setup_boat_menu(layer, vp)
    save_button = Button.new()
    save_button.text = "SALVAR"
    save_button.position = Vector2(vp.x - 190, 245)
    save_button.size = Vector2(78, 42)
    _style_button(save_button, Color("#2b7655"), Color("#4cae7a"))
    save_button.pressed.connect(_save_game)
    layer.add_child(save_button)
    load_button = Button.new()
    load_button.text = "CARREGAR"
    load_button.position = Vector2(vp.x - 108, 245)
    load_button.size = Vector2(83, 42)
    _style_button(load_button, Color("#69518e"), Color("#9a75c4"))
    load_button.pressed.connect(_load_game)
    layer.add_child(load_button)
    fruit_button = Button.new()
    fruit_button.text = "FRUTAS"
    fruit_button.position = Vector2(vp.x - 190, 295)
    fruit_button.size = Vector2(165, 42)
    _style_button(fruit_button, Color("#9b5c27"), Color("#d88739"))
    fruit_button.pressed.connect(_toggle_fruit_menu)
    layer.add_child(fruit_button)
    _setup_fruit_menu(layer, vp)
    _setup_fruit_choice(layer, vp)
    _setup_skills_panel(layer, vp)
    weapon_button = Button.new()
    weapon_button.text = "ARMAS"
    weapon_button.position = Vector2(vp.x - 190, 345)
    weapon_button.size = Vector2(165, 42)
    _style_button(weapon_button, Color("#5f3d2b"), Color("#a87542"))
    weapon_button.pressed.connect(_toggle_weapon_menu)
    layer.add_child(weapon_button)
    _setup_weapon_menu(layer, vp)
    inventory_button = Button.new()
    inventory_button.text = "INVENTÁRIO"
    inventory_button.position = Vector2(vp.x - 190, 395)
    inventory_button.size = Vector2(165, 42)
    _style_button(inventory_button, Color("#3d536d"), Color("#5e86aa"))
    inventory_button.pressed.connect(_toggle_inventory)
    layer.add_child(inventory_button)
    _setup_inventory_panel(layer, vp)
    view_button = Button.new()
    view_button.text = "1ª PESSOA"
    view_button.position = Vector2(vp.x - 190, 445)
    view_button.size = Vector2(165, 42)
    _style_button(view_button, Color("#38466f"), Color("#6079bd"))
    view_button.pressed.connect(_toggle_view)
    layer.add_child(view_button)
    _setup_start_menu()

func _toggle_view() -> void:
    first_person = not first_person
    player.visible = not first_person
    if view_button:
        view_button.text = "3ª PESSOA" if first_person else "1ª PESSOA"
    _toast("Câmera em primeira pessoa." if first_person else "Câmera em terceira pessoa.")

func _ui_box(background: Color, border: Color, radius: int) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = background
    box.border_color = border
    box.set_border_width_all(2)
    box.set_corner_radius_all(radius)
    return box

func _style_button(button: Button, normal: Color, hover: Color) -> void:
    button.add_theme_stylebox_override("normal", _ui_box(normal, Color(1, 1, 1, 0.25), 30))
    button.add_theme_stylebox_override("hover", _ui_box(hover, Color.WHITE, 30))
    button.add_theme_stylebox_override("pressed", _ui_box(Color("#f0b83d"), Color.WHITE, 30))
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_color_override("font_hover_color", Color.WHITE)

func _make_direction_button(layer: CanvasLayer, label: String, pos: Vector2, direction: Vector2) -> void:
    var button := Button.new()
    button.text = label
    button.position = pos
    button.size = Vector2(70, 62)
    button.add_theme_font_size_override("font_size", 26)
    _style_button(button, Color("#16516a"), Color("#2e8ba0"))
    button.button_down.connect(func(): joystick = direction)
    button.button_up.connect(func(): joystick = Vector2.ZERO)
    layer.add_child(button)

func _setup_start_menu() -> void:
    menu_layer = CanvasLayer.new()
    add_child(menu_layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_layer.add_child(root)
    var shade := ColorRect.new()
    shade.color = Color(0.015, 0.04, 0.10, 0.94)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(shade)
    var vp := get_viewport().get_visible_rect().size
    var title := Label.new()
    title.text = "ONE PIECE\nRPG 3D"
    title.position = Vector2(0, 62)
    title.size = Vector2(vp.x, 150)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 58)
    title.add_theme_color_override("font_color", Color("#ffe66d"))
    root.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "Escolha seu caminho na Grand Line"
    subtitle.position = Vector2(0, 220)
    subtitle.size = Vector2(vp.x, 40)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 22)
    subtitle.add_theme_color_override("font_color", Color("#a9d8e6"))
    root.add_child(subtitle)
    var marine := Button.new()
    marine.text = "⚓  MARINHEIRO\nIlha da Marinha"
    marine.position = Vector2(vp.x * 0.16, 330)
    marine.size = Vector2(300, 145)
    marine.add_theme_font_size_override("font_size", 24)
    _style_button(marine, Color("#14528a"), Color("#2d91d3"))
    marine.pressed.connect(func(): _start_game("marine"))
    root.add_child(marine)
    var marine_portrait := TextureRect.new()
    marine_portrait.texture = load("res://assets/marine_portrait.png")
    marine_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    marine_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    marine_portrait.position = Vector2(vp.x * 0.16 + 86, 245)
    marine_portrait.size = Vector2(128, 128)
    root.add_child(marine_portrait)
    var pirate := Button.new()
    pirate.text = "☠  PIRATA\nIlha dos Piratas"
    pirate.position = Vector2(vp.x * 0.60, 330)
    pirate.size = Vector2(300, 145)
    pirate.add_theme_font_size_override("font_size", 24)
    _style_button(pirate, Color("#8f293d"), Color("#d54755"))
    pirate.pressed.connect(func(): _start_game("pirate"))
    root.add_child(pirate)
    var pirate_portrait := TextureRect.new()
    pirate_portrait.texture = load("res://assets/pirate_portrait.png")
    pirate_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    pirate_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    pirate_portrait.position = Vector2(vp.x * 0.60 + 86, 245)
    pirate_portrait.size = Vector2(128, 128)
    root.add_child(pirate_portrait)
    var foot := Label.new()
    foot.text = "Marinheiro nasce azul  •  Pirata nasce vermelho"
    foot.position = Vector2(0, vp.y - 70)
    foot.size = Vector2(vp.x, 35)
    foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    foot.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
    root.add_child(foot)

func _start_game(chosen_faction: String) -> void:
    faction = chosen_faction
    game_started = true
    player.visible = true
    player.position = (marine_spawn if faction == "marine" else pirate_spawn) + Vector3(0, GROUND_Y, 0)
    player_mesh.material_override = _mat(Color("#f2c52f"))
    menu_layer.queue_free()
    _toast("Marinheiro! Defenda a justiça." if faction == "marine" else "Pirata! A aventura começa!")

func _setup_fruit_menu(layer: CanvasLayer, vp: Vector2) -> void:
    fruit_menu = Panel.new()
    fruit_menu.position = Vector2(vp.x * 0.5 - 210, vp.y * 0.5 - 205)
    fruit_menu.size = Vector2(420, 410)
    fruit_menu.add_theme_stylebox_override("panel", _ui_box(Color(0.03, 0.07, 0.12, 0.97), Color("#ffd166"), 22))
    fruit_menu.visible = false
    layer.add_child(fruit_menu)
    var title := Label.new()
    title.text = "VENDEDOR DE FRUTAS\nJunte dinheiro e compre poderes"
    title.position = Vector2(20, 18)
    title.size = Vector2(380, 62)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 21)
    title.add_theme_color_override("font_color", Color("#ffe36d"))
    fruit_menu.add_child(title)
    var y := 95.0
    for fruit_id in fruit_catalog.keys():
        var fruit = fruit_catalog[fruit_id]
        var b := Button.new()
        b.text = str(fruit["name"]) + "  —  ฿" + str(fruit["cost"]) + "  |  " + str(fruit["skills"].size()) + " skills"
        b.position = Vector2(28, y)
        b.size = Vector2(364, 52)
        _style_button(b, fruit["color"].darkened(0.38), fruit["color"])
        b.pressed.connect(func(): _buy_fruit(str(fruit_id)))
        fruit_menu.add_child(b)
        y += 63.0
    var close := Button.new()
    close.text = "FECHAR"
    close.position = Vector2(145, 350)
    close.size = Vector2(130, 42)
    _style_button(close, Color("#4f5260"), Color("#767b8c"))
    close.pressed.connect(func(): fruit_menu.visible = false)
    fruit_menu.add_child(close)

func _toggle_fruit_menu() -> void:
    if fruit_menu:
        fruit_menu.visible = not fruit_menu.visible

func _buy_fruit(fruit_id: String) -> void:
    var fruit = fruit_catalog[fruit_id]
    if coins < int(fruit["cost"]):
        _toast("Dinheiro insuficiente! Derrote NPCs para ganhar ฿.")
        return
    coins -= int(fruit["cost"])
    if fruit_menu: fruit_menu.visible = false
    pending_fruit = fruit_id
    if fruit_choice_panel: fruit_choice_panel.visible = true

func _setup_fruit_choice(layer: CanvasLayer, vp: Vector2) -> void:
    fruit_choice_panel = Panel.new()
    fruit_choice_panel.position = Vector2(vp.x * 0.5 - 220, vp.y * 0.5 - 130)
    fruit_choice_panel.size = Vector2(440, 260)
    fruit_choice_panel.add_theme_stylebox_override("panel", _ui_box(Color(0.03, 0.07, 0.12, 0.98), Color("#ffe36d"), 22))
    fruit_choice_panel.visible = false
    layer.add_child(fruit_choice_panel)
    var title := Label.new()
    title.name = "ChoiceTitle"
    title.text = "FRUTA COMPRADA"
    title.position = Vector2(20, 25)
    title.size = Vector2(400, 60)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 24)
    fruit_choice_panel.add_child(title)
    var store := Button.new()
    store.text = "GUARDAR NO INVENTÁRIO"
    store.position = Vector2(25, 125)
    store.size = Vector2(185, 64)
    _style_button(store, Color("#3d536d"), Color("#5e86aa"))
    store.pressed.connect(_store_pending_fruit)
    fruit_choice_panel.add_child(store)
    var eat := Button.new()
    eat.text = "COMER E USAR POWERS"
    eat.position = Vector2(230, 125)
    eat.size = Vector2(185, 64)
    _style_button(eat, Color("#a24a2d"), Color("#df7543"))
    eat.pressed.connect(_eat_pending_fruit)
    fruit_choice_panel.add_child(eat)

func _store_pending_fruit() -> void:
    if pending_fruit == "": return
    inventory.append(pending_fruit)
    _toast("Fruta guardada no inventário.")
    pending_fruit = ""
    fruit_choice_panel.visible = false

func _eat_pending_fruit() -> void:
    if pending_fruit == "": return
    current_fruit = pending_fruit
    var eaten: Dictionary = fruit_catalog[current_fruit]
    pending_fruit = ""
    fruit_choice_panel.visible = false
    _show_fruit_skills()
    _toast("Comeu " + str(eaten["name"]) + ": " + ", ".join(eaten["skills"]))

func _setup_skills_panel(layer: CanvasLayer, vp: Vector2) -> void:
    skills_panel = Panel.new()
    skills_panel.position = Vector2(vp.x * 0.5 - 270, vp.y - 125)
    skills_panel.size = Vector2(540, 105)
    skills_panel.add_theme_stylebox_override("panel", _ui_box(Color(0.02, 0.04, 0.08, 0.9), Color("#75dfff"), 18))
    skills_panel.visible = false
    layer.add_child(skills_panel)

func _show_fruit_skills() -> void:
    if skills_panel == null: return
    for b in skill_buttons:
        b.queue_free()
    skill_buttons.clear()
    var skills: Array = fruit_catalog[current_fruit]["skills"]
    for i in skills.size():
        var b := Button.new()
        b.text = str(i + 1) + ". " + str(skills[i])
        b.position = Vector2(8 + (i % 3) * 177, 8 + (i / 3) * 48)
        b.size = Vector2(168, 40)
        _style_button(b, fruit_catalog[current_fruit]["color"].darkened(0.42), fruit_catalog[current_fruit]["color"])
        b.pressed.connect(func(): _use_fruit_skill(i))
        skills_panel.add_child(b)
        skill_buttons.append(b)
    skills_panel.visible = true

func _use_fruit_skill(index: int) -> void:
    if not game_started or current_fruit == "gomu": return
    if not _is_land_position(player.position) and not (current_fruit == "gelo" and index == 2):
        _toast("A maldição do mar enfraquece a fruta!")
        return
    var skill_name := str(fruit_catalog[current_fruit]["skills"][index])
    _play_power_callout(skill_name)
    if current_fruit == "gelo" and index == 2:
        ice_slide_time = 120.0
        _toast("Patinação: rastro de gelo e velocidade aumentada!")
        return
    var forward := -player.global_transform.basis.z
    _create_fruit_skill_effect(index, forward)
    if current_fruit == "fogo" and index == 2:
        var dash_target := player.position + forward * 8.0
        if _is_land_position(dash_target):
            player.position = dash_target
            _create_fruit_skill_effect(0, forward)
        _toast("Impulso Solar: dash com rastro de fogo!")
    if current_fruit == "fogo" and index == 4:
        var shield := _mesh_cylinder(1.8, 0.16, Color("#ff9d21"), player.global_position + Vector3(0, 1.0, 0))
        shield.material_override = _mat(Color("#ff9d21"), 0.2, Color("#ff4b16"))
        var shield_tween := create_tween()
        shield_tween.tween_property(shield, "scale", Vector3(1.2, 5.0, 1.2), 0.3)
        shield_tween.tween_interval(3.0)
        shield_tween.tween_callback(shield.queue_free)
    if current_fruit == "fogo" and index == 5:
        var meteor := _mesh_sphere(1.4, Color("#ff4a1f"), player.global_position + forward * 7.0 + Vector3(0, 14, 0))
        meteor.material_override = _mat(Color("#ff4a1f"), 0.25, Color("#ff9d21"))
        var meteor_tween := create_tween()
        meteor_tween.tween_property(meteor, "position", player.global_position + forward * 7.0, 0.6)
        meteor_tween.tween_callback(meteor.queue_free)
    if current_fruit == "gelo" and index == 1:
        var freeze_field := _mesh_cylinder(22.0, 0.12, Color("#a7f3ff"), player.global_position + Vector3(0, -1.0, 0))
        freeze_field.material_override = _mat(Color("#a7f3ff"), 0.25, Color("#62eaff"))
        var field_tween := create_tween()
        field_tween.tween_property(freeze_field, "scale", Vector3(1.35, 1.0, 1.35), 0.35)
        field_tween.tween_interval(8.5)
        field_tween.tween_callback(freeze_field.queue_free)
        for e in enemies:
            if e["alive"] and e["node"].global_position.distance_to(player.global_position) < 45.0:
                e["frozen"] = 9.0
    if current_fruit == "gelo" and index == 3:
        var crystal_wall := _mesh_box(Vector3(8.0, 5.0, 0.5), Color("#8deaff"), player.global_position + forward * 4.0 + Vector3(0, 2.0, 0))
        crystal_wall.material_override = _mat(Color("#8deaff"), 0.2, Color("#62eaff"))
        get_tree().create_timer(8.0).timeout.connect(crystal_wall.queue_free)
    if current_fruit == "gelo" and index == 4:
        for hail_i in range(8):
            var hail := _mesh_cylinder(0.28, 1.2, Color("#d9fbff"), player.global_position + Vector3(randf_range(-5, 5), 8.0, randf_range(-5, 5)))
            hail.material_override = _mat(Color("#d9fbff"), 0.15, Color("#75dfff"))
            var hail_tween := create_tween()
            hail_tween.tween_property(hail, "position", hail.position + Vector3(0, -7, 0), 0.55)
            hail_tween.tween_callback(hail.queue_free)
    var damage := 60.0 * float(fruit_catalog[current_fruit]["mult"])
    for e in enemies:
        if e["alive"] and e["node"].global_position.distance_to(player.global_position) < 11.0:
            e["hp"] = int(e["hp"]) - int(damage)
    _toast(str(fruit_catalog[current_fruit]["skills"][index]) + ": " + _skill_description(current_fruit, index))

func _skill_description(fruit_id: String, index: int) -> String:
    if fruit_id == "fogo":
        return ["esfera que explode no impacto", "chamas em cone à frente", "dash rápido com rastro de fogo", "coluna de fogo sob o inimigo", "chamas ao redor do corpo", "rocha flamejante cai do céu"][index]
    if fruit_id == "gelo":
        return ["estaca rápida que perfura e aplica lentidão", "congela os inimigos ao redor por 9 segundos", "rastro de gelo e grande aumento de velocidade", "parede de cristal que bloqueia ataques", "pedras de gelo caem em área pequena", "lâmina de gelo para combate próximo"][index]
    return "poder elemental atingindo os inimigos próximos"

func _create_fruit_skill_effect(index: int, forward: Vector3) -> void:
    var fruit: Dictionary = fruit_catalog[current_fruit]
    var color: Color = fruit["color"]
    var origin := player.global_position + Vector3(0, 1.2, 0) + forward * 1.5
    var effect: MeshInstance3D
    if current_fruit == "gelo":
        effect = _mesh_cylinder(0.45 + index * 0.12, 2.5 + index * 0.25, color, origin)
        effect.rotation_degrees = Vector3(0, 0, 90)
    elif current_fruit == "fogo":
        effect = _mesh_sphere(0.8 + index * 0.1, color, origin)
    else:
        effect = _mesh_box(Vector3(1.0 + index * 0.12, 1.0 + index * 0.12, 1.0 + index * 0.12), color, origin)
    effect.material_override = _mat(color, 0.3, color)
    effect.scale = Vector3(0.25, 0.25, 0.25)
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(effect, "scale", Vector3(2.4, 2.4, 2.4), 0.35)
    tween.tween_property(effect, "position", origin + forward * (4.0 + index), 0.35)
    tween.chain().tween_callback(effect.queue_free)

func _setup_inventory_panel(layer: CanvasLayer, vp: Vector2) -> void:
    inventory_panel = Panel.new()
    inventory_panel.position = Vector2(vp.x * 0.5 - 210, vp.y * 0.5 - 180)
    inventory_panel.size = Vector2(420, 360)
    inventory_panel.add_theme_stylebox_override("panel", _ui_box(Color(0.03, 0.05, 0.10, 0.98), Color("#75dfff"), 20))
    inventory_panel.visible = false
    layer.add_child(inventory_panel)

func _toggle_inventory() -> void:
    if inventory_panel == null: return
    inventory_panel.visible = not inventory_panel.visible
    if inventory_panel.visible:
        for child in inventory_panel.get_children(): child.queue_free()
        var title := Label.new()
        title.text = "INVENTÁRIO DE FRUTAS"
        title.position = Vector2(20, 18)
        title.size = Vector2(380, 42)
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        title.add_theme_font_size_override("font_size", 21)
        inventory_panel.add_child(title)
        if inventory.is_empty():
            var empty := Label.new()
            empty.text = "Nenhuma fruta guardada."
            empty.position = Vector2(20, 90)
            inventory_panel.add_child(empty)
        else:
            for i in inventory.size():
                var fruit_id := inventory[i]
                var fruit = fruit_catalog[fruit_id]
                var b := Button.new()
                b.text = str(fruit["name"]) + " — COMER"
                b.position = Vector2(25, 75 + i * 56)
                b.size = Vector2(370, 44)
                _style_button(b, fruit["color"].darkened(0.45), fruit["color"])
                b.pressed.connect(func(): _eat_inventory_fruit(fruit_id))
                inventory_panel.add_child(b)

func _eat_inventory_fruit(fruit_id: String) -> void:
    if fruit_id in inventory: inventory.erase(fruit_id)
    current_fruit = fruit_id
    inventory_panel.visible = false
    _show_fruit_skills()
    _toast("Fruta comida! Seis poderes liberados.")

func _setup_weapon_menu(layer: CanvasLayer, vp: Vector2) -> void:
    weapon_menu = Panel.new()
    weapon_menu.position = Vector2(vp.x * 0.5 - 235, vp.y * 0.5 - 230)
    weapon_menu.size = Vector2(470, 455)
    weapon_menu.add_theme_stylebox_override("panel", _ui_box(Color(0.04, 0.045, 0.07, 0.98), Color("#e3b341"), 22))
    weapon_menu.visible = false
    layer.add_child(weapon_menu)
    var title := Label.new()
    title.text = "LOJA DE ARMAS\nEscolha sua arma e suas skills"
    title.position = Vector2(20, 16)
    title.size = Vector2(430, 62)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 21)
    title.add_theme_color_override("font_color", Color("#ffe36d"))
    weapon_menu.add_child(title)
    var y := 92.0
    for weapon_id in weapon_catalog.keys():
        var weapon = weapon_catalog[weapon_id]
        var b := Button.new()
        b.text = str(weapon["name"]) + "  —  ฿" + str(weapon["cost"]) + "  |  " + str(weapon["skills"]) + " skills"
        b.position = Vector2(22, y)
        b.size = Vector2(426, 58)
        _style_button(b, weapon["color"].darkened(0.45), weapon["color"])
        b.pressed.connect(func(): _buy_weapon(str(weapon_id)))
        weapon_menu.add_child(b)
        y += 67.0
    var close := Button.new()
    close.text = "FECHAR"
    close.position = Vector2(165, 382)
    close.size = Vector2(140, 44)
    _style_button(close, Color("#4f5260"), Color("#767b8c"))
    close.pressed.connect(func(): weapon_menu.visible = false)
    weapon_menu.add_child(close)

func _toggle_weapon_menu() -> void:
    if weapon_menu:
        weapon_menu.visible = not weapon_menu.visible

func _buy_weapon(weapon_id: String) -> void:
    var weapon = weapon_catalog[weapon_id]
    if coins < int(weapon["cost"]):
        _toast("Dinheiro insuficiente para essa arma.")
        return
    coins -= int(weapon["cost"])
    current_weapon = weapon_id
    if weapon_menu: weapon_menu.visible = false
    _toast("Equipou " + str(weapon["name"]) + " com " + str(weapon["skills"]) + " skills!")

func _save_game() -> void:
    if not game_started or player == null: return
    var data := {"faction": faction, "level": level, "kills": kills, "coins": coins, "hp": hp, "max_hp": max_hp, "x": player.position.x, "y": player.position.y, "z": player.position.z, "on_boat": on_boat, "boat_owned": boat_owned, "weapon": current_weapon, "fruit": current_fruit, "inventory": inventory, "version": 5}
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()
        _toast("Jogo salvo!")

func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        _toast("Nenhum save encontrado.")
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    var data = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(data) != TYPE_DICTIONARY: return
    faction = str(data.get("faction", "pirate"))
    level = int(data.get("level", 6))
    kills = int(data.get("kills", 0))
    coins = int(data.get("coins", 15000))
    hp = int(data.get("hp", 220))
    max_hp = int(data.get("max_hp", 220))
    boat_owned = str(data.get("boat_owned", "none"))
    if boat_owned != "none" and boat_catalog.has(boat_owned):
        boat.scale = Vector3.ONE * float(boat_catalog[boat_owned]["scale"])
    current_weapon = str(data.get("weapon", "punho"))
    current_fruit = str(data.get("fruit", "gomu"))
    inventory = data.get("inventory", [])
    player.position = Vector3(float(data.get("x", pirate_spawn.x)), float(data.get("y", GROUND_Y)), float(data.get("z", pirate_spawn.z)))
    game_started = true
    player.visible = true
    player_mesh.material_override = _mat(Color("#f2c52f"))
    if is_instance_valid(menu_layer): menu_layer.queue_free()
    _toast("Save carregado!")

func _update_ui() -> void:
    if hp_bar == null: return
    hp_bar.max_value = max_hp
    hp_bar.value = hp
    level_label.text = ("MARINHA" if faction == "marine" else "PIRATA") + "  •  LV. %d" % level
    status_label.text = "HP %d/%d    ฿ %d    KOs %d" % [hp, max_hp, coins, kills]
    if weapon_button:
        var weapon_name := "Punho"
        var skill_count := 0
        if weapon_catalog.has(current_weapon):
            weapon_name = str(weapon_catalog[current_weapon]["name"])
            skill_count = int(weapon_catalog[current_weapon]["skills"])
        weapon_button.text = "ARMAS\n" + weapon_name + " · " + str(skill_count) + " skills"
    if boat_button:
        boat_button.text = "DESEMBARCAR" if on_boat else ("EMBARCAR" if boat_owned != "none" else "COMPRAR BARCO")

func _toast(text: String) -> void:
    if toast == null: return
    toast.text = text
    toast.modulate = Color.WHITE
    var tween := create_tween()
    tween.tween_interval(1.4)
    tween.tween_property(toast, "modulate", Color(1, 1, 1, 0), 0.8)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
        _attack()
        return
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SHIFT:
        _dash()
        return
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_RIGHT:
            camera_dragging = event.pressed
            camera_last_pos = event.position
        elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            _attack()
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_start = event.position
            camera_drag_start = event.position
            camera_last_pos = event.position
            camera_dragging = event.position.x > 500
        else:
            var delta: Vector2 = event.position - touch_start
            camera_dragging = false
            if delta.length() < 20 and event.position.x > 500:
                _attack()
    elif event is InputEventScreenDrag:
        if camera_dragging:
            var camera_delta: Vector2 = event.position - camera_last_pos
            camera_yaw -= camera_delta.x * 0.012
            camera_pitch = clampf(camera_pitch - camera_delta.y * 0.006, -1.15, -0.35)
            camera_last_pos = event.position
