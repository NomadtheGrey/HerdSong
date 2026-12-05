class_name Player
extends Node3D
## HerdSong — the player (greybox step 3).
##
## A small, vulnerable alien, built from primitives: about 0.8 m tall,
## clearly smaller than the dog-sized Pupback it meets in step 4.
## Movement and the kneel: pressing interact lowers the body and slows
## the approach — the first bond beat. The kneel is a state the
## creatures read; the player itself owns only the pose and the pace.
## No collision yet. The flat ground is the floor; the player samples
## the Savanna's ground height every physics frame so it stands on the
## rolling ground instead of floating or sinking.
##
## Numbers are DRAFT until Adam's pin pass (tenet 12).

const WALK_SPEED := 4.0 # DRAFT: first cut, modest walking pace.
const KNEEL_SPEED := 1.5 # DRAFT: slow approach while kneeling.
const KNEEL_BODY_SCALE := 0.7 # DRAFT: how much the body squashes when kneeling.
const TURN_RATE := 10.0 # DRAFT: how fast the body swings to face travel.

const SKIN_COLOR := Color(0.68, 0.62, 0.78) # Placeholder pale lilac skin.
const DARK_COLOR := Color(0.08, 0.08, 0.12) # Placeholder dark eyes.

var _savanna: Savanna
var _rig: CameraRig
var _body: Node3D
var _kneeling := false


func _ready() -> void:
	name = "Player"
	_build_body()


## Main hands over the Savanna after creating the player. The player
## only reads ground height from it — never the sky, the fog, or the sun.
func attach_savanna(savanna: Savanna) -> void:
	_savanna = savanna


## Main hands over the rig after creating both. The rig owns the
## camera yaw; movement is relative to it.
func attach_rig(rig: CameraRig) -> void:
	_rig = rig


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_toggle_kneel()


## The kneel is a toggle: one keypress down, the next back up. The
## body squashes toward the feet — the crouch read — and the pace
## drops to a slow approach.
func _toggle_kneel() -> void:
	_kneeling = not _kneeling
	_apply_kneel_pose()


func _apply_kneel_pose() -> void:
	if _kneeling:
		_body.scale.y = KNEEL_BODY_SCALE
		return
	_body.scale.y = 1.0


## Creatures read this: the kneel is the first bond beat, and the
## Pupback's tolerance depends on it.
func is_kneeling() -> bool:
	return _kneeling


func _physics_process(delta: float) -> void:
	if _savanna == null:
		return
	if _rig == null:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := _rig.ground_direction(input)
	var speed := WALK_SPEED
	if _kneeling:
		speed = KNEEL_SPEED
	if direction.length() > 0.01:
		position += direction * speed * delta
		_face_travel(direction, delta)
	position.y = _savanna.get_ground_height(position.x, position.z)


func _face_travel(direction: Vector3, delta: float) -> void:
	# The body turns toward travel; standing still it keeps its
	# last facing. Forward is -Z, so the yaw is the negated atan2.
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_RATE * delta)


func _build_body() -> void:
	# Primitives only, feet at y = 0, head top at about 0.82 m.
	# Small on purpose: the player is the vulnerable one here.
	var body := Node3D.new()
	body.name = "Body"
	add_child(body)
	_body = body
	var skin := StandardMaterial3D.new()
	skin.albedo_color = SKIN_COLOR
	skin.roughness = 1.0
	var dark := StandardMaterial3D.new()
	dark.albedo_color = DARK_COLOR
	dark.roughness = 1.0
	_add_capsule(body, skin, 0.05, 0.22, Vector3(-0.09, 0.11, 0.0))
	_add_capsule(body, skin, 0.05, 0.22, Vector3(0.09, 0.11, 0.0))
	_add_capsule(body, skin, 0.13, 0.36, Vector3(0.0, 0.40, 0.0))
	_add_sphere(body, skin, 0.14, Vector3(0.0, 0.68, 0.0))
	_add_sphere(body, dark, 0.035, Vector3(-0.05, 0.70, -0.12))
	_add_sphere(body, dark, 0.035, Vector3(0.05, 0.70, -0.12))
	_add_capsule(body, skin, 0.04, 0.24, Vector3(-0.19, 0.42, 0.0))
	_add_capsule(body, skin, 0.04, 0.24, Vector3(0.19, 0.42, 0.0))


func _add_capsule(parent: Node3D, material: Material, radius: float, height: float, offset: Vector3) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = offset
	parent.add_child(part)


func _add_sphere(parent: Node3D, material: Material, radius: float, offset: Vector3) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = offset
	parent.add_child(part)
