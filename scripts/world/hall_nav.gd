class_name HallNav
extends RefCounted
## Where something can walk: a navigation mesh baked, once, from the colliders under `roots` (nodes whose frames coincide:
## the corridors with their rooms, the lift and the stairs; the security office with the night-duty room) on its own
## navigation map, so what hunts you (Zombie) can follow you anywhere there on foot. The doors that open (`doors`:
## {block, ...}) are left out of the bake, as if they stood open: whoever walks the path opens them. `floors`: more to
## walk on or round (boxes in the first root's frame): floor where the roots have none, a gate as it will stand open. The bake runs in a thread; path() is empty till `ready`.

const CELL := 0.08                # (fine enough for the 1 m doors and stairs once RADIUS is off both sides)
const CELL_H := 0.08
const RADIUS := 0.24
const HEIGHT := 1.76

var ready := false
var _map: RID
var _region: RID
var _mesh: NavigationMesh


func _init(roots: Array, box: AABB, doors: Array, floors: Array = []) -> void:
	_mesh = NavigationMesh.new()
	_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	_mesh.geometry_collision_mask = Geo.LAYER_WORLD
	_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	_mesh.cell_size = CELL
	_mesh.cell_height = CELL_H
	_mesh.agent_radius = RADIUS
	_mesh.agent_height = HEIGHT
	_mesh.agent_max_climb = 0.32
	_mesh.agent_max_slope = 46.0
	_mesh.filter_baking_aabb = box
	var was := []
	for dr: Dictionary in doors:
		var b := dr.block as StaticBody3D
		was.append([b, b.collision_layer])
		b.collision_layer = 0
	var src := NavigationMeshSourceGeometryData3D.new()
	for i in roots.size():
		var part := src if i == 0 else NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(_mesh, part, roots[i])
		if i > 0:
			src.merge(part)
	for f: AABB in floors:
		var bm := BoxMesh.new()
		bm.size = f.size
		src.add_faces(bm.get_faces(), Transform3D(Basis(), f.get_center()))
	for w: Array in was:
		(w[0] as StaticBody3D).collision_layer = w[1]
	_map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(_map, CELL)
	NavigationServer3D.map_set_cell_height(_map, CELL_H)
	NavigationServer3D.map_set_active(_map, true)
	_region = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(_region, _map)
	NavigationServer3D.region_set_transform(_region, (roots[0] as Node3D).global_transform)
	NavigationServer3D.bake_from_source_geometry_data_async(_mesh, src, _baked)


func _baked() -> void:
	NavigationServer3D.region_set_navigation_mesh(_region, _mesh)
	ready = true


## The way from `a` to `b` (global; their nearest walkable points), empty when there is none yet.
func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	if not ready or NavigationServer3D.map_get_iteration_id(_map) == 0:
		return PackedVector3Array()
	return NavigationServer3D.map_get_path(_map, a, b, true)


func closest(p: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(_map, p)


func free_map() -> void:
	if _region.is_valid():
		NavigationServer3D.free_rid(_region)
		NavigationServer3D.free_rid(_map)
		_region = RID()
		_map = RID()
