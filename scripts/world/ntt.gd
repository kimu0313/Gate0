class_name Ntt
extends Node3D
## The thing in the baggage storage room (the story's "NTT"; user, 2026-12-04: a shape made of luggage — cases, bags and
## torn tags put together into something person-high that reads as a heap of bags when it is still — and it moves only
## while nobody is looking at it). Built from the room's own bags: two duffels and a pair of small cases for legs, a
## backpack for hips, an upright hard case for a chest, long soft bags for arms with bunches of torn tags for hands, a
## round toiletry bag for a head with a luggage tag across its face, torn tags hanging off it everywhere.
##
## While it is seen — any of its feet, chest or head on screen with nothing solid (glass and railings do not count)
## between it and the eye — it does not move at all. Unseen it makes for you at SPEED, and every time it sets off it takes
## a new pose, so each look finds it nearer and standing differently. It goes anywhere on B1 you can (user, 2026-12-15:
## "걔는 거기서만 있게하지말고 플레이어가 안에 들어왔으면 그 지하1층 전체 다 돌아다닐 수 있게"): `nav` is the whole floor with its
## stairs, decks and rooms, and a shut door (`doors`) only holds it DOOR_T. With `keep` it comes no nearer than that and
## catches nobody (it stands there and watches); else within CATCH of you, unseen: `caught`. While a paper or a keypad
## has the screen it waits. When it comes to a stop under your eyes after moving, the bags settle (a soft thump) — what
## you hear when you turn round.

signal caught

const SPEED := 2.3               # m/s, while unseen
const CATCH := 1.05              # how near it gets you (unseen)
const REPATH := 0.35             # s between path updates
const DOOR_T := 2.4              # s a shut door holds it
const POSES := ["stand", "reach", "lean", "crooked", "crouch", "reach", "crooked"]
## A heartbeat while you are near it (user: "ett와 플레이어가 가까이에 있을때는 이 소리가 나게 해줘", with
## freesound_community-human-heartbeat-60-bpm-87143.mp3): in your own chest, not placed in the room — silent beyond
## HEART_FAR, loudest (HEART_DB) and a little quicker (HEART_PITCH) at HEART_NEAR. Only while you are in its room or it
## hunts you; cut off when it catches you.
const HEART := "ntt_heartbeat_loop"
const HEART_FAR := 9.0
const HEART_NEAR := 1.5
const HEART_DB := 4.0
const HEART_QUIET_DB := -30.0
const HEART_PITCH := 1.22

var store: BagStore
var nav: HallNav                 # where it can walk
var doors: Array = []            # ... and the doors on its way (ArchiveRoom.set_open's)
var keep := 0.0                  # it comes no nearer than this (0: it comes for you)
var active := false              # hunting
var armed := false               # waiting to be seen once before it hunts (BaggageStory: the reveal)
var lens := false                # a copy only cameras see (the old camera's photos)
var seen := false
var body: StaticBody3D
var _parts := {}                 # joint name -> Node3D
var _path := PackedVector3Array()
var _path_t := 0.0
var _moving := false
var _moved := 0.0                # how far since it was last seen
var _door: Dictionary = {}
var _door_t := 0.0
var _mask := -1
var _rustle: AudioStreamPlayer3D
var _heart: AudioStreamPlayer
var _heart_k := 0.0               # 0 silent .. 1 right on you (eased)
var _heart_cut := false
var _rng := RandomNumberGenerator.new()
var _arm_t := 0.0
var _pose := ""
var player: Player
var blocked_by: Callable         # optional: true while it must stay put whatever happens (a story's hold)


static func create(parent: Node3D, s: BagStore, lens_only := false) -> Ntt:
	var n := Ntt.new()
	n.name = "Ntt" if not lens_only else "NttLens"
	n.store = s
	n.lens = lens_only
	parent.add_child(n)
	n._build()
	return n


func _build() -> void:
	_rng.seed = 2317
	var case_m: Material = store._m.case_dark
	var case2: Material = store._m.case_red2
	var soft := [Mats.std(Color(0.07, 0.07, 0.08), 0.92), Mats.std(Color(0.12, 0.15, 0.2), 0.9),
		Mats.std(Color(0.25, 0.2, 0.14), 0.9), Mats.std(Color(0.2, 0.08, 0.07), 0.92)]
	var paper: Material = store._m.paper
	var strap := Mats.std(Color(0.05, 0.05, 0.05), 0.7)
	var root := _joint("root", self, Vector3.ZERO)
	var hips := _joint("hips", root, Vector3(0, 0.95, 0))
	_box(hips, Vector3(0, 0, 0), Vector3(0.38, 0.22, 0.24), soft[1])
	_box(hips, Vector3(0, -0.02, 0.13), Vector3(0.3, 0.14, 0.06), soft[0])
	for s in [-1.0, 1.0]:
		var side := "l" if s < 0 else "r"
		var hip := _joint("hip_" + side, hips, Vector3(s * 0.12, -0.05, 0))
		_caps(hip, Vector3(0, -0.22, 0), 0.12, 0.5, soft[2 if s < 0 else 0])
		_box(hip, Vector3(0, -0.1, 0.11), Vector3(0.05, 0.3, 0.02), strap)
		var knee := _joint("kn_" + side, hip, Vector3(0, -0.45, 0))
		_caps(knee, Vector3(0, -0.22, 0), 0.1, 0.48, soft[3 if s < 0 else 1])
		# the foot: a small case lying flat
		var foot := MeshInstance3D.new()
		foot.mesh = store._bag_mesh(case2 if s < 0 else case_m, false)
		knee.add_child(foot)
		foot.transform = Transform3D(Basis.from_scale(Vector3(0.18, 0.12, 0.32) / BhsLine.BAG), Vector3(0, -0.47, 0.06))
		_tags(knee, Vector3(0, -0.1, 0.1), 2, paper)
	var spine := _joint("spine", hips, Vector3(0, 0.08, 0))
	# the chest: an upright hard case, ribbed, its handle up
	var chest := MeshInstance3D.new()
	chest.mesh = store._bag_mesh(case_m, true)
	spine.add_child(chest)
	chest.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(0.48, 0.24, 0.66) / BhsLine.BAG), Vector3(0, 0.36, 0.12))
	_box(spine, Vector3(0, 0.64, 0), Vector3(0.12, 0.05, 0.04), strap)
	_box(spine, Vector3(-0.1, 0.3, 0.13), Vector3(0.04, 0.5, 0.01), strap)
	_tags(spine, Vector3(0.18, 0.62, 0.12), 3, paper)
	_tags(spine, Vector3(-0.2, 0.12, 0.13), 2, paper)
	for s in [-1.0, 1.0]:
		var side := "l" if s < 0 else "r"
		var sh := _joint("sh_" + side, spine, Vector3(s * 0.31, 0.6, 0))
		_caps(sh, Vector3(0, -0.2, 0), 0.075, 0.46, soft[0 if s < 0 else 2])
		var el := _joint("el_" + side, sh, Vector3(0, -0.42, 0))
		_caps(el, Vector3(0, -0.19, 0), 0.065, 0.42, soft[1 if s < 0 else 3])
		# the hand: a bunch of torn tags on a strap
		_box(el, Vector3(0, -0.42, 0), Vector3(0.05, 0.08, 0.03), strap)
		_tags(el, Vector3(0, -0.45, 0), 5, paper, 0.16)
	var neck := _joint("neck", spine, Vector3(0, 0.7, 0.02))
	_box(neck, Vector3(0, 0.06, 0), Vector3(0.06, 0.14, 0.05), strap)
	var head := _joint("head", neck, Vector3(0, 0.14, 0))
	var hm := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.15
	sp.height = 0.27
	sp.radial_segments = 14
	sp.rings = 8
	hm.mesh = sp
	hm.material_override = soft[2]
	head.add_child(hm)
	hm.position = Vector3(0, 0.1, 0)
	hm.scale = Vector3(1.05, 0.95, 0.9)
	_box(head, Vector3(0, 0.1, 0.0), Vector3(0.31, 0.012, 0.012), strap)            # its zip, round it
	# the face: a luggage tag across it, torn, a barcode's bars
	var face := Node3D.new()
	head.add_child(face)
	face.position = Vector3(0.01, 0.1, 0.138)
	face.rotation.z = 0.2
	_box(face, Vector3.ZERO, Vector3(0.11, 0.17, 0.003), paper)
	for k in 9:
		_box(face, Vector3(-0.035 + k * 0.009, -0.02, 0.002), Vector3(0.004 + (k % 3) * 0.002, 0.07, 0.001), strap)
	_box(face, Vector3(0, 0.05, 0.002), Vector3(0.07, 0.016, 0.001), Mats.std(Color(0.55, 0.08, 0.06), 0.6))
	_tags(head, Vector3(0.0, 0.2, 0.0), 4, paper, 0.12)
	if lens:
		_set_layers(Geo.VIS_LENS)
	else:
		body = StaticBody3D.new()
		body.collision_layer = Geo.LAYER_WORLD
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = 0.32
		shape.height = 1.8
		cs.shape = shape
		body.add_child(cs)
		add_child(body)
		body.position = Vector3(0, 0.9, 0)
		_rustle = Snd.make_loop("bag_rustle_loop", self, -60.0, 3.0, 26.0)
		_rustle.position = Vector3(0, 1.0, 0)
	for mi in find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if lens else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	pose("stand")


func _joint(n: String, parent: Node3D, at: Vector3) -> Node3D:
	var j := Node3D.new()
	j.name = n
	parent.add_child(j)
	j.position = at
	_parts[n] = j
	return j


func _box(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	return Geo.box(parent, at, size, mat, false)


func _caps(parent: Node3D, at: Vector3, r: float, ln: float, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = ln
	c.radial_segments = 10
	c.rings = 3
	mi.mesh = c
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = at
	mi.scale = Vector3(1.0, 1.0, 0.82)


## `n` torn tags hanging at `at` (each on a short string, turned every way, some longer).
func _tags(parent: Node3D, at: Vector3, n: int, paper: Material, spread := 0.08) -> void:
	for k in n:
		var t := Node3D.new()
		parent.add_child(t)
		t.position = at + Vector3(_rng.randf_range(-spread, spread), _rng.randf_range(-0.03, 0.03), _rng.randf_range(-spread, spread) * 0.5)
		t.rotation = Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0, TAU), _rng.randf_range(-0.5, 0.5))
		var ln := _rng.randf_range(0.07, 0.14)
		Geo.box(t, Vector3(0, -0.03 - ln * 0.5, 0), Vector3(0.045, ln, 0.002), paper, false)
		Geo.box(t, Vector3(0, -0.015, 0), Vector3(0.002, 0.03, 0.002), store._m.black, false)


func _set_layers(mask: int) -> void:
	for mi in find_children("*", "VisualInstance3D", true, false):
		(mi as VisualInstance3D).layers = mask


# --------------------------------------------------------------------------------------------
## Its joints' rotations for each pose (radians; "y" lowers the whole of it).
const POSE := {
	"stand": {"spine": Vector3(0.12, 0, 0.05), "neck": Vector3(0.25, 0, 0.2), "head": Vector3(0, 0.15, 0.35),
		"sh_l": Vector3(0.1, 0, -0.12), "sh_r": Vector3(0.05, 0, 0.16), "el_l": Vector3(-0.25, 0, 0), "el_r": Vector3(-0.4, 0, 0)},
	"reach": {"spine": Vector3(0.3, 0, 0), "neck": Vector3(-0.25, 0, 0), "head": Vector3(0, 0, 0.7),
		"sh_l": Vector3(-1.35, 0.1, -0.1), "sh_r": Vector3(-1.55, -0.1, 0.15), "el_l": Vector3(-0.25, 0, 0), "el_r": Vector3(-0.1, 0, 0),
		"hip_l": Vector3(-0.25, 0, 0), "kn_l": Vector3(0.4, 0, 0), "hip_r": Vector3(0.2, 0, 0)},
	"lean": {"spine": Vector3(0.75, 0.3, 0), "neck": Vector3(-0.55, 0, 0), "head": Vector3(0, 0, -0.9),
		"sh_l": Vector3(-0.6, 0, -0.1), "sh_r": Vector3(-0.75, 0, 0.1), "el_l": Vector3(-0.1, 0, 0), "el_r": Vector3(0, 0, 0),
		"hip_l": Vector3(-0.35, 0, 0), "hip_r": Vector3(-0.3, 0, 0), "kn_l": Vector3(0.4, 0, 0), "kn_r": Vector3(0.35, 0, 0), "y": -0.06},
	"crooked": {"spine": Vector3(0.2, -0.55, 0.32), "neck": Vector3(0.35, 0.45, 0), "head": Vector3(0, 0, 1.25),
		"sh_l": Vector3(-0.4, 0, -0.95), "sh_r": Vector3(0.25, 0, 0.45), "el_l": Vector3(-0.3, 0, 0), "el_r": Vector3(-1.7, 0, 0),
		"hip_l": Vector3(-0.45, 0, 0.12), "kn_l": Vector3(0.6, 0, 0), "hip_r": Vector3(0.15, 0, -0.1), "kn_r": Vector3(0.15, 0, 0), "y": -0.08},
	"crouch": {"spine": Vector3(0.7, 0, 0.1), "neck": Vector3(-0.7, 0, 0), "head": Vector3(0, 0.3, 0.4),
		"sh_l": Vector3(-0.9, 0, -0.2), "sh_r": Vector3(-1.0, 0, 0.25), "el_l": Vector3(-0.3, 0, 0), "el_r": Vector3(-0.2, 0, 0),
		"hip_l": Vector3(-1.3, 0, -0.15), "hip_r": Vector3(-1.2, 0, 0.15), "kn_l": Vector3(1.8, 0, 0), "kn_r": Vector3(1.7, 0, 0), "y": -0.4},
	"heap": {"root": Vector3(1.45, 0.4, 0.2), "spine": Vector3(0.5, 0.2, 0.4), "neck": Vector3(0.6, 0, 0.6), "head": Vector3(0, 0, 1.2),
		"sh_l": Vector3(-2.2, 0, -0.6), "sh_r": Vector3(0.3, 0, 1.1), "el_l": Vector3(-0.6, 0, 0), "el_r": Vector3(-1.2, 0, 0),
		"hip_l": Vector3(-1.4, 0, -0.3), "hip_r": Vector3(-0.8, 0, 0.4), "kn_l": Vector3(1.9, 0, 0), "kn_r": Vector3(1.2, 0, 0), "y": -0.62}}


func pose(kind: String, jitter := 0.0) -> void:
	_pose = kind
	var p: Dictionary = POSE.get(kind, POSE.stand)
	for j: String in _parts:
		var r: Vector3 = p.get(j, Vector3.ZERO)
		if jitter > 0.0 and j != "root":
			r += Vector3(_rng.randf_range(-jitter, jitter), _rng.randf_range(-jitter, jitter), _rng.randf_range(-jitter, jitter))
		(_parts[j] as Node3D).rotation = r
	(_parts.root as Node3D).position.y = float(p.get("y", 0.0))


# --------------------------------------------------------------------------------------------
## Is it seen by `cam` (on screen, nothing solid in between; what carries the meta "see_through" is not solid)?
func is_seen(cam: Camera3D) -> bool:
	if cam == null:
		return false
	var vp := cam.get_viewport().get_visible_rect().grow(-6.0)
	var space := get_world_3d().direct_space_state
	var heights := [0.15, 0.95, 1.45, 1.85] if _pose != "heap" else [0.2, 0.45]
	for hgt: float in heights:
		var p := global_position + Vector3(0, hgt + float((POSE.get(_pose, {}) as Dictionary).get("y", 0.0)) * 0.5, 0)
		if cam.is_position_behind(p):
			continue
		if not vp.has_point(cam.unproject_position(p)):
			continue
		var q := PhysicsRayQueryParameters3D.create(cam.global_position, p, Geo.LAYER_WORLD)
		var out: Array[RID] = []
		if body:
			out.append(body.get_rid())
		for k in 5:
			q.exclude = out
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				return true
			if not (hit.collider as Object).has_meta("see_through"):
				break
			out.append(hit.rid)
	return false


## How far off you are over the floor.
func distance() -> float:
	return Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z).length()


## What lights it: the storage room is sealed (Geo.VIS_SEALED), the rest of B1 is not.
func _layers() -> void:
	var m := Geo.VIS_SEALED if BagStore.in_room(store.to_local(global_position)) else 1
	if m != _mask:
		_mask = m
		_set_layers(m)


func _physics_process(dt: float) -> void:
	if lens or player == null or not is_inside_tree():
		return
	_layers()
	if not active and not armed:
		_stop_sound()
		return
	seen = is_seen(get_viewport().get_camera_3d())
	if armed:
		_arm_t += dt
		if seen or _arm_t > 7.0:
			armed = false
			active = true
		return
	if seen or Game.paused_by_ui or not player.controls_enabled or nav == null or not nav.ready or (blocked_by.is_valid() and blocked_by.call()):
		_halt()
		return
	# unseen: on its way
	var you := player.global_position
	if keep > 0.0 and distance() < keep + (0.0 if _moving else 1.0) and absf(you.y - global_position.y) < 1.5:
		_halt()
		return
	if _catches():
		return
	_path_t -= dt
	if _path_t <= 0.0 or _path.is_empty():
		_path_t = REPATH
		_path = nav.path(global_position, you)
	while not _path.is_empty() and Vector2(_path[0].x - global_position.x, _path[0].z - global_position.z).length() < 0.1:
		_path.remove_at(0)
	if _path.is_empty() and (distance() > 1.5 or absf(you.y - global_position.y) > 1.0):
		_halt()                                           # (nowhere nearer to go)
		return
	if _at_door(dt):
		_halt()
		return
	if not _moving:
		_moving = true
		pose(POSES[_rng.randi() % POSES.size()], 0.12)
		if _rustle:
			if not _rustle.playing:
				_rustle.play(randf() * 3.0)
			_rustle.volume_db = -8.0
	var target := you if _path.is_empty() else _path[0]
	var dir := Vector3(target.x - global_position.x, 0, target.z - global_position.z)
	var mv := dir.normalized() * minf(SPEED * dt, dir.length())
	_moved += mv.length()
	var to := global_position + mv
	to.y = _floor_at(to, target.y)
	global_position = to
	# it faces you
	var look := Vector3(you.x - to.x, 0, you.z - to.z)
	if look.length() > 0.05:
		global_rotation.y = atan2(look.x, look.z)


## Unseen, right on you, with nothing in between.
func _catches() -> bool:
	var you := player.global_position
	if keep > 0.0 or distance() > CATCH or absf(you.y - global_position.y) > 1.2:
		return false
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.2, 0), you + Vector3(0, 1.0, 0), Geo.LAYER_WORLD)
	q.exclude = [body.get_rid(), player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		return false
	_halt()
	active = false
	_heart_cut = true
	if _heart:
		_heart.stop()
	caught.emit()
	return true


## The floor under `p` (its height): what a ray finds near where it stands, else the path's own.
func _floor_at(p: Vector3, path_y: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, global_position.y + 0.55, p.z), Vector3(p.x, global_position.y - 0.7, p.z), Geo.LAYER_WORLD)
	q.exclude = [body.get_rid(), player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if not hit.is_empty() else path_y


## A shut door in its way: it leans on it, knocks, and after a while the door gives. True while it stands there. (A
## door's root has its way through along its X, its width along its Z.)
func _at_door(dt: float) -> bool:
	for dr: Dictionary in doors:
		if bool(dr.open):
			continue
		var root := dr.root as Node3D
		var inv := root.global_transform.affine_inverse()
		var a := inv * global_position
		if absf(a.x) > 0.62 or absf(a.z) > 0.8 or absf(a.y) > 1.2:
			continue
		var through := false                          # (does its way go through it?)
		for i in mini(_path.size(), 6):
			var b := inv * _path[i]
			if signf(b.x) != signf(a.x) and absf(b.x) > 0.02:
				through = absf(b.z) < 1.6
				break
		if not through:
			continue
		if _door != dr:
			_door = dr
			_door_t = 0.0
		var was := _door_t
		_door_t += dt
		for blow: float in [0.4, 1.5]:
			if was < blow and _door_t >= blow:
				Terminal.current.rattle(dr)
				Snd.play_at("bag_settle_%d" % _rng.randi_range(1, 3), root.global_position + Vector3(0, 0.9, 0), 0.0, 0.7, 6.0, 40.0)
		if _door_t < DOOR_T:
			return true
		_door = {}
		ArchiveRoom.set_open(dr, true)
	return false


func _process(dt: float) -> void:
	if lens or player == null or not is_inside_tree():
		return
	var want := 0.0
	if not _heart_cut and is_visible_in_tree() and (active or armed or BagStore.in_room(store.to_local(player.global_position))):
		want = clampf((HEART_FAR - distance()) / (HEART_FAR - HEART_NEAR), 0.0, 1.0)
		if keep > 0.0 or absf(player.global_position.y - global_position.y) > 2.0:
			want *= 0.55
	_heart_k = move_toward(_heart_k, want, dt * (1.5 if want > _heart_k else 0.6))
	if _heart_k <= 0.001:
		if _heart and _heart.playing:
			_heart.stop()
		return
	if _heart == null:
		_heart = AudioStreamPlayer.new()
		_heart.bus = "SFX"
		_heart.stream = Snd.stream(HEART)
		add_child(_heart)
	if not _heart.playing and not _heart_cut:
		_heart.play()
	var k := _heart_k * _heart_k * (3.0 - 2.0 * _heart_k)
	_heart.volume_db = lerpf(HEART_QUIET_DB, HEART_DB, k) if k > 0.02 else -60.0
	_heart.pitch_scale = lerpf(1.0, HEART_PITCH, k)


func _halt() -> void:
	if _moving:
		_moving = false
		_stop_sound()
		if _moved > 0.4 and player and player.global_position.distance_to(global_position) < 16.0:
			Snd.play_at("bag_settle_%d" % _rng.randi_range(1, 3), global_position + Vector3(0, 0.8, 0), -4.0, _rng.randf_range(0.85, 1.05), 5.0, 30.0)
		_moved = 0.0


func _stop_sound() -> void:
	if _rustle and _rustle.playing:
		_rustle.stop()


## Stands it at `at` (hall coordinates, the floor) facing `yaw`.
func place(at: Vector3, yaw: float) -> void:
	global_position = store.to_global(Vector3(at.x, 0, at.z))
	rotation.y = yaw
	_path = PackedVector3Array()
	_moved = 0.0
