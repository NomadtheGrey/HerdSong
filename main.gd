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
