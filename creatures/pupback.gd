class_name Pupback
extends Node3D
## HerdSong — the Pupback (greybox step 4).
##
## The first companion: dog-sized, built from primitives, a tawny
## brown coat so it reads apart from the player's pale lilac at a
## glance. Clearly bigger than the 0.82 m player, still small beside
## the giants to come.
##
## Follow, and the first bond beat: Pupback walks to the player and
## settles about 2 m away; when the player stops, it stands idle and
## wags its tail. When the player kneels nearby, Pupback tolerates
## them — it holds its ground calmly instead of closing the gap, tail
## wagging. That tolerance is the beat; the rest of bonding is later
## work. When a predator threatens, Pupback plants itself between the
## predator and the player — its presence, not the player's speed,
## drives the predator off (step 6). The Pupback samples the Savanna's
## ground height every physics frame, same as the player, so it stands
## on the rolling ground instead of floating or sinking.
##
## Numbers are DRAFT until Adam's pin pass (tenet 12).

const FOLLOW_DISTANCE := 2.0 # DRAFT: metres it keeps from the player.
const FOLLOW_SPEED := 4.5 # DRAFT: slightly faster than the player's 4.0, so it closes gaps.
const TOLERANCE_RANGE := 3.0 # DRAFT: a kneeling player is tolerated within this range.
const STAND_RANGE := 4.0 # DRAFT: it stands its ground while this near the player.
const TURN_RATE := 8.0 # DRAFT: how fast the body swings to face travel.
const WAG_SPEED := 6.0 # DRAFT: tail wags per second while idle.
const WAG_SWING := 0.4 # DRAFT: tail wag amplitude, radians.

const COAT_COLOR := Color(0.62, 0.42, 0.22) # Placeholder tawny brown coat.
const DARK_COLOR := Color(0.35, 0.22, 0.12) # Placeholder dark ears, snout, eyes.

var _savanna: Savanna
var _player: Player
var _predator: Predator
var _tail_pivot: Node3D
var _idle_time := 0.0


func _ready() -> void:
	# The node name is the creature name, read from the one constants
	# file — nowhere in the repo spells it out twice.
	name = GameNames.FIRST_COMPANION
	_build_body()


## Main hands over the Savanna after creating the Pupback. It only
## reads ground height from it — never the sky, the fog, or the sun.
func attach_savanna(savanna: Savanna) -> void:
	_savanna = savanna


## Main hands over the player after creating both. The Pupback only
## reads the player's position — the player never changes for it.
func attach_player(player: Player) -> void:
	_player = player


## Main hands over the predator after creating both. The Pupback only
## asks whether it is threatening — it never touches the predator's
## state machine.
func attach_predator(predator: Predator) -> void:
	_predator = predator


## The predator reads this: it only breaks off while the Pupback is
## standing its ground. Standing ground takes two things — a predator
## that is actually threatening, and the Pupback close enough to the
## player to count as between them. If the player has run off and the
## Pupback is far behind, the predator keeps coming.
func is_standing_ground() -> bool:
	if _predator == null:
		return false
	if _player == null:
		return false
	if not _predator.is_threatening():
		return false
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	return to_player.length() <= STAND_RANGE


func _physics_process(delta: float) -> void:
	if _savanna == null:
		return
	if _player == null:
		return
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	# The predator response (step 6): a threatening predator and a
	# Pupback near the player means planted, not following. It holds
	# the line instead of closing to follow distance.
	if is_standing_ground():
		_stand_ground(delta)
		position.y = _savanna.get_ground_height(position.x, position.z)
		return
	# The first bond beat: a kneeling player nearby is tolerated.
	# Pupback holds its ground instead of closing to follow distance,
	# and the idle tail wag says it is settled, not skittish.
	var tolerated := _player.is_kneeling() and distance <= TOLERANCE_RANGE
	if not tolerated and distance > FOLLOW_DISTANCE:
		var direction := to_player.normalized()
		global_position += direction * FOLLOW_SPEED * delta
		_face_travel(direction, delta)
		_idle_time = 0.0
		_tail_pivot.rotation.y = 0.0
	_idle_time += delta
	_wag_tail()
	position.y = _savanna.get_ground_height(position.x, position.z)


func _stand_ground(delta: float) -> void:
	# Planted: face the threat, hold the line, tail wagging. The
	# wag is the settled signal — the Pupback is not fleeing, and
	# the predator reads that and breaks off.
	var to_predator := _predator.global_position - global_position
	to_predator.y = 0.0
	if to_predator.length() > 0.01:
		_face_travel(to_predator.normalized(), delta)
	_idle_time += delta
	_wag_tail()


func _face_travel(direction: Vector3, delta: float) -> void:
	# The body turns toward travel; standing still it keeps its
	# last facing. Forward is -Z, so the yaw is the negated atan2.
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_RATE * delta)


func _wag_tail() -> void:
	# Idle only: a slow side-to-side wag. While following, the tail
	# holds still — the wag is the "settled" signal, not decoration.
	if _idle_time < 0.5:
		return
	_tail_pivot.rotation.y = sin(_idle_time * WAG_SPEED) * WAG_SWING


func _build_body() -> void:
	# Primitives only, feet at y = 0, head top at about 1.07 m.
	# Dog-sized on purpose: bigger than the player, small beside a giant.
	var body := Node3D.new()
	body.name = "Body"
	add_child(body)
	var coat := StandardMaterial3D.new()
	coat.albedo_color = COAT_COLOR
	coat.roughness = 1.0
	var dark := StandardMaterial3D.new()
	dark.albedo_color = DARK_COLOR
	dark.roughness = 1.0
	# Torso: a long box, the quadruped read.
	_add_box(body, coat, Vector3(0.40, 0.45, 0.90), Vector3(0.0, 0.55, 0.0))
	# Head + snout + ears, forward is -Z.
	_add_sphere(body, coat, 0.22, Vector3(0.0, 0.85, -0.55))
	_add_box(body, dark, Vector3(0.16, 0.12, 0.22), Vector3(0.0, 0.78, -0.78))
	_add_box(body, dark, Vector3(0.08, 0.14, 0.08), Vector3(-0.13, 1.02, -0.52))
	_add_box(body, dark, Vector3(0.08, 0.14, 0.08), Vector3(0.13, 1.02, -0.52))
	_add_sphere(body, dark, 0.035, Vector3(-0.08, 0.88, -0.74))
	_add_sphere(body, dark, 0.035, Vector3(0.08, 0.88, -0.74))
	# Four legs.
	_add_box(body, coat, Vector3(0.12, 0.50, 0.12), Vector3(-0.14, 0.25, -0.32))
	_add_box(body, coat, Vector3(0.12, 0.50, 0.12), Vector3(0.14, 0.25, -0.32))
	_add_box(body, coat, Vector3(0.12, 0.50, 0.12), Vector3(-0.14, 0.25, 0.32))
	_add_box(body, coat, Vector3(0.12, 0.50, 0.12), Vector3(0.14, 0.25, 0.32))
	# Tail on a pivot at the rear, angled up; the pivot wags it.
	_tail_pivot = Node3D.new()
	_tail_pivot.name = "TailPivot"
	_tail_pivot.position = Vector3(0.0, 0.72, 0.45)
	_tail_pivot.rotation.x = -0.8
	body.add_child(_tail_pivot)
	_add_capsule(_tail_pivot, coat, 0.05, 0.34, Vector3(0.0, 0.17, 0.0))


func _add_box(parent: Node3D, material: Material, size: Vector3, offset: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = offset
	parent.add_child(part)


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
