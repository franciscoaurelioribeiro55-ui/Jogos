extends Control
class_name SolariaVirtualJoystick

signal value_changed(value: Vector2)

var active := false
var touch_id := -1
var value := Vector2.ZERO
var radius := 72.0
var knob_radius := 28.0

func _ready() -> void:
	custom_minimum_size = Vector2(180, 180)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, radius + 5.0, Color(0.02, 0.08, 0.1, 0.28))
	draw_circle(center, radius, Color(0.12, 0.25, 0.28, 0.62))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.78, 0.91, 0.84, 0.72), 3.0)
	var knob_center := center + value * radius * 0.62
	draw_circle(knob_center, knob_radius + 3.0, Color(0.01, 0.04, 0.05, 0.35))
	draw_circle(knob_center, knob_radius, Color(0.86, 0.73, 0.39, 0.92))
	draw_arc(knob_center, knob_radius, 0.0, TAU, 32, Color(1.0, 0.93, 0.68, 0.9), 2.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			active = true
			touch_id = event.index
			_update_value(event.position)
			accept_event()
		elif active and event.index == touch_id:
			_reset()
			accept_event()
	elif event is InputEventScreenDrag and active and event.index == touch_id:
			_update_value(event.position)
			accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			active = true
			_update_value(event.position)
		else:
			_reset()
		accept_event()
	elif event is InputEventMouseMotion and active:
		_update_value(event.position)
		accept_event()

func _update_value(local_position: Vector2) -> void:
	var center := size * 0.5
	value = (local_position - center).limit_length(radius) / radius
	value_changed.emit(value)
	queue_redraw()

func _reset() -> void:
	active = false
	touch_id = -1
	value = Vector2.ZERO
	value_changed.emit(value)
	queue_redraw()
