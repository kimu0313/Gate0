class_name OfficeNpc
extends Node3D
## The facilities manager (관리자), waiting at the CCTV room's console in the office (Shift1.BOSS_AT — user: "관리자 cctv실
## 안에 앉아있는걸로"; he sat at a desk in the north arm before) to hand the night over to the new hire
## (user: "관리실안 사무실 책상 어딘가에 공항직원 상사가 플레이어에게 인수인계를 해 주기 위해 앉아있어 … 그 npc와는 e키를
## 눌러서 대화 할 수 있어"; his name and lines from the user, 2026-11-05: polite, tired, and evasive about what the night
## is like). Built from primitives like the rest of the office: a man in a navy uniform jacket over a pale blue shirt,
## tie pulled loose, staff card on a lanyard, glasses, slumped back in an office chair with his right hand on the mouse
## and his left on his knee. He breathes, works the mouse, now and then sighs; he looks up at you while he talks, and
## away when he does not know how to put it.
##
## [E] on him: he talks, one line a press (player-paced subtitles, "npc" with his name; no sound — user: "말소리 없애줘");
## the first time through, LINES; after that AGAIN. Once he has gone to rest he lies asleep on the night-duty room's bed
## (create_asleep — user: "관리실 나갔다 들어오면 관리자는 숙직실 침대 위에 누워있게"), and [E] on him only gets a snore
## (SNORE). Local frame: seated he faces -Z (his desk), feet on the floor at y 0; asleep he lies on his back along +X
## (his head that way) on whatever is at y 0.

signal started                    # the first [E] on him: the talk has begun
signal line_said(i: int)          # he has just said LINES[i] (the story hands things over on some: FILE_LINE, RADIO_LINE)
signal finished                   # the first talk is over (every line of LINES heard)

const NAME := "관리자"
## The handover, the first time you speak to him (the user's lines, as written — rewritten 2026-11-06, again 2026-12-04;
## their stage directions "(파일을 건네주며)" / "(무전기를 건네주며)" are the hand-overs on FILE_LINE / RADIO_LINE).
const LINES := [
	"아, 오늘부터 근무하시는 분 맞으시죠?",
	"...시간 딱 맞춰 오셨네요.",
	"보통 첫날에는 조금 일찍 오시던데.",
	"뭐, 늦으신 건 아니니까요.",
	"저는 야간 시설관리 담당자입니다. 간단하게 업무 설명부터 드릴게요.",
	"공항 내부를 순찰하면서 시설에 이상이 없는지 확인하시면 됩니다.",
	"고장 난 시설이나 특이사항이 있으면...",
	"여기에 정리해서 관리실로 보고해 주시면 되고요.",
	"순찰하시기 전에 지침서는 꼭 한번 읽어보세요.",
	"야간 근무 시 주의사항도 적혀 있습니다.",
	"조금 이해가 안 되는 내용도 있을 텐데, 일단 적힌 대로만 해주시면 됩니다.",
	"손전등이랑 작업복은 저쪽에 있고, 지침서는 자료실에 있습니다.",
	"그리고 근무 중에는 외부 이용객과 마주칠 일이 있을 수도 있는데...",
	"그런 경우는 거의 없지만, 혹시 마주치시면 반드시 지침서에 적힌 대로 행동해 주세요.",
	"...네? 외부 이용객이요?",
	"아, 첫날이니 별일 없을 겁니다. 너무 신경 쓰지 마세요.",
	"시설에 문제가 생기거나 도움이 필요하시면 이걸로 관리실에 연락해 주세요.",
	"물론... 연락이 항상 되는 건 아니지만요.",
	"뭐, 나머지는 근무하시면서 천천히 익히시면 됩니다.",
	"그럼 저는 숙직실에 있을 테니까, 준비되시면 근무 시작하세요.",
]
## The lines he looks away on (he trails off, or does not know how to put it — my pick, not the user's).
const LOOK_AWAY := [12, 14, 17]
## A sigh now and then as he talks (user: "관리자와 대화 할때 … 이 음원의 처음 2초 부분만 나오게 해줘. 대사 세줄에 이 음원2초",
## with freesound_community-man-sighing-68824.mp3): the clip's first SIGH_LEN s, from his head, on his 1st, 4th, 7th …
## line (every SIGH_EVERY lines he says, whichever talk it is; not his snores).
const SIGH := "npc_sigh"
const SIGH_EVERY := 3
const SIGH_LEN := 2.0
const SIGH_DB := 8.0
var _said := 0
## The line he hands you the file on ("(파일을 건네주며) 여기에 정리해서 관리실로 보고해 주시면 되고요.").
const FILE_LINE := 7
## The line he hands you the radio on ("(무전기를 건네주며) 시설에 문제가 생기거나…").
const RADIO_LINE := 16
## Afterwards, while he is still at his desk.
const AGAIN := [
	"준비되시면 근무 시작하세요.",
]
## Asleep on the night-duty room's bed (user: "누워있는 관리자에게 말 걸면 그냥 ...드르렁 이런 대사로").
const SNORE := [
	"...드르렁",
	"...드르렁... 쿠울...",
	"...음... 드르렁",
]
const SKIN := Color(0.78, 0.6, 0.48)

var talked := false               # LINES heard to the end
var asleep := false               # lying on the night-duty room's bed (create_asleep)
var hud: Hud                      # (set by the story) to clear his line when he stops
var talking := false
var use: Interactable
var _line := -1
var _again := 0
var _look := 0.0                  # 0 the screen .. 1 you (eased)
var _look_want := 0.0
var _t := 0.0
var _head: Node3D
var _upper: Node3D
var _hand_r: Node3D
var _hand_r_base := Vector3.ZERO
signal arrived                    # (standing) at the end of run_path
var standing := false             # on his feet (create_standing): runs, stops, talks
var lines_custom: Array = []      # (standing) what he says, one a press (say_lines)
var _body: Node3D                 # (standing) everything above the floor: it bobs as he runs
var _legs: Array = []             # (standing) [hip, knee] left, right
var _arms: Array = []             # (standing) [shoulder, elbow] left, right
var _path: Array[Vector3] = []    # (standing) where he is running to, in his parent's space
var _speed := 0.0                 # (standing) the pace run_path asked for
var _cur := 0.0                   # (standing) his speed now: he picks up speed and brakes into a stop (no dead halts)
var _heading := Vector3.ZERO      # (standing) the way he is moving, turned smoothly (he swings round corners)
var _phase := 0.0
var _run := 0.0                   # 0 standing .. 1 running (follows his speed)
var _brake := 0.0                 # (standing) 0 .. 1 caught in a hard stop: leaning back, knees giving, settling after
var _lean := 0.0                  # (standing) the upper body's pitch, on a spring so it rocks back and settles
var _lean_v := 0.0
var _puff := 0.0                  # (standing) out of breath after a sprint (dies away over seconds)
var _skid_step := false           # (standing) the planted step at the end of a hard stop is still to come
## (standing) getting going / the stop he plans / the hardest he can stop when the spot comes up too soon (a skid)
const RUN_ACCEL := 14.0
const RUN_BRAKE := 11.0
const RUN_BRAKE_MAX := 26.0
var _hold := 0.0                  # (standing) 0 arm down .. 1 holding something out to you (eased)
var _hold_want := 0.0
var _held: Node3D                 # (standing) what he holds out (hold)
## The user's model (ManagerModel), when it is there: posed every frame from the joints below, which then carry no
## meshes of their own (the primitive body is the fallback, and `-- --no-tripo`).
var _model: ManagerModel
## (seated, model) where his right hand rests on the mouse and his left on his knee, in his own space
const SEAT_MOUSE := Vector3(0.2, 0.9, -0.45)
const SEAT_KNEE := Vector3(-0.12, 0.64, -0.24)
const SEAT_KNEE_R := Vector3(0.13, 0.65, -0.25)     # (his right hand comes off the mouse onto his knee as he turns)
## (seated) when he turns to you he swivels round in his chair where it stands, chair and all (user: "그냥 고개
## 돌아가는거 말고 의자랑 몸 전체가 돌아가게", then "의자 뒤로 빼고 말하는게 아니라 그냥 회전만 해도돼": no rolling back; his
## head holds still): the most he turns, how much of the way round to you he turns
const SWIVEL_MAX := 2.4
const SWIVEL_SHARE := 1.0
var _chair: Node3D                # (seated) his chair (set_chair)
var _swivel: Node3D               # ... and its seat and back, which turn with him
var _seat_xf := Transform3D()     # where he sits facing the screens (global), and where the chair stands
var _chair_xf := Transform3D()
var _creaked := false


static func create(parent: Node3D, pos: Vector3, rot_y: float) -> OfficeNpc:
	var n := OfficeNpc.new()
	n.name = "OfficeNpc"
	parent.add_child(n)
	n.position = pos
	n.rotation.y = rot_y
	n._build()
	return n


## Him asleep, on his back along local +X (his head that way), on a surface at local y 0 (`pos` in `parent`).
static func create_asleep(parent: Node3D, pos: Vector3, rot_y: float) -> OfficeNpc:
	var n := OfficeNpc.new()
	n.name = "OfficeNpcAsleep"
	n.asleep = true
	n.talked = true
	parent.add_child(n)
	n.position = pos
	n.rotation.y = rot_y
	n._build_asleep()
	return n


## Him on his feet (user: "자료실에서 지침서를 얻으면 우측에서 관리자가 뛰어와서 말을 걸어"): standing at `pos` in
## `parent`, facing -Z turned by `rot_y`; run_path() runs him along points (arms pumping, footsteps), arrived when he
## stops; say_lines() makes him talk (the first line at once, then one a press).
static func create_standing(parent: Node3D, pos: Vector3, rot_y: float) -> OfficeNpc:
	var n := OfficeNpc.new()
	n.name = "OfficeNpcStanding"
	n.standing = true
	n.talked = true
	parent.add_child(n)
	n.position = pos
	n.rotation.y = rot_y
	n._build_standing()
	return n


## Runs along `points` (in his parent's space) at `speed`; `arrived` when he is at the last. Calling it again while
## he runs only changes where he is going: his speed carries on (he brakes into the last point, never halts dead).
func run_path(points: Array, speed := 3.6) -> void:
	_path = []
	for p: Vector3 in points:
		_path.append(p)
	_speed = speed


## (Standing) still on his way somewhere (run_path not yet arrived).
func moving() -> bool:
	return not _path.is_empty()


## (Standing) holds `item` out to you in his right hand (its frame: front +Z toward you, top +Y), until release().
func hold(item: Node3D) -> void:
	release()
	var el: Node3D = _arms[1][1]
	if _model:
		var at := BoneAttachment3D.new()
		_model.skeleton.add_child(at)
		at.bone_name = "fore_r"
		at.add_child(item)
		item.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)), ManagerModel.GRIP + Vector3(0, 0.02, -0.03))
		_held = at
		_hold_want = 1.0
		return
	el.add_child(item)
	# in the forearm's frame once the arm is raised: -Y runs out toward you, -Z is up
	item.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)), Vector3(0, -0.34, -0.05))
	_held = item
	_hold_want = 1.0


## (Standing) whatever he held out is gone (handed over); the arm goes down.
func release() -> void:
	if _held:
		_held.queue_free()
		_held = null
	_hold_want = 0.0


## Starts talking: `lines` one a press, the first now.
func say_lines(lines: Array) -> void:
	lines_custom = lines.duplicate()
	_line = -1
	use.enabled = true
	_press()


func _build_standing() -> void:
	var m := _mats()
	_body = Node3D.new()
	add_child(_body)
	var hips := Node3D.new()
	_body.add_child(hips)
	hips.position = Vector3(0, 0.95, 0)
	Geo.box(hips, Vector3(0, 0.0, 0.0), Vector3(0.34, 0.2, 0.22), m.trousers, false)
	for side: float in [-1.0, 1.0]:
		var hip := Node3D.new()
		hips.add_child(hip)
		hip.position = Vector3(side * 0.1, -0.06, 0)
		_limb(hip, Vector3.ZERO, Vector3(0, -0.43, 0), 0.07, m.trousers)
		var knee := Node3D.new()
		hip.add_child(knee)
		knee.position = Vector3(0, -0.43, 0)
		_limb(knee, Vector3.ZERO, Vector3(0, -0.4, 0), 0.058, m.trousers)
		Geo.box(knee, Vector3(0, -0.42, -0.05), Vector3(0.1, 0.08, 0.26), m.shoe, false)
		_legs.append([hip, knee])
	_upper = Node3D.new()
	hips.add_child(_upper)
	_upper.position = Vector3(0, 0.06, 0)
	Geo.box(_upper, Vector3(0, 0.28, 0.0), Vector3(0.38, 0.54, 0.22), m.jacket, false)
	Geo.box(_upper, Vector3(0, 0.34, -0.112), Vector3(0.12, 0.4, 0.012), m.shirt, false)
	var tie := Geo.box(_upper, Vector3(0.015, 0.31, -0.12), Vector3(0.05, 0.34, 0.006), m.tie, false)
	tie.rotation.z = 0.08
	Geo.box(_upper, Vector3(0, 0.53, -0.07), Vector3(0.16, 0.05, 0.1), m.shirt, false)
	Geo.box(_upper, Vector3(-0.06, 0.39, -0.124), Vector3(0.012, 0.28, 0.004), m.lanyard, false)
	Geo.box(_upper, Vector3(-0.06, 0.23, -0.128), Vector3(0.07, 0.1, 0.004), m.card, false)
	for side: float in [-1.0, 1.0]:
		Geo.sphere(_upper, Vector3(side * 0.21, 0.5, 0.0), 0.075, m.jacket)
		var sh := Node3D.new()
		_upper.add_child(sh)
		sh.position = Vector3(side * 0.225, 0.49, 0.0)
		_limb(sh, Vector3.ZERO, Vector3(side * 0.02, -0.29, 0), 0.055, m.jacket)
		var el := Node3D.new()
		sh.add_child(el)
		el.position = Vector3(side * 0.02, -0.29, 0)
		_limb(el, Vector3.ZERO, Vector3(0, -0.27, 0), 0.045, m.jacket)
		Geo.box(el, Vector3(0, -0.31, 0), Vector3(0.06, 0.09, 0.04), m.skin, false)
		_arms.append([sh, el])
	Geo.cyl(_upper, Vector3(0, 0.6, 0.0), 0.055, 0.1, m.skin)
	_head = Node3D.new()
	_upper.add_child(_head)
	_head.position = Vector3(0, 0.63, 0.0)
	_build_head(_head, m, false)
	if ManagerModel.available():
		for mi in _body.find_children("*", "GeometryInstance3D", true, false):
			(mi as GeometryInstance3D).visible = false
		_model = ManagerModel.create(self)
	use = Interactable.create(self, Vector3(0, 1.0, 0), Vector3(0.6, 1.8, 0.5), "대화하기", Callable())
	use.press_sound = ""
	use.callback = _press
	use.enabled = false


## Running along _path (or standing, catching his breath, his head toward you). He picks up speed and brakes into the
## end of his path — a skid when it comes up too soon — instead of halting dead; his stride follows his speed (it
## shortens as he slows, so his legs never freeze mid-stride); he swings round corners; a hard stop throws his weight
## back onto a braced front leg, his knees give and he rocks back up out of it (_lean on a spring); his steps go on
## through the stop to a last planted one, and he is out of breath for a while after a sprint.
func _process_standing(delta: float, player: Node3D) -> void:
	var running := not _path.is_empty()
	var was := _cur
	if running:
		# how far there is still to go: he brakes to be at rest at the end
		var remain := 0.0
		var from := position
		for p: Vector3 in _path:
			remain += Vector2(p.x - from.x, p.z - from.z).length()
			from = p
		var want := minf(_speed, maxf(sqrt(2.0 * RUN_BRAKE * remain), 0.35))
		if want >= _cur:
			_cur = move_toward(_cur, want, RUN_ACCEL * delta)
		else:
			var need := _cur * _cur / maxf(2.0 * remain, 0.001)
			_cur = move_toward(_cur, want, clampf(need, RUN_BRAKE, RUN_BRAKE_MAX) * delta)
		var step := _cur * delta
		while step > 0.0 and not _path.is_empty():
			var target: Vector3 = _path[0]
			var to := target - position
			to.y = 0.0
			var dist := to.length()
			var last := _path.size() == 1
			if last and dist <= step:
				position = Vector3(target.x, position.y, target.z)
				_path.pop_front()
				arrived.emit()
				break
			if not last and dist < 0.5:              # round the corner without stopping at it
				_path.pop_front()
				continue
			var dir := to / maxf(dist, 0.0001)
			if _heading == Vector3.ZERO or dist < 0.6:
				_heading = dir
			else:
				_heading = _heading.rotated(Vector3.UP, _heading.signed_angle_to(dir, Vector3.UP) * minf(1.0, delta * 9.0))
			position += _heading * minf(step, dist)
			step = 0.0
		if _heading != Vector3.ZERO:
			rotation.y = lerp_angle(rotation.y, atan2(-_heading.x, -_heading.z), minf(1.0, delta * 12.0))
	else:
		_cur = 0.0
	# a hard stop: how hard he is braking now, at speed; it eases in fast and out slowly once he stands
	var decel := maxf(0.0, was - _cur) / maxf(delta, 0.0001)
	var hard := clampf(decel / RUN_BRAKE, 0.0, 1.0) * clampf((was - 2.0) / 3.0, 0.0, 1.0)
	if hard > _brake:
		_brake = move_toward(_brake, hard, delta * 8.0)
	else:
		_brake = move_toward(_brake, hard, delta * (3.0 if running else 0.9))
	# steps with his stride; heavier while he brakes; one last planted step as he comes to rest from a hard stop
	var before := floori(_phase / PI)
	_phase += delta * _cur * 2.7
	if floori(_phase / PI) != before:
		_step_sound(-3.0 + 2.0 * _brake, randf_range(0.94, 1.04) - 0.08 * _brake)
	if _brake > 0.5 and running:
		_skid_step = true
	elif _skid_step and not running:
		_skid_step = false
		_step_sound(-1.5, 0.86)
	_run = move_toward(_run, clampf(_cur / 3.2, 0.0, 1.0), delta * 5.0)
	_puff = move_toward(_puff, 1.0, delta * 0.8) if _cur > 4.0 else move_toward(_puff, 0.0, delta * 0.12)
	var s := sin(_phase)
	var c := cos(_phase)
	var b := _brake * _brake * (3.0 - 2.0 * _brake)
	for i in 2:
		var sg := 1.0 if i == 0 else -1.0
		var hip: Node3D = _legs[i][0]
		var knee: Node3D = _legs[i][1]
		# braced: the left leg out in front, the right under him, both knees giving
		hip.rotation.x = sg * s * 0.75 * _run + (0.34 if i == 0 else -0.14) * b
		knee.rotation.x = -(0.25 + 0.95 * maxf(0.0, sg * c)) * _run - (0.22 if i == 0 else 0.42) * b
		var sh: Node3D = _arms[i][0]
		var el: Node3D = _arms[i][1]
		sh.rotation.x = -sg * s * 0.6 * _run + 0.04 + 0.32 * b
		el.rotation.x = 1.25 * _run + 0.12 + 0.3 * b
	# the right arm raised, holding something out to you
	_hold = move_toward(_hold, _hold_want, delta * 2.5)
	if _hold > 0.0:
		var e := _hold * _hold * (3.0 - 2.0 * _hold)
		var sh_r: Node3D = _arms[1][0]
		var el_r: Node3D = _arms[1][1]
		sh_r.rotation.x = lerpf(sh_r.rotation.x, 0.95, e)
		sh_r.rotation.z = lerpf(0.0, -0.18, e)
		el_r.rotation.x = lerpf(el_r.rotation.x, 0.55, e)
	_body.position.y = absf(s) * 0.05 * _run - 0.055 * b
	# leaning into the run, thrown back by a hard stop and rocking back up (a spring: a little overshoot); out of
	# breath once he stops, more so after a sprint
	var breath := (1.0 - _run) * (0.5 + 0.5 * sin(_t * 5.2)) * (0.6 + 0.8 * _puff)
	var lean_want := -0.2 * _run + 0.3 * b - 0.05 * breath
	_lean_v += (lean_want - _lean) * 90.0 * delta
	_lean_v *= exp(-11.0 * delta)
	_lean += _lean_v * delta
	_upper.rotation.x = _lean
	# his head holds still (user: only his arms and legs move): standing, he turns his whole body to face you
	_head.rotation = Vector3.ZERO
	if player and not running and (talking or _held != null):
		var to := player.global_position - global_position
		if Vector2(to.x, to.z).length() > 0.3:
			rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), minf(1.0, delta * 3.0))


## One of his steps on the corridor floor.
func _step_sound(db: float, pitch: float) -> void:
	Snd.play_at(Snd.variant("footstep_tile"), global_position + Vector3(0, 0.05, 0), db, pitch, 8.0)


## The clothes and skin he is made of.
static func _mats() -> Dictionary:
	var lens := Mats.std(Color(0.75, 0.82, 0.85, 0.12), 0.05)
	lens.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return {
		"jacket": Mats.std(Color(0.11, 0.14, 0.22), 0.8), "shirt": Mats.std(Color(0.66, 0.74, 0.84), 0.75),
		"trousers": Mats.std(Color(0.12, 0.13, 0.15), 0.8), "shoe": Mats.std(Color(0.04, 0.04, 0.04), 0.35),
		"skin": Mats.std(SKIN, 0.65), "hair": Mats.std(Color(0.06, 0.05, 0.05), 0.7),
		"dark": Mats.std(Color(0.03, 0.03, 0.03), 0.4), "lens": lens,
		"tie": Mats.std(Color(0.38, 0.08, 0.08), 0.6), "lanyard": Mats.std(Color(0.1, 0.22, 0.6), 0.8),
		"card": Mats.std(Color(0.92, 0.92, 0.9), 0.6), "lip": Mats.std(Color(0.45, 0.28, 0.25), 0.6),
	}


## His head, in its own frame: the crown up +Y, the face toward -Z, the neck at the origin. `shut`: eyes closed and the
## mouth a little open (asleep).
static func _build_head(head: Node3D, m: Dictionary, shut: bool) -> void:
	var face := Geo.sphere(head, Vector3(0, 0.12, -0.01), 0.11, m.skin)
	face.scale = Vector3(0.88, 1.12, 1.0)
	var scalp := Geo.sphere(head, Vector3(0, 0.17, 0.02), 0.112, m.hair)
	scalp.scale = Vector3(0.92, 0.82, 1.02)
	for sx: float in [-1.0, 1.0]:
		Geo.box(head, Vector3(sx * 0.098, 0.12, 0.0), Vector3(0.02, 0.05, 0.035), m.skin, false)        # ears
		# eyes: half shut, or shut (a thin line)
		Geo.box(head, Vector3(sx * 0.036, 0.14, -0.105), Vector3(0.022, 0.004 if shut else 0.009, 0.006), m.dark, false)
		Geo.box(head, Vector3(sx * 0.038, 0.165, -0.103), Vector3(0.034, 0.008, 0.008), m.hair, false)  # brows
		# glasses: a thin black rim round each eye
		Geo.box(head, Vector3(sx * 0.037, 0.14, -0.112), Vector3(0.052, 0.036, 0.004), m.lens, false)
		for ry: float in [-1.0, 1.0]:
			Geo.box(head, Vector3(sx * 0.037, 0.14 + ry * 0.018, -0.113), Vector3(0.054, 0.004, 0.005), m.dark, false)
		for rx: float in [-1.0, 1.0]:
			Geo.box(head, Vector3(sx * 0.037 + rx * 0.026, 0.14, -0.113), Vector3(0.004, 0.036, 0.005), m.dark, false)
		Geo.box(head, Vector3(sx * 0.064, 0.14, -0.075), Vector3(0.004, 0.005, 0.07), m.dark, false)
	Geo.box(head, Vector3(0, 0.12, -0.112), Vector3(0.018, 0.04, 0.016), m.skin, false)                 # nose
	Geo.box(head, Vector3(0, 0.072, -0.1), Vector3(0.04, 0.014 if shut else 0.006, 0.006), m.lip, false)  # mouth


func _build() -> void:
	if ManagerModel.available():
		_build_seated_model()
		return
	var m := _mats()
	# legs: thighs out over the seat, shins down, shoes
	for sx: float in [-1.0, 1.0]:
		_limb(self, Vector3(sx * 0.1, 0.5, 0.02), Vector3(sx * 0.12, 0.5, -0.4), 0.075, m.trousers)
		_limb(self, Vector3(sx * 0.12, 0.5, -0.4), Vector3(sx * 0.13, 0.09, -0.44), 0.06, m.trousers)
		Geo.box(self, Vector3(sx * 0.13, 0.04, -0.5), Vector3(0.1, 0.08, 0.26), m.shoe, false)
	Geo.box(self, Vector3(0, 0.5, 0.02), Vector3(0.36, 0.16, 0.3), m.trousers, false)       # seat of the trousers
	# the upper body leans back in the chair, slumped; it turns a little toward you when he has to talk
	_upper = Node3D.new()
	add_child(_upper)
	_upper.position = Vector3(0, 0.55, 0.04)
	_upper.rotation.x = 0.16
	Geo.box(_upper, Vector3(0, 0.27, 0.02), Vector3(0.38, 0.54, 0.22), m.jacket, false)
	Geo.box(_upper, Vector3(0, 0.33, -0.1), Vector3(0.12, 0.4, 0.012), m.shirt, false)          # shirt front between lapels
	var tie := Geo.box(_upper, Vector3(0.015, 0.3, -0.108), Vector3(0.05, 0.34, 0.006), m.tie, false)
	tie.rotation.z = 0.08                                                                     # pulled loose
	Geo.box(_upper, Vector3(0, 0.52, -0.06), Vector3(0.16, 0.05, 0.1), m.shirt, false)          # open collar
	# lanyard and staff card
	Geo.box(_upper, Vector3(-0.06, 0.38, -0.112), Vector3(0.012, 0.28, 0.004), m.lanyard, false)
	Geo.box(_upper, Vector3(-0.06, 0.22, -0.116), Vector3(0.07, 0.1, 0.004), m.card, false)
	# shoulders and arms: right hand on the mouse, left on his knee
	for sx: float in [-1.0, 1.0]:
		Geo.sphere(_upper, Vector3(sx * 0.21, 0.49, 0.02), 0.075, m.jacket)
	_limb(_upper, Vector3(0.22, 0.48, 0.02), Vector3(0.25, 0.22, -0.14), 0.055, m.jacket)
	_limb(_upper, Vector3(0.25, 0.22, -0.14), Vector3(0.22, 0.24, -0.5), 0.045, m.jacket)
	_hand_r = Node3D.new()
	_upper.add_child(_hand_r)
	_hand_r.position = Vector3(0.22, 0.24, -0.52)
	_hand_r_base = _hand_r.position
	Geo.box(_hand_r, Vector3.ZERO, Vector3(0.08, 0.035, 0.1), m.skin, false)
	_limb(_upper, Vector3(-0.22, 0.48, 0.02), Vector3(-0.27, 0.2, -0.08), 0.055, m.jacket)
	_limb(_upper, Vector3(-0.27, 0.2, -0.08), Vector3(-0.15, 0.0, -0.32), 0.045, m.jacket)
	Geo.box(_upper, Vector3(-0.14, -0.01, -0.36), Vector3(0.08, 0.04, 0.1), m.skin, false)
	# neck and head (the head turns from the neck)
	Geo.cyl(_upper, Vector3(0, 0.59, 0.0), 0.055, 0.1, m.skin)
	_head = Node3D.new()
	_upper.add_child(_head)
	_head.position = Vector3(0, 0.62, 0.0)
	_build_head(_head, m, false)
	# he is solid, and [E] on him talks
	Geo.blocker(self, Vector3(0, 0.65, -0.12), Vector3(0.55, 1.3, 0.75))
	use = Interactable.create(self, Vector3(0, 0.9, -0.08), Vector3(0.7, 1.1, 0.7), "대화하기", Callable())
	use.press_sound = ""
	use.callback = _press


## Asleep on his back along +X, his front up: legs straight, feet fallen a little apart, hands folded on his stomach,
## head on the pillow turned a little toward -Z (the room). _upper is his chest (it rises and falls).
func _build_asleep() -> void:
	if ManagerModel.available():
		_build_asleep_model()
		return
	var m := _mats()
	for sz: float in [-1.0, 1.0]:
		_limb(self, Vector3(-0.05, 0.08, sz * 0.1), Vector3(-0.47, 0.075, sz * 0.115), 0.075, m.trousers)
		_limb(self, Vector3(-0.47, 0.07, sz * 0.115), Vector3(-0.84, 0.062, sz * 0.13), 0.06, m.trousers)
		var shoe := Geo.box(self, Vector3(-0.9, 0.1, sz * 0.14), Vector3(0.08, 0.2, 0.1), m.shoe, false)
		shoe.rotation.x = sz * 0.35                                                            # toes fallen outward
	Geo.box(self, Vector3(0.0, 0.09, 0), Vector3(0.3, 0.18, 0.36), m.trousers, false)        # seat of the trousers
	_upper = Node3D.new()
	add_child(_upper)
	_upper.position = Vector3(0.05, 0.0, 0.0)
	Geo.box(_upper, Vector3(0.27, 0.11, 0), Vector3(0.54, 0.22, 0.38), m.jacket, false)
	Geo.box(_upper, Vector3(0.33, 0.222, 0), Vector3(0.4, 0.012, 0.12), m.shirt, false)          # shirt front
	var tie := Geo.box(_upper, Vector3(0.3, 0.23, 0.015), Vector3(0.34, 0.006, 0.05), m.tie, false)
	tie.rotation.y = 0.08
	Geo.box(_upper, Vector3(0.52, 0.17, 0), Vector3(0.05, 0.1, 0.16), m.shirt, false)            # open collar
	Geo.box(_upper, Vector3(0.38, 0.233, -0.06), Vector3(0.28, 0.004, 0.012), m.lanyard, false)
	var card := Geo.box(_upper, Vector3(0.2, 0.236, -0.075), Vector3(0.1, 0.004, 0.07), m.card, false)
	card.rotation.y = 0.3
	for sz: float in [-1.0, 1.0]:
		Geo.sphere(_upper, Vector3(0.49, 0.11, sz * 0.21), 0.075, m.jacket)
		_limb(_upper, Vector3(0.48, 0.1, sz * 0.22), Vector3(0.22, 0.09, sz * 0.25), 0.055, m.jacket)
		_limb(_upper, Vector3(0.22, 0.09, sz * 0.25), Vector3(0.1, 0.22, sz * 0.07), 0.045, m.jacket)
		Geo.box(_upper, Vector3(0.08, 0.245, sz * 0.045), Vector3(0.1, 0.035, 0.08), m.skin, false)  # hands folded
	# the head is not on the chest, so it stays on the pillow as he breathes
	var neck := Geo.cyl(self, Vector3(0.64, 0.15, 0), 0.055, 0.1, m.skin)
	neck.rotation.z = PI / 2
	_head = Node3D.new()
	add_child(_head)
	_head.position = Vector3(0.65, 0.17, 0)
	# crown along +X, face up (+Y), turned a little toward -Z (the room)
	_head.basis = Basis(Vector3.RIGHT, -0.35) * Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0))
	_build_head(_head, m, true)
	# (the bed under him is already solid; nothing of his may stop the [E] ray)
	use = Interactable.create(self, Vector3(0.0, 0.2, 0), Vector3(1.8, 0.45, 0.6), "대화하기", Callable())
	use.press_sound = ""
	use.callback = _press


## A rounded limb from `a` to `b` (a capsule along the segment).
static func _limb(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var len := a.distance_to(b)
	var c := Geo.capsule(parent, (a + b) * 0.5, r, len + r * 2.0, m)
	var dir := (b - a).normalized()
	var axis := Vector3.UP.cross(dir)
	if axis.length() > 0.0001:
		c.transform.basis = Basis(axis.normalized(), Vector3.UP.angle_to(dir))


func _press() -> void:
	if standing:
		# on his feet: the lines he came with (say_lines), one a press; then he has nothing more to say
		_line += 1
		if _line >= lines_custom.size():
			_end_talk()
			use.enabled = false
			finished.emit()
			return
		talking = true
		use.prompt = "계속 듣기"
		_say(lines_custom[_line])
		if _line == 0:
			started.emit()
		line_said.emit(_line)
		return
	if asleep:
		# he does not wake: a snore, and the next press clears it
		if talking:
			_end_talk()
			return
		talking = true
		_say(SNORE[_again % SNORE.size()])
		_again += 1
		return
	if not talked:
		_line += 1
		if _line >= LINES.size():
			_end_talk()
			talked = true
			finished.emit()
			return
		talking = true
		use.prompt = "계속 듣기"
		_say(LINES[_line])
		if _line == 0:
			started.emit()
		line_said.emit(_line)
		# he looks up at you, and away when he does not know how to put it
		_look_want = 0.3 if LOOK_AWAY.has(_line) else 1.0
	else:
		if talking:
			_end_talk()
			return
		talking = true
		use.prompt = "계속 듣기"
		_say(AGAIN[_again % AGAIN.size()])
		_again += 1
		_look_want = 0.8


func _say(line: String) -> void:
	Events.subtitle.emit("npc", NAME + "|" + line, 60.0)
	if not asleep:
		if _said % SIGH_EVERY == 0:
			_sigh()
		_said += 1


## The first SIGH_LEN s of the sigh clip at his head, faded out at the cut.
func _sigh() -> void:
	var at := _head.global_position if _head and _head.is_inside_tree() else global_position + Vector3(0, 1.5, 0)
	var p := Snd.play_at(SIGH, at, SIGH_DB, 1.0, 4.0, 25.0)
	if p == null:
		return
	var t := p.create_tween()
	t.tween_interval(SIGH_LEN - 0.25)
	t.tween_property(p, "volume_db", SIGH_DB - 40.0, 0.25)
	t.tween_callback(p.queue_free)


func _end_talk() -> void:
	talking = false
	use.prompt = "대화하기"
	if hud:
		hud.hide_subtitle()
	_look_want = 0.0


func _process(delta: float) -> void:
	_t += delta
	var player := get_tree().get_first_node_in_group("player") as Node3D
	# after a while without a word he goes back to his screen (or his sleep)
	if talking and player and player.global_position.distance_to(global_position) > 3.2:
		_end_talk()
	if asleep:
		# slow, deep breathing: the chest rises and falls
		var b := 0.5 + 0.5 * sin(_t * 1.15)
		if _model:
			_pose_asleep(b)
		else:
			_upper.scale = Vector3(1.0, 1.0 + b * 0.06, 1.0 + b * 0.01)
		return
	if standing:
		_process_standing(delta, player)
		if _model:
			_pose_standing()
		return
	_look = move_toward(_look, _look_want, delta * 1.25)
	_swivel_round()
	# his head and body hold still (user: "그냥 캐릭터 고개 돌아가는거 없게해. 팔다리만 움직이고"): he turns to you with his
	# chair, his whole body round (_swivel_round), and only his arms and legs move — no head turned toward you, no twist,
	# no sigh; just his breathing and the mouse
	_head.rotation = Vector3.ZERO
	_upper.rotation = Vector3(0.16, 0.0, 0.0)
	_upper.position.y = 0.55 + sin(_t * 1.6) * 0.004
	if _look < 0.3 or _model:
		_hand_r.position = _hand_r_base + Vector3(sin(_t * 2.3) * 0.006 + sin(_t * 0.7) * 0.01, 0, cos(_t * 1.9) * 0.008)
	if _model:
		_pose_seated()


# --------------------------------------------------------------------------------------------
# the user's model (ManagerModel)

## Seated at the console on the user's model: the same _upper / _head / _hand_r the primitive body turns (no meshes on
## them), the model posed from them each frame (_pose_seated).
func _build_seated_model() -> void:
	_model = ManagerModel.create(self)
	_upper = Node3D.new()
	add_child(_upper)
	_upper.position = Vector3(0, 0.55, 0.04)
	_upper.rotation.x = 0.16
	_head = Node3D.new()
	_upper.add_child(_head)
	_head.position = Vector3(0, 0.62, 0.0)
	_hand_r = Node3D.new()
	_upper.add_child(_hand_r)
	_hand_r.position = Vector3(0.22, 0.24, -0.52)
	_hand_r_base = _hand_r.position
	_pose_seated()
	Geo.blocker(self, Vector3(0, 0.65, -0.12), Vector3(0.55, 1.3, 0.75))
	use = Interactable.create(self, Vector3(0, 0.9, -0.08), Vector3(0.7, 1.1, 0.7), "대화하기", Callable())
	use.press_sound = ""
	use.callback = _press


## Asleep on his back on the user's model (as _build_asleep): along +X, his head that way, his front up, his face
## turned away from the room toward the wall (+Z: the model's eyes are painted open), his hands folded on his stomach.
func _build_asleep_model() -> void:
	_model = ManagerModel.create(self)
	# the model's up along +X, its front (-Z) up, its back on the bed (sunk in a little)
	_model.transform = Transform3D(Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0)), Vector3(-0.9, 0.12, 0))
	_upper = Node3D.new()
	add_child(_upper)
	_head = Node3D.new()
	add_child(_head)
	_pose_asleep(0.0)
	use = Interactable.create(self, Vector3(0.0, 0.2, 0), Vector3(1.8, 0.45, 0.6), "대화하기", Callable())
	use.press_sound = ""
	use.callback = _press


func _pose_seated() -> void:
	var m := _model
	m.rot = {}
	m.scl = {"spine": Vector3(1.0, 1.0, 1.0 + (_upper.position.y - 0.55) * 4.0)}
	m.root_offset = Vector3(0, -0.28, 0.01)
	for side: float in [-1.0, 1.0]:
		var sd := "_l" if side < 0.0 else "_r"
		m.rot["thigh" + sd] = Basis.from_euler(Vector3(1.31, 0, side * 0.07))
		m.rot["shin" + sd] = Basis.from_euler(Vector3(-1.31, 0, -side * 0.03))
	m.rot["spine"] = Basis.from_euler(_upper.rotation)
	m.rot["head"] = Basis.from_euler(_head.rotation)
	m.apply()
	# his right hand stays on the mouse (where it lies on the console) until he turns away from it, then rests on his knee
	var mouse := SEAT_MOUSE + (_hand_r.position - _hand_r_base)
	if _chair and is_inside_tree():
		mouse = global_transform.affine_inverse() * (_seat_xf * mouse)
	var off := smoothstep(0.1, 0.55, _look)
	m.reach(1, mouse.lerp(SEAT_KNEE_R, off), Vector3(1, -0.3, 0.6).lerp(Vector3(1, 0.2, 0.4), off), lerpf(-1.2, -0.4, off))
	m.reach(-1, SEAT_KNEE, Vector3(-1, 0, 0.5))
	m.apply()


## `b` 0 .. 1: breathing in.
func _pose_asleep(b: float) -> void:
	var m := _model
	m.rot = {"head": Basis.from_euler(Vector3(-0.14, -0.85, 0)), "thigh_l": Basis.from_euler(Vector3(0, 0, -0.05)),
		"thigh_r": Basis.from_euler(Vector3(0, 0, 0.05)), "shin_l": Basis.from_euler(Vector3(-0.04, 0, 0)),
		"shin_r": Basis.from_euler(Vector3(-0.04, 0, 0))}
	m.scl = {"spine": Vector3(1.0 + b * 0.008, 1.0, 1.0 + b * 0.035)}
	m.root_offset = Vector3.ZERO
	m.apply()
	m.reach(1, Vector3(0.04, 1.08, -0.15), Vector3(1, 0, 0.3))
	m.reach(-1, Vector3(-0.04, 1.12, -0.15), Vector3(-1, 0, 0.3))
	m.apply()


func _pose_standing() -> void:
	var m := _model
	m.rot = {"spine": Basis.from_euler(_upper.rotation), "head": Basis.from_euler(_head.rotation)}
	m.scl = {}
	var names := [["thigh_l", "shin_l", "arm_l", "fore_l"], ["thigh_r", "shin_r", "arm_r", "fore_r"]]
	for i in 2:
		m.rot[names[i][0]] = Basis.from_euler((_legs[i][0] as Node3D).rotation)
		m.rot[names[i][1]] = Basis.from_euler((_legs[i][1] as Node3D).rotation)
		m.rot[names[i][2]] = Basis.from_euler((_arms[i][0] as Node3D).rotation)
		m.rot[names[i][3]] = Basis.from_euler((_arms[i][1] as Node3D).rotation)
	m.root_offset = _body.position
	m.apply()


## (seated) His chair: from now on he swivels round in it to face you (_swivel_round). Call once he
## is placed (he sits at the chair's own spot, on its column).
func set_chair(chair: Node3D) -> void:
	if chair == null or standing or asleep:
		return
	_chair = chair
	_swivel = chair.get_node_or_null("Swivel")
	if _swivel == null:
		_swivel = TripoProps.swivel(chair, 0.27)       # (through the gas column)
	_seat_xf = global_transform
	_chair_xf = chair.global_transform


## Turns him and its seat round its column toward you, by how far he looks at you (_look); the chair stays put.
func _swivel_round() -> void:
	if _chair == null or not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var yaw := 0.0
	if player:
		var cam := (player as Player).camera.global_position if player is Player else player.global_position + Vector3(0, 1.6, 0)
		var q := _seat_xf.affine_inverse() * cam
		yaw = clampf(atan2(-q.x, -q.z) * SWIVEL_SHARE, -SWIVEL_MAX, SWIVEL_MAX)
	var turn := yaw * smoothstep(0.0, 1.0, _look)
	var axis := _chair_xf.origin
	var r := Basis(Vector3.UP, turn)
	global_transform = Transform3D(r * _seat_xf.basis, axis + r * (_seat_xf.origin - axis))
	if _swivel:
		_swivel.rotation.y = turn
	# a creak of the chair as he sets off round, and as he turns back
	var going := _look_want > _look
	if absf(_look - _look_want) > 0.05 and _creaked != going:
		_creaked = going
		Snd.play_at("amb_creak_1" if going else "amb_creak_2", global_position + Vector3(0, 0.45, 0), -14.0, 1.35, 2.5, 14.0)
