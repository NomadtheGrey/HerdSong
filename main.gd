extends Node3D
## HerdSong — wiring only.
##
## Main is wiring: refs, listeners, composition. No game logic lives
## here and no world state lives here — the player, the creatures,
## the world, and the UI each own their own modules under their own
## folders, and this file only puts them together. Separation of
## concerns is house law, not a preference.
##
## The scaffold holds the scene's shape only: a camera, a light, and
## an empty World node. The greybox landings attach systems to the
## refs below; until then there is deliberately nothing to play.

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
