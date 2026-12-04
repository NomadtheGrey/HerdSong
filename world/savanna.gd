class_name Savanna
extends Node3D
## HerdSong — the greybox savanna (world module, step 2).
##
## This module owns ground and sky only: a gently rolling low-poly
## ground plane, a procedural sky, and haze fog. No scatter, no
## props, no trees — those are later landings. The player, the
## creatures, and the camera rig attach to Main separately; this
## module never reaches for them.
##
## Palette is placeholder greybox, not final art: dry-grass gold for
## the ground, warm haze at the horizon. The painterly low-poly look
## lands with the art pass, not here.

const GROUND_SIZE := 200.0
const GROUND_SEGMENTS := 64
const GROUND_COLOR := Color(0.71, 0.58, 0.27) # Placeholder dry-grass gold.
const SKY_TOP := Color(0.45, 0.66, 0.88) # Placeholder pale blue zenith.
const SKY_HORIZON := Color(0.98, 0.85, 0.62) # Placeholder warm horizon.
const FOG_COLOR := Color(0.92, 0.82, 0.62) # Placeholder warm haze.
const GROUND_BOTTOM := Color(0.23, 0.18, 0.10) # Placeholder dark earth underfoot.

var _sun: DirectionalLight3D


func _ready() -> void:
	# The node name is the biome name, read from the one constants
	# file — nowhere in the repo spells it out twice.
	name = GameNames.BIOME_SAVANNA
	_build_ground()
	_build_sky()


## Main calls this with its DirectionalLight3D. The light lives in
## main.tscn; this module only points it — it never creates a second
## sun, so there is exactly one shadow-casting light in the scene.
func attach_sun(sun: DirectionalLight3D) -> void:
	_sun = sun
	_sun.rotation_degrees = Vector3(-52.0, -35.0, 0.0)
	_sun.light_color = Color(1.0, 0.92, 0.78)
	_sun.light_energy = 1.1
	_sun.shadow_enabled = true


func _build_ground() -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var step := GROUND_SIZE / GROUND_SEGMENTS
	for i in GROUND_SEGMENTS:
		for j in GROUND_SEGMENTS:
			var a := _ground_point(i, j, step)
			var b := _ground_point(i + 1, j, step)
			var c := _ground_point(i, j + 1, step)
			var d := _ground_point(i + 1, j + 1, step)
			_add_triangle(verts, normals, a, d, b)
			_add_triangle(verts, normals, a, c, d)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.albedo_color = GROUND_COLOR
	material.roughness = 1.0
	var instance := MeshInstance3D.new()
	instance.name = "Ground"
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)


func _ground_point(i: int, j: int, step: float) -> Vector3:
	var x := -GROUND_SIZE * 0.5 + i * step
	var z := -GROUND_SIZE * 0.5 + j * step
	return Vector3(x, _ground_height(x, z), z)


func _ground_height(x: float, z: float) -> float:
	# Two long sine waves only: rolling savanna, never hills. The
	# amplitude stays under a metre so a dog-sized companion never
	# disappears into a dip.
	return 0.55 * sin(x * 0.045 + 1.3) * cos(z * 0.05) + 0.35 * sin(x * 0.021) * sin(z * 0.037 + 0.8)


## Step 3: the player samples this every physics frame to stand on
## the rolling ground. Same function the ground mesh is built from —
## one height rule, read two ways, never two rules.
func get_ground_height(x: float, z: float) -> float:
	return _ground_height(x, z)


func _add_triangle(verts: PackedVector3Array, normals: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	# One normal per face, shared by its three corners: flat facets,
	# the low-poly read, instead of smooth-shaded hills.
	var normal := (b - a).cross(c - a).normalized()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	normals.append(normal)
	normals.append(normal)
	normals.append(normal)


func _build_sky() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = SKY_TOP
	sky_material.sky_horizon_color = SKY_HORIZON
	sky_material.ground_bottom_color = GROUND_BOTTOM
	sky_material.ground_horizon_color = FOG_COLOR
	var sky := Sky.new()
	sky.sky_material = sky_material
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.7
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = FOG_COLOR
	environment.fog_light_energy = 0.6
	environment.fog_depth_begin = 80.0
	environment.fog_depth_end = 200.0
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	world_environment.environment = environment
	add_child(world_environment)
