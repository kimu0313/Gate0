class_name Peeker
extends Node3D
## The records room's peeking figure (user, 2026-12-13, with their picture of a bald brown head and two hands peeking
## round a straight edge: "플레이어가 [자료실] 문 열었을때 책장쪽 맨 뒤에 이 그림이 뺴꼼 보이게 해줘. 그리고 가까이 갔을때
## 옆으로 샥! 하면서 사라지게 해줘"; then "자료실에 이거 왜 안나와"): the picture as a cut-out
## (assets/textures/level/peek_face.png, made by tools/make_peek_tex.gd) standing at the far end of the pallet rack on
## the shelving's side of the middle aisle, its straight edge just off the rack's last upright and turned to face the
## door, so from the doorway a face looks out from behind the rack at the back of the room, a hand on its corner.
## Come within TRIGGER of it and it whips sideways in behind the rack (SLIDE in SLIDE_TIME, a swish) and is gone.
## Once per game: Game flag "peek_seen" (kept into Wake, so it does not come back there).
## The moment it is gone, bare feet run off (user: "자료실에서 그 이상한 사람 사라지고 바로 이 음원 속도 5배 빠르게 한거
## 나오게 해줘" — freesound_community-01-10-footsteps-tile-male-barefoot-slow-pace-33546.mp3 at 5x, pitch and all:
## assets/audio/sfx/peek_run.wav, 6.5 s, from just before its first step): the sound moves along `run` (the parent's
## space), round behind the shelving, over the clip's length.
##
## Its origin is the foot of the straight edge; its +Z faces the way it is seen from. Unshaded and a little dim
## (SHADE): the room is dark but for the desk lamps, and it must still show from the door.

const TEX := "res://assets/textures/level/peek_face.png"
const EDGE_U := 0.8463                              # where the picture's straight edge runs (make_peek_tex.gd prints it)
const ASPECT := 605.0 / 1123.0                      # the picture's width / height
const HEIGHT := 1.05                                # the picture in the room (its head about 0.55 m: a little big, so it reads from the door)
const HEAD_V := 0.365                               # the head's middle, down the picture (0 = top)
const TRIGGER := 6.0                                # how near you come before it goes
const SLIDE := 0.8
const SLIDE_TIME := 0.13
const SHADE := 0.9
const RUN_SOUND := "peek_run"
const RUN_DB := 8.0
const RUN_TIME := 6.5                                # the clip's length: the steps move along `run` over it

var _quad: MeshInstance3D
var _gone := false
var _run := PackedVector3Array()


## Puts one into `parent`: its straight edge on the floor at `edge_at`, facing `face_to` (both in `parent`'s space),
## the head's middle at `head_y`; `run` = where its footsteps go once it is gone (the parent's space; the first point
## where they start). Nothing if it has been seen already this game.
static func create(parent: Node3D, edge_at: Vector3, face_to: Vector3, head_y: float, run := PackedVector3Array()) -> Peeker:
	if Game.flag("peek_seen"):
		return null
	var p := Peeker.new()
	p.name = "Peeker"
	p._run = run
	parent.add_child(p)
	p.position = Vector3(edge_at.x, 0.0, edge_at.z)
	var d := face_to - edge_at
	p.rotation.y = atan2(d.x, d.z)                    # its +Z toward face_to
	var w := HEIGHT * ASPECT
	var q := QuadMesh.new()
	q.size = Vector2(w, HEIGHT)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = load(TEX)
	m.albedo_color = Color(SHADE, SHADE, SHADE)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.45
	m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.disable_fog = true                              # (the haze over 11 m left it a dark smudge from the door)
	p._quad = MeshInstance3D.new()
	p._quad.mesh = q
	p._quad.material_override = m
	p._quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(p._quad)
	# the picture's straight edge on the origin; the head's middle at head_y
	p._quad.position = Vector3((0.5 - EDGE_U) * w, head_y + (HEAD_V - 0.5) * HEIGHT, 0.0)
	return p


func _process(_dt: float) -> void:
	if _gone:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or not cam.current:
		return
	var at := global_position + Vector3(0, _quad.position.y, 0)
	var flat := cam.global_position - at
	flat.y = 0.0
	if flat.length() > TRIGGER:
		return
	_go()


## In behind the rack: a quick sideways whip along its own +X (the straight edge's side), a swish, then hidden.
func _go() -> void:
	_gone = true
	Game.set_flag("peek_seen")
	var at := global_position + Vector3(0, _quad.position.y, 0)
	Snd.play_at("peek_swish", at, -4.0, randf_range(0.95, 1.05), 4.0, 22.0)
	var to := _quad.position + Vector3(SLIDE, 0, 0)
	var tw := create_tween()
	tw.tween_property(_quad, "position", to, SLIDE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): visible = false)
	tw.tween_callback(_run_off)
	tw.tween_interval(RUN_TIME + 0.5)
	tw.tween_callback(queue_free)


## Bare feet running off behind the shelving: the sped-up steps, their source carried along `_run` (evenly by length)
## over RUN_TIME.
func _run_off() -> void:
	var par := get_parent() as Node3D
	var pts := PackedVector3Array()
	for q in _run:
		pts.append(par.to_global(q))
	if pts.is_empty():
		pts.append(global_position + Vector3(0, 0.3, 0))
	var p := Snd.play_at(RUN_SOUND, pts[0], RUN_DB, 1.0, 6.0, 30.0)
	if p == null or pts.size() < 2:
		return
	var total := 0.0
	for k in range(1, pts.size()):
		total += pts[k].distance_to(pts[k - 1])
	var tw := p.create_tween()
	for k in range(1, pts.size()):
		tw.tween_property(p, "global_position", pts[k], RUN_TIME * pts[k].distance_to(pts[k - 1]) / maxf(total, 0.01))
