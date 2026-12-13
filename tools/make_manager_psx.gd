extends SceneTree
## Makes the manager's in-game model (ManagerModel) from a Mixamo-rigged FBX (user, 2026-12-13: "관리자 모델을 바꾸고
## 싶어 … 와이셔츠에 넥타이 하고있는 캐릭터 에셋으로 관리자 교체 해줘" with Characters_psx_1.2.zip — its
## Models/Rig/Male/Character_Male_36.fbx, a low-poly PSX-style man in a white shirt, grey tie, black trousers and shoes,
## 1,338 triangles, one 512 px texture in Textures/Character_Male_36.png):
##   godot --headless --path . --script res://tools/make_manager_psx.gd -- <rigged fbx> <texture png> [out dir] [name]
##   godot --headless --path . --import
## It poses the mesh at the rig's rest (its A-pose) through the FBX's own skin, turns it to face -Z (his right toward +X)
## with its feet at y 0, scales it to ManagerModel.HEIGHT, folds the rig's weights onto ManagerModel's eleven bones (MAP:
## fingers into the forearm, shoulders into the spine, the neck into the head) and saves ManagerModel.MESH and the
## albedo (ManagerModel.TEX). It prints the BONES table (the joints read off the rig) and GRIP to put into
## manager_model.gd: the mesh only fits the joints it was made with. `name` (default manager) names the files
## (<name>_mesh.res, <name>_albedo.png in `out dir`, default assets/models/npc): the player's body is made the same way
## (PlayerBody: Character_18_Police = player, Character_09 = player_casual) and its tables go into player_body.gd.

const PREFIX := "mixamorig_"
const HAND := 0.18
const PALM := 0.07


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var fbx: String = args[0]
	var tex: String = args[1]
	var dir: String = args[2] if args.size() > 2 else "res://assets/models/npc"
	var nm: String = args[3] if args.size() > 3 else "manager"
	var out_mesh := dir.path_join(nm + "_mesh.res")
	var out_tex := dir.path_join(nm + "_albedo.png")
	var doc := FBXDocument.new()
	var st := FBXState.new()
	if doc.append_from_file(fbx, st) != OK:
		push_error("cannot read " + fbx)
		quit(1)
		return
	var root := doc.generate_scene(st)
	var sk: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var skin := mi.skin
	var a := mi.mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var vb: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var vw: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var per := vb.size() / pos.size()
	# each bind: its skeleton bone, and the matrix that takes a vertex to where the rest pose puts it
	var bind_xf: Array[Transform3D] = []
	var bind_to: PackedInt32Array = []
	for i in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0:
			b = sk.find_bone(skin.get_bind_name(i))
		bind_xf.append(sk.get_bone_global_rest(b) * skin.get_bind_pose(i))
		bind_to.append(_target(sk.get_bone_name(b)))
	# the joints (rig rest, skeleton space)
	var j := func(n: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(PREFIX + n)).origin
	var hips: Vector3 = j.call("Hips")
	# posed at rest
	var rest := PackedVector3Array()
	var rn := PackedVector3Array()
	rest.resize(pos.size())
	rn.resize(pos.size())
	var lo := INF
	var hi := -INF
	for vi in pos.size():
		var p := Vector3.ZERO
		var n := Vector3.ZERO
		var tw := 0.0
		for k in per:
			var w := vw[vi * per + k]
			if w <= 0.0:
				continue
			var xf := bind_xf[vb[vi * per + k]]
			p += (xf * pos[vi]) * w
			n += (xf.basis * nrm[vi]) * w
			tw += w
		rest[vi] = p / tw
		rn[vi] = n.normalized()
		lo = minf(lo, rest[vi].y)
		hi = maxf(hi, rest[vi].y)
	var s := ManagerModel.HEIGHT / (hi - lo)
	# turned round (the rig faces +Z, his left toward +X): face -Z, his right toward +X
	var to_game := func(p: Vector3) -> Vector3: return Vector3(-(p.x - hips.x), p.y - lo, -(p.z - hips.z)) * s
	for vi in pos.size():
		rest[vi] = to_game.call(rest[vi])
		rn[vi] = Vector3(-rn[vi].x, rn[vi].y, -rn[vi].z)
	# the weights, folded onto ManagerModel's bones
	var nb := ManagerModel.BONES.size()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(pos.size() * 4)
	weights.resize(pos.size() * 4)
	var count := PackedInt32Array()
	count.resize(nb)
	for vi in pos.size():
		var acc := {}
		for k in per:
			var w := vw[vi * per + k]
			if w <= 0.0:
				continue
			var t := bind_to[vb[vi * per + k]]
			acc[t] = acc.get(t, 0.0) + w
		var ws := []
		for t: int in acc:
			ws.append([acc[t], t])
		ws.sort_custom(func(x, y): return x[0] > y[0])
		ws = ws.slice(0, 4)
		var tot := 0.0
		for w in ws:
			tot += w[0]
		for k in 4:
			bones[vi * 4 + k] = ws[k][1] if k < ws.size() else 0
			weights[vi * 4 + k] = ws[k][0] / tot if k < ws.size() else 0.0
		count[ws[0][1]] += 1
	for i in nb:
		print("  %-8s %d" % [ManagerModel.BONES[i][0], count[i]])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = rest
	arr[Mesh.ARRAY_NORMAL] = rn
	arr[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]
	arr[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
	arr[Mesh.ARRAY_BONES] = bones
	arr[Mesh.ARRAY_WEIGHTS] = weights
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	print("%d vertices, %d triangles, scale %.4f" % [rest.size(), (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, s])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_mesh.get_base_dir()))
	print("mesh -> ", ResourceSaver.save(am, out_mesh))
	var img := Image.load_from_file(tex)
	print("albedo %dx%d -> %d" % [img.get_width(), img.get_height(), img.save_png(ProjectSettings.globalize_path(out_tex))])
	# the joint table for ManagerModel.BONES
	var g := func(n: String) -> Vector3: return to_game.call(j.call(n))
	# the fingertips and the palm: the rig's middle finger, or (a rig with no finger bones: the 33-bone ones) the hand
	# carried on along the forearm by HAND (wrist to fingertip) / PALM (wrist to the palm's middle)
	var has_fingers := sk.find_bone(PREFIX + "RightHandMiddle4") >= 0
	var tip_of := func(side: String) -> Vector3:
		if has_fingers:
			return g.call(side + "HandMiddle4")
		var w: Vector3 = g.call(side + "Hand")
		return w + (w - g.call(side + "ForeArm")).normalized() * HAND
	var palm_of := func(side: String) -> Vector3:
		if has_fingers:
			return (g.call(side + "Hand") + g.call(side + "HandMiddle1")) * 0.5
		var w: Vector3 = g.call(side + "Hand")
		return w + (w - g.call(side + "ForeArm")).normalized() * PALM
	var rows := [
		["hips", -1, g.call("Hips"), g.call("Hips") + Vector3(0, -0.09, 0), 0.16],
		["spine", 0, g.call("Spine"), g.call("Neck"), 0.15],
		["head", 1, g.call("Neck"), g.call("HeadTop_End"), 0.085],
		["arm_l", 1, g.call("LeftArm"), g.call("LeftForeArm"), 0.05],
		["fore_l", 3, g.call("LeftForeArm"), tip_of.call("Left"), 0.045],
		["arm_r", 1, g.call("RightArm"), g.call("RightForeArm"), 0.05],
		["fore_r", 5, g.call("RightForeArm"), tip_of.call("Right"), 0.045],
		["thigh_l", 0, g.call("LeftUpLeg"), g.call("LeftLeg"), 0.075],
		["shin_l", 7, g.call("LeftLeg"), g.call("LeftFoot"), 0.06],
		["thigh_r", 0, g.call("RightUpLeg"), g.call("RightLeg"), 0.075],
		["shin_r", 9, g.call("RightLeg"), g.call("RightFoot"), 0.06],
	]
	print("const BONES := [")
	for r: Array in rows:
		print("\t[\"%s\", %d, %s, %s, %s]," % [r[0], r[1], _v(r[2]), _v(r[3]), r[4]])
	print("]")
	# the grip: the palm (between the wrist and the middle knuckle), down the right forearm
	var elbow: Vector3 = g.call("RightForeArm")
	var tip: Vector3 = tip_of.call("Right")
	var palm: Vector3 = palm_of.call("Right")
	print("const GRIP := Vector3(0, %.3f, -0.02)" % -(palm - elbow).dot((tip - elbow).normalized()))
	quit()


## Which of ManagerModel's bones a rig bone's weight goes to.
static func _target(rig: String) -> int:
	var n := rig.trim_prefix(PREFIX)
	var side := "_l" if n.begins_with("Left") else ("_r" if n.begins_with("Right") else "")
	var part := n.trim_prefix("Left").trim_prefix("Right")
	var ours := "spine"
	if n == "Hips":
		ours = "hips"
	elif n.begins_with("Neck") or n.begins_with("Head"):
		ours = "head"
	elif part == "Arm":
		ours = "arm" + side
	elif part == "ForeArm" or part.begins_with("Hand"):
		ours = "fore" + side
	elif part == "UpLeg":
		ours = "thigh" + side
	elif part == "Leg" or part.begins_with("Foot") or part.begins_with("Toe"):
		ours = "shin" + side
	return ManagerModel.bone_index(ours)


static func _v(v: Vector3) -> String:
	return "Vector3(%.3f, %.3f, %.3f)" % [v.x, v.y, v.z]
