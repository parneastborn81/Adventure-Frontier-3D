
extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var speed := 6.0
var gravity := 18.0
var attack_timer := 0.0
var enemy: Node3D
var health := 100
var level := 1
var xp := 0

func _ready():
    create_world()
    create_player()
    create_enemy()
    create_hud()

func create_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.65, 0.7, 0.8)
    env.environment = environment
    add_child(env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, -30, 0)
    sun.light_energy = 1.2
    add_child(sun)

    var floor = MeshInstance3D.new()
    var mesh = PlaneMesh.new()
    mesh.size = Vector2(100, 100)
    floor.mesh = mesh
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.32, 0.16)
    floor.material_override = mat
    add_child(floor)

func create_player():
    player = CharacterBody3D.new()
    player.name = "Hero"
    add_child(player)

    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    body.mesh = capsule
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.15, 0.35, 0.9)
    body.material_override = mat
    body.position.y = 0.9
    player.add_child(body)

    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    player.add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5, 8)
    camera.rotation_degrees = Vector3(-25, 0, 0)
    player.add_child(camera)
    camera.current = true

func create_enemy():
    enemy = Node3D.new()
    enemy.position = Vector3(4, 0, -5)
    add_child(enemy)

    var mesh = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    mesh.mesh = capsule
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.8, 0.08, 0.08)
    mesh.material_override = mat
    mesh.position.y = 0.9
    enemy.add_child(mesh)

func create_hud():
    var hud = CanvasLayer.new()
    add_child(hud)

    var label = Label.new()
    label.name = "Info"
    label.text = "ADVENTURE FRONTIER 3D\nLevel 1 | Leben: 100\nBewege dich mit dem Joystick"
    label.position = Vector2(20, 20)
    label.add_theme_font_size_override("font_size", 22)
    hud.add_child(label)

    var attack = Button.new()
    attack.text = "ANGRIFF"
    attack.position = Vector2(220, 500)
    attack.size = Vector2(130, 65)
    hud.add_child(attack)
    attack.pressed.connect(attack_enemy)

func attack_enemy():
    if enemy and player.global_position.distance_to(enemy.global_position) < 5:
        enemy.queue_free()
        enemy = null
        xp += 50
        if xp >= 100:
            level += 1
            xp = 0

func _physics_process(delta):
    var direction = Vector3.ZERO

    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        direction.z -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        direction.z += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        direction.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        direction.x += 1

    direction = direction.normalized()
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed

    if not player.is_on_floor():
        player.velocity.y -= gravity * delta

    player.move_and_slide()
