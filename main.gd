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
@onready var _world: Node3D = $World


func _ready() -> void:
	# Attachment points for the greybox landings. Nothing to wire yet:
	# the player, the creatures, and the world arrive as their own
	# modules, and their wiring lands here with them.
	pass
