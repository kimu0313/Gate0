class_name BaggageStory
extends StoryScript
## B1 — the baggage sorting hall (user, 2026-12-12: "B1의 진행은 이렇게 정리하면 돼" — 1 B1 진입, 2 바코드 스캔, 3 컨베이어
## 수리, 4 작업구역 청소 (ETT), 5 업무 완료 및 보고 → 다음 층; asked, they chose: melt the old B1 beats into it, the orders
## come from the control room's terminal and not the radio, ETT is the same thing made of bags and it hunts you, and B1 is
## left through a vent). The details below are mine, not the user's — the scan readouts, the line starting by itself and
## jamming, what is caught in it, the breaker cabinet and its code, the stains, the report and the vent's way out.
##
## You come down the stairs from 4F (Wake: the padlocked gate) and through the stairwell's B1 door straight onto
## the hall's floor; the door shuts behind you and will not open again. The manager comes on the radio: he is down on B1
## too and sees nobody (you are in the accident's year: see RADIO_ARRIVE) — he gives no orders.
##
## 1 — the control room (its door opens): the supervisor's terminal has tonight's work order (ORDER_BODY): scan LINE 2's
## bags, repair LINE 2, clean the storage room, then report here. The barcode scanner lies on the same desk.
## 2 — LINE 2: power it on the control room's LINE POWER panel (its panel on the line control desk, on the deck over the
## lobby, is dead till then), start it there. The order's bags come out of the screening machine one at a time and stop at
## LINE 2's scan station on the strip (quiet holds): [E] scans each (SCANS — a
## ticket dated 1987, the same bag twice, a bag that weighs as much as a man). The sixth is the leather bag nobody checked
## in: the line jams, the machine alarms (UNKNOWN), the scanner cannot read it — its paper tag reads flight SH 000 to GATE 0,
## 0SH 000217 (you keep it). Stop the line: something moves inside it, and once you look away it is gone. The terminal looks
## the number up and the printer prints the one record it finds — flight SH 000 left GATE 0 on 3 November 1987 with its
## crew and 41 passengers and vanished after its last contact at 02:17 (the clue to every code here); while it prints the
## video wall's camera on the storage room's door shows someone standing there who is not there.
## 3 — LINE 2 starts by itself, grinds and trips (FAULT). At the screening machine's exit mouth something is caught: you
## pull, the lights go, the belt runs, something pulls back — and you are left holding a wired bundle of 41 SH 000 tags.
## The breaker: LINE 2's cabinet on the MCC lineup (the MCC room off the lobby) has a keypad and a note ("그날,
## 마지막 교신 시각") — 0217 opens it; raise the breaker, restart at the desk. The storage room's door, locked till now, creaks
## open by itself.
## 4 — the mop by the control room's north door; four dark stains on the storage room's floor, deeper in each time. Once
## you are in there with the mop the heap of bags along the south wall gets up behind your back: the thing (Ntt) — still
## while seen, on its way while not — and from then on it goes anywhere on B1 (user, 2026-12-15: "걔는 거기서만 있게하지말고
## 플레이어가 안에 들어왔으면 그 지하1층 전체 다 돌아다닐 수 있게"; the door used to slam on it). While stains are left it only
## follows and stands STALK off (mine: you have to look at the floor); the last one gone, it comes for you.
## 5 — the terminal takes the report and sends you on: "관제실 환기구 → 상층", the thing after you all the way (a shut door
## holds it a moment). The vent's grille falls off by itself; crawl the duct (crouched; it does not fit) to the shaft and
## its ladder going up. That is where it stops for now (ask the user what is above).
##
## The old storage-room beats stay as things to find: the terminal (the cleaning that never got finished), the previous
## worker's log (it tells you how the thing behaves) and his camera (its photos of it coming nearer).
## Checkpoints: "" (in from the stairs), "repair" (the line tripped), "clean" (repaired), "ntt" (the thing awake),
## "vent" (reported). Caught: black, a scream, back to the checkpoint.

const LINE_I := 1                          # LINE 2 in BaggageHall.lines
const TAG_NO := "0SH 000217"
const CODE := "0217"
const THOUGHT_GAP_MS := 6000
const CCTV_EYE := Vector3(-7.4, 4.3, -13.9)        # the camera on the storage room's door (hall coordinates)
const CCTV_LOOK := Vector3(-13.7, 1.15, -12.0)
const CCTV_FIGURE := Vector3(-13.1, 0, -12.15)     # where the one only the camera sees stands (before the door)
const WALL_CELL := Vector3(2.25, 1.41, 0.011)      # the video wall cell showing it (BhsZones.video_wall's frame)
const SCANNER_AT := Vector3(-5.6, BhsZones.SUPER_PC.y, -9.9)   # on the supervisor's desk, right of the printer's tray
const SHEET_OUT := 0.13                   # how far from the printer's middle the printed sheet has come when it stops
const MOP_AT := Vector3(-5.0, 0, -11.15)           # the mop bucket outside the control room, against its north glass by its north door
const MCC_Z := -5.7                                # LINE 2's section of the MCC lineup (BhsZones._mcc_room, i = 5)
const MCC_FACE := BaggageHall.X1 - 0.05 - 0.6 - 0.002   # its front face (x; it faces -X)
const STAINS := [Vector3(-15.7, 0, -12.7), Vector3(-20.6, 0, -13.1), Vector3(-21.2, 0, -9.2), Vector3(-24.0, 0, -3.7)]

# Since the breakdown he and you are in the same building but not the same time (user, 2026-12-11: you have come into
# the airport of the accident's year): he is still looking for you and cannot find you, and he gives no work here (user,
# 2026-12-12: "지시는 무전 말고 단말기"). (The wording is mine.)
const RADIO_ARRIVE := [
	"……들리세요? 관리자입니다.",
	"저도 지금 지하 1층에 내려와 있는데요…",
	"아무도 안 보이네요. 분명히 같은 층인데.",
	"……여보세요? 거기 계신 거 맞아요?"]
const RADIO_SHAFT := "……들리세요? 무슨 소리가… 위에서 나는 것 같은데……"
## Its steps, in order: recorded only, not on the to-do list on screen (StoryDirector.task; user, 2026-12-11: the list
## stops at the uniform and the flashlight — from there the player finds the way).
const TASK_ORDER := "[b]관제실[/b] 단말기에서 작업 지시 확인하기"
const TASK_POWER := "[b]2번 라인[/b] 전원 확인하기"
const TASK_START := "[b]2번 라인[/b] 가동하기"
const TASK_SCAN := "[b]2번 라인[/b] 수하물 바코드 스캔하기"
const TASK_TAG := "[b]멈춘 수하물[/b] 태그 확인하기"
const TASK_STOP := "[b]2번 라인[/b] 정지하기"
const TASK_LOG := "[b]관제실[/b] 컴퓨터에서 태그 번호 조회하기"
const TASK_JAM := "[b]2번 라인[/b]에 걸린 것 빼내기"
const TASK_BREAKER := "[b]동력반[/b]에서 2번 라인 차단기 올리기"
const TASK_RESTART := "[b]2번 라인[/b] 다시 가동하기"
const TASK_CLEAN := "[b]수하물 보관실[/b] 바닥 청소하기"
const TASK_ESCAPE := "[b]수하물 보관실[/b]에서 빠져나가기"
const TASK_REPORT := "[b]관제실[/b] 단말기로 작업 완료 보고하기"
const TASK_VENT := "[b]환기구[/b]로 빠져나가기"

const ORDER_TITLE := "B1 수하물 처리장 · 야간 작업 지시"
const ORDER_BODY := "11월 03일 (화) 야간      담당 : 신규\n\n1. 바코드 스캔 — 2번 라인\n   관제실 전원반에서 라인 전원을 넣고\n   입구 로비 위 2층 데크의 라인 운영 데스크에서 가동.\n   분류장 2번 라인 스캔대에서\n   멈추는 수하물의 태그를 하나씩 스캔.\n   스캐너 : 관제실 감독 책상.\n   등록되지 않은 태그는 이 단말기에서 조회.\n\n2. 컨베이어 수리 — 2번 라인\n   걸린 것을 빼내고, 동력반실(입구 로비 옆)의\n   2번 라인 차단기를 올린 뒤 재가동.\n   ※ 동력반 점검 코드는 이 단말기에 기록하지 않음.\n\n3. 작업구역 청소 — 수하물 보관실\n   바닥 오염 제거. 청소 도구 : 관제실 문 앞.\n\n세 가지를 마치면 이 단말기로 완료 보고."
## The order's bags, one at a time out of the screening machine: [what the scanner reads, a thought after it, its look].
const SCANS := [
	["0SH 104431 · SH 217 → 제주 · 처리 완료", "", 0],
	["0SH 104432 · SH 401 → 김포 · 처리 완료", "", 1],
	["0SH 104433 · SH 109 → 부산 · 발권 1987.11.03", "……1987년?", 2],
	["0SH 104432 · 이미 처리된 수하물입니다", "……방금 그 가방이다.", 1],
	["0SH 104434 · SH 217 → 제주 · 중량 73.0 kg", "……가방 무게가 아니다.", 3]]
const TAG_TITLE := "수하물 태그 · BAGGAGE TAG"
const TAG_BODY := "FLIGHT    SH 000\nTO        GATE 0\nDATE      03 NOV\nTAG NO    0SH 000217\nNAME      —\n\n취급 · HANDLING :  보관 HOLD"
const MOVE_TITLE := "태그 조회 결과 · 사고 기록"
const MOVE_BODY := "> 조회 : 0SH 000217\n등록된 수하물이 아닙니다 · 관련 기록 1건\n\n── SH 000편 실종 ──\n1987년 11월 3일, 승무원과 승객 41명을 태우고 GATE 0을 떠난 SH 000편이 실종되었다. 02시 17분, 관제탑과의 교신을 마지막으로 레이더에서 사라졌다.\n기체와 탑승자는 끝내 발견되지 않았고, 실려 있던 수하물도 돌아오지 않았다.\n\n※ 일부 기록만 출력되었습니다."
const TAGS_TITLE := "엉킨 수하물 태그 묶음"
const TAGS_BODY := "SH 000 · GATE 0 · 03 NOV\n\n같은 편, 같은 날짜의 태그가 철사로 한데 묶여 있다.\n세어 보니 41장.\n이름 칸은 모두 비어 있다."
const NOTE_TITLE := "동력반 메모"
const NOTE_BODY := "2번 라인 차단기함\n점검 코드 —\n그날, 마지막 교신 시각.\n(네 자리)"
const STORE_TITLE := "보관실 관리 단말기 · 보관 기록"
const STORE_BODY := "보관함 48칸   사용 31 · 빈칸 17\n\n> 조회 : 0SH 000217\n등록된 보관 기록이 없습니다 · NO RECORD\n\n> 청소 기록\n11/01   바닥 오염 제거 — 미완료\n11/02   바닥 오염 제거 — 미완료\n11/03   바닥 오염 제거 —"
const LOG_TITLE := "근무 일지 — 수하물 보관실 (야간)"
const LOG_BODY := "11/01\n2번 라인에 또 미등록 짐. 태그 번호를 조회하면 그 실종 기록만 나온다.\n그날 밤 사라진 비행기. 그 비행기의 짐이다.\n\n11/02\n보관실 바닥에 검은 얼룩. 닦아도 다음 날이면 또 번져 있다.\n짐 더미 쪽에서 무언가 끌리는 소리.\n\n11/03\n짐 더미가 자리를 옮긴다. 보고 있으면 움직이지 않는다.\n사진을 찍어 뒀다. 찍을 때마다 가까워진다.\n\n11/03 (늦게)\n누가 들어오면 그게 일어난다.\n마지막 얼룩을 닦으면 이쪽으로 온다.\n눈을 떼지 마라. 등을 보이지 마라.\n문을 닫아도 따라 나온다."
const REPORT_TITLE := "작업 완료 보고"
const REPORT_BODY := "> B1 수하물 처리장 · 11월 03일 야간\n  1. 바코드 스캔 ........ 완료\n  2. 컨베이어 수리 ...... 완료\n  3. 작업구역 청소 ...... 완료\n\n접수되었습니다.\n\n다음 작업 구역으로 이동하십시오.\n경로 : 관제실 환기구 → 상층"

var hall: BaggageHall
var store: BagStore
var line: BhsLine
var lift: Lift
var ntt: Ntt
var nav: HallNav                             # where it can walk: all of B1
var _after_you := false                      # the stains are done: it comes for you (it only stalks before that)
var _out_thought := false
var lens: Ntt                                # the copy only cameras see (CCTV, the old photos)
var odd_bag: Node3D
var odd_use: Interactable
var odd_tag_mesh: Node3D
var s_hold := 0.0                            # where the order's bags stop (at LINE 2's scan station)
var s_inside := 0.0                          # inside the screening machine (where they come from, unseen)
var s_mouth := 0.0                           # its exit (south) mouth
var eds_label: Label3D
var pc_use: Interactable
var sheet: Node3D
var sheet_use: Interactable
var scanner: Node3D
var scanner_use: Interactable
var scan_bag: Node3D                         # the order's bag on the belt now
var scan_use: Interactable
var jam: Node3D
var jam_use: Interactable
var mcc: Dictionary = {}                     # LINE 2's breaker cabinet: hinge, keypad, note, lever, lever_use, lamp
var mop: Node3D
var mop_use: Interactable
var stains: Array = []                       # {root, mat, use}
var cctv_vp: SubViewport
var cctv_cam: Camera3D
var cctv_screen: MeshInstance3D
var photos: Array = []                       # the old camera's (Image)
var _last_thought := -100000
var _alarm := false
var _figure_on := false
var _creep_t := 5.0
var _locker_t := 0.0
var _locker_moved := 0
var _in_room_t := 0.0
var _eds_lamp: MeshInstance3D
var _scanned := false
var _ended := false


# --------------------------------------------------------------------------------------------
func setup() -> void:
	var t := d.terminal
	hall = t.baggage_hall
	store = hall.store
	line = hall.lines[LINE_I]
	lift = t.lift
	Geo.set_text(t.sec_calendar_year, "1987")       # the office calendar: past the breakdown it is the accident's year
	var live := has_meta("live")
	if not live:
		for zn in t.zones:
			t.set_zone_light(zn, false, true)
		t.service_hall.zone.set_on(false, true)
	# what you carry (from the save; started with nothing — `--chapter baggage` — the prologue's kit)
	if Game.inventory.is_empty():
		for id: String in ["file", "radio", "flashlight", "guide", "camera"]:
			Game.add_item(id)
	for gone: String in ["staff_card"]:              # (the old B1's: there is no staff door any more)
		Game.remove_item(gone)
	var p := d.player
	p.flashlight_owned = Game.has_item("flashlight")
	p.camera_owned = Game.has_item("camera")
	p.no_sprint = false
	d.ui.hud.set_flashlight_hint(p.flashlight_owned)
	d.tab_opens = "guide" if Game.has_item("file") or Game.has_item("guide") else "none"
	d.ui.hud.hide_key_hints()
	# the storage room's lights also light what only cameras see (the photos' figure); the hall's already do
	for l in store.find_children("*", "Light3D", true, false):
		(l as Light3D).light_cull_mask |= Geo.VIS_LENS
	# LINE 2 stands empty and dead (its power is the control room's); no bags of its own come in: the order's come out of
	# the screening machine one at a time
	for b: Dictionary in line.bags.duplicate():
		line.take_off(b.n)
		(b.n as Node).queue_free()
	line.spawning = false
	line.set_powered(Game.flag("b1_power"))
	line.refused.connect(_line_refused)
	line.power_changed.connect(_line_power)
	line.toggled.connect(_line_toggled)
	_find_points()
	_eds_lamp = hall.find_child("EdsLamp", true, false) as MeshInstance3D
	_build_eds_screen()
	_build_pc()
	_build_scanner()
	_build_cctv()
	_build_jam()
	_build_mcc()
	_build_mop()
	_build_stains()
	# the thing, and its copy only cameras see
	var z: BhsZones = hall.zones
	var doors := [z.control_door, z.control_door_n, z.mcc_door, store.hall_door]
	var still: Array[AABB] = []
	for at: Transform3D in store.moving_spots:               # (the locker that moves stands in either of its places)
		still.append(at * AABB(Vector3(-0.23, 0, -0.25), Vector3(0.46, 1.9, 0.5)))
	nav = HallNav.new([hall], AABB(Vector3(BagStore.RX0 - 0.5, -0.6, BaggageHall.Z0 - 0.2),
			Vector3(BaggageHall.X1 - BagStore.RX0 + 1.0, 8.5, BaggageHall.Z1 - BaggageHall.Z0 + 0.3)), doors, still)
	ntt = Ntt.create(store, store)
	Geo.seal(ntt)
	ntt.player = p
	ntt.nav = nav
	ntt.doors = doors
	ntt.blocked_by = _in_the_vent
	ntt.place(store.HEAP_AT + Vector3(0.2, 0, 0.15), PI * 0.8)
	ntt.pose("heap")
	ntt.caught.connect(_caught)
	lens = Ntt.create(hall, store, true)
	lens.visible = false
	# the storage room: locked till LINE 2 is repaired (its things to find inside)
	store.terminal_use.callback = _terminal
	store.log_use.callback = _read_log
	store.camera_use.callback = _take_camera
	_lock_store(not Game.flag("b1_repaired"))
	# the vent
	(hall.vent.use as Interactable).callback = func() -> void: hall.open_vent()
	# the lift: dead (it broke down on the way down; its B1 doors stay shut)
	if not live:
		lift.busy = true
		lift.set_powered(false)
	_restore(live)


## Puts the world as the checkpoint left it (a fresh load) and you where it starts.
func _restore(live: bool) -> void:
	var cp := Game.checkpoint
	var p := d.player
	if cp != "":
		line.set_powered(true)
		Game.set_flag("b1_power")
		Game.set_flag("b1_started")
	if Game.flag("b1_order"):
		scanner.visible = not Game.has_item("scanner")
		scanner_use.enabled = scanner.visible
	if Game.has_item("old_camera"):
		store.camera_mesh.visible = false
		(store.camera_use as Interactable).enabled = false
	if Game.flag("b1_tripped") and not Game.flag("b1_repaired"):
		line.set_fault(true)
	if Game.flag("b1_tripped") and not Game.has_item("tag_bundle"):
		jam.visible = true
		jam_use.enabled = true
	if Game.flag("b1_mcc_open"):
		_mcc_open(false)
	if Game.flag("b1_repaired"):
		_lever_up(false)
	if Game.has_item("mop"):
		mop.visible = false
		mop_use.enabled = false
	for i in stains.size():
		if Game.flag("b1_stain_%d" % i):
			_stain_gone(i, false)
	if live:
		return
	_lock_b1_door()
	d.ui.cut_to(1.0)
	match cp:
		"repair":
			p.teleport(Transform3D(Basis(), hall.to_global(Vector3(-6.4, 0.05, -8.6))))
			_face(hall.to_global(BhsZones.SUPER_PC + Vector3(0, 0.2, 0)))
		"clean":
			ArchiveRoom.set_open(store.hall_door, true)
			p.teleport(Transform3D(Basis(Vector3.UP, PI / 2), hall.to_global(Vector3(-6.0, 0.05, -12.0))))
		"ntt":
			ArchiveRoom.set_open(store.hall_door, true)
			ntt.place(store.HEAP_AT + Vector3(0, 0, -1.0), 0.0)
			ntt.pose("stand")
			ntt.armed = true
			_after_you = true
			var at := store.DESK_AT + Vector3(0.3, 0.05, -1.25)
			p.teleport(Transform3D(Basis(), hall.to_global(at)))
			_face(hall.to_global(store.HEAP_AT + Vector3(0, 1.2, -1.0)))
		"vent":
			ArchiveRoom.set_open(store.hall_door, true)
			ntt.place(Vector3(BaggageHall.X0 + 1.6, 0, BagStore.DOOR_Z), PI / 2)      # (out on the strip, by the storage room)
			ntt.pose("reach")
			ntt.active = true
			_after_you = true
			hall.open_vent(false)
			p.teleport(Transform3D(Basis(), hall.to_global(Vector3(BaggageHall.VENT_X, 0.05, -2.2))))
			_face(hall.to_global(Vector3(BaggageHall.VENT_X, 0.5, 0.0)))
		_:
			# (just in from the stairs' door, facing up the hall: its frame's +Z runs into the hall)
			var root: Node3D = hall.stair_door.root
			p.teleport(Transform3D(root.global_basis * Basis(Vector3.UP, PI), root.global_transform * Vector3(0.0, 0.05, 0.9)))


func _face(world_point: Vector3) -> void:
	var p := d.player
	var dir := world_point - p.camera.global_position
	p.set_look(atan2(-dir.x, -dir.z), atan2(dir.y, Vector2(dir.x, dir.z).length()))


func _exit_tree() -> void:
	if nav:
		nav.free_map()


# --------------------------------------------------------------------------------------------
func run() -> void:
	var cp := Game.checkpoint
	if not has_meta("live"):
		d.ui.fade_to(0.0, 1.2)
	match cp:
		"repair":
			await _repair()
			await _clean()
			await _report()
		"clean":
			await _clean()
			await _report()
		"ntt":
			await _escape()
			await _report()
		"vent":
			await _vent()
		_:
			await _arrive()
			await _order()
			await _scan()
			await _the_bag()
			await _lookup()
			await _trip()
			await _repair()
			await _clean()
			await _report()


func _think(text: String, dur := 3.4, force := false) -> void:
	var now := Time.get_ticks_msec()
	if not force and now - _last_thought < THOUGHT_GAP_MS:
		return
	_last_thought = now
	Events.subtitle.emit("self", text, dur)


## Is this point on your screen with nothing solid between it and your eye (and no paper or keypad in front)?
func _seen_pos(p: Vector3) -> bool:
	var cam := d.player.camera
	if cam == null or Game.paused_by_ui:
		return false
	if cam.is_position_behind(p):
		return false
	var vp := cam.get_viewport().get_visible_rect()
	if not vp.has_point(cam.unproject_position(p)):
		return false
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, p, Geo.LAYER_WORLD)
	q.exclude = [d.player.get_rid()]
	var hit := get_viewport().get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or (hit.position as Vector3).distance_to(p) < 0.35


func _near_xz(local_pt: Vector3, r: float) -> bool:
	var q := hall.to_local(d.player.global_position)
	return Vector2(q.x - local_pt.x, q.z - local_pt.z).length() < r


func _in_control_room() -> bool:
	var q := hall.to_local(d.player.global_position)
	return BhsZones.CONTROL.has_point(Vector2(q.x, q.z)) and q.y < 3.0


# --------------------------------------------------------------------------------------------
# 1: in from the stairs, the radio, the work order
func _arrive() -> void:
	if has_meta("live"):
		# (carried through the stairwell's B1 door into the hall: wait till you are in it, or a while)
		var t0 := Time.get_ticks_msec()
		await d.until(func() -> bool: return BaggageHall.in_hall(d.player.global_position) or Time.get_ticks_msec() - t0 > 8000)
	# the door shuts behind you by itself; from then on it is locked
	var stairs: StairCore = d.terminal.stairs
	await d.until(func() -> bool: return stairs == null or not stairs.is_open)
	_lock_b1_door()
	await d.wait(2.4)
	if not Game.has_item("radio"):
		Game.add_item("radio")
	for s: String in RADIO_ARRIVE:
		await d.radio("관리자", s)
	await d.wait(0.8)
	_think("……관제실 단말기부터 확인해 봐야겠다.", 3.4, true)


## The stairwell's B1 door, from the hall's side: shut, it only rattles.
func _lock_b1_door() -> void:
	var stairs: StairCore = d.terminal.stairs
	if stairs == null or stairs.sides.size() < 2:
		return
	var door: Dictionary = stairs.sides[1].door
	(door.use as Interactable).prompt = "문 열기"
	(door.use as Interactable).callback = func() -> void:
		d.terminal.rattle(door)
		_think("잠겨있다.", 2.4, true)


func _order() -> void:
	d.task(TASK_ORDER)
	pc_use.prompt = "작업 지시 확인"
	pc_use.callback = _read_order
	pc_use.enabled = true
	await d.until(func() -> bool: return Game.flag("b1_order"))


func _read_order() -> void:
	Snd.play_at("keypad_beep", pc_use.global_position, -10.0, 1.2, 3.0)
	await d.ui.read_doc(ORDER_TITLE, ORDER_BODY, "mono")
	if Game.flag("b1_order"):
		return
	Game.set_flag("b1_order")
	Game.add_material(ORDER_TITLE, ORDER_BODY)
	d.task_done(TASK_ORDER)
	scanner_use.enabled = not Game.has_item("scanner")
	d.task(TASK_POWER)
	d.task(TASK_START)
	d.task(TASK_SCAN)
	if line.powered:
		_line_power(true)
	if Game.flag("b1_started"):
		d.task_done(TASK_START)


# --------------------------------------------------------------------------------------------
# 2: LINE 2's bags
func _line_refused() -> void:
	if not line.powered:
		_think("전원이 안 들어와 있다. 관제실에서 확인해 봐야겠다.", 3.4, true)
	elif line.fault and jam.visible:
		_think("……뭔가 걸려 있다.", 3.0, true)
	elif line.fault:
		_think("……차단기가 내려간 것 같다. 동력반을 봐야겠다.", 3.4, true)


func _line_power(on: bool) -> void:
	if on and not Game.flag("b1_power"):
		Game.set_flag("b1_power")
	if on and d.tasks.has(TASK_POWER):
		d.task_done(TASK_POWER)


func _line_toggled(on: bool) -> void:
	if on and not Game.flag("b1_started"):
		Game.set_flag("b1_started")
	if on and d.tasks.has(TASK_START):
		d.task_done(TASK_START)


## Where the order's bags come from (inside the screening machine, unseen), its exit mouth (the south one, 2026-12-14: the
## lines run south; the jam) and where they stop (at LINE 2's scan station, 2026-12-12).
func _find_points() -> void:
	var pts: PackedVector3Array = line.main.p
	s_inside = _s_near(Vector3(BaggageHall.LINE_X[LINE_I], BaggageHall.SCAN_Y, BaggageHall.EDS_AT.z), pts)
	s_mouth = _s_near(BaggageHall.EDS_AT + Vector3(0, BaggageHall.SCAN_Y, BaggageHall.EDS_LEN * 0.5), pts)
	s_hold = BaggageHall.scan_s(LINE_I)


func _s_near(want: Vector3, pts: PackedVector3Array) -> float:
	var best := 1e9
	var s := 0.0
	for i in pts.size():
		var q := pts[i]
		var dd := Vector2(q.x - want.x, q.z - want.z).length()
		if dd < best:
			best = dd
			s = i * BhsLine.STEP
	return s


func _scan() -> void:
	await d.until(func() -> bool: return line.running)
	for i in SCANS.size():
		var spec: Array = SCANS[i]
		await d.until(func() -> bool: return line.running)
		scan_bag = _scan_tray(int(spec[2]))
		var rec := line.add_custom(scan_bag, s_inside, s_hold)
		rec["quiet"] = true                       # (it waits for you; the line is not jammed)
		await d.until(func() -> bool: return rec.get("held", false))
		_scanned = false
		scan_use.enabled = true
		await d.until(func() -> bool: return _scanned)
		Events.notify.emit(spec[0], "info")
		_station_text(String(spec[0]).replace(" · ", "\n"), Color(0.55, 0.95, 1.0))
		if String(spec[1]) != "":
			await d.wait(0.7)
			_think(spec[1], 3.0, true)
		await d.wait(0.6)
		line.release(rec)
		await d.wait(1.6)
		_station_text("LINE 2\nSCAN READY", Color(0.55, 0.95, 1.0))
	d.task_done(TASK_SCAN)


## One of the order's bags, in a grey tray like the line's own: a case or a soft bag by `look`, a paper tag on its
## handle; [E] scans it.
func _scan_tray(look: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ScanBag"
	var tm := MeshInstance3D.new()
	tm.mesh = BhsLine.tray_mesh()
	tm.material_override = line.tray_mat
	root.add_child(tm)
	var specs := [
		[Vector3(0.42, 0.24, 0.62), Color(0.07, 0.07, 0.08), true],     # a black hard case
		[Vector3(0.44, 0.22, 0.6), Color(0.1, 0.13, 0.26), false],      # a navy soft bag (the one that comes twice)
		[Vector3(0.46, 0.2, 0.66), Color(0.36, 0.24, 0.14), false],     # an old brown suitcase (the 1987 ticket)
		[Vector3(0.5, 0.3, 0.76), Color(0.42, 0.44, 0.45), true]]       # a big grey case (too heavy)
	var sp: Array = specs[look]
	var size: Vector3 = sp[0]
	var bag := MeshInstance3D.new()
	bag.mesh = BhsLine.bag_mesh(bool(sp[2]))
	bag.set_surface_override_material(0, Mats.std(sp[1], 0.55 if bool(sp[2]) else 0.8))
	bag.set_surface_override_material(1, line.trim_mat)
	root.add_child(bag)
	bag.transform = Transform3D(Basis(Vector3.UP, 0.05) * Basis.from_scale(size / BhsLine.BAG), Vector3(0, 0.016, 0))
	var tag := Node3D.new()
	root.add_child(tag)
	tag.position = Vector3(0.1, 0.016 + size.y + 0.004, 0.05)
	tag.rotation.y = 0.4
	Geo.box(tag, Vector3.ZERO, Vector3(0.06, 0.002, 0.13), Mats.std(Color(0.9, 0.88, 0.8), 0.8), false)
	for k in 7:
		Geo.box(tag, Vector3(-0.02 + k * 0.006, 0.0015, 0.03), Vector3(0.003, 0.001, 0.04), Mats.std(Color(0.1, 0.1, 0.1), 0.7), false)
	scan_use = Interactable.create(root, Vector3(0, 0.25, 0), Vector3(0.8, 0.55, 1.0), "바코드 스캔", _scan_press)
	scan_use.press_sound = ""
	scan_use.enabled = false
	return root


func _scan_press() -> void:
	if not Game.has_item("scanner"):
		Snd.play_at("button_press", scan_use.global_position, -12.0, 1.1, 3.0)
		_think("……스캐너가 있어야 한다.", 2.6, true)
		return
	scan_use.enabled = false
	Snd.play_at("beep_ok", scan_use.global_position, -6.0, 1.25, 3.0)
	_scanned = true


# --------------------------------------------------------------------------------------------
## The bag that was never checked in: out of the screening machine, held on the belt just past it, the machine
## alarming; the scanner cannot read it — its paper tag can be read. Stop the line: it moves inside, then it is gone.
func _the_bag() -> void:
	await d.until(func() -> bool: return line.running)
	odd_bag = _make_odd_bag()
	var rec := line.add_custom(odd_bag, s_inside, s_hold)
	await d.until(func() -> bool: return rec.get("held", false))
	_alarm = true
	_scan_alarm()
	_station_text("판독 불가\nUNKNOWN", Color(1.0, 0.35, 0.3))
	if not _near_xz(hall.scan_points[LINE_I].pos, 14.0):
		_think("……판독기 쪽에서 경보가 울린다.", 3.2, true)
	d.task(TASK_TAG)
	odd_use.enabled = true
	d.player.photo_taken.connect(_photo_check)
	await d.until(func() -> bool: return Game.flag("b1_tag"))
	d.task(TASK_STOP)
	await d.until(func() -> bool: return not line.running and not line.starting)
	if d.player.photo_taken.is_connected(_photo_check):
		d.player.photo_taken.disconnect(_photo_check)
	d.task_done(TASK_STOP)
	Game.set_flag("b1_stopped")
	_alarm = false
	# something moves inside it; once nobody is looking it is gone
	await d.wait(1.2)
	var rustle := Snd.make_loop("bag_rustle_loop", odd_bag, -10.0, 2.0, 16.0)
	rustle.position = Vector3(0, 0.2, 0)
	BaggageHall._start(rustle)
	for k in 2:                                       # (knocking from inside: the game's knock, Snd.KNOCK, muffled)
		Snd.play_at(Snd.KNOCK, odd_bag.global_position + Vector3(0, 0.15, 0), -6.0, 0.8, 3.0, 20.0)
		var tw := odd_bag.create_tween()
		var t := 0.0
		for at: float in [0.075, 0.3, 0.525, 0.9]:     # (its knocks, at pitch 0.8)
			tw.tween_interval(maxf(0.0, at - t))
			tw.tween_property(odd_bag, "rotation:z", 0.06, 0.04)
			tw.tween_property(odd_bag, "rotation:z", 0.0, 0.08)
			t = at + 0.12
		await d.wait(randf_range(1.9, 2.6))
	if _seen_pos(odd_bag.global_position + Vector3(0, 0.15, 0)):
		_think("……안에서, 뭔가 움직인다.", 3.0, true)
	var gone_t := 0.0
	while gone_t < 0.6:
		await get_tree().process_frame
		gone_t = 0.0 if _seen_pos(odd_bag.global_position + Vector3(0, 0.15, 0)) else gone_t + get_process_delta_time()
	var where := odd_bag.global_position
	line.take_off(odd_bag)
	odd_bag.queue_free()
	odd_bag = null
	_station_text("LINE 2\nSCAN READY", Color(0.55, 0.95, 1.0))
	# seen again (its top or its middle, within 9 m) — or, if you never look back, the thought comes anyway
	var since := Time.get_ticks_msec()
	await d.until(func() -> bool:
		var near := d.player.global_position.distance_to(where) < 9.0
		var seen := _seen_pos(where + Vector3(0, 0.15, 0)) or _seen_pos(where + Vector3(0, 0.32, 0))
		return (near and seen) or Time.get_ticks_msec() - since > 25000)
	if Time.get_ticks_msec() - since <= 25000:
		_think("……없어졌다.", 2.6, true)
		await d.wait(2.8)
	_think("관제실 단말기에서 태그 번호를 조회해 봐야겠다.", 3.6, true)


func _make_odd_bag() -> Node3D:
	var n := Node3D.new()
	n.name = "OddBag"
	var leather := Mats.std(Color(0.23, 0.15, 0.09), 0.7)
	var strap := Mats.std(Color(0.12, 0.08, 0.05), 0.6)
	var brass := Mats.std(Color(0.55, 0.45, 0.22), 0.35, 0.8)
	Geo.box(n, Vector3(0, 0.15, 0), Vector3(0.44, 0.28, 0.66), leather, false)
	Geo.box(n, Vector3(0, 0.15, 0), Vector3(0.452, 0.02, 0.672), strap, false)
	for z in [-0.18, 0.18]:
		Geo.box(n, Vector3(0, 0.15, z), Vector3(0.456, 0.292, 0.04), strap, false)
		Geo.box(n, Vector3(0.0, 0.296, z), Vector3(0.05, 0.004, 0.05), brass, false)
	Geo.box(n, Vector3(0, 0.31, 0), Vector3(0.05, 0.03, 0.16), strap, false)
	# the tag on its handle (a white paper tag on a string, the barcode's bars)
	odd_tag_mesh = Node3D.new()
	n.add_child(odd_tag_mesh)
	odd_tag_mesh.position = Vector3(0.12, 0.33, 0.03)
	odd_tag_mesh.rotation = Vector3(-0.5, 0.4, 0.15)
	var paper := Mats.std(Color(0.9, 0.88, 0.8), 0.8)
	Geo.box(odd_tag_mesh, Vector3(0.0, 0.0, 0.06), Vector3(0.06, 0.002, 0.12), paper, false)
	for k in 7:
		Geo.box(odd_tag_mesh, Vector3(-0.02 + k * 0.006, 0.0015, 0.08), Vector3(0.003, 0.001, 0.04), strap, false)
	Geo.box(odd_tag_mesh, Vector3(0, 0.0015, 0.035), Vector3(0.045, 0.001, 0.012), Mats.std(Color(0.6, 0.08, 0.06), 0.6), false)
	odd_use = Interactable.create(n, Vector3(0, 0.25, 0), Vector3(0.8, 0.6, 0.95), "바코드 스캔", _read_tag)
	odd_use.press_sound = ""
	odd_use.enabled = false
	return n


## [E] on the bag nobody checked in: the scanner will not read it; you read its paper tag (and keep it).
func _read_tag() -> void:
	if Game.flag("b1_tag"):
		await d.ui.read_doc(TAG_TITLE, TAG_BODY, "mono")
		return
	if not Game.has_item("scanner"):
		_think("……스캐너가 있어야 한다.", 2.6, true)
		return
	odd_use.enabled = false
	Snd.play_at("beep_error", odd_bag.global_position + Vector3(0, 0.3, 0), -4.0, 0.9, 3.0)
	Events.notify.emit("판독 불가 · 등록되지 않은 수하물", "alert")
	await d.wait(1.0)
	Snd.play_at("paper_tear_2", odd_bag.global_position + Vector3(0, 0.3, 0), -6.0, 1.1, 3.0)
	odd_tag_mesh.visible = false
	await d.ui.read_doc(TAG_TITLE, TAG_BODY, "mono")
	Game.set_flag("b1_tag")
	Game.add_item("odd_tag")
	Game.add_material(TAG_TITLE, TAG_BODY)
	Events.notify.emit("미등록 수하물 태그를 챙겼다.", "good")
	d.task_done(TASK_TAG)
	odd_use.prompt = "태그 다시 보기"
	odd_use.enabled = true
	await d.wait(0.6)
	_think("SH 000……? 그런 편은 없다.", 3.2, true)
	await d.wait(3.4)
	if line.running:
		_think("……일단 라인부터 세워야겠다.", 3.0, true)


func _photo_check() -> void:
	if odd_bag == null or Game.flag("b1_photo"):
		return
	var c := odd_bag.global_position + Vector3(0, 0.15, 0)
	if d.player.camera.global_position.distance_to(c) < 8.0 and _seen_pos(c):
		Game.set_flag("b1_photo")


## LINE 2's scan station alarming (the bag it cannot read): its stack lamp flashing red, beeping.
func _scan_alarm() -> void:
	var red := Mats.emissive(Color(1.0, 0.12, 0.06), 5.0, Color(0.3, 0.03, 0.02))
	var sp: Dictionary = hall.scan_points[LINE_I]
	var lamp := sp.lamp_mesh as MeshInstance3D
	var at := lamp.global_position
	var k := 0
	while _alarm and is_inside_tree():
		lamp.material_override = red if k % 2 == 0 else null
		if k % 2 == 0:
			Snd.play_at("beep_error", at, -2.0 if k < 12 else -8.0, 0.82, 8.0, 60.0)
		k += 1
		await get_tree().create_timer(0.45 if k < 12 else 1.2).timeout
	lamp.material_override = null


## What LINE 2's scan station's screen says.
func _station_text(text: String, col: Color) -> void:
	var lab := hall.scan_points[LINE_I].label as Label3D
	Geo.set_text(lab, text)
	lab.modulate = col


## The screening machine's monitor on its arm: its message.
func _build_eds_screen() -> void:
	var fwd := Basis(Vector3.UP, BaggageHall.EDS_SCREEN_YAW) * Vector3(0, 0, 1)      # (the way the screen faces)
	var at := BaggageHall.EDS_SCREEN + fwd * 0.001
	eds_label = Geo.label(hall, "EDS-2\nSTANDBY", at, BaggageHall.EDS_SCREEN_YAW, 48, Color(1, 1, 1), 0.0016, false, "lcd")
	eds_label.modulate = Color(0.55, 0.95, 1.0)
	Geo.fit(eds_label, 0.34, 0.19)


# --------------------------------------------------------------------------------------------
## The control room: the supervisor's terminal (the order, the tag lookup, the report) and the printer beside it.
func _build_pc() -> void:
	var at := BhsZones.SUPER_PC + Vector3(0.0, 0.3, 0.05)
	pc_use = Interactable.create(hall, at, Vector3(0.5, 0.5, 0.5), "작업 지시 확인", _read_order)
	pc_use.press_sound = "ui_click"
	pc_use.enabled = false
	sheet = Node3D.new()
	hall.add_child(sheet)
	sheet.rotation.y = PI                             # (it comes out toward the sitter, +Z)
	sheet.position = BhsZones.PRINTER + Vector3(0, BhsZones.PRINTER_SLOT.x, SHEET_OUT)
	Geo.box(sheet, Vector3(0, 0, -0.1), Vector3(0.21, 0.003, 0.3), Mats.std(Color(0.93, 0.92, 0.88), 0.8), false)
	for k in 8:
		Geo.box(sheet, Vector3(-0.02 + (k % 2) * 0.01, 0.002, -0.2 + k * 0.025), Vector3(0.15, 0.001, 0.005), Mats.std(Color(0.15, 0.15, 0.17), 0.7), false)
	sheet.visible = false
	sheet_use = Interactable.create(sheet, Vector3(0, 0.05, -0.1), Vector3(0.36, 0.2, 0.4), "출력된 기록 챙기기", _take_sheet)
	sheet_use.press_sound = ""
	sheet_use.enabled = false


## The barcode scanner in its charging cradle on the supervisor's desk (a pistol-grip gun, a red window, a green lamp).
func _build_scanner() -> void:
	scanner = Node3D.new()
	scanner.name = "Scanner"
	hall.add_child(scanner)
	scanner.position = SCANNER_AT
	scanner.rotation.y = 0.35
	var black := Mats.std(Color(0.06, 0.06, 0.065), 0.5)
	var grey := Mats.std(Color(0.3, 0.31, 0.32), 0.45)
	var cradle := Node3D.new()
	hall.add_child(cradle)
	cradle.position = SCANNER_AT
	cradle.rotation.y = 0.35
	Geo.box(cradle, Vector3(0, 0.015, 0), Vector3(0.1, 0.03, 0.16), black, false)
	Geo.box(cradle, Vector3(0.035, 0.031, -0.05), Vector3(0.012, 0.004, 0.012), Mats.emissive(Color(0.2, 1.0, 0.35), 2.0, Color(0.1, 0.4, 0.15)), false)
	Geo.box(scanner, Vector3(0, 0.07, 0.03), Vector3(0.055, 0.075, 0.12), grey, false)                 # the head
	Geo.box(scanner, Vector3(0, 0.07, 0.092), Vector3(0.045, 0.05, 0.004), Mats.emissive(Color(1.0, 0.1, 0.06), 0.8, Color(0.3, 0.02, 0.02)), false)
	var grip := Geo.box(scanner, Vector3(0, 0.045, -0.04), Vector3(0.04, 0.1, 0.045), black, false)
	grip.rotation.x = -0.35
	Geo.box(scanner, Vector3(0, 0.05, 0.0), Vector3(0.012, 0.03, 0.015), Mats.std(Color(0.75, 0.6, 0.1), 0.5), false)   # trigger
	scanner_use = Interactable.create(scanner, Vector3(0, 0.07, 0), Vector3(0.22, 0.2, 0.26), "스캐너 챙기기", _take_scanner)
	scanner_use.press_sound = ""
	scanner_use.enabled = false


func _take_scanner() -> void:
	scanner_use.enabled = false
	scanner.visible = false
	Snd.play("card_pickup", -6.0, 0.85)
	Snd.play_at("beep_ok", hall.to_global(SCANNER_AT), -14.0, 1.4, 3.0)
	Game.add_item("scanner")
	Events.notify.emit("바코드 스캐너를 챙겼다.", "good")


func _lookup() -> void:
	d.task(TASK_LOG)
	pc_use.prompt = "태그 번호 조회"
	pc_use.callback = _query
	pc_use.enabled = true
	await d.until(func() -> bool: return Game.has_item("move_log"))


func _query() -> void:
	pc_use.enabled = false
	Snd.play_at("keypad_beep", pc_use.global_position, -10.0, 1.2, 3.0)
	await d.wait(0.5)
	Snd.play_at("beep_ok", pc_use.global_position, -12.0, 1.0, 3.0)
	await d.wait(0.6)
	# the printer: a sheet feeds out over a few seconds; the one on the camera stands at the door meanwhile
	_figure(true)
	var p := hall.to_global(BhsZones.PRINTER)
	Snd.play_at("printer_dot", p, -4.0, 1.0, 4.0)
	sheet.visible = true
	sheet.position = BhsZones.PRINTER + Vector3(0, BhsZones.PRINTER_SLOT.x, BhsZones.PRINTER_SLOT.y - 0.26)
	var tw := sheet.create_tween()
	tw.tween_property(sheet, "position:z", BhsZones.PRINTER.z + SHEET_OUT, 3.3)
	await tw.finished
	sheet_use.enabled = true


func _take_sheet() -> void:
	sheet_use.enabled = false
	sheet.visible = false
	Snd.play("page_flip", -6.0)
	await d.ui.read_doc(MOVE_TITLE, MOVE_BODY, "mono")
	Game.add_item("move_log")
	Game.add_material(MOVE_TITLE, MOVE_BODY)
	Events.notify.emit("출력된 기록을 챙겼다.", "good")
	d.task_done(TASK_LOG)
	_figure(false)
	await d.wait(0.6)
	_think("……사라진 비행기의 짐이다.", 3.0, true)


## The live camera on the storage room's door, on one of the video wall's screens (rendered only while you are in
## the control room).
func _build_cctv() -> void:
	cctv_vp = SubViewport.new()
	cctv_vp.size = Vector2i(320, 240)
	cctv_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hall.add_child(cctv_vp)
	cctv_cam = Camera3D.new()
	cctv_cam.fov = 62.0
	cctv_cam.far = 60.0
	cctv_cam.cull_mask = 0xFFFFF & ~(Geo.VIS_PORTAL_HIDDEN | Mirror.VIS_BEHIND)
	cctv_vp.add_child(cctv_cam)
	cctv_cam.look_at_from_position(hall.to_global(CCTV_EYE), hall.to_global(CCTV_LOOK))
	cctv_cam.environment = hall._hall_env()
	# its infrared lamp: lights what it looks at for the camera only (on the lens layer, which the player's view culls)
	var ir := OmniLight3D.new()
	cctv_cam.add_child(ir)
	ir.light_energy = 1.6
	ir.omni_range = 14.0
	ir.omni_attenuation = 0.9
	ir.light_specular = 0.1
	ir.light_volumetric_fog_energy = 0.0
	ir.layers = Geo.VIS_LENS
	var vw := hall.zones.video_wall
	cctv_screen = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.42, 0.78)
	cctv_screen.mesh = q
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/cctv_live.gdshader")
	sm.set_shader_parameter("feed", cctv_vp.get_texture())
	cctv_screen.material_override = sm
	cctv_screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vw.add_child(cctv_screen)
	cctv_screen.position = WALL_CELL
	var osd := Geo.label(vw, "CAM 07   B1 보관실 앞", WALL_CELL + Vector3(-0.38, 0.33, 0.003), 0.0, 32, Color(0.85, 1.0, 0.85), 0.0011, false, "lcd")
	osd.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	osd.set_meta("no_fit", true)
	var rec := Geo.label(vw, "● REC  02:21", WALL_CELL + Vector3(0.5, -0.34, 0.003), 0.0, 32, Color(1.0, 0.4, 0.35), 0.0011, false, "lcd")
	rec.set_meta("no_fit", true)


func _figure(on: bool) -> void:
	_figure_on = on
	lens.visible = on
	if on:
		lens.global_position = hall.to_global(CCTV_FIGURE)
		lens.rotation.y = atan2(CCTV_EYE.x - CCTV_FIGURE.x, CCTV_EYE.z - CCTV_FIGURE.z)
		lens.pose("stand")


var _saw_figure := false
var _saw_nobody := false
var _saw_t := 0.0


func _process(dt: float) -> void:
	if d == null or d.player == null:
		return
	if cctv_vp:
		var on := _in_control_room()
		cctv_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		if _figure_on and on:
			var scr := cctv_screen.global_position
			if not _saw_figure and d.player.camera.global_position.distance_to(scr) < 7.5 and d.player.facing_dot(scr) > 0.93:
				_saw_figure = true
				_saw_t = 0.0
				_think("……누가 서 있다.", 2.6, true)
			elif _saw_figure and not _saw_nobody:
				_saw_t += dt
				var door := hall.to_global(CCTV_FIGURE + Vector3(0, 1.2, 0))
				if _saw_t > 1.0 and d.player.facing_dot(door) > 0.95:
					_saw_nobody = true
					_think("……아무도 없다.", 2.6, true)
	_storage_tick(dt)
	_out_tick()


# --------------------------------------------------------------------------------------------
# 3: the line starts by itself and jams; what is caught in it; the breaker
func _trip() -> void:
	await d.wait(2.5)
	if not line.powered:
		line.set_powered(true)
	line.start()                                  # (nobody at the station: the horn, the drives wind up)
	await d.until(func() -> bool: return line.running)
	await d.wait(3.2)
	var mouth := line.to_global(BhsLine.xf_at(line.main, s_mouth).origin)
	Snd.play_at("lift_brake", mouth + Vector3(0, 0.3, 0), -2.0, 0.8, 8.0, 60.0)
	await d.wait(0.9)
	Snd.play_at("padlock_break", mouth + Vector3(0, 0.3, 0), 0.0, 0.6, 8.0, 60.0)
	Snd.play_at("sub_boom", mouth, -4.0, 1.0, 10.0, 70.0)
	line.set_fault(true)
	Game.set_flag("b1_tripped")
	jam.visible = true
	jam_use.enabled = true
	Game.set_checkpoint("repair")
	d.task(TASK_JAM)
	await d.wait(1.4)
	_think("……2번 라인이 저절로 움직였다.", 3.2, true)


## What is caught in the screening machine's exit mouth: a wad of old paper tags wired together, straps hanging from it,
## half under the rubber curtain.
func _build_jam() -> void:
	jam = Node3D.new()
	jam.name = "Jam"
	line.add_child(jam)
	jam.transform = BhsLine.xf_at(line.main, s_mouth + 0.3)
	var paper := Mats.std(Color(0.82, 0.79, 0.7), 0.85)
	var red := Mats.std(Color(0.55, 0.08, 0.06), 0.6)
	var strap := Mats.std(Color(0.08, 0.07, 0.06), 0.6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for k in 26:
		var t := Node3D.new()
		jam.add_child(t)
		t.position = Vector3(rng.randf_range(-0.14, 0.14), 0.02 + rng.randf_range(0.0, 0.16), rng.randf_range(0.02, 0.32))
		t.rotation = Vector3(rng.randf_range(-1.2, 1.2), rng.randf_range(-PI, PI), rng.randf_range(-0.8, 0.8))
		Geo.box(t, Vector3.ZERO, Vector3(0.06, 0.002, 0.13), paper, false)
		Geo.box(t, Vector3(0, 0.0015, 0.035), Vector3(0.045, 0.001, 0.012), red, false)
	for k in 3:
		var s := Geo.box(jam, Vector3(-0.1 + k * 0.1, 0.06, 0.15), Vector3(0.025, 0.006, 0.5), strap, false)
		s.rotation = Vector3(rng.randf_range(-0.4, 0.2), rng.randf_range(-0.5, 0.5), 0.0)
	Geo.box(jam, Vector3(0, 0.1, 0.16), Vector3(0.24, 0.012, 0.012), Mats.std(Color(0.4, 0.38, 0.35), 0.4, 0.8), false)   # the wire
	jam.visible = false
	jam_use = Interactable.create(jam, Vector3(0, 0.2, 0.15), Vector3(0.7, 0.5, 0.7), "걸린 것 빼내기", _pull_jam)
	jam_use.press_sound = ""
	jam_use.enabled = false


## [E] on it: you pull, it pulls back. The lights go, the belt runs a moment, a jerk — and you are left holding the
## bundle (41 SH 000 tags).
func _pull_jam() -> void:
	jam_use.enabled = false
	var p := d.player
	d.cutscene(true)
	var at := jam.global_position + Vector3(0, 0.15, 0)
	p.look_at_point(at, 0.35)
	await d.wait(0.5)
	for k in 2:
		Snd.play_at("paper_tear_%d" % (k + 1), at, -6.0, 0.9, 3.0)
		var tw := jam.create_tween()
		tw.tween_property(jam, "position", jam.position + (p.global_position - jam.global_position).normalized() * 0.04 * (k + 1), 0.08)
		tw.tween_property(jam, "position", jam.position, 0.2)
		p.add_shake(0.08)
		await d.wait(0.55)
	# the lights go; the belt runs under your hands; something on the other side pulls
	Snd.play("power_down", -4.0, 0.8)
	d.ui.cut_to(1.0)
	await d.wait(0.5)
	Snd.play_at("bhs_motor_start", line.to_global(BhsLine.xf_at(line.main, s_mouth).origin), -2.0, 0.85, 6.0, 50.0)
	Snd.play_at("bag_settle_2", at, -2.0, 0.7, 5.0, 30.0)
	await d.wait(0.7)
	Snd.play_at("lift_bang", at, -2.0, 0.8, 6.0, 40.0)
	p.add_shake(0.6)
	p.look_at_point(at + Vector3(0, -0.3, 0), 0.1)
	await d.wait(0.8)
	Snd.play_at("bhs_motor_stop", at, -4.0, 0.85, 6.0, 50.0)
	await d.wait(0.6)
	jam.visible = false
	d.ui.fade_to(0.0, 0.5)
	Snd.play("power_up", -8.0, 0.9)
	await d.wait(0.6)
	d.cutscene(false)
	Game.add_item("tag_bundle")
	Game.add_material(TAGS_TITLE, TAGS_BODY)
	Snd.play("page_flip", -6.0, 0.8)
	await d.ui.read_doc(TAGS_TITLE, TAGS_BODY, "mono")
	Events.notify.emit("엉킨 태그 묶음을 빼냈다.", "good")
	d.task_done(TASK_JAM)
	d.task(TASK_BREAKER)
	await d.wait(0.5)
	_think("……41장.", 2.6, true)


## LINE 2's breaker cabinet over its section of the MCC lineup (the east wall, under the far deck): a grey steel door
## hinged on its left with a keypad on its right and a note taped on it; inside, the breaker (down) and a lamp.
func _build_mcc() -> void:
	var f := MCC_FACE
	var zc := MCC_Z
	var root := Node3D.new()
	root.name = "Line2Breaker"
	hall.add_child(root)
	var body := hall._w(Color(0.6, 0.62, 0.6), {"metallic": 0.35, "roughness": 0.55, "rust": 0.25, "grime": 0.6})
	var black := Mats.std(Color(0.06, 0.06, 0.065), 0.5)
	var hinge := Node3D.new()
	root.add_child(hinge)
	hinge.position = Vector3(f - 0.06, 0, zc - 0.37)
	var w := 0.74
	Geo.box(hinge, Vector3(0, 1.12, w * 0.5), Vector3(0.02, 1.64, w), body, false)
	Geo.box(hinge, Vector3(-0.011, 1.84, w * 0.5), Vector3(0.002, 0.11, 0.5), Mats.std(Color(0.92, 0.92, 0.88), 0.6), false)
	var title := Geo.label(hinge, "2번 라인 차단기 · LINE 2", Vector3(-0.0125, 1.84, w * 0.5), -PI / 2, 48, Color(0.08, 0.08, 0.08), 0.0013, false, "print")
	Geo.fit(title, 0.44, 0.08)
	for k in 5:
		Geo.box(hinge, Vector3(-0.011, 0.52 + k * 0.03, w * 0.5), Vector3(0.002, 0.012, 0.4), black, false)          # vents
	# the keypad on its latch side
	var kp := Vector3(-0.03, 1.22, w - 0.11)
	Geo.box(hinge, kp, Vector3(0.03, 0.2, 0.13), Mats.std(Color(0.07, 0.07, 0.075), 0.5, 0.3), false)
	var lcd := Mats.emissive(Color(0.55, 0.9, 0.5), 0.4, Color(0.05, 0.08, 0.05))
	Geo.box(hinge, kp + Vector3(-0.016, 0.065, 0), Vector3(0.002, 0.035, 0.1), lcd, false)
	var keys := Mats.std(Color(0.62, 0.62, 0.6), 0.4, 0.6)
	for r in 4:
		for c in 3:
			Geo.box(hinge, kp + Vector3(-0.017, 0.02 - r * 0.028, -0.035 + c * 0.035), Vector3(0.006, 0.02, 0.026), keys, false)
	var led := Mats.emissive(Color(1.0, 0.12, 0.08), 2.5, Color(0.2, 0.02, 0.02))
	Geo.box(hinge, kp + Vector3(-0.017, 0.065, 0.048), Vector3(0.004, 0.012, 0.012), led, false)
	var keypad := Interactable.create(hinge, kp + Vector3(-0.05, 0, 0), Vector3(0.1, 0.26, 0.2), "점검 코드 입력", _mcc_keypad)
	keypad.press_sound = ""
	# the note taped on it (yellow, handwritten)
	var note := Node3D.new()
	hinge.add_child(note)
	note.position = Vector3(-0.012, 1.5, 0.3)
	note.rotation.x = 0.08
	Geo.box(note, Vector3.ZERO, Vector3(0.002, 0.09, 0.09), Mats.std(Color(0.93, 0.85, 0.35), 0.8), false)
	for k in 4:
		Geo.box(note, Vector3(-0.0012, 0.025 - k * 0.016, 0), Vector3(0.001, 0.004, 0.06 - k * 0.01), Mats.std(Color(0.12, 0.13, 0.3), 0.7), false)
	var note_use := Interactable.create(note, Vector3(-0.04, 0, 0), Vector3(0.08, 0.16, 0.16), "메모 읽기",
		func() -> void: d.ui.read_doc(NOTE_TITLE, NOTE_BODY, "hand"))
	note_use.press_sound = "page_flip"
	var block := Geo.blocker(root, Vector3(f - 0.06, 1.12, zc), Vector3(0.02, 1.64, w))
	# inside: the breaker on the section's face (a black plate, a lever pointing down = off), its lamp
	var plate := Vector3(f - 0.006, 1.2, zc + 0.05)
	Geo.box(root, plate, Vector3(0.012, 0.36, 0.2), black, false)
	var lever := Node3D.new()
	root.add_child(lever)
	lever.position = plate + Vector3(-0.012, 0, 0)
	lever.rotation.x = 0.0
	Geo.box(lever, Vector3(-0.01, -0.07, 0), Vector3(0.02, 0.14, 0.035), Mats.std(Color(0.75, 0.12, 0.08), 0.5), false)
	Geo.box(lever, Vector3(-0.02, -0.14, 0), Vector3(0.03, 0.03, 0.06), black, false)
	var lamp := Mats.emissive(Color(1.0, 0.15, 0.08), 3.0, Color(0.3, 0.03, 0.02))
	Geo.box(root, plate + Vector3(-0.008, 0.21, 0), Vector3(0.006, 0.03, 0.03), lamp, false)
	var lever_use := Interactable.create(root, plate + Vector3(-0.07, 0, 0), Vector3(0.12, 0.42, 0.26), "차단기 올리기", _raise_breaker)
	lever_use.press_sound = ""
	lever_use.enabled = false
	lever_use.collision_layer = 0             # (behind the shut door)
	mcc = {"root": root, "hinge": hinge, "keypad": keypad, "note": note_use, "block": block, "lever": lever,
		"lever_use": lever_use, "lamp": lamp, "led": led, "open": false}


func _mcc_keypad() -> void:
	if mcc.open:
		return
	d.ui.open_keypad(func(code: String) -> void:
		if code == CODE:
			d.ui.keypad.show_result(true)
			_mcc_unlocked()
		else:
			d.ui.keypad.show_result(false))


func _mcc_unlocked() -> void:
	await d.wait(0.7)
	d.ui.close_modal()
	Game.set_flag("b1_mcc_open")
	_mcc_open(true)


func _mcc_open(animate: bool) -> void:
	mcc.open = true
	(mcc.keypad as Interactable).enabled = false
	(mcc.block as StaticBody3D).collision_layer = 0
	(mcc.led as StandardMaterial3D).emission = Color(0.2, 1.0, 0.35)
	(mcc.led as StandardMaterial3D).albedo_color = Color(0.2, 1.0, 0.35)
	var lu: Interactable = mcc.lever_use
	lu.enabled = not Game.flag("b1_repaired")
	lu.collision_layer = Geo.LAYER_INTERACT
	var hinge: Node3D = mcc.hinge
	if not animate:
		hinge.rotation.y = deg_to_rad(-100.0)
		return
	Snd.play_at("lock_click", hinge.global_position + Vector3(0, 1.2, 0.5), -6.0, 0.9, 4.0)
	Snd.play_at("amb_creak_2", hinge.global_position + Vector3(0, 1.2, 0.5), -6.0, 1.1, 4.0)
	var tw := hinge.create_tween()
	tw.tween_property(hinge, "rotation:y", deg_to_rad(-100.0), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _raise_breaker() -> void:
	(mcc.lever_use as Interactable).enabled = false
	Snd.play_at("switch_heavy", (mcc.lever as Node3D).global_position, -2.0, 0.9, 4.0)
	_lever_up(true)
	await d.wait(0.4)
	Snd.play("power_up", -8.0, 0.8)
	Game.set_flag("b1_repaired")
	line.set_fault(false)
	d.task_done(TASK_BREAKER)
	d.task(TASK_RESTART)
	await d.wait(0.6)
	_think("다시 가동해 봐야겠다.", 2.8, true)


func _lever_up(animate: bool) -> void:
	var lever: Node3D = mcc.lever
	(mcc.lamp as StandardMaterial3D).emission = Color(0.2, 1.0, 0.35)
	(mcc.lamp as StandardMaterial3D).albedo_color = Color(0.2, 1.0, 0.35)
	if animate:
		lever.create_tween().tween_property(lever, "rotation:x", PI, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		lever.rotation.x = PI


func _repair() -> void:
	if not Game.has_item("tag_bundle"):
		d.task(TASK_JAM)
		await d.until(func() -> bool: return Game.has_item("tag_bundle"))
	if not Game.flag("b1_repaired"):
		d.task(TASK_BREAKER)
		await d.until(func() -> bool: return Game.flag("b1_repaired"))
	d.task(TASK_RESTART)
	await d.until(func() -> bool: return line.running)
	d.task_done(TASK_RESTART)
	Game.set_checkpoint("clean")
	# the storage room's door, locked till now, opens by itself (heard across the hall)
	await d.wait(2.0)
	_lock_store(false)
	ArchiveRoom.set_open(store.hall_door, true)
	var door_at := (store.hall_door.root as Node3D).global_position + Vector3(0, 1.2, 0)
	Snd.play_at("lock_click", door_at, 0.0, 0.85, 8.0, 40.0)
	Snd.play_at("amb_creak_1", door_at, 2.0, 0.75, 10.0, 60.0)


# --------------------------------------------------------------------------------------------
# 4: the storage room's floor; the thing
## The storage room's way in: locked (it only rattles) or the room's own door again.
func _lock_store(locked: bool) -> void:
	var use: Interactable = store.hall_door.use
	if locked:
		use.callback = func() -> void:
			d.terminal.rattle(store.hall_door)
			_think("잠겨있다.", 2.4, true)
	else:
		use.callback = func() -> void: ArchiveRoom.set_open(store.hall_door, not store.hall_door.open)


## The mop bucket by the control room: yellow, its wringer, the mop standing in it; a wet-floor sign beside it.
func _build_mop() -> void:
	var root := Node3D.new()
	root.name = "MopBucket"
	hall.add_child(root)
	root.position = MOP_AT
	root.rotation.y = 0.3
	var yellow := Mats.std(Color(0.85, 0.66, 0.08), 0.55)
	var black := Mats.std(Color(0.08, 0.08, 0.08), 0.6)
	Geo.box(root, Vector3(0, 0.2, 0), Vector3(0.42, 0.3, 0.34), yellow, false)
	Geo.box(root, Vector3(0, 0.352, 0), Vector3(0.38, 0.004, 0.3), Mats.std(Color(0.12, 0.1, 0.08), 0.15), false)   # the water
	Geo.box(root, Vector3(0.1, 0.42, 0), Vector3(0.16, 0.16, 0.3), black, false)                                 # the wringer
	for c in [Vector2(-0.17, -0.13), Vector2(0.17, -0.13), Vector2(-0.17, 0.13), Vector2(0.17, 0.13)]:
		Geo.box(root, Vector3(c.x, 0.03, c.y), Vector3(0.05, 0.06, 0.05), black, false)
	Geo.blocker(root, Vector3(0, 0.25, 0), Vector3(0.44, 0.5, 0.36))
	mop = Node3D.new()
	root.add_child(mop)
	mop.position = Vector3(-0.08, 0.3, 0.0)
	mop.rotation.z = 0.12
	Geo.box(mop, Vector3(0, 0.62, 0), Vector3(0.025, 1.3, 0.025), Mats.std(Color(0.3, 0.45, 0.75), 0.45), false)
	Geo.box(mop, Vector3(0, -0.02, 0), Vector3(0.16, 0.12, 0.12), Mats.std(Color(0.72, 0.7, 0.62), 1.0), false)
	mop_use = Interactable.create(root, Vector3(-0.05, 0.75, 0), Vector3(0.5, 1.3, 0.45), "대걸레 챙기기", _take_mop)
	mop_use.press_sound = ""
	# the folded A-frame sign (no words: a yellow board with a figure slipping)
	var sign := Node3D.new()
	hall.add_child(sign)
	sign.position = MOP_AT + Vector3(0.8, 0, 0.0)
	sign.rotation.y = -0.4
	for sz: float in [-1.0, 1.0]:
		var b := Geo.box(sign, Vector3(0, 0.32, sz * 0.09), Vector3(0.3, 0.62, 0.012), yellow, false)
		b.rotation.x = sz * 0.28
	Geo.box(sign, Vector3(0, 0.42, -0.105), Vector3(0.1, 0.1, 0.004), black, false)


func _take_mop() -> void:
	mop_use.enabled = false
	mop.visible = false
	Snd.play_at("bag_settle_3", hall.to_global(MOP_AT + Vector3(0, 0.4, 0)), -10.0, 1.4, 3.0)
	Game.add_item("mop")
	Events.notify.emit("대걸레를 챙겼다.", "good")


## The dark stains on the storage room's floor (STAINS: in from the door, deeper each time, the last by the desk): wet,
## dark red with a dried rim, a smear and drips (floor_stain.gdshader; plain black-red was lost on the dark floor paint of
## 2026-12-15); sealed like the room.
func _build_stains() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 217
	for i in STAINS.size():
		var root := Node3D.new()
		root.name = "Stain%d" % i
		store.add_child(root)
		root.position = STAINS[i] + Vector3(0, 0.003 + i * 0.0004, 0)
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/floor_stain.gdshader")
		m.set_shader_parameter("seed", 3.0 + i * 5.3)
		var pool := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2.ONE * rng.randf_range(1.9, 2.3)
		pool.mesh = pm
		pool.material_override = m
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pool.rotation.y = rng.randf_range(0, TAU)
		root.add_child(pool)
		Geo.seal(root)
		var use := Interactable.create(root, Vector3(0, 0.15, 0), Vector3(1.3, 0.3, 1.3), "바닥 닦기", _scrub.bind(i))
		use.press_sound = ""
		use.set_meta("floor_y", store.to_global(Vector3(0, 0, 0)).y)
		stains.append({"root": root, "mat": m, "use": use, "gone": false})


func _scrub(i: int) -> void:
	var st: Dictionary = stains[i]
	if not Game.has_item("mop"):
		_think("……걸레가 있어야겠다.", 2.6, true)
		return
	(st.use as Interactable).enabled = false
	var p := d.player
	var at := (st.root as Node3D).global_position
	for k in 3:
		Snd.play_at("wall_rub", at + Vector3(0, 0.1, 0), -8.0, randf_range(1.2, 1.45), 3.0)
		p.add_shake(0.03)
		await d.wait(0.55)
	_stain_gone(i, true)
	Game.set_flag("b1_stain_%d" % i)
	var left := 0
	for s: Dictionary in stains:
		if not s.gone:
			left += 1
	if left == 0:
		d.task_done(TASK_CLEAN)
		_wake_it()
	elif i == 0 or left == 2:
		await d.wait(0.6)
		_think("……닦이긴 한다." if i == 0 else "……또 있다.", 2.6, true)


func _stain_gone(i: int, animate: bool) -> void:
	var st: Dictionary = stains[i]
	st.gone = true
	(st.use as Interactable).enabled = false
	(st.use as Interactable).collision_layer = 0
	if not animate:
		(st.root as Node3D).visible = false
		return
	var tw := (st.root as Node3D).create_tween().set_parallel(true)
	var mat: ShaderMaterial = st.mat
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("fade", v), 1.0, 0.0, 1.2)
	tw.chain().tween_callback(func() -> void: (st.root as Node3D).visible = false)


func _clean() -> void:
	if not Game.flag("b1_repaired"):
		return
	d.task(TASK_CLEAN)
	_stir()
	await d.until(func() -> bool: return _after_you)
	await _escape()


## You are in the storage room with the mop: the heap gets up while you are not looking at it (it waits if you are), and
## follows you about, STALK off.
const STALK := 3.2

func _stir() -> void:
	await d.until(func() -> bool:
		return _after_you or (Game.has_item("mop") and BagStore.in_room(hall.to_local(d.player.global_position)) and _out_of_sight()))
	if ntt.active:
		return
	ntt.keep = STALK
	await _get_up()
	ntt.active = true


func _out_of_sight() -> bool:
	return not ntt.is_seen(d.player.camera) and ntt.distance() > 2.5


## The heap on its feet, a step out from the wall.
func _get_up() -> void:
	ntt.place(store.HEAP_AT + Vector3(0, 0, -1.0), 0.0)
	ntt.pose("stand")
	Snd.play_at("bag_settle_2", hall.to_global(store.HEAP_AT + Vector3(0, 0.6, 0)), -1.0, 0.8, 5.0, 30.0)
	await d.wait(0.35)
	Snd.play_at("bag_settle_1", hall.to_global(store.HEAP_AT + Vector3(0, 1.0, -0.6)), -4.0, 0.7, 5.0, 30.0)


## The last stain gone: it comes for you.
func _wake_it() -> void:
	if _after_you:
		return
	_after_you = true
	await d.wait(0.8)
	if store.flicker:
		Snd.play("flicker_zap", -14.0, 0.8)
	if not ntt.active:                                  # (still lying there: you never took your eyes off it)
		await d.until(_out_of_sight)
		await _get_up()
	Snd.play("tension_rise", -10.0, 0.9)
	ntt.keep = 0.0
	ntt.active = true
	Game.set_checkpoint("ntt")


## In the duct: it does not fit.
func _in_the_vent() -> bool:
	return hall.to_local(d.player.global_position).z > BaggageHall.Z1 + 0.1


## Out of the room with it after you: it follows.
func _escape() -> void:
	d.task(TASK_ESCAPE)
	await d.until(func() -> bool:
		var q := hall.to_local(d.player.global_position)
		return ntt.active and q.x > BagStore.RX1 + 1.2 and BaggageHall.in_hall(d.player.global_position) and not BagStore.in_room(q))
	d.task_done(TASK_ESCAPE)


## Seen out of the storage room for the first time.
func _out_tick() -> void:
	if not _out_thought and _after_you and ntt.active and ntt.seen and not BagStore.in_room(hall.to_local(ntt.global_position)):
		_out_thought = true
		_think("……밖으로 나왔다.", 2.6, true)


func _storage_tick(dt: float) -> void:
	if store == null:
		return
	var q := hall.to_local(d.player.global_position)
	if not BagStore.in_room(q) or _after_you:
		return
	_in_room_t += dt
	# the bags in the aisle creep toward the door, a step at a time, while nobody looks
	_creep_t -= dt
	if _creep_t <= 0.0:
		_creep_t = randf_range(4.0, 7.0)
		for cb: Dictionary in store.creep_bags:
			var n: Node3D = cb.node
			var nxt := int(cb.at) + 1
			if nxt >= (cb.steps as Array).size():
				continue
			if _seen_pos(n.global_position + Vector3(0, 0.35, 0)) or _seen_pos(store.to_global((cb.steps as Array)[nxt]) + Vector3(0, 0.35, 0)):
				continue
			if d.player.global_position.distance_to(n.global_position) < 2.5:
				continue
			cb.at = nxt
			n.position = (cb.steps as Array)[nxt]
			n.rotation.y += randf_range(-0.25, 0.25)
			Snd.play_at("bag_settle_%d" % randi_range(1, 3), n.global_position + Vector3(0, 0.3, 0), -16.0, 1.1, 3.0, 18.0)
			break
	# the locker column changes places (twice at most), never under your eyes
	if _locker_moved < 2 and _in_room_t > 25.0 + _locker_moved * 40.0:
		_locker_t += dt
		var lk := store.moving_locker
		var to: Transform3D = store.moving_spots[(_locker_moved + 1) % 2]
		var from_seen := _seen_pos(lk.global_position + Vector3(0, 1.0, 0))
		var to_seen := _seen_pos(store.to_global(to.origin) + Vector3(0, 1.0, 0))
		var far := d.player.global_position.distance_to(lk.global_position) > 4.0 and d.player.global_position.distance_to(store.to_global(to.origin)) > 4.0
		if _locker_t > 1.5 and not from_seen and not to_seen and far:
			lk.transform = to
			_locker_moved += 1
			_locker_t = 0.0
			Snd.play_at("locker_scrape", store.to_global(to.origin) + Vector3(0, 0.6, 0), -6.0, 0.9, 5.0, 30.0)
		elif from_seen or to_seen:
			_locker_t = 0.0


func _terminal() -> void:
	Snd.play_at("keypad_beep", store.terminal_use.global_position, -12.0, 1.1, 3.0)
	await d.ui.read_doc(STORE_TITLE, STORE_BODY, "mono")
	if not Game.flag("b1_store_rec"):
		Game.set_flag("b1_store_rec")
		Game.add_material(STORE_TITLE, STORE_BODY)
		await d.wait(0.4)
		_think("……한 번도 끝난 적이 없다.", 3.0, true)


func _read_log() -> void:
	await d.ui.read_doc(LOG_TITLE, LOG_BODY, "hand")
	if not Game.flag("b1_worklog"):
		Game.set_flag("b1_worklog")
		Game.add_material(LOG_TITLE, LOG_BODY)


## The previous worker's camera: you take it and look through what is on it — the aisle by the lockers, and in it,
## nearer each time, the thing.
func _take_camera() -> void:
	store.camera_use.enabled = false
	store.camera_mesh.visible = false
	Snd.play("card_pickup", -6.0, 0.9)
	Game.add_item("old_camera")
	Events.notify.emit("이전 근무자의 카메라를 챙겼다.", "good")
	await d.wait(0.5)
	if photos.is_empty():
		await _render_photos()
	var stamps: Array = []
	for ph: Array in BagStore.PHOTOS:
		stamps.append("11 03  %s" % ph[5])
	await d.ui.show_photos(photos, stamps, "이전 근무자의 카메라")


## Renders the old camera's shots: the lens-only copy of the thing put where it stood in each, the room through a
## camera that sees it.
func _render_photos() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(800, 600)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hall.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.05
	cam.cull_mask = 0xFFFFF & ~(Geo.VIS_PORTAL_HIDDEN | Mirror.VIS_BEHIND)
	cam.environment = hall._hall_env()
	vp.add_child(cam)
	cam.current = true
	# the camera's flash: lights the room and the thing up close, falls off into the dark; on the lens layer only, so
	# the player's own view (which culls that layer) is never lit by it
	var flash := OmniLight3D.new()
	cam.add_child(flash)
	flash.position = Vector3(0.06, 0.08, 0.0)
	flash.light_color = Color(1.0, 0.97, 0.9)
	flash.light_energy = 2.4
	flash.omni_range = 9.0
	flash.omni_attenuation = 1.4
	flash.light_specular = 0.3
	flash.light_volumetric_fog_energy = 0.0
	flash.layers = Geo.VIS_LENS
	var copy := Ntt.create(store, store, true)
	var headless := DisplayServer.get_name() == "headless"
	for ph: Array in BagStore.PHOTOS:
		var eye: Vector3 = ph[0]
		var look: Vector3 = ph[1]
		var at: Vector3 = ph[2]
		cam.look_at_from_position(hall.to_global(eye), hall.to_global(look))
		copy.visible = at != Vector3.INF
		if copy.visible:
			copy.place(at, atan2(eye.x - at.x, eye.z - at.z))
			copy.pose(ph[4], 0.08)
		if headless:
			photos.append(Image.create(4, 3, false, Image.FORMAT_RGB8))
			continue
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		photos.append(img if img and not img.is_empty() else Image.create(4, 3, false, Image.FORMAT_RGB8))
	copy.queue_free()
	vp.queue_free()


# --------------------------------------------------------------------------------------------
# 5: the report; the vent
func _report() -> void:
	d.task(TASK_REPORT)
	pc_use.prompt = "작업 완료 보고"
	pc_use.callback = _send_report
	pc_use.enabled = true
	await d.until(func() -> bool: return Game.flag("b1_reported"))
	await _vent()


func _send_report() -> void:
	pc_use.enabled = false
	Snd.play_at("keypad_beep", pc_use.global_position, -10.0, 1.2, 3.0)
	await d.wait(0.4)
	await d.ui.read_doc(REPORT_TITLE, REPORT_BODY, "mono")
	Game.add_material(REPORT_TITLE, REPORT_BODY)
	Game.set_flag("b1_reported")
	d.task_done(TASK_REPORT)
	# behind you, low in the south wall, the vent's grille comes away by itself
	await d.wait(1.2)
	hall.open_vent()
	Game.set_checkpoint("vent")
	await d.wait(1.0)
	_think("……환기구.", 2.4, true)
	await d.wait(1.4)
	Events.notify.emit("[CTRL] 웅크려서 지나갈 수 있습니다.", "info")


func _vent() -> void:
	d.task(TASK_VENT)
	var shaft: Vector3 = hall.vent.shaft
	await d.until(func() -> bool: return _near_xz(shaft, BaggageHall.SHAFT * 0.5 - 0.1))
	d.task_done(TASK_VENT)
	_ended = true
	await d.wait(0.8)
	_think("……위로 이어진다.", 2.8, true)
	await d.wait(3.0)
	await d.radio("관리자", RADIO_SHAFT)


## Caught: black at once, a scream in the dark, back to the checkpoint.
func _caught() -> void:
	if d.dead:
		return
	d.dead = true
	d.player.controls_enabled = false
	d.ui.close_all()
	d.ui.cut_to(1.0)
	d.ui.hud.visible = false
	Snd.play("monster_scream", -3.0, 0.85)
	Snd.play("bag_settle_1", 0.0, 0.7)
	await get_tree().create_timer(2.4).timeout
	Game.restart_checkpoint()
