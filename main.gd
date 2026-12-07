extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")

var player: CityPlayer
var hud: MobileHUD
var mission_target := Vector3(0, 0, -58)
var mission_complete := false
var money := 500
var save_path := "user://nova_city_save.cfg"

func _ready() -> void:
    _load_save()
    _create_environment()
    _create_city()
    _create_player_and_car()
    _create_mission_marker()
    _create_hud()

func _process(_delta: float) -> void:
    if not mission_complete and player != null and player.global_position.distance_to(mission_target) < 5.0:
        mission_complete = true
        money += 250
        hud.set_money(money)
        hud.set_mission("Задание выполнено! Награда: $250")
        _save_game()

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.08, 0.2, 0.38)
    sky_mat.sky_horizon_color = Color(0.65, 0.78, 0.88)
    sky_mat.ground_bottom_color = Color(0.08, 0.1, 0.12)
    sky_mat.ground_horizon_color = Color(0.5, 0.55, 0.58)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 1.0
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _create_city() -> void:
    _add_box("Ground", Vector3(0, -0.55, 0), Vector3(230, 1, 230), Color(0.16, 0.28, 0.19), true)
    # Main roads and cross streets.
    for z in [-60.0, 0.0, 60.0]:
        _add_box("Road", Vector3(0, -0.02, z), Vector3(230, 0.12, 13), Color(0.075, 0.085, 0.1), false)
        for x in range(-105, 110, 12):
            _add_box("RoadMark", Vector3(float(x), 0.055, z), Vector3(5, 0.025, 0.22), Color(0.92, 0.84, 0.55), false)
    for x in [-60.0, 0.0, 60.0]:
        _add_box("Road", Vector3(x, -0.015, 0), Vector3(13, 0.12, 230), Color(0.075, 0.085, 0.1), false)
    # Sidewalk blocks.
    for z in [-52.0, -8.0, 8.0, 52.0]:
        _add_box("Sidewalk", Vector3(0, 0.02, z), Vector3(230, 0.18, 3), Color(0.42, 0.43, 0.4), false)
    for x in [-52.0, -8.0, 8.0, 52.0]:
        _add_box("Sidewalk", Vector3(x, 0.02, 0), Vector3(3, 0.18, 230), Color(0.42, 0.43, 0.4), false)

    var rng := RandomNumberGenerator.new()
    rng.seed = 7117
    for ix in range(-4, 5):
        for iz in range(-4, 5):
            if abs(ix) <= 1 or abs(iz) <= 1:
                continue
            var x := float(ix) * 24.0
            var z := float(iz) * 24.0
            var h := rng.randf_range(8.0, 28.0)
            var w := rng.randf_range(10.0, 16.0)
            var d := rng.randf_range(10.0, 16.0)
            var colors := [Color(0.48, 0.51, 0.55), Color(0.66, 0.55, 0.43), Color(0.34, 0.43, 0.5), Color(0.55, 0.58, 0.49)]
            _add_box("Building", Vector3(x, h * 0.5, z), Vector3(w, h, d), colors[rng.randi_range(0, colors.size() - 1)], true)
            # Simple window bands.
            for floor_index in range(1, int(h / 3.2)):
                _add_box("WindowBand", Vector3(x, float(floor_index) * 3.2, z - d * 0.501), Vector3(w * 0.78, 0.85, 0.08), Color(0.13, 0.24, 0.3), false)

    # A waterfront promenade on the east edge.
    _add_box("Water", Vector3(111, -0.15, 0), Vector3(8, 0.15, 230), Color(0.04, 0.28, 0.43), false)

func _add_box(node_name: String, pos: Vector3, dimensions: Vector3, color: Color, solid: bool) -> void:
    var body := StaticBody3D.new() if solid else Node3D.new()
    body.name = node_name
    body.position = pos
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    mesh_instance.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = dimensions
        collision.shape = shape
        body.add_child(collision)
    add_child(body)

func _create_player_and_car() -> void:
    player = PLAYER_SCRIPT.new()
    player.name = "Player"
    player.position = Vector3(-7, 1, 7)
    add_child(player)

    var car = CAR_SCRIPT.new()
    car.name = "NovaCoupe"
    car.position = Vector3(-3, 0.2, 9)
    add_child(car)

func _create_mission_marker() -> void:
    var marker := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 1.1
    cylinder.bottom_radius = 1.1
    cylinder.height = 0.15
    marker.mesh = cylinder
    marker.position = mission_target
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.55, 1.0)
    mat.emission_enabled = true
    mat.emission = Color(0.02, 0.25, 1.0)
    marker.material_override = mat
    add_child(marker)

func _create_hud() -> void:
    hud = MobileHUD.new()
    hud.set_script(HUD_SCRIPT)
    hud.player = player
    player.hud = hud
    add_child(hud)
    hud.set_money(money)
    if mission_complete:
        hud.set_mission("Задание выполнено")
    else:
        hud.set_mission("Задание: доберись до синей точки")

func _load_save() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(save_path) == OK:
        money = int(cfg.get_value("player", "money", 500))
        mission_complete = bool(cfg.get_value("mission", "first_complete", false))

func _save_game() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("player", "money", money)
    cfg.set_value("mission", "first_complete", mission_complete)
    cfg.save(save_path)
