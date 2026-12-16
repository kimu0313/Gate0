class_name ManagerModel
extends Node3D
## The manager (관리자) as the user's model (user, 2026-12-13: "관리자 캐릭터 이걸로 바꿔줘. 몸 부위별로 나눠져 있는
## 버전이야" — a Tripo FBX of a man in a white shirt, navy tie, glasses, dark trousers and brown shoes, A-pose, no rig;
## a PSX model replaced it for a while and was taken back: "관리자 이전 에셋으로 바꿔줘 다시"). tools/make_manager_model.gd
## turns it Y-up facing -Z at HEIGHT, decimates it and skins it to BONES (its joints measured on this model) — the mesh
## only fits the joints it was made with. The player's own body (PlayerBody) is a model made the same way with its own
## joints (create's `spec`). This builds the skeleton and the skinned mesh and poses it the way OfficeNpc's
## primitive body was posed: every bone takes a local rotation relative to a NEUTRAL pose (standing, arms hanging down — identity for every bone, as OfficeNpc's
## joints are at rest), so OfficeNpc's joint rotations carry straight over. The arm bones are bound along the model's
## A-pose arm (their local -Y runs down the arm), which is what lets the neutral pose hang the arms down.
##
## Frame: feet at y 0, face toward -Z, his right toward +X (as OfficeNpc).

const MESH := "res://assets/models/npc/manager_mesh.res"
const TEX := "res://assets/models/npc/manager_%s.jpg"
const HEIGHT := 1.76

## [name, parent, joint (bind, the model's A-pose), end (bind), radius (for the weights)]
const BONES := [
	["hips", -1, Vector3(0, 0.95, 0.035), Vector3(0, 0.86, 0.035), 0.16],
	["spine", 0, Vector3(0, 1.02, 0.03), Vector3(0, 1.45, 0.035), 0.15],
	["head", 1, Vector3(0, 1.51, 0.04), Vector3(0, 1.7, 0.02), 0.085],
	["arm_l", 1, Vector3(-0.18, 1.4, 0.05), Vector3(-0.351, 1.165, 0.035), 0.05],
	["fore_l", 3, Vector3(-0.351, 1.165, 0.035), Vector3(-0.525, 0.84, -0.075), 0.045],
	["arm_r", 1, Vector3(0.18, 1.4, 0.05), Vector3(0.351, 1.165, 0.035), 0.05],
	["fore_r", 5, Vector3(0.351, 1.165, 0.035), Vector3(0.525, 0.84, -0.075), 0.045],
	["thigh_l", 0, Vector3(-0.095, 0.86, 0.035), Vector3(-0.143, 0.48, 0.04), 0.075],
	["shin_l", 7, Vector3(-0.143, 0.48, 0.04), Vector3(-0.19, 0.09, 0.05), 0.06],
	["thigh_r", 0, Vector3(0.095, 0.86, 0.035), Vector3(0.143, 0.48, 0.04), 0.075],
	["shin_r", 9, Vector3(0.143, 0.48, 0.04), Vector3(0.19, 0.09, 0.05), 0.06],
]
## The arm bones are bound along the arm (their -Y down it); the rest are bound with no rotation.
const ALIGNED := ["arm_l", "fore_l", "arm_r", "fore_r"]
## Where the hand grips (a held thing, a reach target), in the forearm's frame: down the forearm past the wrist.
const GRIP := Vector3(0, -0.36, -0.03)
## The player's own body (PlayerBody): the security guard, made by the same tool as `player`, its joints measured on it
## (`make_manager_model.gd … measure`) — kept here, not in PlayerBody, so the tool can read them without the game's
## autoloads.
const PLAYER := {
	"mesh": "res://assets/models/npc/player_mesh.res",
	"tex": "res://assets/models/npc/player_%s.jpg",
	"grip": Vector3(0, -0.36, -0.03),
	"bones": [
		["hips", -1, Vector3(0, 0.95, 0.04), Vector3(0, 0.86, 0.04), 0.16],
		["spine", 0, Vector3(0, 1.02, 0.035), Vector3(0, 1.46, 0.035), 0.15],
		["head", 1, Vector3(0, 1.52, 0.035), Vector3(0, 1.72, 0.01), 0.085],
		["arm_l", 1, Vector3(-0.19, 1.4, 0.06), Vector3(-0.368, 1.165, 0.055), 0.05],
		["fore_l", 3, Vector3(-0.368, 1.165, 0.055), Vector3(-0.535, 0.85, -0.045), 0.045],
		["arm_r", 1, Vector3(0.19, 1.4, 0.06), Vector3(0.368, 1.165, 0.055), 0.05],
		["fore_r", 5, Vector3(0.368, 1.165, 0.055), Vector3(0.535, 0.85, -0.045), 0.045],
		["thigh_l", 0, Vector3(-0.1, 0.86, 0.035), Vector3(-0.131, 0.49, 0.03), 0.075],
		["shin_l", 7, Vector3(-0.131, 0.49, 0.03), Vector3(-0.166, 0.09, 0.04), 0.06],
		["thigh_r", 0, Vector3(0.1, 0.86, 0.035), Vector3(0.131, 0.49, 0.03), 0.075],
		["shin_r", 9, Vector3(0.131, 0.49, 0.03), Vector3(0.166, 0.09, 0.04), 0.06],
	],
}

## What hunts you on 4F after the breakdown (Zombie): the user's zombie (2026-12-15, "zombie humanoid 3d model.zip"), made by the same tool as
## `zombie`; it stands with its head fallen forward to its left, its arms out from its sides.
const ZOMBIE := {
	"mesh": "res://assets/models/npc/zombie_mesh.res",
	"tex": "res://assets/models/npc/zombie_%s.jpg",
	"grip": Vector3(0, -0.3, -0.02),
	"bones": [
		["hips", -1, Vector3(0.005, 0.94, 0.035), Vector3(0.005, 0.85, 0.03), 0.16],
		["spine", 0, Vector3(0.005, 1.0, 0.035), Vector3(0.0, 1.19, 0.04), 0.15],
		["head", 13, Vector3(-0.015, 1.45, 0.03), Vector3(-0.1, 1.66, -0.02), 0.1],
		["arm_l", 13, Vector3(-0.19, 1.365, 0.05), Vector3(-0.36, 1.13, 0.022), 0.05],
		["fore_l", 3, Vector3(-0.36, 1.13, 0.022), Vector3(-0.545, 0.82, -0.045), 0.045],
		["arm_r", 13, Vector3(0.195, 1.365, 0.05), Vector3(0.357, 1.13, 0.022), 0.05],
		["fore_r", 5, Vector3(0.357, 1.13, 0.022), Vector3(0.543, 0.82, -0.05), 0.045],
		["thigh_l", 0, Vector3(-0.1, 0.84, 0.015), Vector3(-0.142, 0.47, 0.003), 0.085],
		["shin_l", 7, Vector3(-0.142, 0.47, 0.003), Vector3(-0.195, 0.15, 0.013), 0.07],
		["thigh_r", 0, Vector3(0.11, 0.84, 0.01), Vector3(0.164, 0.47, -0.003), 0.085],
		["shin_r", 9, Vector3(0.164, 0.47, -0.003), Vector3(0.21, 0.15, 0.0), 0.07],
		# (more than the others have: it is seen walking, so it has ankles, and a back that bends in two places)
		["foot_l", 8, Vector3(-0.195, 0.115, 0.015), Vector3(-0.21, 0.045, -0.15), 0.05],
		["foot_r", 10, Vector3(0.211, 0.115, 0.0), Vector3(0.222, 0.045, -0.16), 0.05],
		["chest", 1, Vector3(0.0, 1.19, 0.04), Vector3(0.0, 1.38, 0.045), 0.15],
	],
}

var skeleton: Skeleton3D
var mesh: MeshInstance3D
## Local rotations relative to neutral (identity = standing, arms down), by bone name; set them, then apply().
var rot := {}
## Scale per bone (breathing), by name.
var scl := {}
## The hips moved from where they stand (bind): sitting, bobbing as he runs.
var root_offset := Vector3.ZERO

var _bind: Array[Transform3D] = []      # each bone's bind transform, skeleton space
var _neutral_off: Array[Vector3] = []   # each bone's joint from its parent's, in the parent's neutral frame
var _global: Array[Transform3D] = []    # the posed bones (skeleton space), after apply()
var _order: Array[int] = []             # the bones, every parent before its children
## Which model (create's `spec`): the manager's by default; the player's body (PlayerBody) passes its own. Every
## model has the same eleven bones in the same order (bone_index), each its own joints (`bones`, BONES’ layout) and grip
## (`grip_at`); a model may have more after them (ZOMBIE: feet, a chest), so a bone's parent can stand later in the list.
var bones: Array = BONES
var grip_at := GRIP
var mesh_path := MESH
var tex := TEX                    # the maps, by kind (albedo, normal, roughness, metallic)
var material: Material            # instead of the plain albedo material (PlayerBody's head-hiding shader)


## The model is there (made by tools/make_manager_model.gd) and not turned off (`-- --no-tripo`).
static func available() -> bool:
	return ResourceLoader.exists(MESH) and not OS.get_cmdline_user_args().has("--no-tripo")


## `spec` (optional): {name, mesh, tex, bones, grip, material} — another model made by tools/make_manager_psx.gd.
static func create(parent: Node3D, spec := {}) -> ManagerModel:
	var m := ManagerModel.new()
	m.name = spec.get("name", "ManagerModel")
	m.bones = spec.get("bones", BONES)
	m.grip_at = spec.get("grip", GRIP)
	m.mesh_path = spec.get("mesh", MESH)
	m.tex = spec.get("tex", TEX)
	m.material = spec.get("material", null)
	parent.add_child(m)
	m._build()
	return m


static func bone_index(n: String) -> int:
	for i in BONES.size():
		if BONES[i][0] == n:
			return i
	return -1


## The bind basis of bone i: along the arm (-Y down it) for ALIGNED, else none.
func bind_basis(i: int) -> Basis:
	var b: Array = bones[i]
	if not ALIGNED.has(b[0]):
		return Basis()
	var d: Vector3 = (b[3] - b[2]).normalized()
	return Basis(Quaternion(Vector3.DOWN, d))


func bind_xform(i: int) -> Transform3D:
	return Transform3D(bind_basis(i), bones[i][2])


func _build() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	for i in bones.size():
		skeleton.add_bone(bones[i][0])
		_bind.append(bind_xform(i))
	# (parents first)
	while _order.size() < bones.size():
		for i in bones.size():
			if not _order.has(i) and (int(bones[i][1]) < 0 or _order.has(int(bones[i][1]))):
				_order.append(i)
	for i in bones.size():
		var b: Array = bones[i]
		var p: int = b[1]
		if p >= 0:
			skeleton.set_bone_parent(i, p)
			skeleton.set_bone_rest(i, _bind[p].affine_inverse() * _bind[i])
			_neutral_off.append(bind_basis(p).inverse() * (b[2] - bones[p][2]))
		else:
			skeleton.set_bone_rest(i, _bind[i])
			_neutral_off.append(Vector3.ZERO)
	skeleton.reset_bone_poses()
	var skin := Skin.new()
	for i in bones.size():
		skin.add_bind(i, _bind[i].affine_inverse())
	mesh = MeshInstance3D.new()
	mesh.name = "Body"
	mesh.mesh = load(mesh_path)
	mesh.material_override = material if material else material_for(tex)
	skeleton.add_child(mesh)
	mesh.skin = skin
	mesh.skeleton = NodePath("..")
	_global.resize(bones.size())
	apply()


static var _mats := {}


## The model's PBR material from its maps (`pattern` % albedo / normal / roughness / metallic, made by the tool).
static func material_for(pattern: String) -> StandardMaterial3D:
	if _mats.has(pattern):
		return _mats[pattern]
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(pattern % "albedo")
	m.normal_enabled = true
	m.normal_texture = load(pattern % "normal")
	m.normal_scale = 0.8
	m.roughness_texture = load(pattern % "roughness")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = 1.0
	m.metallic_texture = load(pattern % "metallic")
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.metallic = 1.0
	m.metallic_specular = 0.4
	_mats[pattern] = m
	return m


## Poses the skeleton from rot / scl / root_offset.
func apply() -> void:
	for i in _order:
		var b: Array = bones[i]
		var r: Basis = rot.get(b[0], Basis())
		if scl.has(b[0]):
			r = r.scaled_local(scl[b[0]])
		var p: int = b[1]
		var g: Transform3D
		if p < 0:
			g = Transform3D(r, b[2] + root_offset)
		else:
			var pg := _global[p]
			g = Transform3D(pg.basis * r, pg.origin + pg.basis * _neutral_off[i])
		_global[i] = g
		# the bone's pose is local to its parent's; its global pose here is in its neutral frame, the skin binds it in
		# its bind frame (the arms along the arm): pose = parent⁻¹ · global
		var local := g if p < 0 else _global[p].affine_inverse() * g
		skeleton.set_bone_pose_position(i, local.origin)
		skeleton.set_bone_pose_rotation(i, local.basis.get_rotation_quaternion())
		skeleton.set_bone_pose_scale(i, local.basis.get_scale())


## Bone `n`'s posed transform in this node's space (after apply()).
func bone_global(n: String) -> Transform3D:
	return _global[index_of(n)]


## Bone `n` in this model's own list (bone_index knows only the eleven every model has).
func index_of(n: String) -> int:
	for i in bones.size():
		if bones[i][0] == n:
			return i
	return -1


## The leg on `side` (-1 left, 1 right) with its ankle at `ankle` (this node's space), the knee toward `pole`, the foot
## turned `foot` (this node's space; identity = flat, as it was bound): sets rot for the thigh, the shin and the foot. The
## hips must be posed (apply() first, then this for both legs, then apply() again). Only for a model with feet.
func leg(side: int, ankle: Vector3, pole: Vector3, foot: Basis) -> void:
	var s := "_l" if side < 0 else "_r"
	var it := index_of("thigh" + s)
	var hips: Transform3D = _global[int(bones[it][1])]
	var hip := hips.origin + hips.basis * _neutral_off[it]
	var u0 := _neutral_off[index_of("shin" + s)]
	var f0 := _neutral_off[index_of("foot" + s)]
	var l1 := u0.length()
	var l2 := f0.length()
	var to := ankle - hip
	var d := clampf(to.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.999)
	var dir := to.normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var out := (pole - dir * pole.dot(dir)).normalized()
	var knee := hip + dir * a + out * h
	var hinge := dir.cross(out).normalized()
	var tg := _leg_frame((knee - hip).normalized(), hinge) * _leg_frame(u0.normalized(), Vector3.RIGHT).inverse()
	var sg := _leg_frame((hip + dir * d - knee).normalized(), hinge) * _leg_frame(f0.normalized(), Vector3.RIGHT).inverse()
	rot["thigh" + s] = (hips.basis.orthonormalized().inverse() * tg).orthonormalized()
	rot["shin" + s] = (tg.inverse() * sg).orthonormalized()
	rot["foot" + s] = (sg.inverse() * foot).orthonormalized()


## The frame of a limb going `down`, bending about `hinge`.
static func _leg_frame(down: Vector3, hinge: Vector3) -> Basis:
	var y := -down
	var x := (hinge - y * hinge.dot(y)).normalized()
	return Basis(x, y, x.cross(y))


## Where the hand on `side` (-1 left, 1 right) grips, in this node's space (after apply()).
func grip(side: int) -> Vector3:
	return _global[bone_index("fore_l" if side < 0 else "fore_r")] * grip_at


## Bends the arm on `side` so its grip reaches `target` (this node's space), the elbow out toward `pole`; sets rot for
## the arm and forearm (call after the spine is posed: apply() first, then reach(), then apply() again). `twist` turns
## the forearm about itself (the palm down for a mouse).
func reach(side: int, target: Vector3, pole: Vector3, twist := 0.0) -> void:
	var arm := "arm_l" if side < 0 else "arm_r"
	var fore := "fore_l" if side < 0 else "fore_r"
	var ia := bone_index(arm)
	var spine: Transform3D = _global[bones[ia][1]]
	var s := spine.origin + spine.basis * _neutral_off[ia]
	var l1 := _neutral_off[bone_index(fore)].length()
	var l2 := grip_at.length()
	var to := target - s
	var d := clampf(to.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.005)
	var dir := to.normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var side_v := (pole - dir * pole.dot(dir))
	if side_v.length() < 0.001:
		side_v = Vector3.BACK - dir * dir.z
	side_v = side_v.normalized()
	var e := s + dir * a + side_v * h
	var t := s + dir * d
	var u := (e - s).normalized()
	var f := (t - e).normalized()
	# the upper arm's frame: -Y down it; it bends at the elbow about +X toward -Z (as OfficeNpc's elbows do)
	var y := -u
	var bend := f - u * f.dot(u)
	var z := -bend.normalized() if bend.length() > 0.001 else spine.basis.z
	var x := y.cross(z).normalized()
	z = x.cross(y).normalized()
	var arm_g := Basis(x, y, z)
	rot[arm] = (spine.basis.orthonormalized().inverse() * arm_g).orthonormalized()
	var ang := u.angle_to(f)
	# the grip is a little forward of the forearm's line (grip_at.z): bend that much less
	ang -= atan2(-grip_at.z, -grip_at.y)
	rot[fore] = Basis(Vector3.RIGHT, ang) * Basis(Vector3.UP, twist)
