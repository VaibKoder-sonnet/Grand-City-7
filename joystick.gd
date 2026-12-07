extends Control
class_name VirtualJoystick

signal changed(value: Vector2)

@export var base_radius := 76.0
@export var knob_radius := 30.0
var value := Vector2.ZERO
var _finger := -1
var _center := Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(base_radius * 2.4, base_radius * 2.4)
    mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _finger == -1:
            _finger = event.index
            _update_value(event.position)
        elif not event.pressed and event.index == _finger:
            _finger = -1
            value = Vector2.ZERO
            changed.emit(value)
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == _finger:
        _update_value(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _finger = 0
            _update_value(event.position)
        else:
            _finger = -1
            value = Vector2.ZERO
            changed.emit(value)
            queue_redraw()
    elif event is InputEventMouseMotion and _finger == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _update_value(event.position)

func _update_value(global_pos: Vector2) -> void:
    var local := global_pos - global_position
    var center := size * 0.5
    var delta := local - center
    value = delta.limit_length(base_radius) / base_radius
    changed.emit(value)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, base_radius, Color(0.05, 0.08, 0.12, 0.42))
    draw_arc(center, base_radius, 0.0, TAU, 48, Color(0.8, 0.9, 1.0, 0.55), 3.0)
    draw_circle(center + value * base_radius, knob_radius, Color(0.72, 0.84, 0.96, 0.78))
    draw_arc(center + value * base_radius, knob_radius, 0.0, TAU, 32, Color.WHITE, 2.0)
