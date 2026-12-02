extends Control
class_name SolariaMinimap

var player: Node3D
var world_size := 110.0

func setup(target: Node3D) -> void:
	player = target
	custom_minimum_size = Vector2(190, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2(0, 0), size)
	draw_style_box(_panel(), rect)
	var map_rect := Rect2(Vector2(12, 28), size - Vector2(24, 40))
	draw_rect(map_rect, Color("#243d42"), true)
	draw_rect(Rect2(map_rect.position + Vector2(8, 8), Vector2(map_rect.size.x * 0.48, map_rect.size.y * 0.72)), Color("#426d55"), true)
	draw_rect(Rect2(map_rect.position + Vector2(map_rect.size.x * 0.53, 12), Vector2(map_rect.size.x * 0.38, map_rect.size.y * 0.38)), Color("#4d475f"), true)
	draw_rect(Rect2(map_rect.position + Vector2(map_rect.size.x * 0.55, map_rect.size.y * 0.53), Vector2(map_rect.size.x * 0.36, map_rect.size.y * 0.35)), Color("#332f42"), true)
	draw_string(ThemeDB.fallback_font, Vector2(14, 18), "GPS • SOLÁRIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffe49a"))
	if player:
		var px: float = clampf((player.global_position.x / world_size + 0.5) * map_rect.size.x, 4.0, map_rect.size.x - 4.0)
		var py: float = clampf((player.global_position.z / world_size + 0.5) * map_rect.size.y, 4.0, map_rect.size.y - 4.0)
		var marker := map_rect.position + Vector2(px, py)
		draw_circle(marker, 6.0, Color("#ff6d67"))
		draw_circle(marker, 2.0, Color.WHITE)

func _panel() -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.02, 0.06, 0.08, 0.82)
	panel.border_color = Color("#9ec6b7")
	panel.set_border_width_all(2)
	panel.corner_radius_top_left = 8
	panel.corner_radius_top_right = 8
	panel.corner_radius_bottom_left = 8
	panel.corner_radius_bottom_right = 8
	return panel
