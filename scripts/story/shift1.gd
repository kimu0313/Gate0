class_name Shift1
extends StoryScript
## The game from its start (user, 2026-11-05: "게임 루프를 다시 정해줄게" — the prologue and the old chapter 1 are out
## of the game; Game.start_new_game comes here). On black, the letter that hired you (LETTER): the night shift at A
## International Airport from 22:00 tonight, in by the staff entrance to the facilities team's office, give your name
## to the member of staff there. Any key, and you are on the 4th floor with your back to the lift you came up in, its
## doors sliding shut behind you, in the corridors that wind round the office (ServiceHall). Find your way round to
## the office's door on the west corridor — it opens ([E]) and you walk in (a PortalView each way: the corridors and
## the office are built apart; Lift.carry moves you across while the door stands open) — and at the guard's desk the
## facilities supervisor (OfficeNpc) is waiting to hand over the night: talk to him with [E]. Nothing is shown as a goal
## (objective() only records the beat).
##
## The way on (user, 2026-11-08) — the lift is dead: its call button only beeps, and the first time you try it you
## think "엘리베이터 전력이 꺼진 듯 하다. / 전력실에서 확인을 해 봐야겠다." and two lines join the to-do list (find the
## power room, power the lift): the power room is behind E's 전력실 door (PowerRoom), its lift panel's handle throws the
## lift's power back on. The stairs are barred on every floor. Take the lift and press any floor: three seconds down,
## it breaks down — a bang, the light goes red, an alarm, the car shakes, the floor screen runs through numbers that
## mean nothing — and within a minute (ESCAPE_TIME) you must take the escape hammer from its clip beside the emergency
## escape box, smash the box's glass with it and pull the lever inside down (user, 2026-12-08: "엘베 고장나면
## 플레이어가 비상탈출용 망치 집어서 비상레버 상자 부순다음에 레버 내리는걸로"; the hammer goes on with you — Wake breaks
## the stairs' padlock with it): the brake bites, the car slams to a stop and you pass out. That is the end of the
## prologue. Too late: a cable snaps, the car falls, and you start again at the lift (checkpoint "lift": set as the
## ride begins; setup() rebuilds what you had done from the flags and items).

## The letter, a paragraph a block, in the user's words (2026-11-05, second version); the first is its heading (bold,
## a size up), [b] marks the part shown bold and yellow, the last is the sender.
const LETTER := [
	"귀하의 합격을 진심으로 축하드립니다.",
	"귀하는 A국제공항 야간 시설관리팀 계약직 채용에 최종 합격하셨습니다.",
	"근무 시작에 앞서 필요한 절차를 진행하기 위해\nA국제공항 내부에 위치한 [b]시설관리팀 관리실로 방문해[/b] 주시기 바랍니다.",
	"앞으로 귀하와 함께하게 되기를 기대합니다.",
	"A국제공항 채용 담당 부서",
]
const TASK_FIND := "시설관리팀 관리실 찾기"
const TASK_TALK := "시설 관리자와 대화하기"
## After the handover (user: "관리자와 대화가 끝나면 ui로 … 이렇게 띄워죠"): the uniform is in locker 04 in the office
## (user: "직원복은 관리실안에 있는 사물함에서 갈아 입을 수 있게"), the flashlight on the guard's desk (user: "플래시
## 라이트는 그냥 책상 위에다가 올려줘"), the guidelines folder in the records room's desk's top drawer (user, 2026-12-11:
## "지침서 책상 서랍에 넣어줘"; it stood on a shelf before — ArchiveRoom.guide_drawer).
const TASK_UNIFORM := "[b]사물함[/b]에 있는 작업복으로 갈아입기"       # ([b]: shown yellow — user)
const TASK_GUIDE := "[b]자료실[/b]에 있는 지침서 챙기기"
const TASK_LIGHT := "[b]책상위[/b]에 있는 손전등 챙기기"
const TASKS_AFTER := [TASK_UNIFORM, TASK_LIGHT]                  # (in this order — user)
## On screen the to-do list stops there (user, 2026-12-11: "왼쪽 위에 뜨는 ui는 옷이랑 손전등 까지만 표시해줘. 그 이후로는
## 플레이어가 알아서 찾아갔으면 좋겠어"): the guidelines and the dead lift's two steps are only recorded (StoryDirector.task).
## The dead lift (user: "플레이어가 엘베 버튼을 누르면 플레이어 대사 ui로 … 왼쪽 상단 ui로 '전력실 찾기' '엘리베이터
## 전력 작동 시키기' 이 두가지 띄워줘"): the thought, then two steps — recorded only since 2026-12-11 (see TASKS_AFTER).
const LIFT_THOUGHT := ["엘리베이터 전력이 꺼진 듯 하다.", "전력실에서 확인을 해 봐야겠다."]
const TASK_POWER_FIND := "전력실 찾기"
const TASK_POWER_ON := "엘리베이터 전력 작동 시키기"
const POWER_THOUGHT := "전력이 불안정한 것 같다."     # thought when the lift's panel comes on in sparks
## Nothing gets under way out of turn (user, 2026-12-26: "순서대로 게임을 진행하지 않아도 게임이 진행되는 문제 …
## 관리자랑 대화하고, 손전등, 무전기, 서류, 파일을 플레이어가 다 획득해야 다른 일을 할 수 있어"): the power room's lift
## handle — the only way on, to the lift and the next part — stays down until the handover is over and you hold the
## file and the radio he gives you, the flashlight and the guidelines (PowerRoom.can_throw, _ready_for_work). Tried
## before that, you think what is still to be done (READY_THOUGHT; the wording is mine) and leave it.
const READY_THOUGHT := {
	"talk": "먼저 관리자에게 인수인계부터 받아야겠다.",
	"light": "손전등부터 챙겨야겠다.",
	"guide": "자료실에서 지침서부터 챙겨야겠다.",
	"both": "손전등이랑 지침서부터 챙겨야겠다.",
}
## The breakdown (user: "엘리베이터 타고 3초정도 지나면 … 1분안에 비상탈출장치의 잠금을 풀고 안에 있는 레버를 당겨야해").
const RIDE_BREAK := 3.0
## Under the whole first part, from the first picture until the lift breaks down (user, 2026-12-13: "엘베 망가지기 전
## 처음 장소는 … 이런 브금 나오게 해줘", "좀 작게. 배경음처럼"): their office room tone, low on the music bus.
const ROOM_TONE := "office_room_tone_loop"
const ROOM_TONE_DB := -6.0
const ROOM_TONE_FADE := 3.0
const ESCAPE_TIME := 60.0
const GLASS_HITS := 2             # the escape box's glass: cracked by the first blow, gone with the second
## Pressing the glass with no hammer in hand: a knock with your fist, and the thought (mine, not the user's).
const BARE_THOUGHT := "……맨손으로는 깨지지 않는다."
const RED := Color(1.0, 0.07, 0.04)
## What the floor screen runs through once it has broken (user: "알수없는 숫자들로").
const SCRAMBLE := ["13", "-2", "B7", "0", "44", "?", "--", "88", "B13", "-0", "9", "77", "E4", "F", "000", "B44", "31",
	"-9", "4?", "B0", "7F", "-44"]
## On the guard's desk top (the south arm's island, its west block, south desk): along its front edge right of the chair
## (behind the chair's back a step away you could not see it), in front of the phone.
const LIGHT_AT := Vector3(-18.135, OfficeKit.DESK_H, -18.9)
const GUIDE_H := 0.3                                             # the folder picture's height (clip to foot)
const START_LOCAL := ServiceHall.FAR + Vector3(0, 0.05, -1.4)   # before the lift, your back to it (corridor space)
## In the CCTV room at its north console, watching the monitors (user: "관리자 cctv실 안에 앉아있는걸로"); he faces -Z
## at rot 0 and the chair +Z, hence the half turn.
const BOSS_AT := Terminal.SEC_CCTV_SEAT
const BOSS_YAW := Terminal.SEC_CCTV_SEAT_YAW - PI

var hall: ServiceHall
var boss: OfficeNpc
var in_office := false            # you have walked into the office
var office_door: OfficeDoor           # the office's west door (both copies, the views through it, carrying you across)
var _found := false               # the to-do (find the office) ticked off
var changed := false              # in the staff uniform
var has_light := false            # the flashlight found
var _uniform: Node3D              # what hangs in locker 04 (the uniform, then your own jacket)
var _uniform_use: Interactable
var _light_node: Node3D           # the flashlight on the desk
var _light_use: Interactable
var has_guide := false            # the guidelines found
var _guide: Node3D                # the folder in the records room's desk drawer
var _guide_use: Interactable
var _runner: OfficeNpc            # the manager, running up to you once you have the guidelines
var scare_armed := false          # the guidelines taken: he waits round the corner at E's south end (_corner_scare)

## Someone knocks from inside the records room as you come up to its shut door (user, 2026-12-13: "노크하는 소리.
## 자료실에 가까이 갔을 때 들리게 해줘") — the user's recording (Snd.KNOCK, four knocks), the leaf giving a little on
## each; once (Game flag "archive_knock"), and only before its door has ever been opened.
const KNOCK_NEAR := 4.5
const KNOCK_AT := [0.06, 0.24, 0.42, 0.72]          # (the knocks in the recording, s)
var scared := false               # ... and has come at you
var _heart: AudioStreamPlayer     # your heart pounding after he comes at you (_pounding_heart)
var power_found := false          # the power room's door opened
var lift_powered := false         # its lift panel thrown back on
var _power_tasks := false         # the two power lines have been put on the to-do list
var _thought_at := -100000
var _ready_thought_at := -100000  # the last "not yet" thought at the lift handle (_power_refused)
var riding := false               # in the lift, its doors shut, on the way down
var emergency := false            # broken down: the minute to pull the escape lever is running
var emergency_t := 0.0
var has_hammer := false           # the escape hammer taken from its clip
var smashing := false             # a swing at the glass under way
var glass_broken := false         # the escape box's glass smashed: the lever can be pulled
var pulled := false               # the escape lever pulled
var _bare_at := -100000           # (the last knock on the glass with no hammer)
var prologue_over := false        # passed out: the end of the prologue
var failed := false               # too late: the car fell
var _siren: AudioStreamPlayer
var _rattle: AudioStreamPlayer
var _scr_t := 0.0
var _flick_t := 0.0
var _jolt_t := 0.0


func setup() -> void:
	var t := d.terminal
	var cp := Game.checkpoint == "lift"                  # back at the lift after the car fell
	hall = t.service_hall
	# the office and the corridors round it lit
	for zn in t.zones:
		t.set_zone_light(zn, zn == "secoffice", true)
	(t.zones.secoffice as LightZone).night_dim = 1.0
	hall.zone.set_on(true, true)
	d.set_clock(21 * 60 + 52)
	_build_door()
	# the checkpoint is set as the car starts down, so you hold the kit by then (the lift handle waits for it); started
	# there directly (`--checkpoint lift`), or from a save made before it waited, you have it all the same
	if cp and _not_ready() != "":
		Game.set_flag("handover")
		for id: String in ["file", "radio", "flashlight", "guide", "camera"]:
			if not Game.has_item(id):
				Game.add_item(id)
	if cp and Game.flag("handover"):
		_put_to_bed()                                    # (he had gone to rest)
	else:
		boss = OfficeNpc.create(t.sec_root, BOSS_AT, BOSS_YAW)
		boss.hud = d.ui.hud
		boss.started.connect(func(): d.ui.hud.task_done(TASK_TALK))   # ticked as the talk begins (user)
		boss.line_said.connect(func(i: int):
			if i == OfficeNpc.FILE_LINE:
				_give_file()
			elif i == OfficeNpc.RADIO_LINE:
				_give_radio())
		boss.finished.connect(func(): Game.set_flag("handover"))
		Terminal.office_layers(boss)
		boss.set_chair(t.sec_cctv_chair)                 # (he swivels round in it to talk to you)
	if not cp:
		for id: String in ["file", "radio", "flashlight", "guide", "camera"]:
			Game.remove_item(id)
	_found = Game.flag("office_found")
	changed = Game.flag("uniform")
	has_light = Game.has_item("flashlight")
	has_guide = Game.has_item("guide")
	# no flashlight until you find one (its [F] hint hidden too), no camera until he gives you one
	d.player.flashlight_owned = has_light
	d.player.camera_owned = Game.has_item("camera")
	if d.player.flashlight_on:
		d.player.toggle_flashlight(0)
	d.ui.hud.set_flashlight_hint(has_light)
	_hang_uniform()
	if not has_light:
		_place_flashlight()
	if not has_guide:
		_place_guide()
	t.locker_toggled.connect(_locker_toggled)
	# [Tab] opens nothing until he hands you the file (the guidelines go in it once you find them)
	d.tab_opens = "guide" if Game.has_item("file") or has_guide else "none"
	d.ui.hud.hide_key_hints()                            # no controls guide on screen (user)
	# the lift: no power (the power room's lift panel is off) — back at the checkpoint it has power again
	var power := hall.power_room
	power_found = cp
	lift_powered = cp
	power.set_on(cp, true)
	power.can_throw = func(): return _not_ready() == ""
	power.refused.connect(_power_refused)
	power.door_opened.connect(_power_room_opened)
	power.switched_on.connect(_power_switched_on)
	t.lift.set_powered(cp)
	t.lift.refused.connect(_lift_refused)
	t.lift.ride_hook = _ride
	Game.remove_item("hammer")                           # (only ever taken in the breakdown, after the checkpoint)
	for c: Dictionary in t.lift.cars:
		(c.escape.hammer_use as Interactable).callback = _take_hammer
		(c.escape.glass_use as Interactable).callback = _hit_glass
		(c.escape.lever_use as Interactable).callback = _pull_lever
	# your back to the lift you came up in, its doors still open (back at the checkpoint: facing it)
	t.lift.open_now(0)
	d.player.teleport(Transform3D(Basis(Vector3.UP, PI) if cp else Basis(), hall.to_global(START_LOCAL)))
	d.player.zone_override = "servicehall"
	d.player.no_sprint = false                           # (running in the corridors is allowed — user: "그냥 복도에서 shift눌러서 달릴 수 있게")
	d.ui.cut_to(1.0)


func run() -> void:
	Snd.set_ambience("amb_night_loop", -20.0, 3.0)
	if Game.checkpoint == "lift":
		await _resume()
		return
	d.player.controls_enabled = false
	await _letter()
	d.terminal.lift.shut()                               # the doors slide shut behind you as the picture comes up
	Snd.set_music(ROOM_TONE, ROOM_TONE_DB, ROOM_TONE_FADE)
	await d.ui.fade_to(0.0, 1.8)
	d.player.controls_enabled = true
	d.objective("시설관리팀 관리실 찾기")
	await d.wait(0.6)
	# the to-do list, top left (user): both lines at once, each ticked off and gone when it is done
	d.ui.hud.task_show(TASK_FIND)
	d.ui.hud.task_show(TASK_TALK)
	await d.until(func(): return in_office)
	d.objective(TASK_TALK)
	await d.until(func(): return boss.talked)
	d.clear_objective()
	# what to do now: on the to-do list, top left
	await d.wait(0.4)
	_show_after()


## The to-do lines for after the handover that are not done yet (done before he finished: left out); the guidelines
## only recorded.
func _show_after() -> void:
	for task: String in TASKS_AFTER:
		if not (task == TASK_UNIFORM and changed) and not (task == TASK_LIGHT and has_light):
			d.ui.hud.task_show(task)
	if not has_guide:
		d.task(TASK_GUIDE)


## Back at the lift after the car fell (checkpoint "lift"): straight in, facing its open doors, with what is left of
## the to-do list.
func _resume() -> void:
	d.player.controls_enabled = true
	Snd.set_music(ROOM_TONE, ROOM_TONE_DB, ROOM_TONE_FADE)
	await d.ui.fade_to(0.0, 1.2)
	if not Game.flag("handover"):
		if not _found:
			d.ui.hud.task_show(TASK_FIND)
		d.ui.hud.task_show(TASK_TALK)
		await d.until(func(): return boss.talked)
		await d.wait(0.4)
	_show_after()


# --------------------------------------------------------------------------------------------
## The staff uniform on its hanger in locker 04 ([E] once the locker is open: 직원복으로 갈아입기) — or your own jacket,
## once you have changed.
func _hang_uniform() -> void:
	var hang: Node3D = d.terminal.sec_locker.hang
	_uniform = _clothes(hang, not changed)
	_uniform_use = Interactable.create(hang, Vector3(0, -0.32, 0.0), Vector3(0.34, 0.7, 0.22), "직원복으로 갈아입기", _change)
	_uniform_use.press_sound = ""
	_uniform_use.enabled = false
	_uniform_use.collision_layer = 0                     # behind the shut door: nothing to reach
	Terminal.office_layers(hang)


func _locker_toggled(open: bool) -> void:
	if _uniform_use and not changed:
		_uniform_use.enabled = open
		_uniform_use.collision_layer = Geo.LAYER_INTERACT if open else 0


## A jacket on a wire hanger under the rail (`hang`, facing +Z): the staff uniform — navy work jacket, grey reflective
## bands, a zip, a white name badge, its cap on the shelf above — or, once you have changed, your own jacket.
func _clothes(hang: Node3D, staff: bool) -> Node3D:
	var n := Node3D.new()
	n.name = "Uniform" if staff else "OwnJacket"
	hang.add_child(n)
	var wire := Mats.get_mat("metal")
	var cloth := Mats.std(Color(0.11, 0.14, 0.22), 0.85) if staff else Mats.std(Color(0.5, 0.47, 0.41), 0.9)
	Geo.cyl(n, Vector3(0, -0.02, 0), 0.003, 0.05, wire)                                      # the hook
	for s: float in [-1.0, 1.0]:
		var arm := Geo.box(n, Vector3(s * 0.09, -0.07, 0), Vector3(0.19, 0.006, 0.006), wire, false)
		arm.rotation.z = -s * 0.38
		var shoulder := Geo.box(n, Vector3(s * 0.1, -0.1, 0), Vector3(0.18, 0.05, 0.1), cloth, false)
		shoulder.rotation.z = -s * 0.36
		var sleeve := Geo.box(n, Vector3(s * 0.175, -0.38, 0.0), Vector3(0.075, 0.5, 0.075), cloth, false)
		sleeve.rotation.z = s * 0.07
	Geo.box(n, Vector3(0, -0.4, 0), Vector3(0.3, 0.58, 0.085), cloth, false)                # the body
	Geo.box(n, Vector3(0, -0.11, 0.025), Vector3(0.13, 0.05, 0.06), cloth, false)          # the collar
	if staff:
		var tape := Mats.std(Color(0.86, 0.88, 0.86), 0.3, 0.2)
		for y: float in [-0.52, -0.6]:
			Geo.box(n, Vector3(0, y, 0.044), Vector3(0.3, 0.022, 0.004), tape, false)
		for s: float in [-1.0, 1.0]:
			Geo.box(n, Vector3(s * 0.178, -0.5, 0.039), Vector3(0.076, 0.02, 0.004), tape, false)
		Geo.box(n, Vector3(0, -0.4, 0.044), Vector3(0.006, 0.56, 0.003), wire, false)         # zip
		Geo.box(n, Vector3(-0.08, -0.24, 0.045), Vector3(0.07, 0.035, 0.003), Mats.get_mat("plastic_white"), false)  # badge
		Geo.box(n, Vector3(0.08, -0.24, 0.045), Vector3(0.045, 0.03, 0.003), Mats.std(Color(0.12, 0.26, 0.62), 0.6), false)
		# the cap on the shelf
		var cap := Geo.sphere(n, Vector3(0, 0.15, -0.02), 0.08, cloth)
		cap.scale = Vector3(1.0, 0.55, 1.05)
		Geo.box(n, Vector3(0, 0.125, 0.085), Vector3(0.13, 0.008, 0.08), cloth, false)       # brim
	else:
		var hood := Geo.box(n, Vector3(0, -0.13, -0.05), Vector3(0.2, 0.14, 0.05), cloth, false)
		hood.rotation.x = 0.3
	return n


## [E] on the uniform: the screen goes dark, you change (fabric, a zip), your own jacket goes on the hanger.
func _change() -> void:
	if changed:
		return
	changed = true
	_uniform_use.enabled = false
	_uniform_use.collision_layer = 0
	d.player.controls_enabled = false
	await d.ui.fade_to(1.0, 0.45)
	Snd.play("cloth_change", -8.0, 1.0, "SFX")
	_uniform.queue_free()
	_uniform = _clothes(d.terminal.sec_locker.hang, false)
	Terminal.office_layers(_uniform)
	Game.set_flag("uniform")
	await d.wait(2.2)
	await d.ui.fade_to(0.0, 0.6)
	d.player.controls_enabled = true
	Events.notify.emit("직원복으로 갈아입었다.", "good")
	d.ui.hud.task_done(TASK_UNIFORM)


# --------------------------------------------------------------------------------------------
## The flashlight lying on the guard's desk (LIGHT_AT), two spare batteries beside it; [E] on it.
func _place_flashlight() -> void:
	var o: Node3D = d.terminal.sec_root
	_light_node = Node3D.new()
	_light_node.name = "Flashlight"
	o.add_child(_light_node)
	_light_node.position = LIGHT_AT
	_light_node.rotation.y = 0.06
	var black := Mats.std(Color(0.05, 0.05, 0.055), 0.4, 0.3)
	var grip := Mats.std(Color(0.1, 0.1, 0.11), 0.85)
	for p: Array in [[Vector3(-0.005, 0.019, 0), 0.018, 0.16, black], [Vector3(0.1, 0.027, 0), 0.027, 0.05, black],
			[Vector3(0.0785, 0.024, 0), 0.022, 0.02, black], [Vector3(-0.09, 0.0185, 0), 0.0175, 0.016, grip]]:
		var c := Geo.cyl(_light_node, p[0], p[1], p[2], p[3])
		c.rotation.z = PI / 2
	for k in 4:
		var ring := Geo.cyl(_light_node, Vector3(-0.055 + k * 0.022, 0.019, 0), 0.0188, 0.008, grip)
		ring.rotation.z = PI / 2
	var lens := Geo.cyl(_light_node, Vector3(0.1255, 0.027, 0), 0.023, 0.003, Mats.std(Color(0.78, 0.8, 0.78), 0.05, 0.7))
	lens.rotation.z = PI / 2
	Geo.box(_light_node, Vector3(0.045, 0.038, 0), Vector3(0.022, 0.008, 0.012), grip, false)   # the switch
	var bats := Node3D.new()
	o.add_child(bats)
	bats.position = LIGHT_AT + Vector3(-0.27, 0.0, -0.005)
	bats.rotation.y = PI / 2 + 0.1
	for k in 2:
		var bat := Geo.cyl(bats, Vector3(k * 0.022, 0.007, 0), 0.007, 0.05, Mats.std(Color(0.75, 0.6, 0.12), 0.5, 0.4))
		bat.rotation.x = PI / 2
	_light_use = Interactable.create(_light_node, Vector3(0.02, 0.03, 0), Vector3(0.28, 0.09, 0.12), "플래시 라이트 줍기", _take_light)
	_light_use.press_sound = ""
	Terminal.office_layers(_light_node)
	Terminal.office_layers(bats)


# --------------------------------------------------------------------------------------------
## The guidelines: the user's folder picture (assets/textures/level/guide_folder.png, cut out by
## tools/make_guide_tex.gd) lying in the records room's desk's top drawer (ArchiveRoom.guide_drawer — user: "지침서 책상
## 서랍에 넣어줘"), a kraft board under it; it rides with the drawer. [E] 지침서 챙기기 reaches it only while the drawer is
## open (its collider is off while it is shut, like the key card in a drawer used to be).
func _place_guide() -> void:
	var dr := ArchiveRoom.guide_drawer
	_guide = Node3D.new()
	_guide.name = "Guidelines"
	dr.inside.add_child(_guide)
	var h := GUIDE_H
	var w := h * 372.0 / 420.0
	# lying face up, its top toward the back of the drawer (readable from the front), a little askew
	_guide.transform = Transform3D(Basis(Vector3.UP, 0.06) * Basis(Vector3.RIGHT, -PI / 2), Vector3(-0.01, 0.017, h * 0.5 - 0.02))
	var pic := StandardMaterial3D.new()
	pic.albedo_texture = load("res://assets/textures/level/guide_folder.png")
	pic.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	pic.alpha_scissor_threshold = 0.5
	pic.roughness = 0.85
	pic.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = pic
	_guide.add_child(mi)
	mi.position = Vector3(0, h * 0.5, 0.001)
	# the folder's body under it (image x 24..322, y 20..401 of 372 x 420: without the tab and the clip)
	var bw := w * (322.0 - 24.0) / 372.0
	var bh := h * (401.0 - 20.0) / 420.0
	var bx := w * ((24.0 + 322.0) * 0.5 / 372.0 - 0.5)
	var by := h * (1.0 - (20.0 + 401.0) * 0.5 / 420.0)
	Geo.box(_guide, Vector3(bx, by, -0.008), Vector3(bw, bh, 0.016), Mats.std(Color(0.7, 0.55, 0.37), 0.85), false)
	_guide_use = Interactable.create(_guide, Vector3(0, h * 0.5, 0.0), Vector3(w, h, 0.12), "지침서 챙기기", _take_guide)
	_guide_use.press_sound = ""
	Geo.seal(_guide)
	var layer := _guide_use.collision_layer
	_guide_use.collision_layer = layer if dr.is_open else 0
	dr.toggled.connect(func(x: Drawer):
		if is_instance_valid(_guide_use):
			_guide_use.collision_layer = layer if x.is_open else 0)


func _take_guide() -> void:
	if has_guide:
		return
	has_guide = true
	Snd.play("page_flip", -6.0)
	Game.add_item("guide")
	_guide.queue_free()
	_guide = null
	_guide_use = null
	Events.notify.emit("지침서를 찾았다.", "good")
	d.task_done(TASK_GUIDE)
	# it goes in the file he handed you ([Tab]: its first spread has the guidelines' sheet now; it was empty)
	d.tab_opens = "guide"
	_arm_scare()
	await d.wait(1.2)
	Events.notify.emit("지침서를 파일에 끼워 넣었다.", "info")


## Once you have the guidelines the manager comes for you — not in the records room any more (user, 2026-12-01: "자료
## 찾고 나와서 복도 쭉 걸어온 다음에 코너에서 도는 구간에 관리자 뛰어오고 확 튀어나와서 말 거는걸로 해줘 점프스퀘어
## 처럼"; it was "자료실에서 지침서를 얻으면 우측에서 관리자가 뛰어와서 말을 걸어"). He waits out of sight in S
## (SCARE_FROM); when you come back down E to within SCARE_Z of its south end, where it turns west into S, he comes
## running round the corner and is in your face: a sting, a jolt, your eyes pulled to him, a moment you cannot move
## (_scare_hit); he stops SCARE_GAP from you and talks: he forgot to give you something, and holds out a camera — it
## is yours on CAMERA_LINE — and says to photograph anything out of the ordinary and put the pictures in the guidelines'
## file (user: "헉헉 거리는 대사는 지워주고 전달해 주지 못한게 있다며 카메라를 전달해줘. 그러면서 이상현상이 보이면
## 찍어서 파일안에 넣으라고 하는 대사로"; the lines as the user wrote them, 2026-12-04).
const ARCHIVE_LINES := [
	"깜빡하고 전해 드리지 못한 게 있어서요.",
	"카메라입니다. 근무하실 때 꼭 챙겨 다니세요.",
	"순회하시다가 특이사항이 보이면 이걸로 찍어 두세요.",
	"찍은 사진은 지침서 파일 안에 넣어 두시면 됩니다.",
	"...그럼, 수고하세요.",
]
const CAMERA_LINE := 1
const SCARE_FROM := Vector3(-15.8, 0.0, -11.75 + ServiceHall.HG)     # where he waits, out of sight in S (corridor space)
const SCARE_CORNER := Vector3(-12.0, 0.0, -12.05)   # round the end of E's west wall, into E
const SCARE_ROUND := 0.7                            # this near the corner he turns for you (he swings round it)
## You, coming down E, this far south: he comes (S opens at -12.85). Early enough that he is round the corner while
## you are still ~3 m short of it at a walk — room for him to charge and brake into you (at -13.7 he was out of the
## corner on top of you and could only stop dead).
const SCARE_Z := -16.5
const SCARE_SPEED := 6.2                            # (you sprint at 4.4)
const SCARE_GAP := 0.8                              # he stops this close to you
const SCARE_HIT := 2.3                              # ... and the sting hits when he is this close
const BED_WALK := [Vector3(-12.9, 0.0, -11.75 + ServiceHall.HG), Vector3(-23.65 - ServiceHall.HG, 0.0, -11.75 + ServiceHall.HG),
	Vector3(-23.65 - ServiceHall.HG, 0.0, -15.5)]   # then to the door (down the middles of S and W)
const BED_WALK_SPEED := 1.5


## The guidelines taken: he will be round the corner at E's south end (the one at his desk or on his bed goes then).
func _arm_scare() -> void:
	if _runner or scared:
		return
	scare_armed = true


## Coming down E past SCARE_Z (from the records room), the handover heard (guidelines taken before it: he comes the
## next time you come down E after it): his running steps, round the corner, at you.
func _scare_due() -> bool:
	if not Game.flag("handover") or riding or prologue_over:
		return false
	var q := hall.to_local(d.player.global_position)
	var e: Rect2 = ServiceHall.HALLS.e
	return q.x > e.position.x and q.x < e.end.x and q.z > SCARE_Z and q.z < e.end.y and absf(q.y) < 1.0


func _corner_scare() -> void:
	scare_armed = false
	scared = true
	if boss:                                             # (at his desk or asleep on the bed: out of sight from E)
		if boss.talking:
			boss._end_talk()
		boss.queue_free()
	_runner = OfficeNpc.create_standing(hall, SCARE_FROM, -PI / 2)
	_runner.hud = d.ui.hud
	boss = _runner
	# out of S and round the corner without stopping at it, then straight at the spot right in front of you, wherever
	# you are by then — the path is renewed every frame, his speed carries on and he brakes hard into that spot
	# (OfficeNpc: a skid if it comes up too soon)
	var rounded := false
	var hit := false
	var stop := SCARE_CORNER
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(_runner) and Time.get_ticks_msec() - t0 < 8000:
		var you := hall.to_local(d.player.global_position)
		you.y = 0.0
		var at := _runner.position
		at.y = 0.0
		if not rounded and at.distance_to(SCARE_CORNER) < SCARE_ROUND:
			rounded = true
		var to := (at if rounded else SCARE_CORNER) - you      # the side he comes at you from
		to.y = 0.0
		if not hit:                        # (from the sting on, the spot stays put: if it kept coming toward him
			stop = you + to / maxf(to.length(), 0.001) * SCARE_GAP     # as you drift on, he could not brake into it)
		_runner.run_path([stop] if rounded else [SCARE_CORNER, stop], SCARE_SPEED)
		if rounded and not hit and at.distance_to(you) < SCARE_HIT:
			hit = true
			_scare_hit(stop)
		await get_tree().process_frame
		if not is_instance_valid(_runner) or not _runner.moving():
			break
	if not is_instance_valid(_runner):
		return
	_runner.run_path([])
	if not hit:
		_scare_hit(stop)
	Geo.blocker(_runner, Vector3(0, 0.9, 0), Vector3(0.5, 1.8, 0.34))
	_runner.line_said.connect(func(i: int):
		if i == CAMERA_LINE:
			_give_camera())
	_runner.finished.connect(_go_to_bed)
	# a breath while he rocks back up out of the stop, then the camera in his hand, held out to you (it changes
	# hands on its line), and he talks as he straightens up
	await d.wait(0.35)
	if not is_instance_valid(_runner):
		return
	_runner.hold(_camera_prop())
	await d.wait(0.3)
	if not is_instance_valid(_runner):
		return
	_runner.say_lines(ARCHIVE_LINES)


## His talk over, he goes off to bed (user, 2026-12-01: "관리자 두번째 복도에서 마주쳤을때 카메라 주고 설명 다 한
## 다음 관리실안에 있는 숙직실로 들어가서 눕는걸로 해줘"): he walks away west along S, up W to the office's door,
## which opens for him; he goes in, it shuts behind him, and he is lying asleep on the night-duty room's bed from then
## on (_put_to_bed — as he is after the handover). Out of your way: nothing of him blocks the corridor while he walks.
## (You in the office when he gets there: the door stays shut, he is simply in bed.)
func _go_to_bed() -> void:
	if not is_instance_valid(_runner):
		return
	var r := _runner
	for b in r.find_children("*", "StaticBody3D", true, false):
		b.queue_free()
	var door := ServiceHall.ENTRY
	r.run_path(BED_WALK + [door + Vector3(-0.75, 0.0, 0.0)], BED_WALK_SPEED)
	await r.arrived
	if not is_instance_valid(r):
		return
	if office_door.side == 0 and not riding and not prologue_over:
		if not office_door.is_open:
			office_door.set_open(true)
		await d.wait(0.7)
		if not is_instance_valid(r):
			return
		r.run_path([door + Vector3(1.25, 0.0, 0.0)], BED_WALK_SPEED)
		await r.arrived
	if is_instance_valid(r):
		r.queue_free()
	if boss == r:
		boss = null
	_runner = null
	await d.wait(0.15)
	if office_door.side == 0:
		office_door.close_soon(0.2)                      # (shuts as soon as nobody stands in the doorway)
	_put_to_bed()


## The moment he is on you: a sting and a low hit — the sting rings on down the corridor (a second copy through the
## long reverb; on its own it died within a second) and your heart pounds and slowly calms (_pounding_heart) — the
## view jolts and flinches back, your eyes are pulled to where his face will be when he stops (`stop`, corridor
## space: aiming at where he was left the view on empty air while he ran on), and for a breath you cannot move.
func _scare_hit(stop: Vector3) -> void:
	var p := d.player
	Snd.play("stinger_hit", 0.0)
	Snd.play("stinger_hit", -4.0, 0.96, "RevLong")
	Snd.play("sub_boom", -8.0)
	_pounding_heart()
	p.add_shake(0.45)
	p.look_at_point(hall.to_global(Vector3(stop.x, 1.6, stop.z)), 0.2)
	var was := p.controls_enabled
	p.controls_enabled = false
	var flinch := create_tween()
	flinch.tween_property(p, "view_drop", 0.07, 0.08).set_trans(Tween.TRANS_SINE)
	flinch.tween_property(p, "view_drop", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	await d.wait(0.9)
	if was and not riding and not prologue_over:
		p.controls_enabled = true


## Your heart after the scare: in at once and fast, then slowing and fading over ~8 s as he talks, so the sting does
## not drop into silence.
func _pounding_heart() -> void:
	if _heart == null:
		_heart = AudioStreamPlayer.new()
		_heart.bus = "SFX"
		add_child(_heart)
	_heart.stream = Snd.stream("heartbeat_loop")
	if _heart.stream == null:
		return
	_heart.volume_db = -30.0
	_heart.pitch_scale = 1.45
	_heart.play()
	var tw := create_tween()
	tw.tween_property(_heart, "volume_db", -10.0, 0.25)
	tw.tween_interval(2.2)
	tw.tween_property(_heart, "volume_db", -48.0, 6.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(_heart.stop)
	create_tween().tween_property(_heart, "pitch_scale", 1.0, 8.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## A compact camera (its front +Z, top +Y): a dark body with a grip, the lens in a silver ring, a flash window, the
## shutter button, a wrist strap.
func _camera_prop() -> Node3D:
	var c := Node3D.new()
	c.name = "Camera"
	var body := Mats.std(Color(0.11, 0.11, 0.12), 0.5)
	var silver := Mats.std(Color(0.7, 0.7, 0.68), 0.3, 0.5)
	Geo.box(c, Vector3.ZERO, Vector3(0.11, 0.064, 0.032), body, false)
	Geo.box(c, Vector3(-0.045, -0.002, 0.019), Vector3(0.022, 0.056, 0.008), Mats.std(Color(0.05, 0.05, 0.05), 0.8), false)   # grip
	var ring := Geo.cyl(c, Vector3(0.012, -0.002, 0.024), 0.024, 0.018, silver)
	ring.rotation.x = PI / 2
	var lens := Geo.cyl(c, Vector3(0.012, -0.002, 0.034), 0.016, 0.004, Mats.std(Color(0.03, 0.04, 0.06), 0.05, 0.3))
	lens.rotation.x = PI / 2
	Geo.box(c, Vector3(0.038, 0.02, 0.0165), Vector3(0.018, 0.01, 0.002), Mats.std(Color(0.85, 0.86, 0.84), 0.2), false)   # flash
	Geo.cyl(c, Vector3(-0.036, 0.035, 0.0), 0.007, 0.006, silver)                                                         # shutter
	Geo.box(c, Vector3(0.055, -0.012, 0.0), Vector3(0.006, 0.03, 0.008), Mats.std(Color(0.08, 0.08, 0.09), 0.7), false)  # strap
	return c


## He gives you the camera: into your belongings, a pickup sound, a toast.
func _give_camera() -> void:
	if Game.has_item("camera"):
		return
	if _runner:
		_runner.release()
	Game.add_item("camera")
	d.player.camera_owned = true
	Snd.play("card_pickup", -6.0)
	Events.notify.emit("카메라를 받았다.", "good")
	await d.wait(1.4)
	Events.notify.emit("[우클릭] 카메라를 꺼낼 수 있습니다.", "info")


func _take_light() -> void:
	if has_light:
		return
	has_light = true
	Snd.play("key_pickup", -6.0)
	Game.add_item("flashlight")
	d.player.flashlight_owned = true
	d.ui.hud.set_flashlight_hint(true)
	_light_node.queue_free()
	_light_node = null
	_light_use = null
	Events.notify.emit("플래시 라이트를 찾았다.", "good")
	d.ui.hud.task_done(TASK_LIGHT)
	await d.wait(1.4)
	Events.notify.emit("[F] 손전등을 켜고 끌 수 있습니다.", "info")


## He hands you the file as he tells you to report in it ("(파일을 건네주며) 여기에 정리해서 관리실로 보고해 주시면
## 되고요."): the guidelines' file — the open case file [Tab] brings up (GuideView). Yours from here (tile bottom right,
## with its key); its photo log and collected material are in use at once, the guidelines' sheet goes in it once you
## take them from the records room (user, asked: the file is today's [Tab] file).
func _give_file() -> void:
	if Game.has_item("file"):
		return
	Game.add_item("file")
	Snd.play("page_flip", -8.0, 0.9)
	Snd.play("card_pickup", -8.0)
	Events.notify.emit("지침서 파일을 받았다.", "good")
	d.tab_opens = "guide"
	await d.wait(1.2)
	Events.notify.emit("[TAB] 지침서 파일을 열 수 있습니다.", "info")


## He hands you the radio as he tells you what it is for: it goes in your belongings (the tile bottom right), a toast
## says so, a pickup and the radio's own click (user: "무전기를 얻었다는 표시가 있었으면").
func _give_radio() -> void:
	if Game.has_item("radio"):
		return
	Game.add_item("radio")
	Snd.play("card_pickup", -6.0)
	Snd.play("radio_on", -16.0, 1.05)
	Events.notify.emit("무전기를 받았다.", "good")


# --------------------------------------------------------------------------------------------
## The lift's call button pressed while it has no power: you think it through (two lines, as subtitles of your own),
## and the first time two lines join the to-do list (the power room, the lift's power). Not more often than every 6.5 s.
func _lift_refused(_i: int) -> void:
	if lift_powered:
		return
	var now := Time.get_ticks_msec()
	if now - _thought_at < 6500:
		return
	_thought_at = now
	Events.subtitle.emit("self", LIFT_THOUGHT[0], 2.6)
	await d.wait(2.7)
	Events.subtitle.emit("self", LIFT_THOUGHT[1], 3.2)
	if _power_tasks:
		return
	_power_tasks = true
	await d.wait(0.6)
	if not power_found:
		d.task(TASK_POWER_FIND)
	if not lift_powered:
		d.task(TASK_POWER_ON)


func _power_room_opened() -> void:
	if power_found:
		return
	power_found = true
	Game.set_flag("power_found")
	d.task_done(TASK_POWER_FIND)


## What is still to be done before the work can start (READY_THOUGHT's key), "" when you have it all: the handover
## heard with the file and the radio in hand, then the flashlight and the guidelines.
func _not_ready() -> String:
	if not Game.flag("handover") or not Game.has_item("file") or not Game.has_item("radio"):
		return "talk"
	var light := Game.has_item("flashlight")
	var guide := Game.has_item("guide")
	if not light and not guide:
		return "both"
	if not light:
		return "light"
	if not guide:
		return "guide"
	return ""


## [E] on the lift handle too soon (PowerRoom.refused): you think what is still to be done, a subtitle of your own;
## not more often than every 3.5 s.
func _power_refused() -> void:
	var key := _not_ready()
	if key == "":
		return
	var now := Time.get_ticks_msec()
	if now - _ready_thought_at < 3500:
		return
	_ready_thought_at = now
	Events.subtitle.emit("self", READY_THOUGHT[key], 3.0)


func _power_switched_on() -> void:
	lift_powered = true
	power_found = true
	Game.set_flag("lift_power")
	d.task_done(TASK_POWER_FIND)
	d.task_done(TASK_POWER_ON)
	# the panel spat sparks as it came on (PowerRoom._spark_burst): you think it through, a subtitle of your own
	# at the bottom that goes again (user: "불꽃 튀기면서 전력이 불안정 하다는 설명 아래 띄워주고 사라지게")
	await d.wait(0.8)
	Events.subtitle.emit("self", POWER_THOUGHT, 3.4)


# --------------------------------------------------------------------------------------------
## A floor pressed in the car (Lift.ride_hook; its doors have just shut): the car starts down, and RIDE_BREAK s in it
## breaks down. The checkpoint is here: fall, and you are back at the lift with what you have now.
func _ride(f: int) -> void:
	var lift := d.terminal.lift
	if riding or not lift.is_inside(0):
		lift._go_lamps(f, false)
		lift.release()
		return
	riding = true
	Game.set_checkpoint("lift")
	Snd.play("lift_jolt", -6.0, 1.0, "SFX")
	d.player.add_shake(0.08)
	lift.motor_to(-10.0, 0.8)
	lift.show_text("4", "▼")
	await d.wait(1.6)
	lift.show_text("3", "▼")
	await d.wait(RIDE_BREAK - 1.6)
	_break_down()


## It breaks down: a bang, the light red, the alarm, the car shaking, the floor screen running wild (in _process);
## the escape hammer can be taken from its clip now, and the escape box's glass broken.
func _break_down() -> void:
	var lift := d.terminal.lift
	emergency = true
	emergency_t = 0.0
	Snd.set_music("", 0.5)                               # (the room tone goes with the bang)
	Snd.play("lift_bang", -1.0, 1.0, "SFX")
	Snd.play("sub_boom", -6.0, 0.9, "SFX")
	d.player.add_shake(0.9)
	lift.motor_to(-7.0, 0.3, 0.72)
	lift.car_light(RED, 1.1)
	# the alarm: the user's recording (2026-12-13: "freesound_community-alarm-1-with-reverberation-30031.mp3 엘리베이터
	# 고장났을 때 나는 소리"), a bell ringing once a second in a hall, looped seamlessly over 13 rings (lift_alarm_loop)
	_siren = _loop_player("lift_alarm_loop", 2.0)        # (user: "좀 더 키워줘": was -4)
	_rattle = _loop_player("lift_shake_loop", -5.0)
	var esc := _esc()
	for key: String in ["hammer_use", "glass_use"]:
		(esc[key] as Interactable).enabled = true
		(esc[key] as Interactable).collision_layer = Geo.LAYER_INTERACT


func _esc() -> Dictionary:
	return d.terminal.lift.cars[0].escape


func _loop_player(sound: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = "SFX"
	p.stream = Snd.stream(sound)
	p.volume_db = db
	add_child(p)
	p.play()
	return p


## [E] on the escape hammer in its clip: it snaps out into your hand (an item from now on — Wake breaks the stairs'
## padlock with it).
func _take_hammer() -> void:
	if not emergency or has_hammer:
		return
	has_hammer = true
	var esc := _esc()
	var use := esc.hammer_use as Interactable
	use.enabled = false
	use.collision_layer = 0
	(esc.hammer as Node3D).visible = false
	Snd.play_at("hammer_take", (esc.hammer as Node3D).global_position, -3.0, 1.0, 3.0)
	Game.add_item("hammer")
	Events.notify.emit("비상 망치를 챙겼다.", "good")
	(esc.glass_use as Interactable).prompt = "망치로 유리 깨기"


## [E] on the escape box's glass. With the hammer: you step up to it and smash it — cracked by the first blow, gone with
## the second (GLASS_HITS), the pieces on the floor — and the lever inside can be pulled. Without: a knock with your
## fist, and the thought (BARE_THOUGHT, not more often than every 4 s).
func _hit_glass() -> void:
	if not emergency or glass_broken or smashing:
		return
	var esc := _esc()
	var glass: Node3D = esc.glass
	if not has_hammer:
		Snd.play_at("glass_knock", glass.global_position, -2.0, randf_range(0.95, 1.05), 3.0)
		d.player.add_shake(0.04)
		if Time.get_ticks_msec() - _bare_at > 4000:
			_bare_at = Time.get_ticks_msec()
			Events.subtitle.emit("self", BARE_THOUGHT, 2.6)
		return
	smashing = true
	var p := d.player
	var use := esc.glass_use as Interactable
	use.enabled = false
	use.collision_layer = 0
	p.cutscene = true
	var box: Node3D = esc.root
	var aim := glass.global_position + box.global_basis.z * 0.004
	await Hammer.approach(p, aim, box.global_basis.z)
	if not emergency:
		return
	var on_hit := func(k: int) -> void:
		if k == 0:
			Snd.play_at("glass_crack", aim, 0.0, randf_range(0.97, 1.03), 3.0)
			Lift.escape_crack(esc)
		else:
			Snd.play_at("glass_shatter", aim, 0.0, 1.0, 4.0)
			Lift.escape_shatter(esc)
			p.add_shake(0.12)
	await Hammer.smash(p, GLASS_HITS, on_hit, p.camera.global_position.distance_to(aim))
	if not emergency:
		return
	Hammer.stand_up(p)
	p.cutscene = false
	smashing = false
	glass_broken = true
	var lever_use := esc.lever_use as Interactable
	lever_use.enabled = true
	lever_use.collision_layer = Geo.LAYER_INTERACT


## [E] on the lever: pulled down hard; the emergency brake bites.
func _pull_lever() -> void:
	if not emergency or not glass_broken or pulled:
		return
	pulled = true
	var esc := _esc()
	var lever_use := esc.lever_use as Interactable
	lever_use.enabled = false
	lever_use.collision_layer = 0
	var lever: Node3D = esc.lever
	Lift.escape_pull(esc)
	Snd.play_at("lift_lever", lever.global_position, -2.0, 1.0, 3.0)
	await d.wait(0.25)
	_stop_car()


## The brake: the car screams to a stop, the alarm dies, the light goes out — and you pass out (the end of the
## prologue).
func _stop_car() -> void:
	var lift := d.terminal.lift
	var p := d.player
	emergency = false
	Snd.play("lift_brake", -1.0, 1.0, "SFX")
	var t0 := 0.0
	while t0 < 2.25:
		p.add_shake(0.06)
		lift.car_light(RED, 1.0 if randf() > 0.3 else randf_range(0.0, 0.35))
		lift.show_text(SCRAMBLE[randi() % SCRAMBLE.size()], "")
		await d.wait(0.06)
		t0 += 0.06
	# the slam: everything stops
	Snd.play("sub_boom", -2.0, 0.8, "SFX")
	p.add_shake(1.0)
	for pl: AudioStreamPlayer in [_siren, _rattle]:
		if pl:
			pl.stop()
	lift.motor_to(-60.0, 0.08)
	lift.car_light(RED, 0.0)
	lift.show_text("", "")
	p.controls_enabled = false
	await d.wait(0.5)
	# he passes out: the view sinks and tips, the eyes close
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "view_drop", 1.15, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(p, "view_roll", 0.55, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var lids := create_tween()
	for step: Array in [[0.55, 0.35], [0.2, 0.25], [0.8, 0.4], [0.5, 0.3], [1.0, 0.35]]:
		lids.tween_property(p, "eyes_script", step[0], step[1]).set_trans(Tween.TRANS_SINE)
	await d.wait(1.4)
	Snd.play("body_fall", -4.0, 0.95, "SFX")
	d.ui.fade_to(1.0, 0.4)
	await d.wait(3.0)
	prologue_over = true
	if OS.get_cmdline_user_args().has("--storytest"):
		return                                           # (the story test takes it from here)
	p.eyes_script = -1.0
	Game.finish_shift1()


## Too late: a cable snaps and the car falls; black on the impact, and back to the lift (the checkpoint).
func _fall() -> void:
	var lift := d.terminal.lift
	var p := d.player
	emergency = false
	failed = true
	for key: String in ["hammer_use", "glass_use", "lever_use"]:
		var u := _esc()[key] as Interactable
		u.enabled = false
		u.collision_layer = 0
	if _rattle:
		_rattle.stop()
	Snd.play("lift_fall", 0.0, 1.0, "SFX")
	p.controls_enabled = false
	lift.motor_to(-4.0, 0.4, 1.6)
	var t0 := 0.0
	while t0 < 2.7:
		p.add_shake(0.08)
		lift.car_light(RED, randf_range(0.0, 1.0) if randf() > 0.4 else 0.0)
		await d.wait(0.05)
		t0 += 0.05
	d.ui.cut_to(1.0)
	for pl: AudioStreamPlayer in [_siren, _rattle]:
		if pl:
			pl.stop()
	lift.motor_to(-60.0, 0.01)
	Snd.play("lift_bang", 0.0, 0.55, "SFX")
	Snd.play("sub_boom", 0.0, 0.7, "SFX")
	await d.wait(2.4)
	Game.restart_checkpoint()


## The letter on black, a paragraph at a time, then "any key".
func _letter() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	# only the letter is in the centred column, so it sits in the middle of the screen (user: "화면의 중앙에");
	# the "any key" hint is pinned near the bottom on its own. (A handwritten card version was tried and dropped the
	# same day — user: "그 전으로 되돌려줘".)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 52)        # (lines and paragraphs spaced out — user: "글자 단이 너무 붙어")
	center.add_child(col)
	var paras: Array[RichTextLabel] = []
	for i in LETTER.size():
		# a plain, square-cut face (user: "담백하고 각진 글씨체"): the sign face (Bahnschrift) with the plain Korean gothic
		var r := UiKit.rich(LETTER[i], 26, Color(0.9, 0.9, 0.88), "display")
		r.custom_minimum_size = Vector2(1000, 0)
		# the part in bold is the one to remember: yellow (user: "시설관리팀 관리실로 방문해 여기는 노란색으로")
		var body := r.text.replace("[b]", "[b][color=#ffc21a]").replace("[/b]", "[/color][/b]")
		if i == 0:
			body = "[font_size=31][b]%s[/b][/font_size]" % body              # the heading
		r.text = "[center]%s[/center]" % body
		r.add_theme_constant_override("line_separation", 16)
		r.modulate.a = 0.0
		col.add_child(r)
		paras.append(r)
	var hint := UiKit.label("계속하려면 아무 키나 누르세요", 18, UiKit.TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate.a = 0.0
	root.add_child(hint)
	hint.anchor_left = 0.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 0.0
	hint.offset_right = 0.0
	hint.offset_top = -110.0
	hint.offset_bottom = -76.0
	await d.wait(0.6)
	# a sentence at a time, quicker (user: "문단이 나오는 속도가 너무 빨라", "아주 조금 빠르게", then "합격메세지 올라오는거
	# 너무 느려" and "문장만 좀 더 빠르게": each fades in over 0.8 s, the next 1.4 s later)
	for r in paras:
		r.create_tween().tween_property(r, "modulate:a", 1.0, 0.8)
		await d.wait(1.4)
	await d.wait(0.5)
	var breathe := hint.create_tween().set_loops()
	breathe.tween_property(hint, "modulate:a", 0.85, 1.1)
	breathe.tween_property(hint, "modulate:a", 0.35, 1.1)
	# any key (let go of whatever was held when the game started first)
	if OS.get_cmdline_user_args().has("--storytest"):
		await d.wait(1.5)                                   # (the bot presses nothing: let a shot see the hint)
	await d.until(func(): return not Input.is_anything_pressed())
	await d.until(func(): return Input.is_anything_pressed() or OS.get_cmdline_user_args().has("--storytest"))
	breathe.kill()
	var out := root.create_tween()
	out.tween_property(root, "modulate:a", 0.0, 0.9)
	await out.finished
	layer.queue_free()


# --------------------------------------------------------------------------------------------
## The office's door on the west corridor (OfficeDoor: both copies together, a view through it each way, carried across
## as you walk through, shutting itself behind you). Opened from the corridor the first time: the office is found.
func _build_door() -> void:
	office_door = OfficeDoor.create(d)
	office_door.opened.connect(func(from_side: int):
		if from_side == 0 and not _found:
			_found = true
			Game.set_flag("office_found")
			d.ui.hud.task_done(TASK_FIND))               # found it: ticked, and the line goes (user)
	office_door.crossed.connect(_crossed)


func _crossed(to: int) -> void:
	if to == 1:
		in_office = true
	elif boss.talked and not boss.asleep and not boss.standing:
		_to_bed()


## He has gone to rest (his last line): once you are out of the office after the handover, he is asleep on the
## night-duty room's bed when you come back (user: "관리실 나갔다 들어오면 관리자는 숙직실 침대 위에 누워있게").
func _to_bed() -> void:
	if boss.talking:
		boss._end_talk()
	boss.queue_free()
	_put_to_bed()


func _put_to_bed() -> void:
	boss = OfficeNpc.create_asleep(d.terminal.dorm_bed, Vector3(-0.04, 0.54, 0.0), 0.0)
	boss.hud = d.ui.hud
	Geo.seal(boss)                                       # (the room's own lamps light only what is sealed)


func _process(delta: float) -> void:
	if scare_armed and _scare_due():
		_corner_scare()
	if not Game.flag("archive_knock"):
		_knock_check()
	if emergency:
		_breaking_down(delta)


## Near the records room's shut door the first time: a knock from inside it (see KNOCK_NEAR).
func _knock_check() -> void:
	if not (d.terminal is Terminal):                    # (the level bake strips the scripts while this still runs)
		return
	var hall := d.terminal.service_hall
	var door: Dictionary = hall.doors_by["자료실"]
	if door.get("open", false):
		Game.set_flag("archive_knock")              # (opened before anyone knocked: no knock any more)
		return
	var at := hall.to_global(Vector3(ArchiveRoom.DOOR_X, 1.25, ArchiveRoom.DOOR_Z - 0.35))
	if d.player.global_position.distance_to(at) > KNOCK_NEAR:
		return
	Game.set_flag("archive_knock")
	Snd.play_at(Snd.KNOCK, at, -2.0, 1.0, 5.0, 30.0)
	var leaf: Node3D = door.leaf
	var tw := leaf.create_tween()
	var t := 0.0
	for k: float in KNOCK_AT:
		tw.tween_interval(maxf(0.0, k - t))
		tw.tween_property(leaf, "rotation:y", deg_to_rad(0.35), 0.03)
		tw.tween_property(leaf, "rotation:y", 0.0, 0.06)
		t = k + 0.09


## The minute after the breakdown: the car shaking harder as it runs out (jolts now and then), the red light
## flickering, the floor screen jumping between numbers that mean nothing; at ESCAPE_TIME the car falls.
func _breaking_down(delta: float) -> void:
	var lift := d.terminal.lift
	var p := d.player
	emergency_t += delta
	if emergency_t >= ESCAPE_TIME:
		_fall()
		return
	var k := emergency_t / ESCAPE_TIME
	var base := 0.5 + 0.25 * k
	if p._shake < base:
		p.add_shake(base - p._shake)
	_jolt_t -= delta
	if _jolt_t <= 0.0:
		_jolt_t = randf_range(1.0, 3.2) * (1.0 - 0.5 * k)
		Snd.play("lift_jolt", -3.0, randf_range(0.65, 0.85), "SFX")
		p.add_shake(0.3)
	_flick_t -= delta
	if _flick_t <= 0.0:
		_flick_t = randf_range(0.04, 0.3)
		lift.car_light(RED, randf_range(0.85, 1.15) if randf() > 0.15 else randf_range(0.0, 0.3))
	_scr_t -= delta
	if _scr_t <= 0.0:
		_scr_t = randf_range(0.08, 0.4) * (1.0 - 0.6 * k)
		var arrows := ["▲", "▼", "", "▼"]
		lift.show_text(SCRAMBLE[randi() % SCRAMBLE.size()], arrows[randi() % arrows.size()])
