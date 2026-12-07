extends CanvasLayer
class_name MobileHUD

var player: CityPlayer
var car: CityCar
var joystick: VirtualJoystick
var status_label: Label
var mission_label: Label
var drive_throttle := false
var drive_brake := false
var steer_value := 0.0
var _last_swipe := Vector2.ZERO
var _swiping := false

func _ready() -> void:
    _build_ui()

func _build_ui() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)

    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    status_label.add_theme_font_size_override("font_size", 22)
    status_label.text = "NOVA CITY  •  $500"
    root.add_child(status_label)

    mission_label = Label.new()
    mission_label.position = Vector2(24, 52)
    mission_label.add_theme_font_size_override("font_size", 18)
    mission_label.text = "Задание: доберись до синей точки"
    root.add_child(mission_label)

    joystick = VirtualJoystick.new()
    joystick.anchor_left = 0.02
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 8
    joystick.offset_top = -190
    joystick.offset_right = 190
    joystick.offset_bottom = -8
    joystick.changed.connect(_on_joystick_changed)
    root.add_child(joystick)

    _add_button(root, "БЕГ", Vector2(-190, -160), Vector2(88, 54), _run_down, _run_up)
    _add_button(root, "ПРЫЖОК", Vector2(-190, -96), Vector2(88, 54), _jump, Callable())
    _add_button(root, "ДЕЙСТВИЕ", Vector2(-190, -32), Vector2(112, 54), Callable(), Callable())

    _add_button(root, "ГАЗ", Vector2(-100, -188), Vector2(88, 64), _gas_down, _gas_up)
    _add_button(root, "ТОРМОЗ", Vector2(-100, -112), Vector2(88, 64), _brake_down, _brake_up)

    var hint := Label.new()
    hint.anchor_left = 1.0
    hint.anchor_right = 1.0
    hint.offset_left = -270
    hint.offset_right = -20
    hint.offset_top = 18
    hint.offset_bottom = 48
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hint.text = "Свайп справа — камера"
    hint.add_theme_font_size_override("font_size", 15)
    root.add_child(hint)

func _add_button(parent: Control, caption: String, bottom_right_offset: Vector2, button_size: Vector2, down: Callable, up: Callable) -> void:
    var b := Button.new()
    b.text = caption
    b.size = button_size
    b.anchor_left = 1.0
    b.anchor_right = 1.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = bottom_right_offset.x
    b.offset_right = bottom_right_offset.x + button_size.x
    b.offset_top = bottom_right_offset.y
    b.offset_bottom = bottom_right_offset.y + button_size.y
    b.add_theme_font_size_override("font_size", 16)
    b.modulate = Color(0.82, 0.9, 1.0, 0.9)
    parent.add_child(b)
    if down.is_valid():
        b.button_down.connect(down)
    if up.is_valid():
        b.button_up.connect(up)
    if caption == "ДЕЙСТВИЕ":
        b.pressed.connect(_interact)

func _on_joystick_changed(value: Vector2) -> void:
    if player != null and player.controls_enabled:
        player.set_joystick(value)
    else:
        steer_value = value.x

func _run_down() -> void:
    if player != null:
        player.set_run(true)

func _run_up() -> void:
    if player != null:
        player.set_run(false)

func _jump() -> void:
    if player != null and player.controls_enabled:
        player.jump()

func _interact() -> void:
    if car != null and car.occupied:
        car.exit_vehicle()
        car = null
        return
    if player == null:
        return
    var nearest: CityCar
    var best := 4.0
    for vehicle in get_tree().get_nodes_in_group("vehicles"):
        var d: float = player.global_position.distance_to(vehicle.global_position)
        if d < best:
            best = d
            nearest = vehicle
    if nearest != null:
        car = nearest
        nearest.enter(player)

func _gas_down() -> void:
    drive_throttle = true
func _gas_up() -> void:
    drive_throttle = false
func _brake_down() -> void:
    drive_brake = true
func _brake_up() -> void:
    drive_brake = false
func _steer_left() -> void:
    steer_value = -1.0
func _steer_right() -> void:
    steer_value = 1.0
func _steer_release() -> void:
    steer_value = 0.0

func get_drive_input() -> Vector3:
    return Vector3(1.0 if drive_throttle else 0.0, 1.0 if drive_brake else 0.0, steer_value)

func set_mission(text_value: String) -> void:
    mission_label.text = text_value

func set_money(amount: int) -> void:
    status_label.text = "NOVA CITY  •  $%d" % amount

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            _swiping = true
            _last_swipe = event.position
        elif not event.pressed:
            _swiping = false
    elif event is InputEventScreenDrag and _swiping and player != null and player.controls_enabled:
        player.rotate_camera(event.relative)
