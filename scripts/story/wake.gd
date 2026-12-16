class_name Wake
extends StoryScript
## After the prologue (user, 2026-11-08: "계속하기 누르면 플레이어가 엘리베이터에서 눈을 뜨고 일어나는거지. 엘리베이터는
## 여전히 빨간 불빛이고 안개가 있어. 엘베 문이 바로 열리는데 복도가 녹색빛 빛만 은은하게 나면서 불 꺼진 복도야. 안개가
## 엄청 쌓여있고."): you come round on the floor of the stopped lift — its light still red, haze in the car — and as you
## open your eyes its doors grind open by themselves onto the corridors (ServiceHall, the 4F landing the car stands
## behind), their lights out but a few far apart (_dark_corridors; the faint green glow they had at first is gone — user,
## 2026-12-02, a photo of a dark corridor), fog lying low over the floor. You get up (a knee, then your feet) and the
## corridors are yours to walk. A moment later the manager calls on the radio (_call): he is on 4F and cannot see you;
## you pick what to say back (two replies, the number keys), he waves it away — nobody rides the lift on a night shift —
## and sends you down the stairs to start from B1 (the to-do line ticks once you are through into the baggage hall).
##
## What you carry comes from the save (Game.finish_shift1 keeps it). The lift is dead (no power: its buttons only
## beep) and stays open; it goes nowhere now. The office's lights are on and red (user, 2026-12-01: "관리실 불빛만
## 빨간색으로 해줘. 엘베 고장 이후에"): you see it through its big windows, and its door opens as before (OfficeDoor:
## a view through it each way, carried across as you walk through, shutting itself behind you).
##
## The way on is down the stairs (user, 2026-12-04: "지하1층은 계단으로 쭉 내려가는거야"; the office just opens): the
## iron gate across them at 4F is shut with a four-wheel combination padlock (user, 2026-12-13, a photo of one: "철창
## 열쇠 망치로 부수는게 아니라 이런 좌물쇠로 되어있어서 플레이어가 4자릿수를 맞춰야 열리는걸로"; the hammer smashing it
## came before): [E] brings it up close (GameUI.open_combo, ComboLockView), you turn its wheels and pull the shackle;
## on CODE it springs open, the chain and the lock drop, the gate creaks open (StairCore.unlock_gate), and the stairs go
## all the way down to B1, where their door (StairCore) carries you into the baggage sorting hall and BaggageStory
## takes over (switch_to). The wheels stay as you leave them. The car's escape box is as you left it
## (Lift.escape_as_left: the glass on the floor, the lever down, the clip empty); the hammer stays with you.
##
## You are not alone on the floor (user, 2026-12-15: "그 괴물 지하 1층말고 엘베 고장난 후 복도에 넣어줘", then: "그냥 좌물쇠 풀면
## 뒤에서 플레이어 걷는 속도로 걸어오는건 어때, 소리도 한번만 질렀으면 좋겠어" — it broke out of the cleaning closet before):
## as the padlock comes off, the dead man (Zombie) stands at the far end of the corridor behind you, in the office's red
## light; he roars once and walks after you as fast as you walk, while the gate creaks open — down the stairs, or
## wherever else you go on 4F, into the office too. He is gone once you are through B1's door. Caught: black, and you
## are back before the open gate with him at the corridor's end again (checkpoint "hunted"). Where exactly he stands,
## the beat before he roars and what being caught costs are my choices, not the user's.

const OFFICE_RED := Color(1.0, 0.13, 0.08)   # every light in the office
## The battens still lit after the breakdown, by their FITTINGS index (user, 2026-12-02, a photo of a dark corridor with
## one panel lit part way down it and two more at its far end: "엘베고장나고 내렸을때 복도 불 꺼져있는걸로 해줘 이렇게"):
## from the lift up V, one 6 m ahead (15) and two at the far end (12, 11) — the photo's view; one in S (4) and one in E
## by the records room (0). None along the office (W, N's east end): its red (_red_spill) is all the light there.
const STILL_LIT := [15, 12, 11, 4, 0]
const COLD := Color(0.84, 0.92, 1.0)  # their light: the photo's cold white
const LIT_ENERGY := 0.5             # (x LightZone.AREA_GAIN) each one's area light, the shape of its tubes
const LIT_RANGE := 6.0
const LIT_FOG := 0.15               # (hardly any of it in the haze: the photo's air is clear)
const FOG := 0.14                   # the fog lying on the floor (density at the floor; thinning upward; was 0.6 — user,
                                    # 2026-12-01: "복도에 안개 조금 없애줘", then "안개 조금 더 없애줘"); no glow of its
                                    # own any more (it glowed green): only the lights left on show it
const FOG_FALLOFF := 1.0
const CAR_GAIN := 0.55              # the car's red light, dimmer than in the breakdown
const SPILL := Color(1.0, 0.03, 0.02)  # the office's red, leaking out into the corridors (_red_spill; kept dim: AgX turns
                                    # a bright red orange)
const SPILL_ENERGY := 9.0           # each big window's spot (from 2 m behind it)
const SPILL_RANGE := 10.0
const SPILL_FOG := 1.8              # how much of it shows in the haze

## The padlock's number. MY DEFAULT, not the user's: the office's wall calendar rings November 3rd (and reads 1987 once
## you are here) — the day the flight went missing in B1's record. Ask the user before building more on it.
const CODE := "1103"
const WRONG_THOUGHT := "……번호가 맞지 않는다."   # (mine) on leaving the lock shut after a wrong pull

# the manager's call once you are up (user, 2026-12-10: "엘리베이터 고장 나고 문 열린후에 무전기로 관리자가 어디있냐 나4층인데
# 그쪽 안보인다 이런식으로 말하는거 … 플레이어가 두가지 대답중에서 선택 … 관리자가 야간근무할때 누가 엘베타냐고 하면서
# 계단으로 이동해서 지하1층부터 둘러보라고"); the wording is mine, after the user's outline
const CALL_AFTER := 2.2               # seconds on your feet before the radio goes
const CALL_LINES := [
	"……여보세요? 들리세요?",
	"지금 어디 계세요? 저 4층인데… 그쪽이 안 보이네요."]
const REPLIES := [                    # what you can say back (Hud.choice_show: ↑ ↓ and [E])
	"엘리베이터가 고장 났었습니다.",
	"복도에 불이 안 들어옵니다."]
const AFTER_REPLY := [                # his first words to each
	["엘리베이터요?"],
	["불이요? …아까 엘리베이터 움직이는 소리가 나던데요."]]
const CALL_END := [
	"야간 근무 때 누가 엘리베이터를 탑니까.",
	"계단으로 내려가세요. 지하 1층부터 둘러보시고요."]
const TASK_DOWN := "[b]계단[/b]으로 지하 1층 내려가기"      # (recorded only, not on screen: StoryDirector.task)

# what comes after you as the padlock opens
const COMES_AT := Vector3(-23.65 - ServiceHall.HG, 0, -24.3)   # W's far end, some 16 m behind you at the gate, red-lit
const ON_STAIRS := 0.6              # of his pace on the stairs: he cuts in close round the well where you go wide, and
                                    # the stiff leg costs him there, so walking down keeps him about as far behind
const ROARS_AFTER := 1.3                # s from the padlock coming off (the chain has dropped, the gate starts to creak)
const FIRST_SIGHT := "……사람이 아니다."

var hall: ServiceHall
var zombie: Zombie
var hunted := false                 # he is after you
var _sighted := false
var awake := false                  # up on your feet, the controls yours
var doors_open := false
var office_door: OfficeDoor         # the office's west door (it opens as before)
var in_office := false              # you have walked into the office
var gate_open := false              # the 4F gate's padlock opened, the gate open
var lock_digits: Array = StairCore.LOCK_START.duplicate()   # its wheels as you left them
var lock_tries := 0                 # wrong pulls this time at it
var down := false                   # through the stairs' B1 door into the baggage hall (BaggageStory from there)
var _gap_line: MeshInstance3D       # the red line under the office's shut door
var calling := false                # the manager talking on the radio (not while your replies wait)
var replied := -1                   # which of REPLIES you gave (-1: not yet)
var call_over := false              # his call done, the way down given


func setup() -> void:
	var t := d.terminal
	hall = t.service_hall
	for zn in t.zones:
		t.set_zone_light(zn, false, true)
	hall.zone.set_on(false, true)
	_dark_corridors()
	_stairs_fog()
	_red_office()
	# past the breakdown the office calendar reads 1987, the year of the accident (user: "엘베 고장난 이후에는 달력에
	# 1987년도로 표기해주고")
	Geo.set_text(t.sec_calendar_year, "1987")
	_red_spill()
	# what you carry (from the save; started with nothing — `--chapter wake`, or no save — the prologue's kit)
	if Game.inventory.is_empty():
		for id: String in ["file", "radio", "flashlight", "guide", "camera", "hammer"]:
			Game.add_item(id)
	# the escape hammer came with you out of the breakdown (a save from before it existed: you have it all the same);
	# the stairs' key of the old way in is gone
	if not Game.has_item("hammer"):
		Game.add_item("hammer")
	Game.remove_item("key_stairs")
	var p := d.player
	p.flashlight_owned = Game.has_item("flashlight")
	p.camera_owned = Game.has_item("camera")
	if p.flashlight_on:
		p.toggle_flashlight(0)
	d.ui.hud.set_flashlight_hint(p.flashlight_owned)
	d.tab_opens = "guide" if Game.has_item("file") or Game.has_item("guide") else "none"
	d.ui.hud.hide_key_hints()
	# the office's door: shut, but it opens
	office_door = OfficeDoor.create(d)
	office_door.crossed.connect(func(to: int):
		if to == 1:
			in_office = true)
	_build_zombie()
	# the gate on the stairs (a combination padlock), the way into B1
	var gate: Dictionary = hall.stair_gates[0]
	(gate.use as Interactable).callback = _try_gate
	(gate.use as Interactable).prompt = "자물쇠 열기"
	(gate.use as Interactable).press_sound = ""
	d.ui.combo.tried.connect(func(_c: String): lock_tries += 1)
	t.stairs.carried.connect(_carried)
	# the lift: stuck at 4F with no power, its light still red, haze in the car
	var lift := t.lift
	lift.set_powered(false)
	lift.car_light(Shift1.RED, CAR_GAIN)
	var c0: Dictionary = lift.cars[0]
	Lift.escape_as_left(c0.escape)                      # (the glass you broke on the floor, the lever down, the clip empty)
	for l: OmniLight3D in c0.lights:
		l.light_volumetric_fog_energy = 1.4              # (its red shows in the haze, and spills out of the doors)
	for fog: FogVolume in (c0.root as Node).find_children("*", "FogVolume", true, false):
		var fm := FogMaterial.new()
		fm.density = 0.09
		fm.albedo = Color(0.62, 0.6, 0.6)
		fm.edge_fade = 0.15
		fog.material = fm
	if Game.checkpoint == "hunted":
		_setup_hunted()
		return
	# you, lying on the car's floor facing the doors, eyes shut
	var root: Node3D = c0.root
	p.teleport(Transform3D(root.global_basis * Basis(Vector3.UP, PI), root.global_transform * Vector3(0.3, 0.05, -1.3)))
	p.controls_enabled = false
	p.view_drop = 1.15
	p.view_roll = 0.55
	p.eyes_script = 1.0
	p.no_sprint = false                                  # (you can run in the corridors — user)
	d.ui.hud.visible = false
	d.ui.cut_to(1.0)


## The music under the floor once the lift has broken down and its doors open (user: "엘베 고장나고 문 열렸을 때 이 브금
## 잔잔하게 깔리게 해줘", with jusatti890-scream-horror-sfx-490916.mp3 — 30 s: a swell out of silence, peaking near
## 14 s, gone by 27 s; looped as given). At -10 dB its peak sits about level with the title music and the rest well under it; it fades out at
## the B1 door.
const BGM := "wake_bgm_loop"
const BGM_DB := -10.0
const BGM_FADE := 4.0


func run() -> void:
	var p := d.player
	Snd.set_ambience("amb_night_loop", -26.0, 4.0)
	if Game.checkpoint == "hunted":
		await _run_hunted()
		return
	await d.wait(3.0)                                   # (straight on from passing out: a while in the dark first)
	d.ui.fade_to(0.0, 2.4)
	# the eyes flutter open; the head lifts off the floor a little
	var lids := create_tween()
	for step: Array in [[0.7, 0.7], [1.0, 0.45], [0.45, 0.9], [0.85, 0.4], [0.25, 0.9], [0.55, 0.3], [0.0, 0.8]]:
		lids.tween_property(p, "eyes_script", step[0], step[1]).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(p, "view_drop", 1.0, 3.0).set_trans(Tween.TRANS_SINE)
	await lids.finished
	# the doors grind open by themselves
	_open_doors()
	await d.wait(0.9)
	# up: a knee, then the feet
	var up := create_tween()
	up.tween_property(p, "view_drop", 0.6, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	up.parallel().tween_property(p, "view_roll", 0.18, 1.0)
	up.tween_interval(0.35)
	up.tween_property(p, "view_drop", 0.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	up.parallel().tween_property(p, "view_roll", 0.0, 1.2)
	await up.finished
	p.eyes_script = -1.0
	p.controls_enabled = true
	d.ui.hud.visible = true
	awake = true
	await d.wait(CALL_AFTER)
	await _call()


# --------------------------------------------------------------------------------------------
## The manager on the radio: where are you — he is on 4F and cannot see you. You answer (one of REPLIES), he waves it
## away (nobody rides the lift on the night shift) and sends you down the stairs to start from B1. The controls stay
## yours all the while; the way down goes on the to-do list. Your answer is kept (Game flag "wake_reply").
func _call() -> void:
	calling = true
	for s: String in CALL_LINES:
		await d.radio("관리자", s)
	calling = false
	replied = await d.choose(REPLIES)
	Game.set_flag("wake_reply", replied)
	calling = true
	await d.radio_reply(REPLIES[replied])
	await d.wait(0.6)
	for s: String in AFTER_REPLY[replied] + CALL_END:
		await d.radio("관리자", s)
	calling = false
	call_over = true
	if not down:
		d.task(TASK_DOWN)


# --------------------------------------------------------------------------------------------
## The gate across the stairs at 4F pressed: its combination padlock comes up close (GameUI.open_combo) with its wheels
## as you left them. Right numbers and a pull: it springs open and the gate with it (StairCore.unlock_gate); left shut
## after a wrong pull, you think so (WRONG_THOUGHT).
func _try_gate() -> void:
	var gate: Dictionary = hall.stair_gates[0]
	if gate.open or d.ui.modal != "":
		return
	lock_tries = 0
	d.player.look_at_point((gate.lock as Node3D).global_position, 0.25)
	d.ui.open_combo(CODE, lock_digits, _lock_closed)


func _lock_closed(opened: bool, setting: String) -> void:
	var gate: Dictionary = hall.stair_gates[0]
	lock_digits.clear()
	for ch in setting:
		lock_digits.append(int(ch))
	# the wheels on the lock itself read what you left them at
	var k := 0
	for n in (gate.lock as Node3D).get_children():
		if n is Label3D and k < lock_digits.size():
			(n as Label3D).text = str(lock_digits[k])
			k += 1
	if opened:
		gate_open = true
		StairCore.unlock_gate(gate)
		_come()
	elif lock_tries > 0:
		Events.subtitle.emit("self", WRONG_THOUGHT, 2.6)


## Carried through the stairs' B1 door into the baggage hall: the hall's story from here.
func _carried(to: int) -> void:
	if to != 1 or down:
		return
	down = true
	_drop_zombie()                                      # (it does not come through with you)
	d.task_done(TASK_DOWN)
	Snd.set_music("", 3.0)                              # (B1 has its own sound: the music stays on this floor)
	d.switch_to("baggage")


# --------------------------------------------------------------------------------------------
func _process(_delta: float) -> void:
	if _gap_line:
		_gap_line.visible = not office_door.is_open
	if not down and zombie.active and not _sighted and _sees_it():
		_sighted = true
		Events.subtitle.emit("self", FIRST_SIGHT, 2.8)


# --------------------------------------------------------------------------------------------
# what comes after you as the padlock opens

## The zombie, not here yet, and its ways about: the corridors with their rooms, the lift and the stairs past the open
## gate (place 0), the office with the night-duty room (place 1), the office's west door between them.
func _build_zombie() -> void:
	var t := d.terminal
	var entry := ServiceHall.ENTRY
	var off := [office_door.hall_frame().origin - entry, office_door.office_frame().origin - entry]
	var knock := func() -> void:
		t.rattle(hall.entry)
		t.rattle(t.sec_entry)
	var west := func(dr: Dictionary) -> Dictionary:
		return {"root": dr.root, "is_open": func() -> bool: return office_door.is_open, "knock": knock,
			"open_it": func() -> void: office_door.set_open(true)}
	var rooms := []
	for dr: Dictionary in hall.doors_by.values():
		if dr.has("open"):                             # (the records room, the power room, the cleaning closet: the rest are locked)
			rooms.append(dr)
	var dorm := {"root": t.sec_dorm.root, "leaf": t.sec_dorm.leaf, "is_open": func() -> bool: return bool(t.sec_dorm.open),
		"open_it": func() -> void: t.open_dorm(true)}
	var night: Node3D = t.find_child("NightDutyRoom", true, false)
	zombie = Zombie.create(hall)
	zombie.spaces = [
		{"nav": _corridor_nav(), "offset": off[0], "way": off[0] + entry + Vector3(0.45, 0, 0), "doors": rooms + [west.call(hall.entry)],
			"across": func(p: Vector3) -> bool: return (p - off[0]).x > entry.x + 0.12 and absf((p - off[0]).z - entry.z) < 0.9 and (p - off[0]).x < entry.x + 1.6},
		{"nav": HallNav.new([t.sec_root, night], AABB(Vector3(-31.0, -0.4, -32.5), Vector3(19.0, 3.4, 28.0)), [t.sec_entry, t.sec_dorm],
				[AABB(Vector3(entry.x - 2.3, -0.1, entry.z - 1.3), Vector3(2.5, 0.1, 2.6))]),
			"offset": off[1], "way": off[1] + entry + Vector3(-0.45, 0, 0), "doors": [dorm, west.call(t.sec_entry)],
			"across": func(p: Vector3) -> bool: return (p - off[1]).x < entry.x - 0.12 and absf((p - off[1]).z - entry.z) < 0.9}]
	zombie.you_in = func() -> int: return 1 if d.player.global_position.y > ServiceHall.ORIGIN.y * 0.5 else 0
	zombie.light_mask = func(p: Vector3) -> int:
		return PlayerBody.mask_at(t, p) if zombie.space == 0 or PlayerBody.mask_at(t, p) != 1 else Terminal.VIS_OFFICE
	zombie.pace_at = func(p: Vector3) -> float:
		return ON_STAIRS if StairCore.local_of(hall.to_local(p)).z < StairCore.GATE_Z and StairCore.contains_hall(hall.to_local(p)) else 1.0
	zombie.player = d.player
	zombie.place(hall.to_global(COMES_AT), 0.0)
	zombie.vanish()
	zombie.caught.connect(_caught)
	# the office's door does not shut on it
	office_door.kept = func() -> bool:
		var q := zombie.global_position - (off[zombie.space] as Vector3) - entry
		return zombie.visible and absf(q.x) < 0.75 and absf(q.z) < 0.8 and absf(q.y) < 1.5


## It goes with this part of the story.
func _drop_zombie() -> void:
	office_door.kept = Callable()
	zombie.vanish()
	zombie.queue_free()


## (He only comes as the gate opens: it counts as open, its leaf against its stop.)
func _corridor_nav() -> HallNav:
	var gate: Dictionary = hall.stair_gates[0]
	var doors := [hall.entry, d.terminal.lift.cars[0], gate]       # (the lift stands open)
	for dr: Dictionary in hall.doors_by.values():
		if dr.has("open"):
			doors.append(dr)
	var to_hall := hall.global_transform.affine_inverse() * (gate.frame as Node3D).global_transform
	var still: Array[AABB] = []
	for b: AABB in StairCore.open_gate_boxes(gate):
		still.append(to_hall * b)
	var low := -StairCore.FLOORS * StairCore.FLOOR_H - 0.4
	return HallNav.new([hall], AABB(Vector3(-41.5, low, -36.0), Vector3(41.0, 3.0 - low, 35.0)), doors, still)


## The padlock has just come off (you face the gate): he stands at the corridor's far end behind you; a beat later he
## roars, once, and comes.
func _come() -> void:
	hunted = true
	zombie.place(hall.to_global(COMES_AT), 0.0)
	zombie.appear()
	Game.set_checkpoint("hunted")
	await d.wait(ROARS_AFTER)
	if not down:
		zombie.wake()


func _sees_it() -> bool:
	var cam := d.player.camera
	var p := zombie.you_see_at() + Vector3(0, 1.4, 0)
	if cam == null or Game.paused_by_ui or zombie.space != int(zombie.you_in.call()) or cam.is_position_behind(p) or zombie.distance() > 16.0:
		return false
	if not cam.get_viewport().get_visible_rect().has_point(cam.unproject_position(p)):
		return false
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, p, Geo.LAYER_WORLD)
	q.exclude = [d.player.get_rid(), zombie.body.get_rid()]
	return hall.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Taken up again after he caught you (or from the save): on your feet before the open gate, he at the corridor's end
## behind you.
func _setup_hunted() -> void:
	var p := d.player
	var lift := d.terminal.lift
	lift.open_now(0)
	lift.busy = true
	gate_open = true
	StairCore.unlock_gate(hall.stair_gates[0], true)
	zombie.place(hall.to_global(COMES_AT), 0.0)
	zombie.appear()
	replied = int(Game.flags.get("wake_reply", 0))
	awake = true
	doors_open = true
	call_over = true
	hunted = true
	_sighted = true
	p.teleport(Transform3D(Basis(Vector3.UP, PI), retry_at()))
	p.no_sprint = false
	d.ui.cut_to(1.0)
	d.task(TASK_DOWN)


## Where you start again: before the gate, where you stood at its padlock (global).
func retry_at() -> Vector3:
	var gate: Vector2 = hall.stair_gates[0].gate
	return hall.to_global(StairCore.hall_of(Vector3((gate.x + gate.y) * 0.5, 0.05, StairCore.GATE_Z + 0.9)))


func _run_hunted() -> void:
	Snd.set_music(BGM, BGM_DB, 1.5)
	d.ui.fade_to(0.0, 1.2)
	await d.wait(1.0)
	zombie.wake()


func _caught() -> void:
	if d.dead:
		return
	d.dead = true
	d.player.controls_enabled = false
	d.ui.close_all()
	d.ui.cut_to(1.0)
	d.ui.hud.visible = false
	Snd.play("sub_boom", -2.0, 0.8)                     # (no second roar: he has had his one — user)
	Snd.play("bone_crack_2", -6.0, 0.7)
	await get_tree().create_timer(2.4).timeout
	Game.restart_checkpoint()


func _open_doors() -> void:
	var lift := d.terminal.lift
	var land: Node3D = lift.cars[0].land
	Snd.play_at("amb_creak_1", land.global_transform * Vector3(0, 1.4, 0), -6.0, 0.7, 5.0)
	# from here on, quietly under it all, the music the user gave for it (BGM): one long swell that fades in from
	# nothing and back out again, looped
	Snd.set_music(BGM, BGM_DB, BGM_FADE)
	lift.busy = true                                    # (it stays open: no idle close, no calls)
	await lift._doors(0, true, true)                    # (broken: the doors grind open, no chime)
	doors_open = true


## The office's own lights on, every one of them red: its tube fittings (the "secoffice" zone, the tubes glowing red
## too), the desk lamps and the CCTV room's glow.
func _red_office() -> void:
	var t := d.terminal
	var z: LightZone = t.zones["secoffice"]
	z.tint(OFFICE_RED)
	t.set_zone_light("secoffice", true, true)
	for l: Light3D in t.sec_root.find_children("*", "Light3D", true, false):
		l.light_color = OFFICE_RED


## The office's red leaking out into the dark corridors (user, 2026-12-01, with a photo of a green-lit locker corridor
## whose far end glows red: "사무실에서 붉은 불빛이 이렇게 새어 나오게"). The office's own lights only light the office
## (VIS_OFFICE), so its light out here is made here: a shadowed spot 2 m behind each big window (in the office's
## footprint, empty on this side) throws the window's shape — the half-down blind's slats on one — across the floor,
## the wall opposite and the ceiling, red in the haze; the panes cast no shadow. The west door's wired glass glows,
## a red line shows under the door and a little light creeps out across the floor from it and through the glass.
func _red_spill() -> void:
	var mask := 0xFFFFF & ~(Geo.VIS_SEALED | Terminal.VIS_OFFICE)
	for pane in hall.office_panes:
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beams := []                                     # [from (behind the window), toward] in ServiceHall's space
	var w_far := (ServiceHall.HALLS.w as Rect2).position.x   # W's far (west) wall
	for z: float in Terminal.SEC_VIEW_W:
		beams.append([Vector3(-20.55, 2.3, z), Vector3(w_far, 0.4, z)])          # out into W (-X)
	for x: float in Terminal.SEC_VIEW_N:
		beams.append([Vector3(x, 2.3, -27.85), Vector3(x, 0.4, -23.0)])           # out into N and W's top (+Z)
	for b: Array in beams:
		var s := Geo.spot(hall, b[0], hall.to_global(b[1]), SPILL, SPILL_ENERGY, SPILL_RANGE, 62.0, true)
		s.light_volumetric_fog_energy = SPILL_FOG
		s.spot_angle_attenuation = 0.6
		s.light_cull_mask = mask
	# the west door (A17): its wired glass, the gap under it
	var e: Dictionary = hall.entry
	var glow := Mats.emissive(SPILL, 2.6, Color(0.2, 0.01, 0.01))
	Geo.box(e.leaf, Vector3(0.028, 1.5, -0.75), Vector3(0.002, 0.46, 0.11), glow, false)
	var door := ServiceHall.ENTRY
	_gap_line = Geo.box(hall, Vector3(door.x - 0.13, 0.005, door.z), Vector3(0.02, 0.01, 0.92), glow, false)
	var under := Geo.spot(hall, Vector3(door.x - 0.17, 0.1, door.z), hall.to_global(Vector3(door.x - 1.1, -0.25, door.z)),
			SPILL, 2.4, 2.8, 80.0)
	under.light_volumetric_fog_energy = 0.5
	under.light_cull_mask = mask
	var through := Geo.spot(hall, Vector3(door.x - 0.2, 1.5, door.z + 0.26), hall.to_global(Vector3(w_far, 1.1, door.z + 0.26)),
			SPILL, 2.0, 4.5, 22.0)
	through.light_volumetric_fog_energy = 0.8
	through.light_cull_mask = mask


## The stair hall open off W's south end (user, 2026-12-01: "복도 불빛이 비상계단쪽에도 새어나갔으면 좋겠어. 그냥 공간을
## 이어줘. 지금 너무 장소가 분리되어있는 듯한 느낌"): its lamps are on the corridors' zone, so it is dark like them, and
## the corridors' floor fog goes on into it — lying on every landing and half landing (a box from just under the floor
## up to the ceiling's height, the corridors' fall-off drawn in its density texture: a box's own falloff would start at
## its middle). (It had the corridors' green glow over every landing; the glow went with theirs.)
func _stairs_fog() -> void:
	var under := 0.5                                     # the box reaches this far under the floor (no edge fade at it)
	var ht := ServiceHall.H + under
	var rows: Array[Image] = []
	for k in 2:
		var img := Image.create(2, 16, false, Image.FORMAT_RF)
		for i in 16:
			var h := (i + 0.5) / 16.0 * ht - under          # (row 0 = the box's bottom)
			var v := clampf(pow(2.0, -FOG_FALLOFF * maxf(h, 0.0)), 0.0, 1.0)
			for x in 2:
				img.set_pixel(x, i, Color(v, 0, 0))
		rows.append(img)
	var tex := ImageTexture3D.new()
	tex.create(Image.FORMAT_RF, 2, 16, 2, false, rows)
	var fm := _fog_mat()
	fm.height_falloff = 0.0
	fm.density_texture = tex
	var levels := []                                     # [floor y, z of its middle, z depth] in the stair hall's frame
	for k in StairCore.FLOORS + 1:                      # 4F down to B1
		var yf := -k * StairCore.FLOOR_H
		var ld := StairCore.LAND + 1.0
		levels.append([yf, StairCore.ZS - ld * 0.5, ld])               # the landing and the tops of the flights
		if k < StairCore.FLOORS:
			var md := StairCore.MIDL + 1.0
			levels.append([yf - StairCore.FLOOR_H * 0.5, StairCore.ZN + md * 0.5, md])   # the half landing
	for s in levels.size():
		var y: float = levels[s][0]
		var z: float = levels[s][1]
		var fog := FogVolume.new()
		fog.size = Vector3(StairCore.X1 - StairCore.X0, ht, levels[s][2])
		fog.material = fm
		hall.add_child(fog)
		fog.position = StairCore.hall_of(Vector3(0.0, y - under + ht * 0.5, z))


## The fog lying on the floor: grey, no glow of its own (only the lights left on and the office's red show it).
func _fog_mat() -> FogMaterial:
	var fm := FogMaterial.new()
	fm.density = FOG
	fm.height_falloff = FOG_FALLOFF
	fm.albedo = Color(0.6, 0.62, 0.64)
	fm.edge_fade = 0.25
	return fm


## The corridors dark, the way a corridor is at night with most of its lights out (user, 2026-12-02, a photo: "엘베
## 고장나고 내렸을때 복도 불 꺼져있는걸로 해줘 이렇게"): every batten dark but a few far apart (STILL_LIT) — their tubes
## lit cold white, an area light the shape of the tubes (its streak on the floor), a little bounce onto the walls round
## it, hardly anything in the haze — and darkness between them; fog lying on the floor, thinning upward. (Until then
## every light was out and a faint green glow hung in the air at each batten: gone.)
func _dark_corridors() -> void:
	var mask := 0xFFFFF & ~(Geo.VIS_SEALED | Terminal.VIS_OFFICE)
	var tube_m := Mats.emissive(COLD, 2.6, Color(0.9, 0.93, 0.95))
	for i: int in STILL_LIT:
		var f: Array = ServiceHall.FITTINGS[i]
		for tube: MeshInstance3D in hall.batten_tubes[i]:
			tube.material_override = tube_m
		var tubes := Vector3(f[0], ServiceHall.H - 0.085, f[1])
		var area := Geo.area_light(hall, tubes, Vector2(1.14, 0.08) if ServiceHall._along_x(f[0], f[1]) else Vector2(0.08, 1.14), COLD,
				LIT_ENERGY * LightZone.AREA_GAIN, LIT_RANGE)
		area.light_volumetric_fog_energy = LIT_FOG
		area.light_cull_mask = mask
		var bounce := Geo.omni(hall, tubes + Vector3(0, -0.6, 0), COLD, 0.12, 4.0)
		bounce.light_specular = 0.0
		bounce.light_volumetric_fog_energy = 0.0
		bounce.light_cull_mask = mask
	for hn: String in ServiceHall.HALLS:
		var r: Rect2 = ServiceHall.HALLS[hn]
		var fog := FogVolume.new()
		fog.size = Vector3(r.size.x, ServiceHall.H * 2.0, r.size.y)
		fog.material = _fog_mat()
		hall.add_child(fog)
		fog.position = Vector3(r.get_center().x, 0.0, r.get_center().y)   # (centred on the floor: densest there)
