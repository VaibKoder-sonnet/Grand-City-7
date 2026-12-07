extends CharacterBody3D
class_name CityPlayer

@export var walk_speed := 5.2
@export var run_speed := 8.2
@export var acceleration := 18.0
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.004
var joystick_input := Vector2.ZERO
var run_held := false
var controls_enabled := true
var camera_yaw := 0.0
var camera_pitch := -0.22
var camera: Camera3D
var spring: SpringArm3D
var body_mesh: MeshInstance3D
var hud: CanvasLayer

func _ready() -> void:
    _build_player()
    add_to_group("player")

func _build_player() -> void:
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

    body_mesh = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    body_mesh.mesh = mesh
    body_mesh.position.y = 0.9
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.28, 0.58)
    body_mesh.material_override = mat
    add_child(body_mesh)

    spring = SpringArm3D.new()
    spring.spring_length = 5.5
    spring.position = Vector3(0, 1.55, 0)
    spring.rotation.x = camera_pitch
    spring.collision_mask = 1
    add_child(spring)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72.0
    spring.add_child(camera)

func _physics_process(delta: float) -> void:
    if not controls_enabled:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
        if not is_on_floor():
            velocity.y -= 9.8 * delta
        move_and_slide()
        return

    var input_vec := joystick_input
    input_vec.x += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    input_vec.y += Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    if input_vec.length() > 1.0:
        input_vec = input_vec.normalized()

    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var direction := (right * input_vec.x + forward * -input_vec.y).normalized()
    var target_speed := run_speed if run_held or Input.is_action_pressed("run") else walk_speed
    var target_velocity := direction * target_speed
    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= 9.8 * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    if direction.length() > 0.1:
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 10.0, 1.0))
    move_and_slide()

func set_joystick(value: Vector2) -> void:
    joystick_input = value

func set_run(value: bool) -> void:
    run_held = value

func jump() -> void:
    if is_on_floor():
        velocity.y = jump_velocity

func rotate_camera(delta: Vector2) -> void:
    camera_yaw -= delta.x * mouse_sensitivity
    camera_pitch = clampf(camera_pitch - delta.y * mouse_sensitivity, -0.85, 0.25)
    rotation.y = camera_yaw
    spring.rotation.x = camera_pitch

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        rotate_camera(event.relative)
    elif event is InputEventScreenDrag:
        # Camera swipes are handled by HUD outside the joystick area.
        if event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            rotate_camera(event.relative)
