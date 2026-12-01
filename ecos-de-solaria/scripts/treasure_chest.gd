extends Area3D
class_name TreasureChest

var opened := false
var chest_visual: Node3D
var owner_world: Node

func setup(world: Node) -> void:
	owner_world = world
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 1.2, 1.2)
	shape.shape = box
	shape.position.y = 0.6
	add_child(shape)
	_build_visual()

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.55
	return m

func _build_visual() -> void:
	chest_visual = Node3D.new()
	add_child(chest_visual)
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(1.35, 0.7, 1.0)
	base.mesh = base_mesh
	base.material_override = _mat(Color("#704329"))
	base.position.y = 0.45
	chest_visual.add_child(base)
	var lid := MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(1.4, 0.22, 1.05)
	lid.mesh = lid_mesh
	lid.material_override = _mat(Color("#c99b3e"), 0.45)
	lid.position = Vector3(0, 0.92, 0)
	chest_visual.add_child(lid)
	var lock := MeshInstance3D.new()
	var lock_mesh := BoxMesh.new()
	lock_mesh.size = Vector3(0.18, 0.26, 0.12)
	lock.mesh = lock_mesh
	lock.material_override = _mat(Color("#ffe49a"), 0.8)
	lock.position = Vector3(0, 0.62, -0.54)
	chest_visual.add_child(lock)

func take_damage(_amount: int) -> void:
	if opened: return
	opened = true
	if owner_world != null and owner_world.has_method("collect_treasure"):
		owner_world.collect_treasure(global_position)
	var tween := create_tween()
	tween.tween_property(chest_visual, "rotation", Vector3(-1.15, 0, 0), 0.35)
