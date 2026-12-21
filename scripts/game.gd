
extends Node3D

# ADVENTURE FRONTIER - OFFLINE LEGENDS
# Godot 4 - erster spielbarer 3D-Prototyp

var player: CharacterBody3D
var camera: Camera3D
var enemy: Node3D

var speed: float = 7.0
var gravity: float = 20.0
var health: int = 100
var enemy_health: int = 100
var level: int = 1
var xp: int = 0
var attack_cooldown: float = 0.0
var enemy_attack_cooldown: float = 0.0
var respawn_timer: float = 0.0

var mobile := {
	"up": false,
	"down": false,
	"left": false,
	"right": false,
	"attack": false
}

var info_label: Label
var message_label: Label


func _ready():
	create_world()
	create_player()
	create_enemy()
	create_hud()


func create_world():
	var environment_node = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.35, 0.55, 0.75)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	environment.ambient_light_energy = 0.8
	environment_node.environment = environment
	add_child(environment_node)

	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.3
	add_child(sun)

	var ground = StaticBody3D.new()
	ground.position.y = -0.3

	var ground_mesh = MeshInstance3D.new()
	var plane = BoxMesh.new()
	plane.size = Vector3(100, 0.5, 100)
	ground_mesh.mesh = plane

	var grass = StandardMaterial3D.new()
	grass.albedo_color = Color(0.16, 0.36, 0.13)
	ground_mesh.material_override = grass
	ground.add_child(ground_mesh)

	var ground_collision = CollisionShape3D.new()
	var ground_shape = BoxShape3D.new()
	ground_shape.size = Vector3(100, 0.5, 100)
	ground_collision.shape = ground_shape
	ground.add_child(ground_collision)
	add_child(ground)

	# Ein paar Bäume zur Dekoration
	for i in range(12):
		var tree = Node3D.new()
		tree.position = Vector3(
			randf_range(-18, 18),
			0,
			randf_range(-18, 18)
		)

		var trunk = MeshInstance3D.new()
		var trunk_mesh = CylinderMesh.new()
		trunk_mesh.top_radius = 0.2
		trunk_mesh.bottom_radius = 0.35
		trunk_mesh.height = 2.0
		trunk.mesh = trunk_mesh
		trunk.position.y = 1.0

		var trunk_material = StandardMaterial3D.new()
		trunk_material.albedo_color = Color(0.3, 0.16, 0.07)
		trunk.material_override = trunk_material
		tree.add_child(trunk)

		var leaves = MeshInstance3D.new()
		var leaf_mesh = SphereMesh.new()
		leaf_mesh.radius = 1.3
		leaf_mesh.height = 2.4
		leaves.mesh = leaf_mesh
		leaves.position.y = 2.7

		var leaf_material = StandardMaterial3D.new()
		leaf_material.albedo_color = Color(0.08, 0.28, 0.08)
		leaves.material_override = leaf_material
		tree.add_child(leaves)

		add_child(tree)


func create_player():
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 5)

	var collision = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.4
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)

	var body = MeshInstance3D.new()
	var body_mesh = CapsuleMesh.new()
	body_mesh.height = 1.8
	body_mesh.radius = 0.4
	body.mesh = body_mesh
	body.position.y = 0.9

	var armor = StandardMaterial3D.new()
	armor.albedo_color = Color(0.12, 0.25, 0.8)
	body.material_override = armor
	player.add_child(body)

	var head = MeshInstance3D.new()
	var head_mesh = SphereMesh.new()
	head_mesh.radius = 0.28
	head_mesh.height = 0.56
	head.mesh = head_mesh
	head.position.y = 2.0

	var skin = StandardMaterial3D.new()
	skin.albedo_color = Color(0.85, 0.65, 0.48)
	head.material_override = skin
	player.add_child(head)

	camera = Camera3D.new()
	camera.position = Vector3(0, 3.2, 6.5)
	camera.rotation_degrees.x = -18
	camera.current = true
	player.add_child(camera)

	add_child(player)


func create_enemy():
	enemy = Node3D.new()
	enemy.name = "ForestMonster"
	enemy.position = Vector3(0, 0, -7)

	var body = MeshInstance3D.new()
	var mesh = CapsuleMesh.new()
	mesh.height = 2.0
	mesh.radius = 0.65
	body.mesh = mesh
	body.position.y = 1.0

	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.65, 0.12, 0.08)
	body.material_override = material
	enemy.add_child(body)

	var eyes = MeshInstance3D.new()
	var eye_mesh = SphereMesh.new()
	eye_mesh.radius = 0.12
	eye_mesh.height = 0.24
	eyes.mesh = eye_mesh
	eyes.position = Vector3(0, 1.5, 0.55)

	var eye_material = StandardMaterial3D.new()
	eye_material.albedo_color = Color(1, 0.8, 0.05)
	eyes.material_override = eye_material
	enemy.add_child(eyes)

	add_child(enemy)


func create_hud():
	var layer = CanvasLayer.new()
	add_child(layer)

	info_label = Label.new()
	info_label.position = Vector2(20, 15)
	info_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(info_label)

	message_label = Label.new()
	message_label.position = Vector2(20, 75)
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.text = "Besiege das Monster!"
	layer.add_child(message_label)

	var size = get_viewport().get_visible_rect().size

	make_hold_button(layer, "▲", Vector2(110, size.y - 190), "up")
	make_hold_button(layer, "▼", Vector2(110, size.y - 85), "down")
	make_hold_button(layer, "◀", Vector2(25, size.y - 135), "left")
	make_hold_button(layer, "▶", Vector2(195, size.y - 135), "right")

	var attack_button = Button.new()
	attack_button.text = "ANGRIFF"
	attack_button.position = Vector2(size.x - 155, size.y - 125)
	attack_button.size = Vector2(130, 85)
	attack_button.add_theme_font_size_override("font_size", 20)
	attack_button.pressed.connect(perform_attack)
	layer.add_child(attack_button)


func make_hold_button(layer: CanvasLayer, caption: String, pos: Vector2, key: String):
	var button = Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(75, 65)
	button.add_theme_font_size_override("font_size", 24)

	button.button_down.connect(func():
		mobile[key] = true
	)
	button.button_up.connect(func():
		mobile[key] = false
	)

	layer.add_child(button)


func _physics_process(delta):
	if player == null:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	enemy_attack_cooldown = maxf(0.0, enemy_attack_cooldown - delta)

	var direction = Vector3.ZERO

	if Input.is_key_pressed(KEY_W) or mobile["up"]:
		direction.z -= 1
	if Input.is_key_pressed(KEY_S) or mobile["down"]:
		direction.z += 1
	if Input.is_key_pressed(KEY_A) or mobile["left"]:
		direction.x -= 1
	if Input.is_key_pressed(KEY_D) or mobile["right"]:
		direction.x += 1

	direction = direction.normalized()

	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed

	if not player.is_on_floor():
		player.velocity.y -= gravity * delta
	else:
		player.velocity.y = 0

	if direction.length() > 0:
		player.rotation.y = atan2(direction.x, direction.z)

	player.move_and_slide()

	if Input.is_key_pressed(KEY_SPACE) and attack_cooldown <= 0:
		perform_attack()

	update_enemy(delta)
	update_hud()


func perform_attack():
	if attack_cooldown > 0 or enemy == null:
		return

	attack_cooldown = 0.7

	var distance = player.global_position.distance_to(enemy.global_position)

	if distance < 3.5 and enemy_health > 0:
		enemy_health -= 25
		message_label.text = "Treffer! Monster-Leben: " + str(enemy_health)

		if enemy_health <= 0:
			xp += 50
			message_label.text = "Monster besiegt! +50 Erfahrung!"

			if xp >= level * 100:
				xp -= level * 100
				level += 1
				health = 100
				message_label.text = "LEVEL AUFGESTIEGEN! Level " + str(level)

			respawn_timer = 3.0
	else:
		message_label.text = "Du bist zu weit entfernt!"


func update_enemy(delta):
	if enemy == null:
		return

	if enemy_health <= 0:
		respawn_timer -= delta

		if respawn_timer <= 0:
			enemy_health = 100
			enemy.position = player.position + Vector3(0, 0, -8)
			message_label.text = "Ein neues Monster erscheint!"
		return

	var distance = enemy.global_position.distance_to(player.global_position)

	if distance > 1.8 and distance < 25:
		var direction = player.global_position - enemy.global_position
		direction.y = 0
		direction = direction.normalized()
		enemy.global_position += direction * 2.0 * delta

	elif distance <= 1.8 and enemy_attack_cooldown <= 0:
		health -= 10
		enemy_attack_cooldown = 1.5
		message_label.text = "Das Monster greift dich an!"

	if health <= 0:
		health = 100
		player.position = Vector3(0, 0.1, 5)
		message_label.text = "Du wurdest besiegt! Du bist wieder am Start."


func update_hud():
	if info_label != null:
		info_label.text = (
			"ADVENTURE FRONTIER\n"
			+ "Level: " + str(level)
			+ "   XP: " + str(xp) + "\n"
			+ "Leben: " + str(health)
			+ "   Monster: " + str(maxi(0, enemy_health))
		)
