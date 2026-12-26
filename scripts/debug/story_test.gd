extends Node
## `-- --storytest [lift|liftfail|loop]` on the game scene (headless OK): plays the part like a player — follows each
## beat, walks the routes, presses [E] on what it needs through the player's own ray — and quits with 0 once it has
## reached the end of the part (1 = a beat never came). `loop` plays the part but does not quit at its end, so the
## game goes on to the next scene (scripts/debug/loop_test.gd drives the whole game that way). A story test never
## writes the player's save.
## The game: with no chapter it plays Shift1 (the prologue) to the end — the dead lift, the handover, the camera, the
## power room, the lift breaking down, the escape lever, passing out; `--chapter shift1 --checkpoint lift` with `lift`
## rides and escapes from the checkpoint, with `liftfail` lets the minute run out (the car falls, the reloaded scene
## checks you are back at the lift); `--chapter wake` comes round in the lift, walks out into the dark corridor, finds the
## escape box as it was left (the hammer in your hands), the office (its door opens), the stairs' gate: the hammer
## breaks its padlock; down the stairs to B1 and on through it (as `--chapter baggage`);
## `--chapter baggage` plays B1 alone
## (LINE 2, the bag nobody checked in, the 1987 record, the storage room, the thing out of it after you, the vent);
## `--chapter wake --checkpoint hunted` is the zombie in the 4F corridors: with `caught` you run into the office and it must
## find you there (round the corridors, through the shut door) and the reload put you back before the open gate;
## `ett-nav` asks whether every place on the floor can be walked to.
## `--chapter baggage --checkpoint ntt` with `caught` looks away until the thing catches you and checks the reload; with
## `roam` it must be able to get everywhere on B1, and up onto the deck after you.


const SPEED := 5.0

var world: Node3D
var _mode := ""
var _shots := ""                 # `--shots <dir>` (windowed): a screenshot at each beat
var _d: StoryDirector
var _p: Player
var _tree: SceneTree          # kept: the test outlives its scene by a frame when the part ends in a scene change
var _toasts: Array = []       # [text, where the player stood] for every notify toast


func _ready() -> void:
	_tree = get_tree()
	var args := OS.get_cmdline_user_args()
	var i := args.find("--storytest")
	if i + 1 < args.size() and not args[i + 1].begins_with("--"):
		_mode = args[i + 1]
	_d = world.director
	_p = world.player
	Events.notify.connect(func(text: String, _kind: String): _toasts.append([text, _p.global_position]))
	var si := args.find("--shots")
	if si >= 0 and si + 1 < args.size() and DisplayServer.get_name() != "headless":
		_shots = args[si + 1]
		DirAccess.make_dir_recursive_absolute(_shots)
	_tree.create_timer(1500.0, true, false, true).timeout.connect(func(): _end(1, "timeout at objective '%s'" % _d.objective_text))
	_log("start chapter=%s checkpoint=%s mode=%s" % [Game.chapter, Game.checkpoint, _mode])
	await _tree.process_frame
	_d.start()
	if Game.chapter == "wake" and Game.checkpoint == "hunted":
		await _hunted()
	elif Game.chapter == "wake":
		await _wake()
	elif Game.chapter == "baggage":
		await _baggage_entry()
	elif Game.checkpoint == "lift" and _mode in ["lift", "liftfail"]:
		await _shift1_lift()
	else:
		await _shift1()


var _roars := 0                  # how often the zombie has roared (_ett_comes counts)


func _shot(name_text: String, settle := 0.6) -> void:
	if _shots == "":
		return
	await _tree.create_timer(settle).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [_shots, name_text])
	_log("shot " + name_text)


## The real mouse must not turn the bot's head: with a window the game captures it, and moving it during a run made [E]
## and the photo miss (2026-12-15). Clicks still go through (the test makes its own).
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		get_viewport().set_input_as_handled()


func _log(s: String) -> void:
	print("[story %6.1f] %s" % [Time.get_ticks_msec() / 1000.0, s])


func _end(code: int, why: String) -> void:
	_log(("PASS " if code == 0 else "FAIL ") + why)
	_tree.quit(code)


func _wait(s: float) -> void:
	await _tree.create_timer(s, false).timeout


## Seconds of game time the physics has run (what moves things, whatever the frame rate).
func _game_time() -> float:
	return Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)


func _obj(prefix: String, limit := 90.0) -> void:
	var t0 := Time.get_ticks_msec()
	while not _d.objective_text.begins_with(prefix):
		if _d.dead and _mode != "caught":
			_end(2, "caught while waiting for '%s'" % prefix)
			return
		if Time.get_ticks_msec() - t0 > limit * 1000.0:
			_end(1, "objective '%s' never came (now '%s')" % [prefix, _d.objective_text])
			return
		await _tree.process_frame
	_log("objective: " + _d.objective_text)


func _walk(points: Array, speed := 2.2) -> void:
	_p.walk_path(points, speed)
	var t0 := Time.get_ticks_msec()
	while _p.walking() and Time.get_ticks_msec() - t0 < 60000:
		await _tree.process_frame
	_log("at %s" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))


## A to-do line as the HUD shows it: its [b] marks (yellow) taken out.
func _plain(s: String) -> String:
	return s.replace("[b]", "").replace("[/b]", "")


func _has_toast(prefix: String) -> bool:
	return _toasts.any(func(t): return str(t[0]).begins_with(prefix))


func _at(x: float, z: float) -> Vector3:
	return Vector3(x, 0.05, z)


## Looks at `target` and presses [E] on what the player's own ray finds there: it must be `prompt`.
func _press(target: Vector3, prompt: String) -> bool:
	_p.look_at_point(target, 0.05)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 900:
		await _tree.process_frame
		if _p.current_interactable and _p.current_interactable.prompt == prompt:
			break
	var it := _p.current_interactable
	if it == null or it.prompt != prompt:
		_end(1, "the [E] ray does not reach '%s' (got '%s', at %s)" % [prompt, it.prompt if it else "nothing", str(_p.global_position.snapped(Vector3.ONE * 0.1))])
		return false
	it.interact()
	_log("[E] " + prompt)
	return true


func _use(root: Node, prompt: String) -> bool:
	for it: Interactable in root.find_children("*", "Interactable", true, false):
		if it.prompt == prompt and it.enabled:
			it.interact()
			_log("[E] " + prompt)
			return true
	_log("!! no '%s' to use" % prompt)
	return false


# =========================================================================================
## The game (Shift1): the letter, the corridor at the lift (its doors shut behind you), round the corridors to the
## office's door, through it, and the supervisor's handover line by line. In `loop` mode it then leaves to the main
## menu (as the pause menu does).
func _shift1() -> void:
	var part := _d.part as Shift1
	var t: Terminal = world.terminal
	var hall := t.service_hall
	if _shots != "":
		await _wait(9.4)
		await _shot("49_letter", 0.0)
	await _obj("시설관리팀", 40.0)
	var q := hall.to_local(_p.global_position)
	if q.distance_to(Shift1.START_LOCAL) > 0.6:
		_end(1, "the game does not start before the lift (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
		return
	_log("at the lift, back to it: %s" % str(q.snapped(Vector3.ONE * 0.1)))
	await _shot("50_start", 0.4)
	await _wait(3.0)
	if t.lift.doors_open:
		_end(1, "the lift's doors did not shut behind the player")
		return
	_log("lift doors shut behind")
	var hud: Hud = world.ui.hud
	if hud._clock.is_visible_in_tree():
		_end(1, "the clock is on screen (it should be gone)")
		return
	var want: Array[String] = ["[ ] " + Shift1.TASK_FIND, "[ ] " + Shift1.TASK_TALK]
	if not hud._task_box.visible or hud.task_lines() != want:
		_end(1, "the to-do list should read %s (got %s)" % [want, hud.task_lines()])
		return
	_log("to-do: %s" % [hud.task_lines()])
	# no controls guide on screen at the start, and [Tab] opens nothing yet
	if hud._keys.visible:
		_end(1, "the controls guide (bottom left) is on screen at the start")
		return
	var tab0 := InputEventAction.new()
	tab0.action = "tablet"
	tab0.pressed = true
	Input.parse_input_event(tab0)
	await _wait(0.4)
	if world.ui.modal != "":
		_end(1, "[Tab] opened '%s' before the file was handed over" % world.ui.modal)
		return
	await _shot("50b_todo", 0.0)
	# the lift is dead: its call button beeps, you think it through, and two lines join the to-do list
	var thought: Array[String] = []
	var on_self := func(kind: String, text: String, _dur: float):
		if kind == "self":
			thought.append(text)
	Events.subtitle.connect(on_self)
	_p.look_at_point((t.lift.cars[0].call as Node3D).global_position, 0.3)
	t.lift._call(0)
	await _wait(1.0)
	await _shot("50c_lift_thought", 0.0)
	await _wait(2.8)
	Events.subtitle.disconnect(on_self)
	if t.lift.doors_open:
		_end(1, "the lift opened (it should have no power)")
		return
	if thought.size() != 2 or thought[0] != Shift1.LIFT_THOUGHT[0] or thought[1] != Shift1.LIFT_THOUGHT[1]:
		_end(1, "pressing the dead lift's button should think %s (got %s)" % [Shift1.LIFT_THOUGHT, thought])
		return
	# the dead lift's two steps are recorded, not on the to-do list (it stops at the uniform and the flashlight)
	var want2: Array[String] = ["[ ] " + Shift1.TASK_FIND, "[ ] " + Shift1.TASK_TALK]
	if hud.task_lines() != want2 or _d.tasks.get(Shift1.TASK_POWER_FIND) != false or _d.tasks.get(Shift1.TASK_POWER_ON) != false:
		_end(1, "after the dead lift the to-do list should still read %s, the power steps only recorded (got %s, steps %s)" % [want2, hud.task_lines(), _d.tasks])
		return
	_log("the lift is dead; thought %s; to-do %s; steps %s" % [thought, hud.task_lines(), _d.tasks])
	if _p.no_sprint:
		_end(1, "you cannot run in the corridors ([SHIFT] should work there)")
		return
	await _shot("50d_power_todo", 0.0)
	# nothing gets under way out of turn: before the handover the power room's lift handle stays down
	if not await _handle_refused(hall.power_room, "talk"):
		return
	# north up the last run, east along the north arm's windows, south down the west corridor to the office's door
	var ez := Terminal.SEC_ENTRY_Z
	await _walk([hall.to_global(Vector3(-36.1, 0.05, -24.75)), hall.to_global(Vector3(-23.65, 0.05, -24.75)),
			hall.to_global(Vector3(-23.65, 0.05, ez))], 2.2)
	_p.look_at_point((hall.entry.root as Node3D).global_position + Vector3(0, 1.1, 0), 0.05)
	await _wait(0.25)
	if _p.current_interactable != hall.entry.use:
		_end(1, "the [E] ray does not reach the office's door from the corridor")
		return
	_p.current_interactable.interact()
	_log("[E] 문 열기 (the office's door, from the corridor)")
	await _wait(0.4)
	if _tl(hud) != ["[x] " + Shift1.TASK_FIND, "[ ] " + Shift1.TASK_TALK]:
		_end(1, "opening the office's door did not tick '%s' (%s)" % [Shift1.TASK_FIND, _tl(hud)])
		return
	_log("to-do after the door: %s" % [_tl(hud)])
	await _shot("51a_ticked", 0.0)
	await _wait(0.8)
	await _shot("51_door_open", 0.0)
	await _walk([hall.to_global(Vector3(-21.4, 0.05, ez))], 1.4)
	await _wait(0.3)
	if not part.in_office or _p.global_position.x < -22.4 or absf(_p.global_position.y) > 0.3:
		_end(1, "through the office's door but not in the office (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return
	_log("in the office at %s" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
	await _walk([Vector3(-20.6, 0.05, -16.6)], 1.4)
	await _wait(2.5)
	if (t.sec_entry.leaf as Node3D).rotation.y > 0.05:
		_end(1, "the office's door did not shut behind the player")
		return
	_log("the door shut behind")
	if _tl(hud) != ["[ ] " + Shift1.TASK_TALK]:
		_end(1, "the ticked line did not go, leaving '%s' (%s)" % [Shift1.TASK_TALK, _tl(hud)])
		return
	_log("to-do once in: %s" % [_tl(hud)])
	# the supervisor in the CCTV room at its north console: up the lane west of the counter, east through the room's
	# doorway (its west face, z -27.75), stand at his left; [E] till he has said it all
	var boss := part.boss
	await _walk([Vector3(-21.0, 0.05, -18.0), Vector3(-21.0, 0.05, -27.75), Vector3(-16.9, 0.05, -27.75),
			Vector3(-16.4, 0.05, -26.95)], 1.6)
	_p.look_at_point(boss.global_position + Vector3(0, 1.1, 0), 0.05)
	await _wait(0.3)
	if _p.current_interactable != boss.use:
		_end(1, "the [E] ray does not reach the supervisor (got '%s')" % (_p.current_interactable.prompt if _p.current_interactable else "nothing"))
		return
	var heard: Array[String] = []
	var on_sub := func(kind: String, text: String, _dur: float):
		if kind == "npc":
			heard.append(text)
	Events.subtitle.connect(on_sub)
	for i in OfficeNpc.LINES.size() + 1:
		boss.use.interact()
		await _wait(0.7)
		if i == 0:
			if _tl(hud) != ["[x] " + Shift1.TASK_TALK]:
				_end(1, "starting the talk did not tick '%s' (%s)" % [Shift1.TASK_TALK, _tl(hud)])
				return
			await _shot("52a_talk_ticked", 0.0)
		if i == 2:
			await _shot("52_boss", 0.0)
		if i == 5 and not _tl(hud).is_empty():
			_end(1, "the to-do list is still up after its last line was ticked (%s)" % [_tl(hud)])
			return
		# the file changes hands on its line ([Tab] opens it from then), the radio on its own
		if i == OfficeNpc.FILE_LINE - 1 and Game.has_item("file"):
			_end(1, "the file was handed over before its line")
			return
		if i == OfficeNpc.FILE_LINE:
			if not Game.has_item("file") or not _has_toast("지침서 파일을 받았다") or _d.tab_opens != "guide":
				_end(1, "no file (or no toast, or [Tab] still shut) on the file line (items %s, tab '%s')" % [Game.inventory, _d.tab_opens])
				return
			_log("the file handed over on: %s" % OfficeNpc.LINES[i])
			await _shot("52a2_file", 0.0)
		if i == OfficeNpc.RADIO_LINE - 1 and Game.has_item("radio"):
			_end(1, "the radio was handed over before its line")
			return
		if i == OfficeNpc.RADIO_LINE:
			if not Game.has_item("radio") or not _has_toast("무전기를 받았다"):
				_end(1, "no radio (or no toast) on the radio line (items %s)" % [Game.inventory])
				return
			_log("the radio handed over on: %s" % OfficeNpc.LINES[i])
			await _shot("52b_radio", 0.0)
	_log("the supervisor said %d lines: %s" % [heard.size(), heard[0] if not heard.is_empty() else ""])
	if not boss.talked or heard.size() != OfficeNpc.LINES.size():
		_end(1, "the handover did not play line by line (%d lines, talked=%s)" % [heard.size(), boss.talked])
		return
	# the next things to do, on the to-do list
	await _wait(1.2)
	var after: Array[String] = []
	for task: String in Shift1.TASKS_AFTER:
		after.append("[ ] " + _plain(task))
	if _tl(hud) != after:
		_end(1, "after the talk the to-do list should read %s (got %s)" % [after, _tl(hud)])
		return
	_log("to-do after the talk: %s" % [_tl(hud)])
	await _shot("52c_tasks", 0.0)
	# [Tab] opens the file now: its guidelines page empty (the guidelines are in the records room)
	var tab1 := InputEventAction.new()
	tab1.action = "tablet"
	tab1.pressed = true
	Input.parse_input_event(tab1)
	await _wait(0.5)
	var gv1: GuideView = world.ui._guide_art
	if world.ui.modal != "guide" or gv1.page_kind() != "guide" or not gv1._rules.is_empty():
		_end(1, "[Tab] should open the file with its guidelines page empty (modal '%s', %d rules)" % [world.ui.modal, gv1._rules.size()])
		return
	await _shot("52c2_file_empty", 0.2)
	Input.parse_input_event(tab1)
	await _wait(0.5)
	if world.ui.modal != "":
		_end(1, "[Tab] did not shut the file")
		return
	_log("[Tab] opens the file; no guidelines in it yet")
	boss.use.interact()
	await _wait(0.5)
	Events.subtitle.disconnect(on_sub)
	if heard.size() != OfficeNpc.LINES.size() + 1:
		_end(1, "talking to him again says nothing")
		return
	# no flashlight yet: [F] does nothing and its hint is hidden
	if _p.flashlight_owned or hud._flash_hint.visible:
		_end(1, "the flashlight works (or its [F] hint shows) before it has been found")
		return
	# changing locker 04 on the north arm's north wall: open it, [E] on the uniform, change
	await _wait(0.4)
	await _walk([Vector3(-16.9, 0.05, -27.75), Vector3(-20.6, 0.05, -27.75), Vector3(-21.0, 0.05, -30.6),
			Vector3(-19.6, 0.05, -30.15)], 1.4)
	var lk: Dictionary = t.sec_locker
	_p.look_at_point((lk.use as Interactable).global_position, 0.05)
	await _wait(0.3)
	if _p.current_interactable != lk.use:
		_end(1, "the [E] ray does not reach locker 04 (got '%s')" % (_p.current_interactable.prompt if _p.current_interactable else "nothing"))
		return
	_p.current_interactable.interact()
	await _wait(0.9)
	_p.look_at_point((lk.hang as Node3D).global_position + Vector3(0, -0.32, 0), 0.05)
	await _wait(0.3)
	if _p.current_interactable != part._uniform_use:
		_end(1, "the [E] ray does not reach the uniform in the open locker (got '%s')" % (_p.current_interactable.prompt if _p.current_interactable else "nothing"))
		return
	await _shot("52d_locker", 0.0)
	_p.current_interactable.interact()
	await _wait(4.0)
	if not part.changed or not Game.flag("uniform") or not _p.controls_enabled or not _has_toast("직원복으로 갈아입었다"):
		_end(1, "changing into the uniform did not finish (changed=%s)" % part.changed)
		return
	_log("changed into the uniform")
	await _shot("52e_changed", 0.0)
	# the flashlight on the guard's desk
	await _walk([Vector3(-20.4, 0.05, -29.0), Vector3(-20.7, 0.05, -26.95), Vector3(-20.7, 0.05, -22.0),
			Vector3(-20.6, 0.05, -17.7), Vector3(-18.0, 0.05, -17.85)], 1.4)
	_p.look_at_point(part._light_node.global_position + Vector3(0, 0.02, 0), 0.1)
	await _wait(0.3)
	var aim_t0 := Time.get_ticks_msec()       # (a slow drawn frame can leave the turn short of it: give it a moment)
	while _p.current_interactable != part._light_use and Time.get_ticks_msec() - aim_t0 < 1500:
		await _tree.process_frame
	if _p.current_interactable != part._light_use:
		var rq := PhysicsRayQueryParameters3D.create(_p.camera.global_position, _p.camera.global_position - _p.camera.global_basis.z * Player.INTERACT_RANGE, Geo.LAYER_WORLD | Geo.LAYER_INTERACT)
		rq.exclude = [_p.get_rid()]
		var hit := _p.get_world_3d().direct_space_state.intersect_ray(rq)
		_end(1, "the [E] ray does not reach the flashlight on the desk (got '%s'; the ray hits %s at %s)" % [
			_p.current_interactable.prompt if _p.current_interactable else "nothing",
			(hit.collider as Node).get_path() if hit else "nothing", str(hit.position) if hit else "-"])
		return
	await _shot("52f_flashlight", 0.0)
	_p.current_interactable.interact()
	await _wait(0.5)
	if not part.has_light or not _p.flashlight_owned or not Game.has_item("flashlight") or not hud._flash_hint.visible:
		_end(1, "picking up the flashlight did not hand it over")
		return
	_p.toggle_flashlight(1)
	await _wait(3.0)
	if not _tl(hud).is_empty() or hud._task_box.visible or _d.tasks.get(Shift1.TASK_GUIDE) != false or not _has_toast("[F] 손전등"):
		_end(1, "after the uniform and the flashlight the to-do list should be gone, the guidelines only recorded (%s, steps %s)" % [_tl(hud), _d.tasks])
		return
	_log("flashlight found; to-do: %s" % [_tl(hud)])
	await _shot("52g_light_on", 0.0)
	# the file, the radio and the flashlight in hand, the guidelines not yet: the handle still stays down
	if not await _handle_refused(hall.power_room, "guide"):
		return
	_p.toggle_flashlight(0)
	# out of the office and back in: he has gone to rest, asleep on the night-duty room's bed, and only snores
	await _wait(0.4)
	await _walk([Vector3(-20.6, 0.05, -16.6), Vector3(-21.5, 0.05, ez)], 1.6)
	_p.look_at_point((t.sec_entry.root as Node3D).global_position + Vector3(0, 1.1, 0), 0.05)
	await _wait(0.25)
	if _p.current_interactable != t.sec_entry.use:
		_end(1, "the [E] ray does not reach the office's door from inside")
		return
	_p.current_interactable.interact()
	await _wait(0.9)
	await _walk([Vector3(-23.6, 0.05, ez)], 1.4)
	await _wait(0.3)
	if not hall.contains(_p.global_position):
		_end(1, "out through the office's door but not in the corridor (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return
	if not part.boss.asleep:
		_end(1, "the manager is not asleep on the bed once you have left the office")
		return
	_log("out in the corridor; the manager has gone to bed")
	# round to the records room at E's end: its door, up the third aisle into the desk's bay, the desk's top drawer
	await _walk([hall.to_global(Vector3(-23.65, 0.05, -11.75)), hall.to_global(Vector3(-11.15, 0.05, -11.75)),
			hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0.05, -20.4))], 2.0)
	var ad: Dictionary = hall.doors_by["자료실"]
	_p.look_at_point((ad.root as Node3D).global_position + Vector3(0, 1.1, 0), 0.05)
	await _wait(0.3)
	if _p.current_interactable != ad.use:
		_end(1, "the [E] ray does not reach the records room's door")
		return
	await _shot("53a_archive_door", 0.0)
	_p.current_interactable.interact()
	await _wait(1.0)
	# the face peeking out from behind the pallet rack at the back, seen from the doorway; gone once you come near
	var peek := hall.find_child("Peeker", true, false) as Peeker
	if peek == null or not peek.visible or Game.flag("peek_seen"):
		_end(1, "no face peeking out at the back of the records room when its door opens")
		return
	_p.look_at_point(peek.global_position + Vector3(0, ArchiveRoom.PEEK_HEAD_Y, 0), 0.1)
	await _wait(0.4)
	await _shot("53a1_peek", 0.0)
	var a3: float = ArchiveRoom.AISLES[2]
	var dr := ArchiveRoom.guide_drawer
	var stand := ArchiveRoom.GUIDE_STAND                           # before the south desk's right pedestal (its chair to the left)
	await _walk([hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0.05, -22.4)), hall.to_global(Vector3(a3, 0.05, -22.5)),
			hall.to_global(Vector3(a3, 0.05, -29.6)), hall.to_global(stand)], 1.6)
	if not Game.flag("peek_seen") or (is_instance_valid(peek) and peek.visible):
		_end(1, "the peeking face did not whip away when you came near it")
		return
	_log("the face peeked out at the back of the records room and whipped away as you came near")
	if part._guide_use.collision_layer != 0:
		_end(1, "the guidelines can be taken through the shut drawer")
		return
	_p.look_at_point(dr.interactable.global_position, 0.1)
	await _wait(0.3)
	if _p.current_interactable != dr.interactable:
		_end(1, "the [E] ray does not reach the desk's top drawer (got '%s')" % (_p.current_interactable.prompt if _p.current_interactable else "nothing"))
		return
	await _shot("53a2_desk", 0.0)
	_p.current_interactable.interact()
	await _wait(0.8)
	if not dr.is_open:
		_end(1, "the desk's top drawer did not open")
		return
	_p.look_at_point(part._guide.global_position, 0.1)
	await _wait(0.3)
	if _p.current_interactable != part._guide_use:
		_end(1, "the [E] ray does not reach the guidelines in the open drawer (got '%s')" % (_p.current_interactable.prompt if _p.current_interactable else "nothing"))
		return
	await _shot("53b_guide", 0.0)
	_p.current_interactable.interact()
	await _wait(3.2)
	if not part.has_guide or not Game.has_item("guide") or not _has_toast("지침서를 찾았다") or not _tl(hud).is_empty():
		_end(1, "taking the guidelines did not finish the list (%s)" % [_tl(hud)])
		return
	_log("the guidelines taken; the to-do list is done")
	if not _has_toast("지침서를 파일에 끼워"):
		_end(1, "no notice that the guidelines went in the file")
		return
	# nobody comes in the records room now; out and back down E, and at its south end, where it turns into S, the
	# manager comes running round the corner at you (the jump scare) and talks
	await _wait(1.5)
	if part._runner != null or not part.scare_armed:
		_end(1, "the manager should be waiting round the corner, not in the records room (armed %s)" % part.scare_armed)
		return
	await _walk([hall.to_global(Vector3(a3, 0.05, -30.6)), hall.to_global(Vector3(a3, 0.05, -22.5)), hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0.05, -22.4)),
			hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0.05, -20.4)), hall.to_global(Vector3(-11.15, 0.05, Shift1.SCARE_Z - 0.7))], 1.8)
	if part.scared:
		_end(1, "the manager came before the corner")
		return
	_p.walk_path([hall.to_global(Vector3(-11.15, 0.05, -12.4))], 2.2)
	var t0 := Time.get_ticks_msec()
	var hit_shot := false
	var top := 0.0            # his fastest, and how fast he still was on the frame before he stood (no dead halt)
	var last_cur := 0.0
	var halt_from := -1.0
	while Time.get_ticks_msec() - t0 < 12000 and not (part._runner and part._runner.talking):
		if not _p.controls_enabled and _p.walking():
			_p._walk_to = Vector3.INF          # (the sting took the controls: a player's hands come off the keys)
			_p._walk_path.clear()
		if part._runner:
			var cur: float = part._runner._cur
			top = maxf(top, cur)
			if halt_from < 0.0 and last_cur > 0.0 and cur == 0.0:
				halt_from = last_cur
			last_cur = cur
		if not hit_shot and part._runner and part._runner.position.distance_to(hall.to_local(_p.global_position)) < 1.4:
			hit_shot = true
			await _shot("53b2_scare", 0.0)
		await _tree.process_frame
	_log("the manager ran at up to %.1f m/s and was down to %.2f m/s when he stood" % [top, halt_from])
	# (with --shots the brake is not judged: saving the shot stalls the game while the walk toward him goes on, so he has
	# to stop short; headless runs measure it)
	if top < 4.0 or (halt_from > 1.5 and _shots == ""):
		_end(1, "the manager's charge: top %.1f m/s, still %.2f m/s when he stopped (should brake into the stop)" % [top, halt_from])
		return
	var runner := part._runner
	if runner == null or not runner.talking or not part.scared:
		_end(1, "the manager did not come round the corner at you and start talking")
		return
	var gap := Vector2(runner.global_position.x - _p.global_position.x, runner.global_position.z - _p.global_position.z).length()
	if gap > 2.0:
		_end(1, "the manager stopped %.1f m away (should be right by you)" % gap)
		return
	_log("the manager came round the corner at you (%.1f m away) and talks" % gap)
	_p.look_at_point(runner.global_position + Vector3(0, 1.6, 0), 0.2)
	await _wait(0.4)
	await _shot("53c_manager", 0.0)
	# he holds out a camera; it is yours on its line (and not before), a toast says so
	if runner._held == null or Game.has_item("camera"):
		_end(1, "the manager should be holding out a camera (held %s, camera in hand %s)" % [runner._held, Game.has_item("camera")])
		return
	for k in Shift1.ARCHIVE_LINES.size():
		runner.use.interact()
		await _wait(0.3)
		if k == Shift1.CAMERA_LINE - 1:
			if not Game.has_item("camera") or not _has_toast("카메라를 받았다") or runner._held != null:
				_end(1, "no camera handed over on its line (items %s)" % [Game.inventory])
				return
			_log("the camera handed over on: %s" % Shift1.ARCHIVE_LINES[Shift1.CAMERA_LINE])
			await _shot("53c2_camera", 0.0)
	if runner.talking:
		_end(1, "the manager's talk did not end")
		return
	# his talk over, he walks off toward the office (to bed)
	await _wait(1.6)
	if is_instance_valid(runner):
		_p.look_at_point(runner.global_position + Vector3(0, 1.4, 0), 0.2)
		await _wait(0.3)
		await _shot("53c3_to_bed", 0.0)
	# [Tab] opens the guidelines now (it did nothing before), and closes them
	var tab := InputEventAction.new()
	tab.action = "tablet"
	tab.pressed = true
	Input.parse_input_event(tab)
	await _wait(0.5)
	if world.ui.modal != "guide" or (world.ui._guide_art as GuideView)._rules.is_empty():
		_end(1, "[Tab] did not open the file with the guidelines in it (modal '%s')" % world.ui.modal)
		return
	await _shot("53d_guide_open", 0.2)
	Input.parse_input_event(tab)
	await _wait(0.4)
	if world.ui.modal != "":
		_end(1, "[Tab] did not close the guidelines")
		return
	_log("[Tab] opens and closes the guidelines")
	# the camera on the mouse: a toast says so; the right button takes it out (the viewfinder), the left takes a
	# shot, the right again puts it away
	var rmb := false
	for ev in InputMap.action_get_events("camera"):
		rmb = rmb or (ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT)
	if not _has_toast("[우클릭] 카메라") or not _p.camera_owned or not rmb:
		_end(1, "no camera on the right mouse button (toast %s, owned %s, bound %s)" % [_has_toast("[우클릭] 카메라"), _p.camera_owned, rmb])
		return
	var click := func(button: MouseButton):
		var e := InputEventMouseButton.new()
		e.button_index = button
		e.pressed = true
		Input.parse_input_event(e)
		var u := InputEventMouseButton.new()
		u.button_index = button
		u.pressed = false
		Input.parse_input_event(u)
	click.call(MOUSE_BUTTON_RIGHT)
	await _wait(0.4)
	if not _p.camera_mode or not hud._viewfinder.visible:
		_end(1, "the right mouse button did not take the camera out")
		return
	var shots0 := Game.photos.size()
	click.call(MOUSE_BUTTON_LEFT)
	await _wait(0.6)
	await _shot("53e_camera_up", 0.0)
	if Game.photos.size() != shots0 + 1:
		_end(1, "the left mouse button with the camera out took no photo")
		return
	click.call(MOUSE_BUTTON_RIGHT)
	await _wait(0.4)
	if _p.camera_mode or hud._viewfinder.visible:
		_end(1, "the right mouse button again did not put the camera away")
		return
	_log("right click takes the camera out and puts it away; left click took a shot")
	# the file turns: [Tab], then → to the photo log (the shot is in it), → to the other material, ← back; [Tab] shuts
	var tab2 := InputEventAction.new()
	tab2.action = "tablet"
	tab2.pressed = true
	Input.parse_input_event(tab2)
	await _wait(0.5)
	var gv: GuideView = world.ui._guide_art
	if world.ui.modal != "guide" or gv.page_kind() != "guide":
		_end(1, "[Tab] did not open the file on its guidelines (page %d)" % gv.page)
		return
	var key := func(action: String):
		var e := InputEventAction.new()
		e.action = action
		e.pressed = true
		Input.parse_input_event(e)
		var u := InputEventAction.new()
		u.action = action
		u.pressed = false
		Input.parse_input_event(u)
	key.call("move_right")
	await _wait(0.5)
	if gv.page_kind() != "photos" or Game.photos.size() < 1:
		_end(1, "→ did not turn the file to its photo log (page %d, '%s')" % [gv.page, gv.page_kind()])
		return
	await _shot("53f_file_photos", 0.0)
	key.call("move_right")
	await _wait(0.5)
	if gv.page_kind() != "materials":
		_end(1, "→ again did not turn to the other material (page %d)" % gv.page)
		return
	await _shot("53g_file_material", 0.0)
	key.call("move_right")
	await _wait(0.3)
	key.call("move_left")
	await _wait(0.4)
	if gv.page_kind() != "photos":
		_end(1, "← did not turn back to the photo log (page %d)" % gv.page)
		return
	Input.parse_input_event(tab2)
	await _wait(0.4)
	if world.ui.modal != "":
		_end(1, "[Tab] did not shut the file")
		return
	_log("the file turns: guidelines → photo log (%d shot) → material → back" % Game.photos.size())
	# from the corner where he stopped you, back up E a step to the power room: its door ticks the first power line, the lift panel's
	# handle the second
	var power := hall.power_room
	await _walk([hall.to_global(Vector3(PowerRoom.WALL_X - 1.05, 0.05, PowerRoom.DOOR_Z))], 2.0)
	if not await _press((power.door.root as Node3D).global_position + Vector3(0, 1.1, 0), "문 열기"):
		_end(1, "the [E] ray does not reach the power room's door")
		return
	await _wait(0.5)
	if _d.tasks.get(Shift1.TASK_POWER_FIND) != true or _d.tasks.get(Shift1.TASK_POWER_ON) != false or not hud.task_lines().is_empty():
		_end(1, "opening the power room's door did not record '%s' (to-do %s, steps %s)" % [Shift1.TASK_POWER_FIND, hud.task_lines(), _d.tasks])
		return
	await _shot("54a_power_door", 0.0)
	await _walk([hall.to_global(Vector3(PowerRoom.WALL_X + 0.75, 0.05, PowerRoom.DOOR_Z + 0.2)), hall.to_global(Vector3(PowerRoom.WALL_X + 2.0, 0.05, PowerRoom.DOOR_Z))], 1.4)
	await _shot("54b_power_room", 0.2)
	# the handle goes up in a spray of sparks; you think the power is unstable (a subtitle of your own)
	var power_thought: Array[String] = []
	var on_power := func(kind: String, text: String, _dur: float):
		if kind == "self":
			power_thought.append(text)
	Events.subtitle.connect(on_power)
	if not await _press(power.lever_use.global_position, "승강기 전원 올리기"):
		_end(1, "the [E] ray does not reach the lift panel's handle")
		return
	await _wait(0.12)
	if power.find_children("*", "CPUParticles3D", true, false).is_empty():
		_end(1, "no sparks off the lift panel as its handle went up")
		return
	await _shot("54b2_sparks", 0.0)
	await _wait(0.8)
	if not t.lift.powered or t.lift.locked or not part.lift_powered:
		_end(1, "throwing the lift panel's handle did not give the lift its power back")
		return
	if _d.tasks.get(Shift1.TASK_POWER_ON) != true or not hud.task_lines().is_empty():
		_end(1, "powering the lift did not record '%s' (to-do %s, steps %s)" % [Shift1.TASK_POWER_ON, hud.task_lines(), _d.tasks])
		return
	_log("the lift has power; steps %s" % [_d.tasks])
	await _shot("54c_power_on", 0.0)
	await _wait(2.2)
	Events.subtitle.disconnect(on_power)
	if not power_thought.has(Shift1.POWER_THOUGHT):
		_end(1, "no thought that the power is unstable after the sparks (got %s)" % [power_thought])
		return
	_log("sparks off the panel; thought: %s" % Shift1.POWER_THOUGHT)
	if hud._task_box.visible:
		_end(1, "the to-do list is still up after its last line was ticked (%s)" % [hud.task_lines()])
		return
	# all the way back round to the lift
	await _walk([hall.to_global(Vector3(PowerRoom.WALL_X + 0.75, 0.05, PowerRoom.DOOR_Z + 0.2)), hall.to_global(Vector3(PowerRoom.WALL_X - 1.05, 0.05, PowerRoom.DOOR_Z)),
			hall.to_global(Vector3(-11.15, 0.05, -11.75)), hall.to_global(Vector3(-23.65, 0.05, -11.75)),
			hall.to_global(Vector3(-23.65, 0.05, -24.75)), hall.to_global(Vector3(-36.1, 0.05, -24.75)),
			hall.to_global(ServiceHall.FAR + Vector3(-0.4, 0.05, -1.6))], 2.4)
	# by now the manager has walked off to the office and lies asleep on the night-duty room's bed
	if part._runner != null or part.boss == null or not part.boss.asleep:
		_end(1, "after the camera the manager should have gone to bed (runner %s, asleep %s)" % [part._runner, part.boss.asleep if part.boss else false])
		return
	_log("the manager has gone into the office and lies asleep in the night-duty room")
	if not await _lift_ride(part, true):
		return
	if _mode == "loop":
		_log("the prologue is over; straight on into the lift")
		Game.finish_shift1()
		return
	_end(0, "shift1: the letter, the dead lift, the corridors, the office's door, the handover, the camera, the power room, the breakdown, passed out")


## The to-do list as shown (since 2026-12-11 only the office, the manager, the uniform and the flashlight ever are).
func _tl(hud: Hud) -> Array[String]:
	return hud.task_lines()


## Calls the lift (at 4F, with power), steps in, presses 1: it breaks down RIDE_BREAK s in (red light, alarm, the floor
## screen scrambled); `escape`: turns the escape box's latch and pulls the lever — the car stops and you pass out
## (Shift1.prologue_over); else waits for the minute to run out (Shift1.failed). False (and the test ended) on a fault.
func _lift_ride(part: Shift1, escape: bool) -> bool:
	var lift: Lift = world.terminal.lift
	var hall := world.terminal.service_hall as ServiceHall
	if not lift.doors_open:
		if not await _press((lift.cars[0].call as Node3D).global_position, "엘리베이터 부르기"):
			_end(1, "the [E] ray does not reach the lift's call button")
			return false
		var t0 := Time.get_ticks_msec()
		while not (lift.doors_open and not lift.busy) and Time.get_ticks_msec() - t0 < 8000:
			await _tree.process_frame
		if not lift.doors_open:
			_end(1, "the lift with power did not open when called")
			return false
	var c0: Node3D = lift.cars[0].root
	await _walk([hall.to_global(ServiceHall.FAR + Vector3(0, 0.05, -0.5)), c0.global_transform * Vector3(-0.2, 0.05, -1.1)], 1.6)
	if not lift.is_inside(0):
		_end(1, "not in the lift's car (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return false
	await _shot("55a_car", 0.3)
	if not await _press((lift.cars[0].buttons[1] as Node3D).global_position, "1층 누르기"):
		_end(1, "the [E] ray does not reach the car's 1 button")
		return false
	var t1 := Time.get_ticks_msec()
	while not part.emergency and Time.get_ticks_msec() - t1 < 12000:
		await _tree.process_frame
	if not part.emergency:
		_end(1, "the lift did not break down on the way down")
		return false
	var secs := (Time.get_ticks_msec() - t1) / 1000.0
	await _wait(0.5)
	var lamp: OmniLight3D = lift.cars[0].lights[0]
	var shown: String = (lift.cars[0].screen as Lift.Led).text
	if lamp.light_color.g > 0.2 or not part._siren or not part._siren.playing or shown in ["3", "4", "1"]:
		_end(1, "the breakdown is not red / has no alarm / shows a real floor (light %s, siren %s, screen '%s')" % [lamp.light_color, part._siren, shown])
		return false
	_log("broke down %.1f s after the doors shut; screen '%s'" % [secs, shown])
	await _shot("55b_breakdown", 0.0)
	var esc: Dictionary = lift.cars[0].escape
	if not escape:
		return true
	_p.look_at_point((esc.root as Node3D).global_position, 0.3)
	await _wait(0.5)
	await _shot("55c_escape_box", 0.0)
	# the glass first with bare hands: it only knocks, and you think it will not break
	var bare: Array[String] = []
	var on_bare := func(kind: String, text: String, _dur: float):
		if kind == "self":
			bare.append(text)
	Events.subtitle.connect(on_bare)
	if not await _press((esc.glass_use as Node3D).global_position, "유리 깨기"):
		Events.subtitle.disconnect(on_bare)
		return false
	await _wait(0.5)
	Events.subtitle.disconnect(on_bare)
	if part.glass_broken or not (esc.glass as Node3D).visible or bare != [Shift1.BARE_THOUGHT]:
		_end(1, "the escape box's glass with no hammer: it should only knock and think %s (broken %s, thoughts %s)" % [Shift1.BARE_THOUGHT, part.glass_broken, bare])
		return false
	# the hammer out of its clip
	if not await _press((esc.hammer_use as Node3D).global_position, "비상 망치 집기"):
		return false
	await _wait(0.4)
	if not Game.has_item("hammer") or (esc.hammer as Node3D).visible or not _has_toast("비상 망치를 챙겼다"):
		_end(1, "taking the escape hammer: no item / still in its clip / no toast (item %s)" % Game.has_item("hammer"))
		return false
	await _shot("55d_hammer", 0.0)
	# the glass with it: two blows, cracked by the first, gone with the second
	if not await _press((esc.glass_use as Node3D).global_position, "망치로 유리 깨기"):
		return false
	var cracked := false
	var t3 := Time.get_ticks_msec()
	while not part.glass_broken and Time.get_ticks_msec() - t3 < 8000:
		await _tree.process_frame
		if (esc.crack as Node3D).visible and (esc.glass as Node3D).visible and not cracked:
			cracked = true
			await _shot("55e_cracked", 0.0)
	if not part.glass_broken or not cracked or (esc.glass as Node3D).visible or not (esc.teeth as Node3D).visible:
		_end(1, "the hammer did not crack and then break the escape box's glass (cracked %s, broken %s)" % [cracked, part.glass_broken])
		return false
	if _p.cutscene or not _p.controls_enabled:
		_end(1, "the controls did not come back after the swing")
		return false
	_log("the glass broken %.1f s into the breakdown" % part.emergency_t)
	await _wait(0.6)
	await _shot("55f_glass_broken", 0.0)
	if not await _press((esc.lever_use as Node3D).global_position, "레버 내리기"):
		_end(1, "the [E] ray does not reach the escape lever")
		return false
	var t2 := Time.get_ticks_msec()
	while not part.prologue_over and Time.get_ticks_msec() - t2 < 15000:
		await _tree.process_frame
	if not part.prologue_over or part.failed:
		_end(1, "pulling the lever did not stop the car and knock you out")
		return false
	_log("the lever pulled %.1f s into the breakdown; the car stopped, passed out" % part.emergency_t)
	return true


## After the prologue (Wake): you come round on the lift's floor, its doors open by themselves, you get up; the car
## is still red, the corridors dark but for a few battens far apart, fog on the floor. Walk out.
func _wake() -> void:
	var part := _d.part as Wake
	var t: Terminal = world.terminal
	var hall := t.service_hall
	await _wait(2.0)
	await _shot("60_coming_round", 0.0)
	var t0 := Time.get_ticks_msec()
	while not part.awake and Time.get_ticks_msec() - t0 < 25000:
		await _tree.process_frame
	if not part.awake or not part.doors_open or not t.lift.doors_open:
		_end(1, "did not come round in the lift with its doors open (awake %s, doors %s)" % [part.awake, t.lift.doors_open])
		return
	if not t.lift.is_inside(0) or _p.view_drop > 0.01 or not _p.controls_enabled:
		_end(1, "not up on your feet in the car (view_drop %.2f)" % _p.view_drop)
		return
	# the music the user gave for this, quietly under it all once the doors are open
	var mus: AudioStreamPlayer = Snd._music
	if not mus.playing or mus.stream != Snd.stream(Wake.BGM):
		_end(1, "the music should be playing once the lift's doors are open (%s)" % [mus.stream.resource_path if mus.stream else "none"])
		return
	_log("music under the corridors: %s at %.1f dB" % [Wake.BGM, mus.volume_db])
	if (t.lift.cars[0].lights[0] as OmniLight3D).light_color.g > 0.2 or hall.zone.is_on:
		_end(1, "the car should still be red and the corridors dark")
		return
	var office: LightZone = t.zones["secoffice"]
	var office_red := office.is_on and office.panel_mat.emission.r > 0.8 and office.panel_mat.emission.g < 0.3
	for l: Light3D in office.lights + t.sec_root.find_children("*", "Light3D", true, false):
		if l.light_color.g > 0.3:
			office_red = false
	if not office_red:
		_end(1, "the office's lights should be on and red")
		return
	for id: String in ["file", "radio", "flashlight", "guide", "camera"]:
		if not Game.has_item(id):
			_end(1, "lost '%s' between the prologue and waking (items %s)" % [id, Game.inventory])
			return
	_log("came round; the doors open on the dark corridor")
	await _shot("61_awake", 0.2)
	if not await _wake_call(part):
		return
	await _walk([hall.to_global(ServiceHall.FAR + Vector3(0, 0.05, -1.0)), hall.to_global(ServiceHall.FAR + Vector3(0, 0.05, -4.0))], 1.4)
	if not hall.contains(_p.global_position) or t.lift.is_inside(0):
		_end(1, "could not walk out of the lift into the corridor")
		return
	_p.look_at_point(hall.to_global(Vector3(-36.1, 1.2, -18.0)), 0.3)
	await _wait(0.6)
	await _shot("62_corridor", 0.0)
	_p.look_at_point(hall.to_global(ServiceHall.FAR + Vector3(0, 1.3, 0.5)), 0.3)
	await _wait(0.6)
	await _shot("63_lift_behind", 0.0)
	if _shots != "":
		# the office through its big west window from the W corridor, lit red (a look only: carried there)
		var at := hall.to_global(Vector3(-24.35, 0.05, -21.4))
		_p.teleport(Transform3D(Basis(Vector3.UP, -PI / 2), at))
		_p.look_at_point(hall.to_global(Vector3(-18.0, 1.3, -19.7)), 0.2)
		await _wait(1.0)
		await _shot("64_office_window", 0.0)
		# the office's red leaking out: up W past its door and windows; then down N toward the corner from the west
		_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(Vector3(-23.9, 0.05, -12.0))))
		_p.look_at_point(hall.to_global(Vector3(-23.4, 1.2, -24.0)), 0.2)
		await _wait(1.0)
		await _shot("65_red_spill_w", 0.0)
		_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(Vector3(-23.9, 0.05, -21.0))))
		_p.look_at_point(hall.to_global(Vector3(-22.9, 2.0, -15.0)), 0.2)
		await _wait(1.0)
		await _shot("65b_office_sign", 0.0)
		_p.teleport(Transform3D(Basis(Vector3.UP, -PI / 2), hall.to_global(Vector3(-34.0, 0.05, -24.75))))
		_p.look_at_point(hall.to_global(Vector3(-24.0, 1.2, -24.75)), 0.2)
		await _wait(1.0)
		await _shot("66_red_spill_n", 0.0)
		# the stair hall off W's south end: dark and fogged like the corridors (from W, then on its 4F landing)
		_p.teleport(Transform3D(Basis(Vector3.UP, PI), hall.to_global(Vector3(-23.65, 0.05, -15.5))))
		_p.look_at_point(hall.to_global(StairCore.hall_of(Vector3(-0.5, 0.9, -3.5))), 0.2)
		await _wait(1.0)
		await _shot("67_stairs_from_w", 0.0)
		_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(StairCore.hall_of(Vector3(-1.65, 0.05, -0.4)))))
		_p.look_at_point(hall.to_global(StairCore.hall_of(Vector3(1.8, -1.2, -5.5))), 0.2)
		await _wait(1.0)
		await _shot("68_stairs_landing", 0.0)
	_log("woke up in the lift; out into the dark corridor")
	# the office opens; the stairs' gate padlocked: the hammer breaks it; down the stairs to B1
	if not await _stairs_gate():
		return
	if not await _descend():
		return
	await _baggage()


## The padlock has just come off: he stands at the corridor's far end behind you, a beat later he roars, once, and comes
## as fast as you walk, watched or not. (The gate swings open meanwhile: you are still before it.)
func _ett_comes(part: Wake) -> bool:
	var hall: ServiceHall = world.terminal.service_hall
	var z := part.zombie
	var t0 := Time.get_ticks_msec()
	while not z.visible and Time.get_ticks_msec() - t0 < 2000:
		await _tree.process_frame
	if not z.visible or z.distance() < 14.0 or z.global_position.distance_to(hall.to_global(Wake.COMES_AT)) > 0.5 or Game.checkpoint != "hunted":
		_end(1, "with the padlock off it should stand at the corridor's far end behind you (visible %s, at %s, checkpoint '%s')" % [
			z.visible, str(hall.to_local(z.global_position)), Game.checkpoint])
		return false
	z.caught.connect(func() -> void: _end(2, "caught on the way down, walking without a stop"))
	_roars = 0
	var was := [false]
	# (through a weak reference: a lambda holding the zombie itself errors on every frame once it is freed at B1's door)
	var zr: WeakRef = weakref(z)
	_tree.process_frame.connect(func() -> void:
		var zz: Zombie = zr.get_ref()
		if zz:
			if zz._voice.playing and not was[0]:
				_roars += 1
			was[0] = zz._voice.playing)
	_p.look_at_point(z.global_position + Vector3(0, 1.2, 0), 0.3)
	t0 = Time.get_ticks_msec()
	while not z.active and Time.get_ticks_msec() - t0 < 4000:
		await _tree.process_frame
	await _tree.process_frame
	if not z.active or not z._voice.playing:
		_end(1, "it should roar and come (active %s, roaring %s, nav ready %s)" % [z.active, z._voice.playing, (z.spaces[0].nav as HallNav).ready])
		return false
	_log("the padlock off: it stands %.1f m behind you, roars, comes" % z.distance())
	if _shots != "":
		for k in 5:
			_p.look_at_point(z.global_position + Vector3(0, 1.2, 0), 0.05)
			await _shot("72b_comes_%d" % (k + 1), 0.0)
			await _wait(0.8)
		z.blocked_by = func() -> bool: return true             # (the rest of the pictures without it)
		return true
	await _wait(0.5)
	for look in [true, false]:
		_p.look_at_point(z.global_position + Vector3(0, 1.2, 0) if look else _p.global_position + (_p.global_position - z.global_position) + Vector3(0, 1.2, 0), 0.05)
		var w0 := z.walked
		var s0 := _game_time()
		await _wait(1.4)
		var v := (z.walked - w0) / maxf(0.01, _game_time() - s0)
		if absf(v - Player.WALK_SPEED) > 0.25:
			_end(1, "it should walk as fast as you do (%.2f m/s): %.2f m/s (looked at %s)" % [Player.WALK_SPEED, v, look])
			return false
		_log("it walks at %.2f m/s %s" % [v, "while you look at it" if look else "while you look away"])
	return true


## `--chapter wake --checkpoint hunted --storytest caught|ett-nav`.
func _hunted() -> void:
	var part := _d.part as Wake
	var hall: ServiceHall = world.terminal.service_hall
	var z := part.zombie
	var t0 := Time.get_ticks_msec()
	while not z.active and Time.get_ticks_msec() - t0 < 30000:
		await _tree.process_frame
	if not z.active or _p.global_position.distance_to(part.retry_at()) > 0.6 or z.global_position.distance_to(hall.to_global(Wake.COMES_AT)) > 1.0 \
			or not hall.stair_gates[0].open or not _p.controls_enabled or _p.view_drop > 0.01 or not world.ui.hud.visible:
		_end(1, "at the checkpoint you should stand before the open gate, it at the corridor's far end (you %s, it %s, active %s, gate %s)" % [
			str(hall.to_local(_p.global_position)), str(hall.to_local(z.global_position)), z.active, hall.stair_gates[0].open])
		return
	z.blocked_by = func() -> bool: return true                 # (till the mode below lets it go)
	while not ((z.spaces[0].nav as HallNav).ready and (z.spaces[1].nav as HallNav).ready) and Time.get_ticks_msec() - t0 < 30000:
		await _tree.process_frame
	if Engine.has_meta("ett_caught"):
		Engine.remove_meta("ett_caught")
		_end(0, "caught: black; back before the open gate, it at the corridor's far end")
		return
	await _shot("69a_retry", 0.5)
	if _mode == "ett-nav":
		await _ett_nav(part)
	else:
		await _ett_caught(part)


const ETT_SPOTS := {
	"the lift's car": Vector3(-36.3, 0, -4.9), "the cleaning closet": Vector3(-38.2, 0, -12.6), "V's north end": Vector3(-36.3, 0, -29.0),
	"N": Vector3(-30.0, 0, -24.6), "W by the office": Vector3(-23.85, 0, -16.2), "B2's end": Vector3(-31.8, 0, -13.2), "S": Vector3(-16.0, 0, -11.6),
	"S2's end": Vector3(-19.6, 0, -5.2), "E's north end": Vector3(-11.0, 0, -20.8), "the power room": Vector3(-6.4, 0, -16.0),
	"the records room's desks": Vector3(-5.4, 0, -29.0), "the records room's back": Vector3(-9.6, 0, -34.6), "the 4F landing": Vector3(-24.0, 0, -9.0)}
const ETT_OFFICE := {
	"the guard's desk": Vector3(-18.6, 0, -18.1), "the CCTV room": Vector3(-16.4, 0, -26.95), "the north arm's north aisle": Vector3(-23.5, 0, -30.5),
	"the north arm's end": Vector3(-26.6, 0, -29.0), "the calendar": Vector3(-16.4, 0, -15.9), "the night-duty room": Vector3(-21.35, 0, -10.6)}


func _ett_nav(part: Wake) -> void:
	var bad: Array[String] = []
	var z := part.zombie
	for i in 2:
		var from: Vector3 = z.global_position if i == 0 else z.spaces[1].way
		var spots: Dictionary = ETT_SPOTS if i == 0 else ETT_OFFICE
		var off: Vector3 = z.spaces[i].offset
		for nm: String in spots.keys() + ["the office's door"]:
			var to: Vector3 = z.spaces[i].way if not spots.has(nm) else off + (spots[nm] as Vector3)
			var p: PackedVector3Array = (z.spaces[i].nav as HallNav).path(from, to)
			var miss := 1e9 if p.is_empty() else p[p.size() - 1].distance_to(to)
			_log("%s %s: ends %.2f m off (%s)" % ["corridors" if i == 0 else "office", nm, miss, "-" if p.is_empty() else str((p[p.size() - 1] - off).snapped(Vector3.ONE * 0.1))])
			if miss > 0.8:
				bad.append(nm)
	if not bad.is_empty():
		_end(1, "no way on foot to: %s" % ", ".join(bad))
		return
	# down the stairs
	for k in StairCore.FLOORS:
		var to: Vector3 = world.terminal.service_hall.to_global(StairCore.hall_of(Vector3(StairCore.X0 * 0.5, -(k + 1) * StairCore.FLOOR_H, -1.0)))
		var p: PackedVector3Array = (z.spaces[0].nav as HallNav).path(z.global_position, to)
		var miss := 1e9 if p.is_empty() else p[p.size() - 1].distance_to(to)
		_log("down to %s: ends %.2f m off" % [["3F", "2F", "1F", "B1"][k], miss])
		if miss > 0.8:
			_end(1, "no way down the stairs to %s" % ["3F", "2F", "1F", "B1"][k])
			return
	_end(0, "every place on 4F and every landing down to B1 can be walked to")


## Into the office ahead of it, the door shut behind you, and still: it comes round the corridors, beats the door open,
## is carried across and gets you.
func _ett_caught(part: Wake) -> void:
	var hall: ServiceHall = world.terminal.service_hall
	var z := part.zombie
	var ez := Terminal.SEC_ENTRY_Z
	var wx := (ServiceHall.HALLS.w as Rect2).get_center().x
	await _walk([hall.to_global(Vector3(wx, 0.05, ez))], 4.0)
	if not await _press((hall.entry.root as Node3D).global_position + Vector3(0, 1.1, 0), "문 열기"):
		return
	await _wait(1.2)
	await _walk([hall.to_global(Vector3(-21.4, 0.05, ez))], 1.8)      # (carried across on the way)
	await _walk([Vector3(-20.9, 0.05, ez), Vector3(-20.9, 0.05, -20.4)], 1.8)
	_p.toggle_flashlight(1)
	await _wait(2.5)
	if not part.in_office or part.office_door.is_open:
		_end(1, "you should be in the office with its door shut behind you (in %s, open %s)" % [part.in_office, part.office_door.is_open])
		return
	_p.look_at_point(Vector3(-22.4, 1.3, ez), 0.2)
	z.blocked_by = Callable()
	var t0 := Time.get_ticks_msec()
	var was_open := false
	var crossed := false
	var roars := 0
	var was := false
	var heart_db := -100.0
	var said := 0
	var shots := [4.5, 3.2, 2.2, 1.4]
	while not _d.dead and Time.get_ticks_msec() - t0 < 90000:
		if part.office_door.is_open and not was_open:
			was_open = true
			_log("it has beaten the office's door open")
			await _shot("69b_office_door", 0.6)
		if z.space == 1 and not crossed:
			crossed = true
			_log("it is in the office")
			await _shot("69c_in_office", 0.0)
		if z._voice.playing and not was:
			roars += 1
		was = z._voice.playing
		if z._heart and z._heart.playing:
			heart_db = maxf(heart_db, z._heart.volume_db)
		if crossed and not shots.is_empty() and z.distance() < float(shots[0]):
			_p.look_at_point(z.global_position + Vector3(0, 1.3, 0), 0.05)
			await _shot("69d_near_%02d" % int(float(shots.pop_front()) * 10.0), 0.1)
		if Time.get_ticks_msec() - t0 > said * 5000:
			said += 1
			_log("it is at %s in place %d, %.1f m walked" % [str((z.global_position - (z.spaces[z.space].offset as Vector3)).snapped(Vector3.ONE * 0.1)), z.space, z.walked])
		await _tree.process_frame
	if not _d.dead or not was_open or not crossed:
		_end(1, "it should come through the office's door and catch you (dead %s, door %s, in the office %s)" % [_d.dead, was_open, crossed])
		return
	if roars > 0 or heart_db < -6.0:
		_end(1, "it should roar only once, as it starts (%d more on the way), and the heartbeat rise as it nears (%.1f dB)" % [roars, heart_db])
		return
	_log("caught in the office; not another roar, heartbeat up to %.1f dB" % heart_db)
	Engine.set_meta("ett_caught", true)


## From the checkpoint before the ride (`--chapter shift1 --checkpoint lift`): `lift` rides, escapes and passes out;
## `liftfail` rides and lets the minute run out (at 6x) — the car falls and the game starts again at the lift, which
## the reloaded scene (this test again) checks.
## The power room's lift handle tried too soon (straight through its [E] callback: the bot is not in the power room
## yet): it stays down, the lift stays dead, and you think Shift1.READY_THOUGHT[key].
func _handle_refused(power: PowerRoom, key: String) -> bool:
	var got: Array[String] = []
	var on_self := func(kind: String, text: String, _dur: float):
		if kind == "self":
			got.append(text)
	Events.subtitle.connect(on_self)
	power.lever_use.callback.call()
	await _wait(0.6)
	Events.subtitle.disconnect(on_self)
	var t: Terminal = world.terminal
	if power.on or t.lift.powered or (_d.part as Shift1).lift_powered:
		_end(1, "the lift handle went up with '%s' still to do" % key)
		return false
	if got.size() != 1 or got[0] != Shift1.READY_THOUGHT[key]:
		_end(1, "the lift handle tried with '%s' still to do should think '%s' (got %s)" % [key, Shift1.READY_THOUGHT[key], got])
		return false
	_log("the lift handle stays down with '%s' still to do: %s" % [key, got[0]])
	return true


func _shift1_lift() -> void:
	var part := _d.part as Shift1
	var t: Terminal = world.terminal
	if Engine.has_meta("liftfail_restarted"):
		Engine.remove_meta("liftfail_restarted")
		await _wait(1.5)
		var q := t.service_hall.to_local(_p.global_position)
		if Game.checkpoint != "lift" or q.distance_to(Shift1.START_LOCAL) > 0.6 or not t.lift.powered or not t.lift.doors_open:
			_end(1, "after the fall the game did not start again at the lift (checkpoint '%s', at %s, powered %s)" % [Game.checkpoint, q, t.lift.powered])
			return
		_end(0, "liftfail: the car fell after the minute; back at the lift with its power on")
		return
	await _wait(1.6)
	if not t.lift.powered or not part.lift_powered:
		_end(1, "at the checkpoint the lift should have its power")
		return
	if not await _lift_ride(part, _mode == "lift"):
		return
	if _mode == "lift":
		_end(0, "lift: the breakdown, the escape box, passed out")
		return
	Engine.time_scale = 6.0
	var t0 := Time.get_ticks_msec()
	while not part.failed and Time.get_ticks_msec() - t0 < 30000:
		await _tree.process_frame
	Engine.time_scale = 1.0
	if not part.failed:
		_end(1, "the car did not fall when the minute ran out (%.1f s)" % part.emergency_t)
		return
	_log("the minute ran out: the car falls")
	await _shot("56_fall", 0.0)
	Engine.set_meta("liftfail_restarted", true)


## The manager's call once you are up (Wake._call): he asks where you are (he is on 4F and cannot see you), two replies
## come up (Wake.REPLIES); the test moves the triangle and answers with real keys (`--reply 2` for the second, else the first), checks
## your line goes out on the radio, he answers that reply and ends on the stairs to B1, and the to-do list gets the way
## down. The controls stay yours all the while.
func _wake_call(part: Wake) -> bool:
	var hud: Hud = _d.ui.hud
	var args := OS.get_cmdline_user_args()
	var ri := args.find("--reply")
	var pick := 1 if ri >= 0 and ri + 1 < args.size() and args[ri + 1] == "2" else 0
	var subs: Array = []
	var on_sub := func(kind: String, text: String, _dur: float) -> void: subs.append([kind, text])
	Events.subtitle.connect(on_sub)
	var t0 := Time.get_ticks_msec()
	while not hud.choice_open() and Time.get_ticks_msec() - t0 < 25000:
		await _tree.process_frame
	if not hud.choice_open():
		Events.subtitle.disconnect(on_sub)
		_end(1, "the manager's call never offered a reply (subtitles %s)" % [subs])
		return false
	for s: String in Wake.CALL_LINES:
		if not subs.has(["radio", "관리자|" + s]):
			Events.subtitle.disconnect(on_sub)
			_end(1, "the call did not say '%s' before the replies (%s)" % [s, subs])
			return false
	if hud.choice_options() != Wake.REPLIES:
		Events.subtitle.disconnect(on_sub)
		_end(1, "the replies on offer are %s, not %s" % [hud.choice_options(), Wake.REPLIES])
		return false
	if not _p.controls_enabled or _p.cutscene:
		Events.subtitle.disconnect(on_sub)
		_end(1, "the replies took the controls away")
		return false
	await _shot("61b_call_reply", 0.4)
	# the rows are all one size; the triangle moves with the real keys (down, round past the last), [E] answers
	var sizes: Array = hud._choice_rows.map(func(r: Dictionary) -> Vector2: return (r.panel as Control).size)
	if sizes.any(func(v: Vector2) -> bool: return not v.is_equal_approx(sizes[0])):
		Events.subtitle.disconnect(on_sub)
		_end(1, "the replies are not one size: %s" % [sizes])
		return false
	var tap := func(code: Key) -> void:
		var key := InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = true
		Input.parse_input_event(key)
		await _wait(0.15)
		var up := key.duplicate() as InputEventKey
		up.pressed = false
		Input.parse_input_event(up)
		await _wait(0.1)
	var stood := _p.global_position
	for k in Wake.REPLIES.size() + pick:
		await tap.call(KEY_DOWN)
		if hud.choice_selected() != (k + 1) % Wake.REPLIES.size() or not hud.choice_open():
			Events.subtitle.disconnect(on_sub)
			_end(1, "the down key should move the triangle (press %d: at %d)" % [k + 1, hud.choice_selected()])
			return false
		if pick == 0 and k == 0:
			await _shot("61b2_call_second", 0.1)
	if _p.global_position.distance_to(stood) > 0.03:
		Events.subtitle.disconnect(on_sub)
		_end(1, "the arrow keys walked you while choosing (%.2f m)" % _p.global_position.distance_to(stood))
		return false
	await tap.call(KEY_E)
	t0 = Time.get_ticks_msec()
	while not part.call_over and Time.get_ticks_msec() - t0 < 40000:
		await _tree.process_frame
	Events.subtitle.disconnect(on_sub)
	if part.replied != pick or not part.call_over:
		_end(1, "the reply did not go through (replied %d, wanted %d, call over %s)" % [part.replied, pick, part.call_over])
		return false
	var want: Array = [["radio", "나|" + str(Wake.REPLIES[pick])]]
	for s: String in Wake.AFTER_REPLY[pick] + Wake.CALL_END:
		want.append(["radio", "관리자|" + s])
	var at := subs.find(want[0])
	if at < 0 or subs.slice(at, at + want.size()) != want:
		_end(1, "after the reply the radio said %s, wanted %s" % [subs.slice(maxi(at, 0)), want])
		return false
	if _d.tasks.get(Wake.TASK_DOWN) != false or not _tl(hud).is_empty():
		_end(1, "'%s' should be recorded, not shown (to-do %s, steps %s)" % [Wake.TASK_DOWN, _tl(hud), _d.tasks])
		return false
	_log("the manager's call: replied '%s'; he sends you down the stairs" % Wake.REPLIES[pick])
	await _shot("61c_call_over", 0.2)
	return true


# =========================================================================================
## Wake goes on (the office opens as it is, B1 is all the way down the stairs): the car's escape box is as you left it
## (the glass on the floor, the lever down, the hammer gone from its clip — it is in your hands); the office's door
## opens; the 4F gate's combination padlock (user, 2026-12-13: "4자릿수를 맞춰야 열리는걸로") holds on the numbers it
## came with, and turned to Wake.CODE it opens and the gate swings open.
func _stairs_gate() -> bool:
	var part := _d.part as Wake
	var t: Terminal = world.terminal
	var hall := t.service_hall
	_p.toggle_flashlight(1)                              # (dark on the 4th floor: a player would have it on)
	var esc: Dictionary = t.lift.cars[0].escape
	if not esc.broken or (esc.glass as Node3D).visible or (esc.hammer as Node3D).visible or (esc.lever as Node3D).rotation.x < 1.0:
		_end(1, "the car's escape box is not as the prologue left it (broken %s, hammer in its clip %s)" % [esc.broken, (esc.hammer as Node3D).visible])
		return false
	if not Game.has_item("hammer") or Game.has_item("key_stairs"):
		_end(1, "after the prologue you should carry the escape hammer and no stairs key (items %s)" % [Game.inventory])
		return false
	if not await _crouch_check():
		return false
	# ---- the office's door opens as it is
	var ez := Terminal.SEC_ENTRY_Z
	_p.teleport(Transform3D(Basis(Vector3.UP, PI), hall.to_global(Vector3(-23.65, 0.05, ez + 2.5))))
	await _wait(0.4)
	await _walk([hall.to_global(Vector3(-23.65, 0.05, ez))], 1.4)
	if not await _press((hall.entry.root as Node3D).global_position + Vector3(0, 1.1, 0), "문 열기"):
		return false
	await _wait(1.4)
	if not part.office_door.is_open:
		_end(1, "the office's door did not open")
		return false
	await _walk([hall.to_global(Vector3(-21.4, 0.05, ez))], 1.4)
	await _wait(0.3)
	if not part.in_office or _p.global_position.x < -22.4 or absf(_p.global_position.y) > 0.3:
		_end(1, "through the office's door but not in the office (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return false
	_log("the office's door opens; in")
	# ---- the gate at 4F: the hammer on its padlock
	var st := func(v: Vector3) -> Vector3: return hall.to_global(StairCore.hall_of(v))
	var gate: Dictionary = hall.stair_gates[0]
	var w_x := (ServiceHall.HALLS.w as Rect2).get_center().x
	var gap_x := (StairCore.OPEN[0] + StairCore.OPEN[1]) * 0.5
	var land_z := (StairCore.GATE_Z + StairCore.ZS) * 0.5
	var west := (StairCore.X0 + StairCore.WELL[0]) * 0.5
	_p.teleport(Transform3D(Basis(Vector3.UP, PI), hall.to_global(Vector3(w_x, 0.05, -13.5))))
	await _wait(0.3)
	await _walk([st.call(Vector3(gap_x, 0, land_z)), st.call(Vector3(west, 0, land_z))], 1.6)
	_p.look_at_point((gate.lock as Node3D).global_position, 0.3)
	await _wait(0.5)
	await _shot("70_gate_locked", 0.0)
	if gate.open or (gate.block as StaticBody3D).collision_layer == 0:
		_end(1, "the stairs' gate is open before its padlock")
		return false
	# the combination padlock: [E] brings it up close; a pull on the numbers it came with holds and, left like that, you
	# think so; turned to Wake.CODE with the keys and pulled, it springs open and the gate with it
	var ui: GameUI = world.ui
	var act := func(action: String):
		var e := InputEventAction.new()
		e.action = action
		e.pressed = true
		Input.parse_input_event(e)
		var u := InputEventAction.new()
		u.action = action
		u.pressed = false
		Input.parse_input_event(u)
	var said: Array[String] = []
	var on_self := func(kind: String, text: String, _dur: float):
		if kind == "self":
			said.append(text)
	Events.subtitle.connect(on_self)
	if not await _press((gate.use as Interactable).global_position, "자물쇠 열기"):
		return false
	await _wait(0.5)
	var start := ""
	for v in StairCore.LOCK_START:
		start += str(v)
	if ui.modal != "combo" or ui.combo.setting() != start:
		_end(1, "[E] on the padlock did not bring it up with its starting numbers (modal '%s', %s)" % [ui.modal, ui.combo.setting()])
		return false
	await _shot("71_gate_lock", 0.0)
	act.call("ui_accept")
	await _wait(0.4)
	if ui.combo.is_open or gate.open:
		_end(1, "the padlock opened on the wrong numbers")
		return false
	act.call("pause")
	await _wait(0.5)
	if ui.modal != "" or not said.has(Wake.WRONG_THOUGHT):
		_end(1, "ESC did not put the padlock down with the wrong-number thought (modal '%s', thoughts %s)" % [ui.modal, said])
		return false
	_log("the padlock holds on the wrong numbers")
	if not await _press((gate.use as Interactable).global_position, "자물쇠 열기"):
		return false
	await _wait(0.5)
	for i in 4:
		var guard := 0
		while ui.combo.sel != i and guard < 8:
			act.call("move_back")
			await _tree.process_frame
			guard += 1
		while ui.combo.digits[i] != int(Wake.CODE[i]) and guard < 30:
			act.call("move_right")
			await _tree.process_frame
			guard += 1
	await _wait(0.5)
	await _shot("71b_gate_code", 0.0)
	if ui.combo.setting() != Wake.CODE:
		_end(1, "the keys did not turn the wheels to %s (%s)" % [Wake.CODE, ui.combo.setting()])
		return false
	if part.hunted or part.zombie.visible:
		_end(1, "nothing should come before the padlock is open")
		return false
	act.call("ui_accept")
	await _wait(1.0)
	Events.subtitle.disconnect(on_self)
	if not part.gate_open or not gate.open or ui.modal != "":
		_end(1, "the right numbers did not open the padlock and the gate (open %s, modal '%s')" % [gate.open, ui.modal])
		return false
	if _p.cutscene or not _p.controls_enabled:
		_end(1, "after the gate: the controls should be yours (cutscene %s)" % _p.cutscene)
		return false
	var t_open := _game_time()
	if not await _ett_comes(part):
		return false
	_p.look_at_point(st.call(Vector3(west, -1.5, StairCore.LAND_N - 2.5)), 0.3)
	await _wait(maxf(0.0, 5.4 - (_game_time() - t_open)))      # (the leaf swings to the creak's clunk)
	if (gate.block as StaticBody3D).collision_layer != 0:
		_end(1, "the gate's leaf still blocks the way after it swung open")
		return false
	await _shot("72_gate_open", 0.8)
	_log("the padlock's numbers open it; the gate swings open")
	return true


## Crouching (user, 2026-12-08: "crtl로 웅크리는 기능도 넣어줘"), in the W corridor: held, the eyes come down and you
## creep (no running); let go under something low (a test slab at 1.3 m) and you stay down; it gone, you stand up.
func _crouch_check() -> bool:
	var hall: ServiceHall = world.terminal.service_hall
	_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(Vector3(-23.65, 0.05, Terminal.SEC_ENTRY_Z + 3.0))))   # (up W, toward the office door)
	await _wait(0.4)
	var stand_eye := _p.head.position.y
	Input.action_press("crouch")
	await _wait(0.6)
	if not _p.crouching or _p.head.position.y > stand_eye - Player.CROUCH_DROP + 0.05:
		Input.action_release("crouch")
		_end(1, "holding the crouch key did not bring the eyes down (crouching %s, eye %.2f, standing %.2f)" % [_p.crouching, _p.head.position.y, stand_eye])
		return false
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(1.0)
	var v := _p.horizontal_speed()
	Input.action_release("sprint")
	Input.action_release("move_forward")
	await _wait(0.4)
	if v > Player.CROUCH_SPEED + 0.1 or v < 0.5:
		Input.action_release("crouch")
		_end(1, "crouched with sprint held you should creep at %.1f m/s (went %.2f)" % [Player.CROUCH_SPEED, v])
		return false
	# something low over you: you stay down until it is gone
	var slab := StaticBody3D.new()
	slab.collision_layer = Geo.LAYER_WORLD
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1.2, 0.2, 1.2)
	cs.shape = bx
	slab.add_child(cs)
	world.add_child(slab)
	slab.global_position = _p.global_position + Vector3(0, 1.4, 0)
	Input.action_release("crouch")
	await _wait(0.6)
	var held_down := _p.crouching
	slab.queue_free()
	await _wait(0.8)
	if not held_down or _p.crouching or absf(_p.head.position.y - stand_eye) > 0.05:
		_end(1, "under something low you should stay down, and stand up once it is gone (down %s, still crouching %s, eye %.2f)" % [held_down, _p.crouching, _p.head.position.y])
		return false
	if not await _stamina_check():
		return false
	_log("crouch: eyes down %.2f m, %.2f m/s with sprint held, kept down under a slab, up once clear" % [Player.CROUCH_DROP, v])
	return true


## Running: the bar shows while any of it is spent; run right out, you only walk (winded) till some is back, then run again.
func _stamina_check() -> bool:
	var hud: Hud = world.ui.hud
	var hall: ServiceHall = world.terminal.service_hall
	_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(Vector3(-23.65, 0.05, Terminal.SEC_ENTRY_Z + 3.0))))
	await _wait(1.2)
	if hud._stam.modulate.a > 0.02:
		_end(1, "rested, the running bar should not show (%.2f)" % hud._stam.modulate.a)
		return false
	_p.stamina = 1.2
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(0.9)
	var fast := _p.horizontal_speed()
	var shown := hud._stam.modulate.a
	await _shot("60b_stamina", 0.0)
	await _wait(1.1)
	var slow := _p.horizontal_speed()
	var out := _p.winded
	await _shot("60c_winded", 0.0)
	_p.teleport(Transform3D(Basis.IDENTITY, hall.to_global(Vector3(-23.65, 0.05, Terminal.SEC_ENTRY_Z + 3.0))))
	await _wait(2.4)
	var again := _p.horizontal_speed()
	Input.action_release("sprint")
	Input.action_release("move_forward")
	_p.stamina = Player.STAMINA_MAX
	if fast < Player.WALK_SPEED * 1.6 or shown < 0.5 or not out or slow > Player.WALK_SPEED + 0.2 or again < Player.WALK_SPEED * 1.6:
		_end(1, "running: %.1f m/s (bar %.2f), run out (%s) %.1f m/s, some back %.1f m/s" % [fast, shown, out, slow, again])
		return false
	_log("running: %.1f m/s with the bar showing; run out, %.1f m/s; some of it back, %.1f m/s" % [fast, slow, again])
	return true


## Down the stairs from 4F to B1 (both flights of every floor), open B1's door and step through — straight into the
## baggage hall (carried through the doorway, no room between two doors): BaggageStory has taken over.
func _descend() -> bool:
	var t: Terminal = world.terminal
	var hall := t.service_hall
	var st := func(v: Vector3) -> Vector3: return hall.to_global(StairCore.hall_of(v))
	# (the way a walker takes it: round the well a metre off it)
	var west: float = StairCore.WELL[0] - 1.0
	var east: float = StairCore.WELL[1] + 1.0
	var land_z := StairCore.LAND_N + 0.9
	var mid_z := StairCore.MID_S - 0.9
	var route := []
	for k in StairCore.FLOORS:
		route.append(st.call(Vector3(west, 0, StairCore.LAND_N + 0.2)))
		route.append(st.call(Vector3(west, 0, mid_z)))
		route.append(st.call(Vector3(east, 0, mid_z)))
		route.append(st.call(Vector3(east, 0, land_z)))
		if k == 1 and _shots != "":
			await _walk(route, 2.2)
			route = []
			_p.look_at_point(st.call(Vector3(StairCore.DOOR_X, -2.0 * StairCore.FLOOR_H + 1.2, StairCore.ZS)), 0.3)
			await _wait(0.8)
			await _shot("76_stairs_2f", 0.0)
	route.append(st.call(Vector3(StairCore.DOOR_X, 0, StairCore.ZS - 0.5)))
	await _walk(route, 2.2)
	var q := hall.to_local(_p.global_position)
	if absf(q.y - StairCore.BOTTOM) > 0.25:
		_end(1, "could not walk down the stairs to B1 (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
		return false
	var z := (_d.part as Wake).zombie
	_log("down the stairs to B1, walking; it is %.1f m off, %.1f m higher" % [z.distance(), z.global_position.y - _p.global_position.y])
	if _shots == "" and (z.global_position.y - _p.global_position.y > 6.0 or _roars != 1):
		_end(1, "it should have followed you down, with one roar (at %s, %d roars)" % [str(hall.to_local(z.global_position)), _roars])
		return false
	if _shots != "":
		_p.look_at_point(st.call(Vector3(StairCore.DOOR_X - 0.6, StairCore.BOTTOM + 1.5, StairCore.ZS)), 0.3)
		await _shot("77_b1_landing", 0.8)
	var sd: StairCore = t.stairs
	if not await _press((sd.sides[0].door.use as Interactable).global_position, "문 열기"):
		return false
	await _wait(0.9)
	if not sd.is_open:
		_end(1, "the B1 door did not open")
		return false
	# (the door opens straight onto the hall: no room between two doors)
	var f0 := sd.frame(0)
	_p.look_at_point(f0 * Vector3(0, 1.5, 4.0), 0.2)
	await _wait(0.7)
	await _shot("78_b1_door_open", 0.0)
	await _walk([f0 * Vector3(0, 0.05, 1.2)], 1.4)
	var t0 := Time.get_ticks_msec()
	while sd.side != 1 and Time.get_ticks_msec() - t0 < 4000:
		await _tree.process_frame
	if sd.side != 1 or not BaggageHall.in_hall(_p.global_position):
		_end(1, "stepping through the B1 door did not carry you into the hall (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return false
	await _wait(0.4)
	if not (_d.part is BaggageStory) or Game.chapter != "baggage":
		_end(1, "through the B1 door but BaggageStory did not take over (chapter '%s')" % Game.chapter)
		return false
	var f1 := sd.frame(1)
	await _walk([f1 * Vector3(0, 0.05, 2.0)], 1.4)
	if not BaggageHall.in_hall(_p.global_position):
		_end(1, "could not walk on into the baggage hall (at %s)" % str(_p.global_position.snapped(Vector3.ONE * 0.1)))
		return false
	_p.look_at_point(f1 * Vector3(0, 1.5, 6.0), 0.2)
	await _wait(0.6)
	await _shot("78b_in_hall", 0.0)
	_log("through the B1 door straight into the baggage hall; BaggageStory from here")
	return true


func _baggage_entry() -> void:
	if Engine.has_meta("ntt_caught"):
		Engine.remove_meta("ntt_caught")
		await _wait(2.0)
		var part := _d.part as BaggageStory
		if Game.checkpoint != "ntt" or part == null or part.ntt.global_position.distance_to(part.store.to_global(BagStore.HEAP_AT + Vector3(0, 0, -1.0))) > 0.5:
			_end(1, "after being caught the game did not start again where the thing woke (checkpoint '%s')" % Game.checkpoint)
			return
		_end(0, "caught: black, a scream; back where the thing woke")
		return
	if _mode == "caught":
		await _ntt_caught()
		return
	if _mode == "roam":
		await _ntt_roam()
		return
	await _baggage()


## `--chapter baggage --checkpoint ntt --storytest roam`: can the thing get to every place on B1 you can? Then for real:
## from the storage room up to you on the deck over the lobby, the doors shut, your back to it.
const NTT_SPOTS := {
	"the lobby": Vector3(1.5, 0, -4.0), "by the stairs' door": Vector3(4.6, 0, -1.2), "the control room": Vector3(-6.4, 0, -8.6),
	"the control room's vent": Vector3(-7.45, 0, -1.6), "the MCC room": Vector3(15.6, 0, -5.7), "LINE 2's scan station": Vector3(13.6, 0, -14.6),
	"LINE 3's scan station": Vector3(-6.9, 0, -14.6), "the strip's west end": Vector3(-12.4, 0, -12.0), "the storage room": Vector3(-24.9, 0, -8.0),
	"the storage room's desk": Vector3(-22.0, 0, -3.2), "the problem bags": Vector3(-5.0, 0, -28.5), "the handlers' corner": Vector3(12.6, 0, -26.0),
	"the deck": Vector3(5.55, 3.2, -9.0), "the gantry over the aisle": Vector3(2.5, 3.2, -20.0), "the upper walk": Vector3(3.0, 4.6, -28.0),
	"the east crossover": Vector3(15.75, 1.9, -18.0), "the west crossover": Vector3(-10.75, 1.9, -18.0)}


func _ntt_roam() -> void:
	var part := _d.part as BaggageStory
	var ntt := part.ntt
	ntt.blocked_by = func() -> bool: return true
	ntt.caught.disconnect(part._caught)
	var t0 := Time.get_ticks_msec()
	while not part.nav.ready and Time.get_ticks_msec() - t0 < 30000:
		await _tree.process_frame
	await _wait(1.0)
	var from := ntt.global_position
	var bad: Array[String] = []
	for nm: String in NTT_SPOTS:
		var to := part.hall.to_global(NTT_SPOTS[nm])
		var p := part.nav.path(from, to)
		var miss := 1e9 if p.is_empty() else p[p.size() - 1].distance_to(to)
		_log("%s: ends %.2f m off" % [nm, miss])
		if miss > 1.1:
			bad.append(nm)
	if not bad.is_empty():
		_end(1, "no way on foot to: %s" % ", ".join(bad))
		return
	ArchiveRoom.set_open(part.store.hall_door, false)
	_p.teleport(Transform3D(Basis(), part.hall.to_global(Vector3(5.55, 3.25, -6.0))))
	_p.set_look(0.0, 0.5)
	await _wait(1.0)
	ntt.armed = false
	ntt.active = true
	ntt.blocked_by = Callable()
	var got := [false]
	ntt.caught.connect(func() -> void: got[0] = true)
	t0 = Time.get_ticks_msec()
	var said := 0
	while not got[0] and Time.get_ticks_msec() - t0 < 60000:
		if Time.get_ticks_msec() - t0 > said * 4000:
			said += 1
			_log("it is at %s" % str(part.hall.to_local(ntt.global_position).snapped(Vector3.ONE * 0.1)))
		await _tree.process_frame
	if not got[0]:
		_end(1, "it never got to you on the deck (at %s)" % str(part.hall.to_local(ntt.global_position).snapped(Vector3.ONE * 0.1)))
		return
	_end(0, "it can walk to every place on B1; up onto the deck after you in %.0f s" % ((Time.get_ticks_msec() - t0) / 1000.0))


## B1 from the stairs (BaggageStory, the user's five steps of 2026-12-12): in by the stairs' door, which then stays
## locked; the radio; the storage room locked; LINE 2's dead station; the control room by its door (the work order, the
## scanner, the LINE POWER panel); start; the order's five bags scanned one at a time (the readouts, the thoughts); the
## bag nobody checked in (alarm, jam, its tag, a photo), stopped (gone once unseen); the 1987 record from the printer
## (the camera on the storage door shows someone); the line starts by itself and trips; what is caught pulled out (41
## tags); the station refuses; the MCC cabinet (its note, a wrong code, 0217, the breaker); restart; the storage room
## opens by itself; the mop; the stains (the log and the old camera's photos on the way); the last one wakes the thing
## (still while seen, moving while not); out of the room the door slams on it; the report; the vent's grille falls; in
## crouched (it will not let you stand), down the duct to the shaft. Long walks are carried (the lift test walks the
## hall); every [E] goes through the player's own ray.
func _baggage() -> void:
	var part := _d.part as BaggageStory
	var t: Terminal = world.terminal
	var bh := t.baggage_hall
	var lift := t.lift
	var hud: Hud = world.ui.hud
	var line: BhsLine = bh.lines[BaggageStory.LINE_I]
	var store := part.store
	# (B1's steps are recorded, not shown: StoryDirector.tasks)
	var has_task := func(s: String) -> bool:
		return _d.tasks.has(s)
	var ticked := func(s: String) -> bool:
		return bool(_d.tasks.get(s, false))
	var thoughts: Array[String] = []
	Events.subtitle.connect(func(kind: String, text: String, _dur: float) -> void:
		if kind == "self":
			thoughts.append(text))
	var close_doc := func() -> void:
		var t0 := Time.get_ticks_msec()
		while world.ui.modal == "" and Time.get_ticks_msec() - t0 < 3000:
			await _tree.process_frame
		await _wait(0.5)
		world.ui.close_all()
		await _wait(0.4)
	var wait_modal := func(ms: int) -> void:
		var t0 := Time.get_ticks_msec()
		while world.ui.modal == "" and Time.get_ticks_msec() - t0 < ms:
			await _tree.process_frame
	var bl := func(x: float, y: float, z: float) -> Vector3: return bh.to_global(Vector3(x, y, z))
	var face := func(p: Vector3) -> void:
		_p.look_at_point(p, 0.05)
		await _wait(0.25)
	var stand := func(local: Vector3, yaw: float) -> void:
		_p.teleport(Transform3D(Basis(Vector3.UP, yaw), bh.to_global(Vector3(local.x, 0.05, local.z))))
		await _wait(0.5)
	var click := func(button: MouseButton):
		var e := InputEventMouseButton.new()
		e.button_index = button
		e.pressed = true
		Input.parse_input_event(e)
		var u := InputEventMouseButton.new()
		u.button_index = button
		u.pressed = false
		Input.parse_input_event(u)
	# ---- arrival: in by the stairs' door in the hall's south wall, the radio, no orders from it
	var t0 := Time.get_ticks_msec()
	while not has_task.call(BaggageStory.TASK_ORDER) and Time.get_ticks_msec() - t0 < 60000:
		await _tree.process_frame
	if not has_task.call(BaggageStory.TASK_ORDER):
		_end(1, "at B1 the radio never ended in the thought of the control room's terminal (%s)" % [_d.tasks])
		return
	if lift.powered or not BaggageHall.in_hall(_p.global_position):
		_end(1, "at B1 you should be in the hall by the stairs' door, the lift dead (powered %s, at %s)" % [lift.powered, _p.global_position.snapped(Vector3.ONE * 0.1)])
		return
	if not hud.task_lines().is_empty() or hud._task_box.visible:
		_end(1, "at B1 the to-do list should not be on screen (%s)" % [hud.task_lines()])
		return
	if not thoughts.any(func(s): return s.begins_with("……관제실 단말기부터")):
		_end(1, "after the radio no thought of the control room's terminal (%s)" % [thoughts])
		return
	_log("at B1 by the stairs' door, the lift dead; the radio gave no orders")
	await _shot("71_b1_arrive", 0.0)
	# the stairs' door behind you: locked now
	var sd: StairCore = t.stairs
	var f1 := sd.frame(1)
	_p.teleport(Transform3D(f1.basis, f1 * Vector3(0, 0.05, 1.1)))
	await _wait(0.5)
	if not await _press((sd.sides[1].door.use as Interactable).global_position, "문 열기"):
		return
	await _wait(1.0)
	if sd.is_open or not thoughts.has("잠겨있다."):
		_end(1, "the stairs' B1 door should stay locked behind you (open %s)" % sd.is_open)
		return
	# the storage room: locked for now
	await stand.call(Vector3(BaggageHall.X0 + 1.4, 0, BagStore.DOOR_Z), PI / 2)
	if not await _press(bl.call(BaggageHall.X0 - 0.15, 1.1, BagStore.DOOR_Z), "문 열기"):
		return
	await _wait(1.0)
	if store.hall_door.open:
		_end(1, "the storage room should be locked till LINE 2 is repaired")
		return
	_log("the stairs' door and the storage room are locked")
	# ---- LINE 2's panel on the 2F line control desk: dead
	var s2: Vector3 = BaggageHall.STATIONS[1][0]
	var spot: Vector3 = bh.scan_points[BaggageStory.LINE_I].pos       # (LINE 2's scan station: the operator's spot)
	var front := s2 + Basis(Vector3.UP, BaggageHall.STATIONS[1][1]) * Vector3(0, 0, 1.0) + Vector3(0, 0.05, 0)
	_p.teleport(Transform3D(Basis(), bh.to_global(front)))
	await _wait(0.5)
	if not await _press(line.use.global_position, "2번 라인 가동"):
		return
	await _wait(0.8)
	if line.starting or line.running or not thoughts.any(func(s): return s.begins_with("전원이 안 들어와")):
		_end(1, "the dead station should only beep and make you think of the control room (thoughts %s)" % [thoughts])
		return
	# ---- the control room: in by its door; the work order; the scanner; the LINE POWER panel
	var cdoor: Dictionary = bh.zones.control_door
	_p.teleport(Transform3D(Basis(Vector3.UP, -PI / 2), bl.call(-2.6, 0.05, -1.55)))
	await _wait(0.5)
	if not await _press((cdoor.use as Interactable).global_position, "문 열기"):
		return
	await _wait(1.1)
	await _walk([bl.call(-5.2, 0.05, -1.55), bl.call(-6.3, 0.05, -1.7)])
	var cq := bh.to_local(_p.global_position)
	if not BhsZones.CONTROL.has_point(Vector2(cq.x, cq.z)) or cq.x > -5.8:
		_end(1, "the control room's door should open and let you in (at %s)" % [str(cq.snapped(Vector3.ONE * 0.1))])
		return
	_log("into the control room by its door")
	await stand.call(Vector3(-6.4, 0, -8.8), 0.0)
	if not await _press(part.pc_use.global_position, "작업 지시 확인"):
		return
	await wait_modal.call(3000)
	await _shot("72_order", 0.6)
	await close_doc.call()
	if not Game.flag("b1_order") or not ticked.call(BaggageStory.TASK_ORDER) or not has_task.call(BaggageStory.TASK_SCAN):
		_end(1, "the work order did not count (%s)" % [_d.tasks])
		return
	if not await _press(part.scanner_use.global_position, "스캐너 챙기기"):
		return
	await _wait(0.5)
	if not Game.has_item("scanner"):
		_end(1, "the scanner was not taken")
		return
	await stand.call(Vector3(-6.3, 0, -1.3), PI)
	var sw: Interactable = bh.zones.line_switches[BaggageStory.LINE_I]
	if not await _press(sw.global_position, "2번 라인 전원 켜기"):
		return
	await _wait(0.4)
	if not line.powered or not ticked.call(BaggageStory.TASK_POWER):
		_end(1, "the panel did not power LINE 2 / tick its line (%s)" % [_d.tasks])
		return
	await _shot("72b_line_power", 0.0)
	# ---- start it
	_p.teleport(Transform3D(Basis(), bh.to_global(front)))
	await _wait(0.5)
	if not await _press(line.use.global_position, "2번 라인 가동"):
		return
	t0 = Time.get_ticks_msec()
	while not line.running and Time.get_ticks_msec() - t0 < 6000:
		await _tree.process_frame
	if not line.running or not ticked.call(BaggageStory.TASK_START):
		_end(1, "LINE 2 did not start / tick (%s)" % [_d.tasks])
		return
	# ---- the order's bags: out of the screening machine one at a time, each scanned where it stops
	for i in BaggageStory.SCANS.size():
		t0 = Time.get_ticks_msec()
		while (part.scan_bag == null or not part.scan_use.enabled) and Time.get_ticks_msec() - t0 < 20000:
			await _tree.process_frame
		if part.scan_bag == null or not part.scan_use.enabled:
			_end(1, "the order's bag %d never stopped past the screening machine" % (i + 1))
			return
		if line.jammed:
			_end(1, "an order's bag should wait quietly, not jam the line")
			return
		var bp := part.scan_bag.global_position
		await stand.call(spot, 0.0)
		await face.call(bp + Vector3(0, 0.2, 0))
		if i == 2:
			await _shot("73_scan_bag", 0.0)
		if not await _press(bp + Vector3(0, 0.25, 0), "바코드 스캔"):
			return
		await _wait(0.6)
		if not _has_toast(String(BaggageStory.SCANS[i][0])):
			_end(1, "scanning bag %d did not show its readout ('%s')" % [i + 1, BaggageStory.SCANS[i][0]])
			return
		if i == 2:
			await _shot("73b_scan_1987", 0.6)
		await _wait(1.0)
	await _wait(1.5)
	for s: String in ["……1987년?", "……방금 그 가방이다.", "……가방 무게가 아니다."]:
		if not thoughts.has(s):
			_end(1, "the scans should have made you think '%s' (%s)" % [s, thoughts])
			return
	_log("five bags scanned: a ticket from 1987, the same bag twice, one too heavy")
	# ---- the bag nobody checked in: out of the screening machine, held, the alarm; the scanner cannot read it
	t0 = Time.get_ticks_msec()
	while not part._alarm and Time.get_ticks_msec() - t0 < 20000:
		await _tree.process_frame
	if not part._alarm or not line.jammed or part.odd_bag == null:
		_end(1, "no unregistered bag held on LINE 2 with the alarm (alarm %s, jam %s)" % [part._alarm, line.jammed])
		return
	var bag := part.odd_bag.global_position
	await stand.call(spot, 0.0)
	await face.call(bag + Vector3(0, 0.2, 0))
	await _shot("74_odd_bag", 0.0)
	if not await _press(bag + Vector3(0, 0.25, 0), "바코드 스캔"):
		return
	await wait_modal.call(4000)
	await _shot("74b_tag", 0.6)
	await close_doc.call()
	if not Game.has_item("odd_tag") or not ticked.call(BaggageStory.TASK_TAG) or not _has_toast("판독 불가"):
		_end(1, "the unregistered bag: no 판독 불가 / no tag kept (%s)" % [_d.tasks])
		return
	# a photo of it (not needed to go on, but it counts)
	await face.call(bag + Vector3(0, 0.15, 0))
	click.call(MOUSE_BUTTON_RIGHT)
	await _wait(0.5)
	click.call(MOUSE_BUTTON_LEFT)
	await _wait(0.7)
	click.call(MOUSE_BUTTON_RIGHT)
	await _wait(0.4)
	if not Game.flag("b1_photo"):
		_end(1, "the photo of the bag did not count (camera %s)" % _p.camera_owned)
		return
	# stop the line by the scan station's emergency stop: it moves inside; gone once you look away
	if not await _press((bh.scan_points[BaggageStory.LINE_I].stop as Interactable).global_position, "비상 정지"):
		return
	await _wait(1.0)
	if line.running or not ticked.call(BaggageStory.TASK_STOP):
		_end(1, "LINE 2 did not stop / tick")
		return
	await face.call(bag)
	await _wait(4.5)
	_p.look_at_point(bh.to_global(Vector3(26.0, 6.0, -10.0)), 0.1)
	t0 = Time.get_ticks_msec()
	while part.odd_bag != null and Time.get_ticks_msec() - t0 < 12000:
		await _tree.process_frame
	if part.odd_bag != null:
		_end(1, "the bag was not gone once you looked away")
		return
	await stand.call(spot, 0.0)
	await face.call(bag + Vector3(0, 0.2, 0))
	await _wait(1.0)
	_log("stopped; something moved inside it, and with your back turned it is gone; thoughts %s" % [thoughts.slice(-2)])
	await _shot("75_gone", 0.0)
	# ---- the lookup: the PC, the printer; the camera on the storage door shows someone
	t0 = Time.get_ticks_msec()
	while not has_task.call(BaggageStory.TASK_LOG) and Time.get_ticks_msec() - t0 < 12000:
		await _tree.process_frame
	if not has_task.call(BaggageStory.TASK_LOG):
		_end(1, "after the bag was gone no line for the PC lookup came (%s)" % [_d.tasks])
		return
	_p.teleport(Transform3D(Basis(), bl.call(-7.2, 0.05, -8.9)))
	await _wait(0.5)
	if not await _press(part.pc_use.global_position, "태그 번호 조회"):
		return
	await _wait(1.6)
	if not part._figure_on or not part.lens.visible:
		_end(1, "while it prints, the camera on the storage door should show someone")
		return
	await face.call(part.cctv_screen.global_position)
	await _wait(0.8)
	await _shot("76_cctv", 0.3)
	if _shots != "":
		var feed := part.cctv_vp.get_texture().get_image()
		if feed:
			feed.save_png("%s/76b_feed.png" % _shots)
	# (the printer stands beside the PC: a step along the desk)
	_p.teleport(Transform3D(Basis(), bl.call(-6.4, 0.05, -8.8)))
	t0 = Time.get_ticks_msec()
	while not part.sheet_use.enabled and Time.get_ticks_msec() - t0 < 8000:
		await _tree.process_frame
	if not await _press(part.sheet_use.global_position, "출력된 기록 챙기기"):
		return
	await wait_modal.call(3000)
	await _shot("76c_record", 0.9)
	await close_doc.call()
	if not Game.has_item("move_log") or not ticked.call(BaggageStory.TASK_LOG) or part._figure_on:
		_end(1, "the printout did not give the record / tick / end the figure (%s)" % [_d.tasks])
		return
	_log("the PC's record: flight SH 000, missing since 1987; the one on the camera is gone")
	# ---- the line starts by itself, grinds and trips; something is caught in it
	t0 = Time.get_ticks_msec()
	while not (line.fault and part.jam.visible) and Time.get_ticks_msec() - t0 < 20000:
		await _tree.process_frame
	if not line.fault or not part.jam.visible or Game.checkpoint != "repair":
		_end(1, "LINE 2 should start by itself and trip with something caught (fault %s, checkpoint '%s')" % [line.fault, Game.checkpoint])
		return
	await _wait(1.6)
	if not thoughts.has("……2번 라인이 저절로 움직였다."):
		_end(1, "the line starting by itself made no thought (%s)" % [thoughts.slice(-3)])
		return
	var jp := part.jam.global_position
	await stand.call(bh.to_local(jp) + Vector3(-1.4, 0, 0.3), 0.0)
	await face.call(jp + Vector3(0, 0.15, 0))
	await _shot("77_jam", 0.0)
	if not await _press(jp + Vector3(0, 0.2, 0.15), "걸린 것 빼내기"):
		return
	await wait_modal.call(9000)
	await _shot("77b_tags", 0.6)
	await close_doc.call()
	if not Game.has_item("tag_bundle") or not ticked.call(BaggageStory.TASK_JAM) or part.jam.visible or _p.cutscene:
		_end(1, "pulling it out did not give the bundle / tick / hand the controls back (%s)" % [_d.tasks])
		return
	_log("pulled out of the screening machine: 41 SH 000 tags wired together")
	# the station refuses: the breaker
	_p.teleport(Transform3D(Basis(), bh.to_global(front)))
	await _wait(0.5)
	if not await _press(line.use.global_position, "2번 라인 가동"):
		return
	await _wait(1.0)
	if line.starting or line.running or not thoughts.any(func(s): return s.begins_with("……차단기가 내려간")):
		_end(1, "tripped, the station should refuse and point at the breaker (%s)" % [thoughts.slice(-2)])
		return
	# ---- the MCC: LINE 2's cabinet (its note, a wrong code, the code, the breaker)
	await stand.call(Vector3(BaggageStory.MCC_FACE - 1.0, 0, BaggageStory.MCC_Z), -PI / 2)
	await face.call(bl.call(BaggageStory.MCC_FACE, 1.3, BaggageStory.MCC_Z))
	await _shot("78_mcc", 0.0)
	if not await _press((part.mcc.note as Interactable).global_position, "메모 읽기"):
		return
	await close_doc.call()
	if not await _press((part.mcc.keypad as Interactable).global_position, "점검 코드 입력"):
		return
	await _wait(0.4)
	for k: String in ["1", "1", "1", "1", "OK"]:
		world.ui.keypad._press(k)
	await _wait(0.6)
	if part.mcc.open:
		_end(1, "the breaker cabinet opened on a wrong code")
		return
	world.ui.close_modal()
	await _wait(0.4)
	if not await _press((part.mcc.keypad as Interactable).global_position, "점검 코드 입력"):
		return
	await _wait(0.3)
	for k: String in ["0", "2", "1", "7", "OK"]:
		world.ui.keypad._press(k)
	await _wait(1.8)
	if not part.mcc.open or world.ui.modal != "":
		_end(1, "the cabinet did not open with %s (modal '%s')" % [BaggageStory.CODE, world.ui.modal])
		return
	if not await _press((part.mcc.lever_use as Interactable).global_position, "차단기 올리기"):
		return
	await _wait(0.8)
	if line.fault or not ticked.call(BaggageStory.TASK_BREAKER):
		_end(1, "the breaker did not clear the fault (%s)" % [_d.tasks])
		return
	await _shot("78b_breaker", 0.3)
	# restart; the storage room opens by itself
	_p.teleport(Transform3D(Basis(), bh.to_global(front)))
	await _wait(0.5)
	if not await _press(line.use.global_position, "2번 라인 가동"):
		return
	t0 = Time.get_ticks_msec()
	while not store.hall_door.open and Time.get_ticks_msec() - t0 < 9000:
		await _tree.process_frame
	if not line.running or Game.checkpoint != "clean" or not store.hall_door.open:
		_end(1, "after the restart the storage room should open by itself (running %s, checkpoint '%s', door %s)" % [line.running, Game.checkpoint, store.hall_door.open])
		return
	_log("LINE 2 repaired and running; the storage room's door opened by itself")
	# ---- out of the control room by its north door onto the strip (walked), the mop by it; the storage room's stains
	var ndoor: Dictionary = bh.zones.control_door_n
	await stand.call(Vector3(BhsZones.NORTH_DOOR_X + 0.3, 0, BaggageHall.SOUTH + 1.6), PI)
	if not await _press((ndoor.use as Interactable).global_position, "문 열기"):
		return
	await _wait(1.1)
	await _walk([bl.call(BhsZones.NORTH_DOOR_X, 0.05, BaggageHall.SOUTH + 0.9), bl.call(BhsZones.NORTH_DOOR_X, 0.05, BaggageHall.SOUTH - 1.0)])
	var nq := bh.to_local(_p.global_position)
	if nq.z > BaggageHall.SOUTH - 0.5:
		_end(1, "the control room's north door should let you out onto the strip (at %s)" % str(nq.snapped(Vector3.ONE * 0.1)))
		return
	_log("out of the control room by its north door onto the strip")
	await stand.call(BaggageStory.MOP_AT + Vector3(0.0, 0, -1.0), PI)
	if not await _press(part.mop_use.global_position, "대걸레 챙기기"):
		return
	await _wait(0.4)
	if not Game.has_item("mop"):
		_end(1, "the mop was not taken")
		return
	_p.teleport(Transform3D(Basis(Vector3.UP, PI / 2), bl.call(BaggageHall.X0 + 1.4, 0.05, BagStore.DOOR_Z)))
	await _wait(0.4)
	await _walk([bl.call(BaggageHall.X0 - 1.6, 0.05, BagStore.DOOR_Z)], 2.0)
	await _shot("79_storage", 0.3)
	for i in BaggageStory.STAINS.size() - 1:
		var sp: Vector3 = BaggageStory.STAINS[i]
		await stand.call(sp + Vector3(0.9, 0, 0.0), PI / 2)
		if i == 0:
			await face.call(bl.call(sp.x, 0.0, sp.z))
			await _shot("79b_stain", 0.0)
		if not await _press(bl.call(sp.x, 0.05, sp.z), "바닥 닦기"):
			return
		await _wait(2.6)
		if not Game.flag("b1_stain_%d" % i):
			_end(1, "stain %d was not cleaned" % i)
			return
		await _wait(0.7)
		if (part.stains[i].root as Node3D).visible:        # (wiped away on screen too: it once only counted)
			_end(1, "stain %d still shows after the mop" % i)
			return
	# the log and the old camera on the desk (on the way)
	await stand.call(BagStore.DESK_AT + Vector3(0.15, 0, -1.35), PI)
	if not await _press(store.log_use.global_position, "근무 일지 읽기"):
		return
	await _shot("80_log", 0.6)
	await close_doc.call()
	if not await _press(store.camera_use.global_position, "카메라 챙기기"):
		return
	t0 = Time.get_ticks_msec()
	while world.ui.modal != "photos" and Time.get_ticks_msec() - t0 < 6000:
		await _tree.process_frame
	if world.ui.modal != "photos" or part.photos.size() != BagStore.PHOTOS.size():
		_end(1, "the old camera did not show its photos (modal '%s', %d)" % [world.ui.modal, part.photos.size()])
		return
	for k in BagStore.PHOTOS.size():
		await _shot("80_photo_%d" % (k + 1), 0.4)
		world.ui._photo_turn(1)
	await _wait(0.8)
	if world.ui.modal != "" or not part.ntt.active or part.ntt.keep < 1.0 or part.ntt.distance() < part.ntt.keep - 0.3:
		_end(1, "the photos should close; in here with the mop the thing should be up, and keep off you (modal '%s', up %s, %.1f m off)" % [
			world.ui.modal, part.ntt.active, part.ntt.distance()])
		return
	_log("the heap got up behind you; with a stain left it stands %.1f m off" % part.ntt.distance())
	# ---- the last stain: the thing gets up
	var last: Vector3 = BaggageStory.STAINS[BaggageStory.STAINS.size() - 1]
	await stand.call(last + Vector3(-0.9, 0, 0.0), -PI / 2)
	if not await _press(bl.call(last.x, 0.05, last.z), "바닥 닦기"):
		return
	await _wait(2.4)
	var ntt := part.ntt
	_p.look_at_point(bl.call(-25.9, 1.0, -0.5), 0.1)
	t0 = Time.get_ticks_msec()
	while ntt.keep > 0.0 and Time.get_ticks_msec() - t0 < 6000:
		await _tree.process_frame
	if Game.checkpoint != "ntt" or not ntt.active or not ticked.call(BaggageStory.TASK_CLEAN):
		_end(1, "the last stain did not wake the thing (checkpoint '%s')" % Game.checkpoint)
		return
	# out of the room, the storage room's door shut behind you: it follows, through the door, while you do not look
	ntt.blocked_by = func() -> bool: return true              # (till the bot stands where it wants)
	await _wait(0.3)
	_p.teleport(Transform3D(Basis(Vector3.UP, -PI / 2), bl.call(BaggageHall.X0 + 1.9, 0.05, BagStore.DOOR_Z)))
	await _wait(0.6)
	if not ticked.call(BaggageStory.TASK_ESCAPE):
		_end(1, "out of the storage room with it up should count (%s)" % [_d.tasks])
		return
	_p.look_at_point(bl.call(BaggageHall.X0, 1.2, BagStore.DOOR_Z), 0.1)
	await _wait(0.4)
	if store.hall_door.open and not await _press((store.hall_door.use as Interactable).global_position, "문 닫기"):
		return
	await _wait(1.2)
	if store.hall_door.open:
		_end(1, "the storage room's door did not shut")
		return
	_p.teleport(Transform3D(Basis(), bl.call(BaggageStory.MOP_AT.x - 1.6, 0.05, -14.0)))
	_p.set_look(-PI / 2, 0.0)                                 # (your back to the storage room)
	ntt.blocked_by = part._in_the_vent
	t0 = Time.get_ticks_msec()
	while BagStore.in_room(bh.to_local(ntt.global_position)) and Time.get_ticks_msec() - t0 < 25000 and not _d.dead:
		await _tree.process_frame
	if _d.dead or not store.hall_door.open or BagStore.in_room(bh.to_local(ntt.global_position)):
		_end(1, "it should open the storage room's door and come out after you (door %s, it at %s)" % [store.hall_door.open, str(bh.to_local(ntt.global_position).snapped(Vector3.ONE * 0.1))])
		return
	while bh.to_local(ntt.global_position).x < BaggageHall.X0 + 1.0 and Time.get_ticks_msec() - t0 < 30000:
		await _tree.process_frame
	await face.call(ntt.global_position + Vector3(0, 1.3, 0))
	await _wait(0.4)
	var at0 := ntt.global_position
	await _shot("81_it", 0.0)
	await _wait(1.5)
	if ntt.global_position.distance_to(at0) > 0.05 or not ntt.seen:
		_end(1, "it moved while you looked at it (%.2f m, seen %s)" % [ntt.global_position.distance_to(at0), ntt.seen])
		return
	_p.set_look(-PI / 2, 0.0)
	await _wait(1.0)
	var moved := ntt.global_position.distance_to(at0)
	await face.call(ntt.global_position + Vector3(0, 1.3, 0))
	if moved < 0.5:
		_end(1, "it did not move while you looked away (%.2f m)" % moved)
		return
	_log("the thing: out through the storage room's door after you; still while seen, %.1f m nearer after 1 s of looking away" % moved)
	await _shot("82_nearer", 0.0)
	# (the bot keeps an eye on it from here: held, so the rest is a check of the part, not of the bot's nerve)
	ntt.blocked_by = func() -> bool: return true
	# ---- the report; the vent
	t0 = Time.get_ticks_msec()
	while not has_task.call(BaggageStory.TASK_REPORT) and Time.get_ticks_msec() - t0 < 12000:
		await _tree.process_frame
	await stand.call(Vector3(-6.4, 0, -8.8), 0.0)
	if not await _press(part.pc_use.global_position, "작업 완료 보고"):
		return
	await wait_modal.call(3000)
	await _shot("83_report", 0.6)
	await close_doc.call()
	t0 = Time.get_ticks_msec()
	while not bh.vent.open and Time.get_ticks_msec() - t0 < 6000:
		await _tree.process_frame
	if not bh.vent.open or Game.checkpoint != "vent" or not ticked.call(BaggageStory.TASK_REPORT):
		_end(1, "after the report the vent should open (open %s, checkpoint '%s')" % [bh.vent.open, Game.checkpoint])
		return
	await stand.call(Vector3(BaggageHall.VENT_X, 0, -1.6), PI)
	await face.call(bl.call(BaggageHall.VENT_X, 0.5, 0.2))
	await _shot("84_vent", 0.6)
	t0 = Time.get_ticks_msec()
	while not _has_toast("[CTRL]") and Time.get_ticks_msec() - t0 < 6000:
		await _tree.process_frame
	if not _has_toast("[CTRL]"):
		_end(1, "no hint that you go through the vent crouched")
		return
	# in crouched; standing up in the duct does not work
	Input.action_press("crouch")
	await _wait(0.6)
	await _walk([bl.call(BaggageHall.VENT_X, 0.05, -0.5), bl.call(BaggageHall.VENT_X, 0.05, 1.6), bl.call(BaggageHall.VENT_X, 0.05, 4.0)], 1.0)
	var vq := bh.to_local(_p.global_position)
	if vq.z < 3.0:
		Input.action_release("crouch")
		_end(1, "crouched, you should get into the duct (at %s)" % str(vq.snapped(Vector3.ONE * 0.1)))
		return
	Input.action_release("crouch")
	await _wait(0.8)
	if not _p.crouching:
		_end(1, "in the duct there is no room to stand: you should stay down")
		return
	await _shot("85_duct", 0.3)
	Input.action_press("crouch")
	var shaft: Vector3 = bh.vent.shaft
	await _walk([bl.call(shaft.x, 0.05, shaft.z)], 1.0)
	Input.action_release("crouch")
	t0 = Time.get_ticks_msec()
	while not part._ended and Time.get_ticks_msec() - t0 < 4000:
		await _tree.process_frame
	await _wait(1.4)
	if not part._ended or not ticked.call(BaggageStory.TASK_VENT) or not thoughts.has("……위로 이어진다."):
		_end(1, "at the shaft's foot the part should end (ended %s)" % part._ended)
		return
	_p.look_at_point(bl.call(shaft.x, BaggageHall.SHAFT_H, shaft.z + 0.3), 0.3)
	await _shot("86_shaft", 0.8)
	if _mode == "loop":
		_log("up the vent to the shaft; back to the main menu")
		Game.go_menu()
		return
	_end(0, "baggage: B1, the work order, five scans, the bag nobody checked in, the 1987 record, the jam, the breaker, the stains, the thing, the report, the vent")


func _ntt_caught() -> void:
	var part := _d.part as BaggageStory
	await _wait(2.0)
	if not part.ntt.active:
		_end(1, "at the checkpoint, seen, the thing should be hunting")
		return
	_p.look_at_point(part.hall.to_global(BagStore.DESK_AT + Vector3(-0.8, 1.0, 0.5)), 0.1)
	var t0 := Time.get_ticks_msec()
	var heart_db := -100.0          # the heartbeat the user gave for it being near you: loudest just before it catches you
	while not _d.dead and Time.get_ticks_msec() - t0 < 20000:
		if part.ntt._heart and part.ntt._heart.playing:
			heart_db = maxf(heart_db, part.ntt._heart.volume_db)
		await _tree.process_frame
	if heart_db < -6.0:
		_end(1, "no heartbeat as it came at you (loudest %.1f dB)" % heart_db)
		return
	_log("heartbeat as it came: up to %.1f dB" % heart_db)
	if not _d.dead:
		_end(1, "it never came while you looked away (at %.1f m)" % part.ntt.global_position.distance_to(_p.global_position))
		return
	_log("caught %.1f s after looking away" % ((Time.get_ticks_msec() - t0) / 1000.0))
	Engine.set_meta("ntt_caught", true)
