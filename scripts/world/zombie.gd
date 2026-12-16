class_name Zombie
extends Node3D
## The dead man in the 4F corridors after the lift has broken down (user, 2026-12-15, with their model "zombie humanoid 3d
## model.zip" and freesound_community-monster-roar-02-102957.mp3 — asked for on B1 first, then: "그 괴물 지하 1층말고 엘베
## 고장난 후 복도에 넣어줘"). His head has fallen forward; once `active` he walks after you wherever you go — down the stairs,
## along the corridors, into the rooms off them, into the security office and the night-duty room (he beats a shut door
## till it gives) — looked at or not, as fast as you walk (SPEED; user: "플레이어 걷는 속도로 걸어오는건 어때" — a third of
## it before), so running gets you away and standing still does not. He roars once, as he comes for you (wake; user:
## "소리도 한번만 질렀으면 좋겠어" — it was every few seconds). Within CATCH of you, before him, with nothing in between:
## `caught`. Once you are past his shoulder he has to turn round first.
##
## The corridors and the office are one floor built in two places (ServiceHall at its ORIGIN, the office in the terminal:
## OfficeDoor carries you across): `spaces` are the two, each with its own way about (HallNav) and doors; he works in the
## coordinates of the one he is in, is carried through the office's door like you, and is heard where he would be.
##
## He stands still while a paper, a keypad or a scene has the screen (you could do nothing about him), and while
## `blocked_by` says so. The body is ManagerModel.ZOMBIE; the walk is worked out here (_gait; user, of the first one, whose
## legs only swung: the walk is awkward): each foot is set down on a spot of the floor and stays there till its leg is
## pulled off it, the hips ride over them; a long step with the good left leg that he falls onto, the stiff right one
## hauled round after it, toes scraping; the head and arms swing late after the body (_spring).

signal caught

const SPEED := Player.WALK_SPEED             # m/s
const CATCH := 0.72                          # how near it gets you, straight ahead of it
const CATCH_SIDE := 0.54                     # ... to either side of that (about touching); past its shoulder, not at all
const REPATH := 0.4                          # s between path updates
const STRIDE := 1.46                         # m for two steps (one each)
const LURCH := 0.2                           # how unevenly it comes on
const TURN := 3.6                            # rad/s
const DOOR_T := 2.4                          # s it beats on a shut door before it gives
const TALL := 1.06                           # (the model stands 1.76 m)
## Its roar, from its own mouth: once, as it starts.
const ROAR := "zombie_roar"
const ROAR_DB := -8.0                        # (the recording is loud: RMS -8 dB; ROAR_MAX caps it right beside you)
const ROAR_MAX := -5.0
const MOUTH := Vector3(0, 1.6, 0.2)
## A heartbeat while it is near you (the one B1's figure has, user: "ett와 플레이어가 가까이에 있을때는 이 소리가 나게 해줘", with
## freesound_community-human-heartbeat-60-bpm-87143.mp3): in your own chest, not placed in the room — silent beyond
## HEART_FAR, loudest (HEART_DB) and a little quicker (HEART_PITCH) at HEART_NEAR; cut off when it catches you.
const HEART := "ntt_heartbeat_loop"
const HEART_FAR := 9.0
const HEART_NEAR := 1.5
const HEART_DB := 4.0
const HEART_QUIET_DB := -30.0
const HEART_PITCH := 1.22

var active := false              # hunting
var player: Player
## The places it can be in, one floor between them: {nav: HallNav, offset: Vector3 (where that place's layout starts,
## global), way: Vector3 (global: just through its side of the door to the other place), across: Callable(point) -> bool
## (through it), doors: Array}. A door: {root, leaf, block, open}, or with `is_open` / `open_it` / `knock` (Callables)
## where it does not open like ArchiveRoom.set_open's. Empty: it only stands (or is walked by hand: walk_shots).
var spaces: Array[Dictionary] = []
var space := 0                   # the one it is in
var you_in: Callable             # -> int: the one you are in
var light_mask: Callable         # (global point) -> the render layer lit there (its mesh goes on it)
var pace_at: Callable            # optional: (global point) -> how much of SPEED it makes there (stairs)
var blocked_by: Callable         # optional: true while it must stay put whatever happens (a story's hold)
var body: StaticBody3D
var model: ManagerModel
var moving := false
var walked := 0.0                # m, since it was placed

var _path := PackedVector3Array()
var _path_t := 0.0
var _travel := 0.0               # m walked: its place in the stride (_gait)
var _travel0 := 0.0              # (a physics tick ago: what is drawn lies in between)
var _at0 := Vector3.ZERO
var _yaw0 := 0.0
var _phase := 0.0                # 0..1 through a stride
var _walk_k := 0.0               # 0 standing .. 1 walking (eased)
var _feet: Array = []            # left, right: see _set_feet
var _hips_y := 0.0
var _speed := 0.0                # m/s, as drawn
var _springs := {}
var _big := 0.0                  # how hard this stride's lurch is
var _near_k := 0.0               # how much it reaches for you (eased)
var _roar_k := 0.0
var _voice: AudioStreamPlayer3D
var _heart: AudioStreamPlayer
var _heart_k := 0.0               # 0 silent .. 1 right on you (eased)
var _heart_cut := false
var _door: Dictionary = {}
var _door_t := 0.0
var _rng := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()
var _t := 0.0
var _mask := -1
var _twitch := 0.0
var _twitch_t := 2.0


static func create(parent: Node3D) -> Zombie:
	var n := Zombie.new()
	n.name = "Zombie"
	parent.add_child(n)
	n._build()
	return n


func _build() -> void:
	_rng.seed = 2317
	_noise.seed = 41
	_noise.frequency = 0.55
	# (the model faces -Z, this node +Z)
	model = ManagerModel.create(self, ManagerModel.ZOMBIE)
	model.rotation.y = PI
	model.scale = Vector3.ONE * TALL
	body = StaticBody3D.new()
	body.collision_layer = Geo.LAYER_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.22                          # (narrow: you can squeeze by it along a corridor's wall)
	shape.height = 1.8
	cs.shape = shape
	body.add_child(cs)
	add_child(body)
	body.position = Vector3(0, 0.9, 0)
	_voice = AudioStreamPlayer3D.new()
	_voice.stream = Snd.stream(ROAR)
	_voice.volume_db = ROAR_DB
	_voice.max_db = ROAR_MAX
	_voice.unit_size = 7.0
	_voice.max_distance = 90.0
	_voice.bus = "SFX"
	Snd.setup_3d(_voice)
	add_child(_voice)
	_voice.position = MOUTH
	_stand()


# --------------------------------------------------------------------------------------------
# how it stands and walks (the bones' turns: +X takes a limb forward, the head and the spine back)
## Standing, before the first frame of the walk: the bones' turns (Euler angles).
const STAND := {"spine": Vector3(-0.1, 0, 0.04), "head": Vector3(-0.1, 0.1, 0), "arm_l": Vector3(0.1, 0, -0.12), "fore_l": Vector3(0.2, 0, 0),
	"arm_r": Vector3(0.05, 0, 0.14), "fore_r": Vector3(0.3, 0, 0)}


func _stand() -> void:
	for b: String in STAND:
		model.rot[b] = Basis.from_euler(STAND[b])
	model.apply()


func _n(k: float, speed := 1.0) -> float:
	return _noise.get_noise_2d(_t * speed, k * 37.0) * 1.8


## A value drawn after `target` like something hanging loose: `hz` how fast it swings, `damp` how soon it settles.
func _spring(key: String, target: float, hz: float, damp: float, dt: float, kick := 0.0) -> float:
	var s: Vector2 = _springs.get(key, Vector2(target, 0.0))
	var w := hz * TAU
	var left := dt
	while left > 0.0:
		var h := minf(left, 0.008)
		s.y += (w * w * (target - s.x) - 2.0 * damp * w * s.y) * h
		s.x += s.y * h
		left -= h
	s.y += kick
	_springs[key] = s
	return s.x


# the walk -----------------------------------------------------------------------------------
const ANKLE := 0.115                     # the ankle over the sole (model space)
const BALL := Vector3(0, -0.095, -0.13)  # from the ankle: what the foot rolls over as its heel comes up
const HEEL := Vector3(0, -0.11, 0.07)    # ... as it lands
const LEG := 0.7316                      # hip to ankle, straight (model space)
## Per leg (left the good one, right the dragged one): when in the stride it swings [from, to], how far out from the
## middle it is set down, how far ahead of the body, how far its toes are turned out, how steeply the heel has come up as
## it leaves the floor, its toes' angle as it lands, how high it is carried.
const GAIT := [
	{"side": -1, "from": 0.0, "to": 0.42, "out": 0.09, "lead": 0.4, "turn": 0.12, "heel": -0.75, "land": 0.26, "lift": 0.09},
	{"side": 1, "from": 0.49, "to": 0.95, "out": 0.14, "lead": 0.28, "turn": -0.45, "heel": -0.7, "land": 0.02, "lift": 0.03}]


## Both feet under it where it stands.
func _set_feet() -> void:
	_feet = []
	for g: Dictionary in GAIT:
		_feet.append({"at": _home(g, 0.0), "yaw": global_rotation.y, "from": Vector3.ZERO, "from_yaw": 0.0, "t": -1.0, "vary": 0.0})
	_at0 = global_position
	_yaw0 = global_rotation.y
	_travel0 = _travel
	_hips_y = -0.04
	_springs.clear()


## Where leg `g`'s foot goes down with the body `ahead` m further on (global; on the floor there).
func _home(g: Dictionary, ahead: float) -> Vector3:
	var b := Basis(Vector3.UP, global_rotation.y)           # (+Z ahead; its left is +X)
	var p := global_position + b * Vector3(-float(g.side) * float(g.out) * TALL, 0, ahead)
	p.y = _floor_at(p, global_position.y, 0.55, 1.2)
	return p


func _animate(dt: float) -> void:
	_t += dt
	if _feet.is_empty():
		_set_feet()
	_walk_k = move_toward(_walk_k, 1.0 if moving else 0.0, dt * 2.2)
	_roar_k = move_toward(_roar_k, 1.0 if _voice and _voice.playing and _voice.get_playback_position() < 3.3 else 0.0, dt * 3.0)
	_twitch_t -= dt
	if _twitch_t <= 0.0:
		_twitch_t = _rng.randf_range(1.5, 5.0)
		_twitch = _rng.randf_range(-1.0, 1.0)
	_twitch = move_toward(_twitch, 0.0, dt * 4.0)
	# where it is drawn: between the last two physics ticks
	var f := clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	var at := _at0.lerp(global_position, f)
	var yaw := lerp_angle(_yaw0, global_rotation.y, f)
	model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI).scaled(Vector3.ONE * TALL), at)
	var was := _phase
	_phase = fposmod(lerpf(_travel0, _travel, f) / STRIDE, 1.0)
	_gait(was, dt, yaw)


## One frame of the walk: the feet, then the hips over them, then what hangs from the hips.
func _gait(was: float, dt: float, yaw: float) -> void:
	var w := _walk_k
	var p := _phase
	var m := model.rot
	var inv := model.global_transform.affine_inverse()
	if p < was - 0.5:
		_big = _rng.randf_range(-0.3, 0.45) if _rng.randf() > 0.2 else 1.0
	# --- the feet
	var ankles: Array[Vector3] = []
	var turns: Array[Basis] = []
	var kick := 0.0
	for i in 2:
		var g: Dictionary = GAIT[i]
		var ft: Dictionary = _feet[i]
		var a: float = g.from
		var b: float = g.to
		var home := _home(g, 0.0)
		# standing, a foot left somewhere odd (it turned, or stopped in mid-step) is brought back under it, one at a time
		var away := Vector2(home.x - (ft.at as Vector3).x, home.z - (ft.at as Vector3).z).length()
		var odd := absf(wrapf(yaw - float(ft.yaw), -PI, PI))
		var other: Dictionary = _feet[1 - i]
		if float(ft.t) < 0.0:
			var due := moving and p >= a and p < b - 0.1
			var fix := not moving and float(other.t) < 0.0 and (away > 0.16 or odd > 0.6)
			if due or fix:
				ft.from = ft.at
				ft.from_yaw = ft.yaw
				ft.t = 0.0
				ft.vary = _rng.randf_range(-0.04, 0.04)
				ft.alone = fix
				if i == 1:
					_drag(ft.at)
		var pitch := 0.0
		var lift := 0.0
		if float(ft.t) >= 0.0:
			if ft.alone or not moving:
				ft.t = minf(1.0, float(ft.t) + dt / 0.7)
			else:
				ft.t = maxf(float(ft.t), clampf((p - a) / (b - a), 0.0, 1.0) if p >= a - 0.02 and p <= b + 0.1 else 1.0)
			var t: float = ft.t
			var ahead := ((b - p) * STRIDE + (float(g.lead) + float(ft.vary)) * TALL) if moving and not ft.alone else 0.0
			var to := _home(g, maxf(ahead, 0.0))
			var k := t * t * (3.0 - 2.0 * t)
			if i == 1:                               # (dragged: it sticks, gives, sticks)
				k = clampf(k + 0.035 * sin(t * TAU * 2.0), 0.0, 1.0)
			ft.at = (ft.from as Vector3).lerp(to, k)
			ft.yaw = lerp_angle(ft.from_yaw, yaw, k)
			lift = sin(PI * minf(t * 1.08, 1.0)) * float(g.lift)
			var leave: float = float(g.heel) * (w if not ft.alone else 0.3)
			pitch = lerpf(leave, float(g.land) * w, smoothstep(0.15 if i == 0 else 0.45, 0.95, t))
			if t >= 1.0:
				ft.t = -1.0
				ft.at = to
				kick = 1.0 if i == 0 else 0.45
				_step_sound(i, ft.at)
		elif moving or w > 0.3:
			# on the floor: the sole comes down flat, then the heel is pulled up as the body goes on over it
			var since := fposmod(p - b, 1.0)
			var stance := 1.0 - (b - a)
			pitch = float(g.land) * w * (1.0 - smoothstep(0.0, 0.09, since))
			pitch += float(g.heel) * w * smoothstep(stance * 0.62, stance, since)
		var foot := Basis(Vector3.UP, float(ft.yaw) - yaw + float(g.turn)) * Basis(Vector3.RIGHT, pitch)
		var flat := Basis(Vector3.UP, float(ft.yaw) - yaw + float(g.turn))
		var pivot := BALL if pitch < 0.0 else HEEL
		var ankle := inv * (ft.at as Vector3) + Vector3(0, ANKLE + lift, 0)
		ankles.append(ankle + flat * pivot - foot * pivot)
		turns.append(foot)
	# --- the hips: over the foot that bears it, turned after the leg that is forward, the dragged side hitched up
	var big := 1.0 + 0.35 * _big
	var c18 := cos(TAU * (p - 0.18))
	var c36 := cos(TAU * (p - 0.36))
	var hitch := 0.5 - 0.5 * cos(TAU * clampf((p - 0.45) / 0.5, 0.0, 1.0))
	var fall := 0.5 - 0.5 * cos(TAU * clampf((p - 0.12) / 0.42, 0.0, 1.0))
	var sway := (0.042 * c18 - 0.01) * w + 0.012 * _n(1.0, 0.7)
	var roll := (0.03 * c18 + 0.085 * hitch) * w
	m.hips = Basis.from_euler(Vector3(-0.06, -0.13 * c36 * w, roll))
	model.root_offset = Vector3(sway, _hips_y, -0.02 - 0.03 * fall * w)
	model.apply()
	var hb := model.bone_global("hips")
	var lim := INF
	for i in 2:
		var s := "_l" if i == 0 else "_r"
		var hip := hb.origin + hb.basis * model._neutral_off[model.index_of("thigh" + s)]
		var flat_d := Vector2(hip.x - ankles[i].x, hip.z - ankles[i].z).length()
		lim = minf(lim, ankles[i].y + sqrt(maxf(0.04, LEG * LEG * 0.988 - flat_d * flat_d)) - hip.y)
	var y := minf(_hips_y + lim, -0.035 - 0.012 * fall * w)
	_hips_y = minf(lerpf(_hips_y, y, 1.0 - exp(-dt * 14.0)), _hips_y + lim)
	model.root_offset.y = _hips_y
	model.apply()
	for i in 2:
		var s := -1 if i == 0 else 1
		model.leg(s, ankles[i], Basis(Vector3.UP, 0.5 * (float(_feet[i].yaw) - yaw) + float(GAIT[i].turn) * 0.6) * Vector3.FORWARD, turns[i])
	# --- the trunk: bent, thrown forward as it falls onto the good leg, hauled over to that side to free the other
	var up := clampf(maxf(_near_k, _roar_k * 0.8), 0.0, 1.0)
	var bend := -0.17 - (0.05 + 0.11 * fall * big - 0.03 * hitch) * w + 0.16 * _roar_k + 0.03 * _n(2.0, 0.6)
	var lean := -roll * 0.75 + (0.15 * hitch * big - 0.05 * fall) * w + 0.03 * _n(3.0, 0.5)
	var turn := (0.2 * c36) * w + 0.05 * _n(4.0, 0.5)
	var sx := _spring("sx", bend, 1.5, 0.6, dt, -0.35 * kick * w)
	var sz := _spring("sz", lean, 1.3, 0.6, dt)
	var sy := _spring("sy", turn, 1.3, 0.7, dt)
	m.spine = Basis.from_euler(Vector3(sx * 0.5, sy * 0.4, sz * 0.5))
	m.chest = Basis.from_euler(Vector3(_spring("cx", sx, 1.6, 0.5, dt) * 0.75 - 0.04, sy * 0.6 + 0.08 * _twitch, _spring("cz", sz, 1.4, 0.5, dt) * 0.6))
	# the head: hung from the neck, late after everything, jarred by each step; up, jaw at you, when it roars
	var hx := _spring("hx", -sx * 0.55 - 0.12 + 0.4 * _roar_k + 0.16 * _near_k + 0.1 * _n(5.0, 0.6), 1.15, 0.28, dt, -1.0 * kick * w)
	var hz := _spring("hz", -sz * 0.4 + 0.14 * _n(6.0, 0.4) + 0.2 * _twitch, 0.95, 0.3, dt, 0.5 * kick * w)
	var hy := _spring("hy", -sy * 0.8 + 0.16 * _n(7.0, 0.35) + 0.3 * _twitch, 1.2, 0.45, dt)
	m.head = Basis.from_euler(Vector3(hx + _roar_k * 0.05 * sin(_t * 31.0), hy, hz))
	# the arms: the left hangs and swings like a weight, the right is drawn up in front; both come up for you when near
	var la := lerpf(0.16 - sx * 0.6 + 0.16 * c36 * w, 1.12 + 0.08 * _n(8.0), up)
	var ra := lerpf(0.42 - sx * 0.5 - 0.12 * c36 * w, 1.3 + 0.08 * _n(9.0), up)
	m.arm_l = Basis.from_euler(Vector3(_spring("la", la, 0.85 + 0.5 * up, 0.25 + 0.4 * up, dt, 0.5 * kick * w * (1.0 - up)), 0.0,
		_spring("lo", lerpf(-0.1 - sz * 0.8, -0.16, up), 1.0, 0.35, dt)))
	m.fore_l = Basis.from_euler(Vector3(_spring("lf", lerpf(0.2, 0.5, up) + 0.1 * _n(10.0), 1.2, 0.3, dt, 0.6 * kick * w), 0, 0))
	m.arm_r = Basis.from_euler(Vector3(_spring("ra", ra, 1.0 + 0.4 * up, 0.35 + 0.3 * up, dt, 0.3 * kick * w * (1.0 - up)), 0.0,
		_spring("ro", lerpf(0.14 - sz * 0.7, 0.1, up), 1.1, 0.4, dt)))
	m.fore_r = Basis.from_euler(Vector3(_spring("rf", lerpf(0.95, 0.36, up) + 0.1 * _n(11.0), 1.4, 0.35, dt, 0.5 * kick * w), 0, 0))
	model.apply()


# --------------------------------------------------------------------------------------------
## Starts hunting, with its one roar.
func wake() -> void:
	active = true
	_heart_cut = false
	roar()


func roar() -> void:
	if _voice == null:
		return
	_voice.pitch_scale = _rng.randf_range(0.9, 1.04)
	_voice.play()


func held() -> bool:
	if Game.paused_by_ui or player.cutscene or not player.controls_enabled:
		return true
	return blocked_by.is_valid() and blocked_by.call()


## Where you are, in the coordinates of the place it is in (the two are one floor: see `spaces`).
func you_at() -> Vector3:
	var y := _yours()
	return player.global_position if y == space else player.global_position + (spaces[space].offset as Vector3) - (spaces[y].offset as Vector3)


## Where it stands, in the coordinates of the place you are in.
func you_see_at() -> Vector3:
	return _heard(global_position)


func _yours() -> int:
	return int(you_in.call()) if you_in.is_valid() and not spaces.is_empty() else space


## Where you hear something of its at `p` from.
func _heard(p: Vector3) -> Vector3:
	var y := _yours()
	return p if y == space else p + (spaces[y].offset as Vector3) - (spaces[space].offset as Vector3)


func distance() -> float:
	var y := you_at()
	return Vector2(y.x - global_position.x, y.z - global_position.z).length()


func _physics_process(dt: float) -> void:
	if player == null or not is_inside_tree():
		return
	_layers()
	_voice.global_position = _heard(global_transform * MOUTH)
	_at0 = global_position
	_yaw0 = global_rotation.y
	_travel0 = _travel
	if not active or held():
		moving = false
		return
	if _caught_you():
		return
	var here: Dictionary = spaces[space] if space < spaces.size() else {}
	var nav: HallNav = here.get("nav")
	if nav == null or not nav.ready:
		moving = false
		return
	var you := you_at()
	# you are in the other place: its way there is through the door between them
	var over := _yours() != space
	if over and (here.across as Callable).call(global_position):
		_carry(1 - space)
		return
	var goal: Vector3 = here.way if over else you
	_path_t -= dt
	if _path_t <= 0.0 or _path.is_empty():
		_path_t = REPATH
		_path = nav.path(global_position, goal)
	while not _path.is_empty() and Vector2(_path[0].x - global_position.x, _path[0].z - global_position.z).length() < 0.1:
		_path.remove_at(0)
	var target := goal
	if not _path.is_empty():
		target = _path[0]
	elif not over and (distance() > 1.5 or absf(you.y - global_position.y) > 1.0):
		moving = false                                    # nowhere nearer to go: it stands there, turned to you
		_turn(you, dt)
		return
	if _at_door(here.doors, dt):
		moving = false
		return
	_turn(target, dt)
	# it comes on in lurches: quick as it falls onto the good leg, slow while it hauls the other up (SPEED on average)
	var dir := Vector3(target.x - global_position.x, 0, target.z - global_position.z)
	var ahead := maxf(0.15, (global_basis.z).dot(dir.normalized()))
	moving = true
	var k := (1.0 + LURCH * cos(TAU * (_travel / STRIDE - 0.24))) / sqrt(1.0 - LURCH * LURCH)
	var pace: float = pace_at.call(global_position) if pace_at.is_valid() else 1.0
	_speed = move_toward(_speed, SPEED * pace * k * ahead, dt * 8.0)
	var step := minf(_speed * dt, dir.length())
	walked += step
	_travel += step
	var to := global_position + dir.normalized() * step
	to.y = lerpf(global_position.y, _floor_at(to, target.y, 0.55, 0.7), 0.35)
	global_position = to


## Through the door into the other place: the same spot of the floor there, its feet where they stood.
func _carry(to: int) -> void:
	var by: Vector3 = (spaces[to].offset as Vector3) - (spaces[space].offset as Vector3)
	space = to
	global_position += by
	_at0 += by
	for ft: Dictionary in _feet:
		ft.at += by
		ft.from += by
	_path = PackedVector3Array()
	_path_t = 0.0
	_door = {}
	_layers()


## The floor under `p` (its height): what a ray finds near where it stands, else the path's own.
func _floor_at(p: Vector3, path_y: float, above: float, below: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, global_position.y + above, p.z), Vector3(p.x, global_position.y - below, p.z), Geo.LAYER_WORLD)
	if body:
		q.exclude = [body.get_rid(), player.get_rid()] if player else [body.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if not hit.is_empty() else path_y


func _turn(to: Vector3, dt: float) -> void:
	var v := Vector2(to.x - global_position.x, to.z - global_position.z)
	if v.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(v.x, v.y) - (get_parent() as Node3D).global_rotation.y, TURN * dt)


## A shut door in its way: it beats on it and, after a while, it gives. True while it stands there. (A door's root has its
## way through along its X, its width along its Z.)
func _at_door(doors: Array, dt: float) -> bool:
	for dr: Dictionary in doors:
		if _is_open(dr):
			continue
		var root := dr.root as Node3D
		var inv := root.global_transform.affine_inverse()
		var a := inv * global_position
		if absf(a.x) > 0.62 or absf(a.z) > 0.75 or absf(a.y) > 1.2:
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
		var at := _heard(root.global_position + Vector3(0, 1.2, 0))
		for blow: float in [0.3, 1.1, 1.9]:
			if was < blow and _door_t >= blow:
				if dr.has("knock"):
					(dr.knock as Callable).call()
				else:
					Terminal.current.rattle(dr)
				Snd.play_at("door_heavy", at, -1.0, _rng.randf_range(0.7, 0.85), 6.0, 40.0)
		_turn(root.global_position, dt)
		if _door_t >= DOOR_T:
			_door = {}
			if dr.has("open_it"):
				(dr.open_it as Callable).call()
			else:
				ArchiveRoom.set_open(dr, true)
			Snd.play_at("door_slam", at, -3.0, 0.8, 6.0, 40.0)
		return true
	return false


func _is_open(dr: Dictionary) -> bool:
	return (dr.is_open as Callable).call() if dr.has("is_open") else bool(dr.get("open", false))


func _caught_you() -> bool:
	var you := you_at()
	var v := Vector3(you.x - global_position.x, 0, you.z - global_position.z)
	var ahead := global_basis.z.dot(v.normalized())
	var near := CATCH if ahead > 0.85 else (CATCH_SIDE if ahead > 0.25 else 0.0)
	if v.length() > near or absf(you.y - global_position.y) > 1.1:
		return false
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.2, 0), you + Vector3(0, 1.0, 0), Geo.LAYER_WORLD)
	q.exclude = [body.get_rid(), player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		return false
	active = false
	moving = false
	_heart_cut = true
	if _heart:
		_heart.stop()
	_voice.stop()
	caught.emit()
	return true


## Its feet: the good one comes down hard, the other scrapes up after it.
func _step_sound(i: int, at: Vector3) -> void:
	if player == null or distance() > 22.0:
		return
	Snd.play_at("footstep_tile_%d" % _rng.randi_range(1, 3), _heard(at), 1.0 if i == 0 else -7.0, _rng.randf_range(0.58, 0.68), 3.0, 26.0)


func _drag(at: Vector3) -> void:
	if player == null or not moving or distance() > 22.0:
		return
	Snd.play_at("wall_rub", _heard(at), -9.0, _rng.randf_range(0.62, 0.78), 3.0, 24.0)


## What lights it: each room's lights reach only their own render layer.
func _layers() -> void:
	var m: int = light_mask.call(global_position + Vector3(0, 0.9, 0)) if light_mask.is_valid() else 1
	if m != _mask:
		_mask = m
		model.mesh.layers = m


func _process(dt: float) -> void:
	if player == null or not is_inside_tree() or not is_visible_in_tree():
		return
	var dist := distance()
	_near_k = move_toward(_near_k, 1.0 if active and dist < 3.6 else 0.0, dt * 0.9)
	_animate(dt)
	var want := 0.0
	if not _heart_cut and active:
		want = clampf((HEART_FAR - dist) / (HEART_FAR - HEART_NEAR), 0.0, 1.0)
		if absf(you_at().y - global_position.y) > 2.0:
			want *= 0.5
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


## Not here (yet, or any more): out of sight, nothing to bump into.
func vanish() -> void:
	active = false
	visible = false
	body.collision_layer = 0


func appear() -> void:
	visible = true
	body.collision_layer = Geo.LAYER_WORLD
	_set_feet()


func _exit_tree() -> void:
	for sp: Dictionary in spaces:
		(sp.nav as HallNav).free_map()


## Stands it at `at` (global) in place `in_space`, facing `yaw`.
func place(at: Vector3, yaw: float, in_space := 0) -> void:
	space = in_space
	global_position = at
	global_rotation = Vector3(0, yaw, 0)
	_path = PackedVector3Array()
	_door = {}
	walked = 0.0
	_speed = 0.0
	if is_inside_tree():
		_set_feet()
		_layers()
