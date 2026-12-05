extends Node3D
## HerdSong — wiring only.
##
## Main is wiring: refs, listeners, composition. No game logic lives
## here and no world state lives here — the player, the creatures,
## the world, and the UI each own their own modules under their own
## folders, and this file only puts them together. Separation of
## concerns is house law, not a preference.
##
## The greybox landings attach systems to the refs below; each
## landing's wiring lands in _ready, and nowhere else.

@onready var _camera: Camera3D = $Camera3D
@onready var _light: DirectionalLight3D = $DirectionalLight3D
@onready var _world: Node3D = $World


func _ready() -> void:
	# Step 2: the greybox savanna. Main only attaches it and hands
	# over the sun; the ground, sky, and fog are the Savanna
	# module's business.
	var savanna := Savanna.new()
	_world.add_child(savanna)
	savanna.attach_sun(_light)
	# Step 3: the player and the camera rig. Main only creates them
	# and hands over the refs — movement lives in the player, the
	# camera lives in the rig.
	var player := Player.new()
	add_child(player)
	player.attach_savanna(savanna)
	var rig := CameraRig.new()
	add_child(rig)
	rig.attach(_camera, player)
	player.attach_rig(rig)
	# Step 4: the Pupback. Main only creates it and hands over the
	# refs — following lives in the creature, not here. It starts a
	# few metres from the player so the follow is visible at once.
	var pupback := Pupback.new()
	add_child(pupback)
	pupback.position = Vector3(3.0, 0.0, 2.0)
	pupback.attach_savanna(savanna)
	pupback.attach_player(player)
	# Step 6: the predator stand-in. Main only creates it and hands
	# over the refs — approach, telegraph, and retreat live in the
	# creature. It starts 20 m from the player so the moment is
	# visible at once.
	var predator := Predator.new()
	add_child(predator)
	predator.position = Vector3(20.0, 0.0, 0.0)
	predator.attach_savanna(savanna)
	predator.attach_player(player)
	predator.attach_pupback(pupback)
	pupback.attach_predator(predator)
