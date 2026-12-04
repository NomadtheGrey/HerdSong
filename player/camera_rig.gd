class_name CameraRig
extends Node3D
## HerdSong — the camera rig (greybox step 3).
##
## Owns the camera yaw (mouse look) and the two camera modes. Main
## hands it the Camera3D and the player; every frame it puts the
## camera where the mode says it goes and looks back at the player.
##
## Modes: OVERHEAD is the high angled view the game opens on;
## OVER_SHOULDER is the close follow view. One keypress (C) flips
## between them instantly — no blend yet, that is a feel pass.
## The mouse is not captured in this cut: moving the mouse turns
## the view while the window has focus. Capture with an Esc release
## lands with the UI, not here.
##
## Numbers are DRAFT until Adam's pin pass (tenet 12).

enum Mode { OVERHEAD, OVER_SHOULDER }

const MOUSE_SENSITIVITY := 0.003 # DRAFT: radians per pixel of mouse travel.
const OVERHEAD_HEIGHT := 14.0 # DRAFT: metres above the player.
const OVERHEAD_BACK := 9.0 # DRAFT: metres behind the player.
const SHOULDER_HEIGHT := 1.9 # DRAFT: metres above the player's feet.
const SHOULDER_BACK := 3.2 # DRAFT: metres behind the player.
const SHOULDER_LOOK_UP := 1.1 # DRAFT: look-target height above feet.
const SHOULDER_LOOK_AHEAD := 1.5 # DRAFT: look-target metres ahead.
const PITCH_MIN := -0.45 # DRAFT: mouse-Y pitch clamp, radians.
const PITCH_MAX := 0.5 # DRAFT: mouse-Y pitch clamp, radians.

var _camera: Camera3D
var _player: Player
var _yaw := 0.0
var _pitch := 0.0
var _mode: Mode = Mode.OVERHEAD


func _ready() -> void:
	name = "CameraRig"


## Main hands over the camera and the player. The rig drives the
## camera's transform every frame; the camera stays a child of Main.
func attach(camera: Camera3D, player: Player) -> void:
	_camera = camera
	_player = player


## The player's movement direction for an input vector, on the ground
## plane, relative to the camera yaw. Forward input walks away from
## the camera; the player never moves on its own.
func ground_direction(input: Vector2) -> Vector3:
	if input.length() < 0.01:
		return Vector3.ZERO
	var forward := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	var right := Vector3(cos(_yaw), 0.0, -sin(_yaw))
	var direction := forward * -input.y + right * input.x
	return direction.normalized()


func current_mode() -> Mode:
	return _mode


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_toggle"):
		_toggle_mode()
	var motion := event as InputEventMouseMotion
	if motion == null:
		return
	_yaw -= motion.relative.x * MOUSE_SENSITIVITY
	_pitch = clampf(_pitch - motion.relative.y * MOUSE_SENSITIVITY, PITCH_MIN, PITCH_MAX)


func _process(_delta: float) -> void:
	if _camera == null:
		return
	if _player == null:
		return
	if _mode == Mode.OVERHEAD:
		_place_overhead()
	if _mode == Mode.OVER_SHOULDER:
		_place_shoulder()


func _toggle_mode() -> void:
	if _mode == Mode.OVERHEAD:
		_mode = Mode.OVER_SHOULDER
		return
	_mode = Mode.OVERHEAD


func _place_overhead() -> void:
	var offset := Vector3(0.0, OVERHEAD_HEIGHT, OVERHEAD_BACK).rotated(Vector3.UP, _yaw)
	_camera.global_position = _player.global_position + offset
	_camera.look_at(_player.global_position + Vector3(0.0, 0.5, 0.0), Vector3.UP)


func _place_shoulder() -> void:
	var forward := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	var right := Vector3(cos(_yaw), 0.0, -sin(_yaw))
	var offset := Vector3(0.0, SHOULDER_HEIGHT, SHOULDER_BACK).rotated(Vector3.UP, _yaw)
	offset = offset.rotated(right, _pitch)
	_camera.global_position = _player.global_position + offset
	var target := _player.global_position + Vector3(0.0, SHOULDER_LOOK_UP, 0.0) + forward * SHOULDER_LOOK_AHEAD
	_camera.look_at(target, Vector3.UP)
