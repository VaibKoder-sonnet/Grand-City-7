extends CharacterBody3D
class_name CityCar

@export var acceleration := 13.0
@export var max_speed := 24.0
@export var reverse_speed := 9.0
@export var steering_speed := 1.7
var speed := 0.0
var occupied := false
var driver: CityPlayer
var camera: Camera3D
var wheels: Array[Node3D] = []

func _ready() -> void:
    _build_car()
    add_to_group("vehicles")

func _build_car() -> void:
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.9, 0.8, 4.0)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.75
    add_child(collision)

    var chassis := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.9, 0.65, 4.0)
    chassis.mesh = box
    chassis.position.y = 0.78
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color(0.72, 0.12, 0.08)
    paint.metallic = 0.35
    paint.roughness = 0.3
    chassis.material_override = paint
    add_child(chassis)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.55, 0.65, 1.8)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.38, -0.15)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.08, 0.18, 0.24, 0.8)
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    cabin.material_override = glass
    add_child(cabin)

    for x in [-0.98, 0.98]:
        for z in [-1.35, 1.35]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.38
            wheel_mesh.bottom_radius = 0.38
            wheel_mesh.height = 0.22
            wheel.mesh = wheel_mesh
            wheel.rotation.z = PI / 2.0
            wheel.position = Vector3(x, 0.42, z)
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.025, 0.025, 0.03)
            wheel.material_override = rubber
            add_child(wheel)
            wheels.append(wheel)

    camera = Camera3D.new()
    camera.position = Vector3(0, 3.2, 7.5)
    camera.rotation_degrees = Vector3(-12, 0, 0)
    camera.fov = 75
    add_child(camera)

func _physics_process(delta: float) -> void:
    if not occupied:
        return
    var throttle := Input.get_action_strength("move_forward")
    var brake := Input.get_action_strength("move_back")
    var steer := Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
    if driver != null and driver.hud != null:
        var hud_node = driver.hud
        if hud_node.has_method("get_drive_input"):
            var drive: Vector3 = hud_node.get_drive_input()
            throttle = maxf(throttle, drive.x)
            brake = maxf(brake, drive.y)
            steer += drive.z

    if throttle > 0.05:
        speed = move_toward(speed, max_speed, acceleration * delta)
    elif brake > 0.05:
        if speed > 0.5:
            speed = move_toward(speed, 0.0, acceleration * 2.2 * delta)
        else:
            speed = move_toward(speed, -reverse_speed, acceleration * delta)
    else:
        speed = move_toward(speed, 0.0, acceleration * 0.38 * delta)

    var steering_factor := clampf(absf(speed) / 7.0, 0.0, 1.0)
    rotation.y += steer * steering_speed * steering_factor * delta * signf(speed if absf(speed) > 0.1 else 1.0)
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 9.8 * delta
    move_and_slide()
    for wheel in wheels:
        wheel.rotate_x(-speed * delta / 0.38)

func enter(player: CityPlayer) -> void:
    occupied = true
    driver = player
    player.controls_enabled = false
    player.visible = false
    player.set_physics_process(false)
    camera.current = true

func exit_vehicle() -> void:
    if not occupied or driver == null:
        return
    occupied = false
    var p := driver
    driver = null
    p.global_position = global_position + global_transform.basis.x * 2.2 + Vector3.UP
    p.visible = true
    p.controls_enabled = true
    p.set_physics_process(true)
    p.camera.current = true
    speed = 0.0
