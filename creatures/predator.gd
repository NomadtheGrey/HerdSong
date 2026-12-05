class_name Predator
extends Node3D
## HerdSong — the predator stand-in (greybox step 6).
##
## A lean raptor × jackal quadruped, built from primitives: low-slung,
## long-snouted, deep chest, tail held out behind for balance. Shoulder
## about 1.1 m — bigger than the Pupback, clearly smaller than the
## giants to come. The threat is speed and teeth, not mass. Dark slate
## coat so it reads as danger against the gold savanna, ember eyes,
## and a rust-red crest down the spine.
##
## This is a GREYBOX STAND-IN, not a real carnivore and not a level-1
## enemy. Carnivores are deferred out of level 1 (pinned); this one
## only proves the borrowed-power moment: it approaches with a
## telegraph, and Pupback's presence drives it off. Its placeholder
## name is Snapjaw — real carnivores get real names in their own
## phase. Adam's read: even if it doesn't work as the stand-in, it
## adds to the menagerie — Snapjaw may graduate to a real roster
## critter.
##
## The moment, in order: it walks in from its spawn, stops at
## telegraph range and raises its crest with its ember eyes flared,
## holds a beat, then stalks in. When the Pupback stands its ground
## between it and the player, it breaks off and retreats to its spawn,
## then idles. The player never fights it.
##
## Numbers are DRAFT until Adam's pin pass (tenet 12).

enum State { APPROACH, TELEGRAPH, STALK, RETREAT, IDLE }

const SPAWN_DISTANCE := 20.0 # DRAFT: metres from the player it starts at.
const APPROACH_SPEED := 4.5 # DRAFT: closing speed before the telegraph.
const TELEGRAPH_RANGE := 12.0 # DRAFT: metres from the player it stops to telegraph.
const TELEGRAPH_HOLD := 1.0 # DRAFT: seconds the crest stays raised before the stalk.
const STALK_SPEED := 6.0 # DRAFT: faster than the player — the threat.
const STALK_MIN_RANGE := 3.0 # DRAFT: closest it gets before it holds and looms.
const RETREAT_SPEED := 4.5 # DRAFT: speed back to its spawn.
const TURN_RATE := 8.0 # DRAFT: how fast the body swings to face travel.
const CREST_RAISED_SCALE := 2.2 # DRAFT: how much the crest lifts when telegraphing.
const EYE_CALM_ENERGY := 1.0 # DRAFT: eye emission at rest.
const EYE_FLARE_ENERGY := 3.0 # DRAFT: eye emission while telegraphing or stalking.

const COAT_COLOR := Color(0.16, 0.16, 0.20) # Placeholder dark slate coat.
const CREST_COLOR := Color(0.55, 0.20, 0.10) # Placeholder rust-red crest stripe.
const EYE_COLOR := Color(1.0, 0.45, 0.10) # Placeholder ember eyes.

var _savanna: Savanna
var _player: Player
var _pupback: Pupback
var _state: State = State.APPROACH
var _telegraph_time := 0.0
var _spawn_point := Vector3.ZERO
var _spawn_recorded := false
var _crest: Node3D
var _eye_material: StandardMaterial3D


func _ready() -> void:
	# The node name is the stand-in name, read from the one constants
	# file — nowhere in the repo spells it out twice. The name is a
	# placeholder: real carnivores get real names in their own phase.
	name = GameNames.PREDATOR_STANDIN
	_build_body()


## Main hands over the Savanna after creating the predator. It only
## reads ground height from it — never the sky, the fog, or the sun.
func attach_savanna(savanna: Savanna) -> void:
	_savanna = savanna


## Main hands over the player after creating both. The predator only
## reads the player's position — the player never fights it.
func attach_player(player: Player) -> void:
	_player = player


## Main hands over the Pupback after creating both. The predator only
## asks whether it is standing its ground.
func attach_pupback(pupback: Pupback) -> void:
	_pupback = pupback


## The Pupback reads this: it only stands its ground while the
## predator is telegraphing or stalking. A retreating or idle predator
## is no threat, so the Pupback goes back to following.
func is_threatening() -> bool:
	return _state == State.TELEGRAPH or _state == State.STALK


## Tests read this; the moment is a state, not a flag.
func current_state() -> State:
	return _state


func _physics_process(delta: float) -> void:
	if _savanna == null:
		return
	if _player == null:
		return
	# The spawn point is the position Main placed us at; record it on
	# the first frame, after Main has set it. The retreat walks home.
	if not _spawn_recorded:
		_spawn_point = global_position
		_spawn_recorded = true
	match _state:
		State.APPROACH:
			_approach(delta)
		State.TELEGRAPH:
			_telegraph(delta)
		State.STALK:
			_stalk(delta)
		State.RETREAT:
			_retreat(delta)
		State.IDLE:
			pass
	position.y = _savanna.get_ground_height(position.x, position.z)


func _approach(delta: float) -> void:
	var distance := _flat_distance_to(_player.global_position)
	# The telegraph fires at range, before the stalk — the player
	# always sees the crest go up before the predator closes.
	if distance <= TELEGRAPH_RANGE:
		_state = State.TELEGRAPH
		_telegraph_time = 0.0
		_raise_crest()
		return
	var direction := _direction_to(_player.global_position)
	global_position += direction * APPROACH_SPEED * delta
	_face_travel(direction, delta)


func _telegraph(delta: float) -> void:
	# It stands still and holds the crest up for a beat. Standing
	# still is the point: the telegraph is a warning, not a charge.
	_face_travel(_direction_to(_player.global_position), delta)
	_telegraph_time += delta
	if _telegraph_time >= TELEGRAPH_HOLD:
		_state = State.STALK


func _stalk(delta: float) -> void:
	# The borrowed-power moment: the Pupback standing its ground
	# breaks the stalk off. The predator never reaches the player
	# while the Pupback is planted between them.
	if _pupback != null and _pupback.is_standing_ground():
		_state = State.RETREAT
		_lower_crest()
		return
	var direction := _direction_to(_player.global_position)
	var distance := _flat_distance_to(_player.global_position)
	# It closes to looming range and holds there — still a threat,
	# still flared, but it does not touch the player. There is no
	# combat in the greybox; the retreat is the only ending.
	if distance > STALK_MIN_RANGE:
		global_position += direction * STALK_SPEED * delta
	_face_travel(direction, delta)


func _retreat(delta: float) -> void:
	var direction := _direction_to(_spawn_point)
	var distance := _flat_distance_to(_spawn_point)
	# Home is the spawn point. Once it is back, it idles — the
	# moment is over, and it does not come back on its own.
	if distance <= 1.0:
		_state = State.IDLE
		return
	global_position += direction * RETREAT_SPEED * delta
	_face_travel(direction, delta)


func _raise_crest() -> void:
	# The crest IS the telegraph: it lifts, and the ember eyes flare
	# with it. Both drop the moment the predator breaks off.
	_crest.scale = Vector3(1.0, CREST_RAISED_SCALE, 1.0)
	_eye_material.emission_energy_multiplier = EYE_FLARE_ENERGY


func _lower_crest() -> void:
	_crest.scale = Vector3.ONE
	_eye_material.emission_energy_multiplier = EYE_CALM_ENERGY


func _face_travel(direction: Vector3, delta: float) -> void:
	# The body turns toward travel; standing still it keeps its
	# last facing. Forward is -Z, so the yaw is the negated atan2.
	if direction.length() < 0.01:
		return
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_RATE * delta)


func _direction_to(target: Vector3) -> Vector3:
	var flat := target - global_position
	flat.y = 0.0
	if flat.length() < 0.01:
		return Vector3.ZERO
	return flat.normalized()


func _flat_distance_to(target: Vector3) -> float:
	var flat := target - global_position
	flat.y = 0.0
	return flat.length()


func _build_body() -> void:
	# Primitives only, feet at y = 0, shoulder top at about 1.1 m.
	# Lean and long on purpose: bigger than the Pupback, built for a
	# lunge, small beside a giant.
	var body := Node3D.new()
	body.name = "Body"
	add_child(body)
	var coat := StandardMaterial3D.new()
	coat.albedo_color = COAT_COLOR
	coat.roughness = 1.0
	var crest_mat := StandardMaterial3D.new()
	crest_mat.albedo_color = CREST_COLOR
	crest_mat.roughness = 1.0
	_eye_material = StandardMaterial3D.new()
	_eye_material.albedo_color = EYE_COLOR
	_eye_material.emission_enabled = true
	_eye_material.emission = EYE_COLOR
	_eye_material.emission_energy_multiplier = EYE_CALM_ENERGY
	# Torso: long and low, the quadruped read.
	_add_box(body, coat, Vector3(0.34, 0.55, 1.30), Vector3(0.0, 0.82, 0.0))
	# Deep chest at the front.
	_add_box(body, coat, Vector3(0.38, 0.60, 0.50), Vector3(0.0, 0.80, -0.45))
	# Head + long snout, forward is -Z.
	_add_box(body, coat, Vector3(0.22, 0.22, 0.45), Vector3(0.0, 1.02, -0.85))
	_add_box(body, coat, Vector3(0.14, 0.12, 0.40), Vector3(0.0, 0.96, -1.20))
	# Ears.
	_add_box(body, coat, Vector3(0.07, 0.16, 0.07), Vector3(-0.09, 1.20, -0.80))
	_add_box(body, coat, Vector3(0.07, 0.16, 0.07), Vector3(0.09, 1.20, -0.80))
	# Ember eyes.
	_add_sphere(body, _eye_material, 0.035, Vector3(-0.09, 1.06, -1.02))
	_add_sphere(body, _eye_material, 0.035, Vector3(0.09, 1.06, -1.02))
	# Crest: a thin rust-red plate down the spine, on its own node so
	# the telegraph can lift it. It grows upward from the spine.
	_crest = Node3D.new()
	_crest.name = "Crest"
	_crest.position = Vector3(0.0, 1.10, 0.05)
	body.add_child(_crest)
	_add_box(_crest, crest_mat, Vector3(0.06, 0.18, 1.05), Vector3(0.0, 0.09, 0.0))
	# Four legs, long and lean, hind legs a touch thicker — built
	# for a lunge.
	_add_box(body, coat, Vector3(0.09, 0.55, 0.09), Vector3(-0.12, 0.275, -0.48))
	_add_box(body, coat, Vector3(0.09, 0.55, 0.09), Vector3(0.12, 0.275, -0.48))
	_add_box(body, coat, Vector3(0.11, 0.58, 0.11), Vector3(-0.12, 0.29, 0.48))
	_add_box(body, coat, Vector3(0.11, 0.58, 0.11), Vector3(0.12, 0.29, 0.48))
	# Tail: long, held out behind for balance — a capsule laid flat
	# along the spine.
	var tail_mesh := CapsuleMesh.new()
	tail_mesh.radius = 0.05
	tail_mesh.height = 0.85
	var tail := MeshInstance3D.new()
	tail.mesh = tail_mesh
	tail.material_override = coat
	tail.position = Vector3(0.0, 0.88, 0.95)
	tail.rotation.x = PI * 0.5
	body.add_child(tail)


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
