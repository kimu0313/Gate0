extends Node
## Debug: `godot --headless --path . res://scenes/game.tscn -- --skip-boot --lift-test` walks the 4th floor's way
## off through the player's own physics, no story: the lift (4F and B1: call it, step in, a floor with no landing
## only lights, ride down to the baggage hall, walk its rooms and every line's station, ride up, step out); the stairs (the 4F gate keeps you on the landing; unlocked, down both
## flights of every floor — the 3F door locked, out onto the arrivals floors by the 2F and 1F doors and back — to B1, through its door straight into the baggage hall, and back up); the power room (its door, the lift panel's handle gives the lift its
## power back); the records room.
## Every [E] is aimed at like a player would (the ray must reach it). Exit 0 when all of it works; otherwise it prints
## where it got stuck.

const SPEED := 3.0
const STAIR_FOOT := -1.0      # just off the lobby's stair foot (BaggageHall.STAIR_Z.x + 0.6; it rises north)
const MCC_DOOR := Vector3(9.0, 0.0, BaggageHall.MCC_DOOR_Z)   # the MCC room's door (in BaggageHall.MCC_ROOM's west wall)
const NORTH_LANE := -30.4     # across the far end, under the four lines' high run (north of FALL_E / FALL_W)
const EAST_X := 12.45         # south from there between the column at x 11.6 and the steam stub (BhsGantry.S3 is west of it)
const WEST_X := -1.2          # south on the west side, between the column at x -2.25 and LINE 4 (BhsGantry.S1 is west of it)

var world: Node3D
var _bad := 0
var _thoughts := []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.5).timeout
	var t: Terminal = world.terminal
	var p: Player = world.player
	var hall := t.service_hall
	Events.subtitle.connect(func(kind: String, text: String, _dur: float):
		if kind == "self":
			_thoughts.append(text))
	for zn in t.zones:
		t.set_zone_light(zn, true, true)
	Engine.time_scale = SPEED
	var lift := t.lift
	var q := Vector3.ZERO
	# (the game scene still sets up the story underneath: its dead lift and its ride hook go)
	lift.ride_hook = Callable()
	lift.set_powered(true)
	# ---- the lift: two landings, 4F and B1 (the baggage hall); call it, step in, a floor with no landing only
	# lights, ride down, walk the hall (the aisle, up the stair onto the near deck), ride back up, step out
	var far := ServiceHall.FAR
	var bh := t.baggage_hall
	p.teleport(Transform3D(Basis(Vector3.UP, PI), hall.to_global(far + Vector3(0, 0.05, -4.0))))
	await _settle()
	await _walk(p, [hall.to_global(far + Vector3(-0.5, 0, -1.0))])
	await _use(p, lift.cars[0].call, "lift call (4F)")
	await _until(func(): return lift.doors_open and not lift.busy, 8.0, "lift doors open at 4F")
	var c0: Node3D = lift.cars[0].root
	await _walk(p, [hall.to_global(far + Vector3(0, 0, -0.5)), c0.global_transform * Vector3(0.2, 0, -0.9)])
	_check(lift.is_inside(0), "in the car at 4F")
	_check(p.zone_override == "lift", "the car is its own zone (%s)" % p.zone_override)
	_check(lift.cars.size() == 4 and lift.floors == [4, -1, 2, 1], "four landings, 4F, B1 and the arrivals floors 2F, 1F (%s)" % str(lift.floors))
	_check((lift.cars[0].buttons as Dictionary).size() == 5, "five floor buttons in the car")
	await _use(p, lift.cars[0].buttons[3], "lift panel (3F)")
	await _wait(1.0)
	_check(lift.at == 0 and lift.doors_open and not lift.busy, "3F has no landing: the car stays at 4F, open")
	await _use(p, lift.cars[0].go, "lift panel (B1)")
	await _until(func(): return lift.at == 1 and lift.doors_open and not lift.busy, 30.0, "the car comes down to B1, open")
	_check(lift.is_inside(1), "carried down in the car")
	var c1: Node3D = lift.cars[1].root
	await _walk(p, [c1.global_transform * Vector3(0, 0, 0.6), bh.to_global(Vector3(0, 0, -3.0))])
	_check(BaggageHall.contains(p.global_position) and absf(bh.to_local(p.global_position).y) < 0.2, "out in the baggage hall")
	_check(t.zone_at(p.global_position) == "baggage" and p.zone_override == "", "in the baggage hall's zone (%s / %s)" % [t.zone_at(p.global_position), p.zone_override])
	var f0 := Engine.get_process_frames()
	var m0 := Time.get_ticks_msec()
	await get_tree().create_timer(2.0 * SPEED).timeout
	print("[lift] B1 frame rate %.0f fps" % ((Engine.get_process_frames() - f0) * 1000.0 / maxf(1.0, Time.get_ticks_msec() - m0)))
	# (2026-12-14, B1 re-laid round the control room) the lobby: up its stair onto the deck over it, the line control
	# desk; down again, into the MCC room by its door; out through the lobby's opening onto the strip, up the aisle to
	# the far end, under the east lines' high run to LINE 1's scan station, back and under the west lines' to LINE 4's,
	# LINE 2's and LINE 3's on the strip, along it to the storage room's door, in by the control room's north door and
	# out by its east door into the lobby again
	var wx := (BaggageHall.WALK.x + BaggageHall.WALK.y) * 0.5
	var sx := (BaggageHall.STAIR_X.x + BaggageHall.STAIR_X.y) * 0.5
	var top := BaggageHall.STAIR_Z.y
	var dy := BaggageHall.DECK_Y
	await _walk(p, [bh.to_global(Vector3(5.6, 0, STAIR_FOOT)), bh.to_global(Vector3(sx, 0, STAIR_FOOT)),
		bh.to_global(Vector3(sx, dy, top - 0.5)), bh.to_global(Vector3(sx - 0.4, dy, top - 1.2))])
	q = bh.to_local(p.global_position)
	_check(absf(q.y - dy) < 0.25 and q.z < top, "up the lobby's stair onto the deck (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# ---- the four lines (BhsLine): each one's panel on the line control desk starts it (warning, then the belt and
	# its bags move) and stops it again. Each comes in high through the far wall, comes down, turns and runs into the
	# west or east wall past its scan station (nothing goes round in a loop).
	_check(bh.lines.size() == 4, "four conveyor lines (%d)" % bh.lines.size())
	for ln: BhsLine in bh.lines:
		var ps: PackedVector3Array = ln.main.p
		var e := ps[ps.size() - 1]
		_check(ps[0].z <= BaggageHall.Z0 and (e.x <= BaggageHall.X0 or e.x >= BaggageHall.X1) and float(ln.main.len) > 20.0,
			"LINE %d runs %.0f m from the far wall round into a side wall" % [ln.number, float(ln.main.len)])
	_check(bh.scan_points.size() == 4, "a scan station on every side run (%d)" % bh.scan_points.size())
	for n in [2, 0, 3, 1]:
		await _walk(p, [bh.to_global(_front(n))])
		await _run_line(p, bh.lines[n], "LINE %d" % (n + 1))
	# a scan station's emergency stop stops its line
	await _walk(p, [bh.to_global(_front(1))])
	await _use(p, bh.lines[1].use, "LINE 2's panel (for the emergency stop)")
	await _until(func(): return bh.lines[1].running, 8.0, "LINE 2 running")
	var es: Interactable = bh.scan_points[1].stop
	_check(es.enabled, "LINE 2's scan station's emergency stop is live while it runs")
	es.interact()
	await _until(func(): return not bh.lines[1].running and not bh.lines[1].starting, 6.0, "the emergency stop stops LINE 2")
	# (2026-12-14) the walks in the air (BhsGantry): from the deck north along W1, east on the bridge N1, up SU onto the
	# upper walk U1, along U2 by the far wall and down S3 to the floor; back up, over to N1's west end and down S1 to
	# the problem bags; back up, east along N1 and south along E1 onto the deck again
	# (2026-12-15) the two high transfer conveyors never stop: their belts and bags have been moving all along, and go on
	await _transfers(bh)
	await _gantry(p, bh)
	# down the stair; the MCC room by its door off the lobby
	await _walk(p, [bh.to_global(Vector3(sx - 0.4, dy, top - 1.2)), bh.to_global(Vector3(sx, dy, top - 0.5)),
		bh.to_global(Vector3(sx, 0, STAIR_FOOT)), bh.to_global(Vector3(5.6, 0, STAIR_FOOT)), bh.to_global(Vector3(6.0, 0, MCC_DOOR.z)),
		bh.to_global(MCC_DOOR + Vector3(-0.9, 0, 0))])
	q = bh.to_local(p.global_position)
	_check(absf(q.y) < 0.2 and BaggageHall.LOBBY.has_point(Vector2(q.x, q.z)), "back down the stair in the lobby (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	var md: Dictionary = bh.zones.mcc_door
	await _use(p, md.use, "the MCC room's door")
	await _wait(1.0)
	await _walk(p, [bh.to_global(MCC_DOOR + Vector3(1.0, 0, 0)), bh.to_global(Vector3(16.3, 0, -5.7))])
	q = bh.to_local(p.global_position)
	_check(BaggageHall.MCC_ROOM.has_point(Vector2(q.x, q.z)) and q.x > 15.5, "into the MCC room up to its lineup (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# out through the lobby's opening onto the strip, up the aisle to the far end
	await _walk(p, [bh.to_global(MCC_DOOR + Vector3(1.0, 0, 0)), bh.to_global(MCC_DOOR + Vector3(-0.9, 0, 0)),
		bh.to_global(Vector3(wx, 0, -8.0)), bh.to_global(Vector3(wx, 0, -12.0))])
	q = bh.to_local(p.global_position)
	_check(q.z < BaggageHall.SOUTH - 1.0, "out of the lobby through its opening onto the strip (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [bh.to_global(Vector3(wx, 0, -23.0)), bh.to_global(Vector3(wx, 0, NORTH_LANE))])
	q = bh.to_local(p.global_position)
	_check(q.z < BaggageHall.Z0 + 2.0 and q.x > BaggageHall.WALK.x and q.x < BaggageHall.WALK.y, "up the aisle to the far end, between the lines (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# under the east lines' high run, down beside the screening machine to LINE 1's scan station
	var sp0: Vector3 = bh.scan_points[0].pos
	await _walk(p, [bh.to_global(Vector3(EAST_X, 0, NORTH_LANE)), bh.to_global(Vector3(EAST_X, 0, sp0.z - 0.8)),
		bh.to_global(Vector3(sp0.x, 0, sp0.z - 0.4))])
	q = bh.to_local(p.global_position)
	_check(Vector2(q.x - sp0.x, q.z - sp0.z).length() < 0.8, "under the east lines to LINE 1's scan station (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# back, and under the west lines' high run to LINE 4's
	var sp3: Vector3 = bh.scan_points[3].pos
	await _walk(p, [bh.to_global(Vector3(EAST_X, 0, sp0.z - 0.8)), bh.to_global(Vector3(EAST_X, 0, NORTH_LANE)),
		bh.to_global(Vector3(WEST_X, 0, NORTH_LANE)), bh.to_global(Vector3(WEST_X, 0, sp3.z - 0.8)),
		bh.to_global(Vector3(sp3.x, 0, sp3.z - 0.4))])
	q = bh.to_local(p.global_position)
	_check(Vector2(q.x - sp3.x, q.z - sp3.z).length() < 0.8, "under the west lines to LINE 4's scan station (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# back to the aisle; down it to the strip, LINE 2's and LINE 3's stations on it
	await _walk(p, [bh.to_global(Vector3(WEST_X, 0, sp3.z - 0.8)), bh.to_global(Vector3(WEST_X, 0, NORTH_LANE)),
		bh.to_global(Vector3(wx, 0, NORTH_LANE)), bh.to_global(Vector3(wx, 0, -14.5))])
	for n in [1, 2]:
		var sp: Vector3 = bh.scan_points[n].pos
		await _walk(p, [bh.to_global(Vector3(sp.x, 0, -14.5)), bh.to_global(Vector3(sp.x, 0, sp.z + 0.2))])
		q = bh.to_local(p.global_position)
		_check(Vector2(q.x - sp.x, q.z - sp.z).length() < 0.8, "along the strip to LINE %d's scan station (at %s)" % [n + 1, str(q.snapped(Vector3.ONE * 0.1))])
		# over the side run by the crossover beside it, and back
		var xs: Vector2 = BhsGantry.X2 if n == 1 else BhsGantry.X1
		var xc := (xs.x + xs.y) * 0.5
		var xf := BhsGantry.XO_FOOT
		var xz := BhsGantry.XO_Z
		await _walk(p, [bh.to_global(Vector3(sp.x, 0, -13.0)), bh.to_global(Vector3(xc, 0, -13.0)), bh.to_global(Vector3(xc, BhsGantry.XO, xz.y - 0.4)),
			bh.to_global(Vector3(xc, BhsGantry.XO, xz.x + 0.4)), bh.to_global(Vector3(xc, 0, xf.x - 0.7))])
		q = bh.to_local(p.global_position)
		_check(q.z < xf.x - 0.3 and absf(q.y) < 0.2, "over the crossover at x %.1f to the north side (at %s)" % [xc, str(q.snapped(Vector3.ONE * 0.1))])
		await _walk(p, [bh.to_global(Vector3(xc, BhsGantry.XO, xz.x + 0.4)), bh.to_global(Vector3(xc, BhsGantry.XO, xz.y - 0.4)),
			bh.to_global(Vector3(xc, 0, -13.0)), bh.to_global(Vector3(sp.x, 0, -13.0)), bh.to_global(Vector3(sp.x, 0, -14.5))])
		q = bh.to_local(p.global_position)
		_check(q.z > xz.y and absf(q.y) < 0.2, "back over it onto the strip (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# along the strip to the storage room's door; in by the control room's north door, out by its east door
	await _walk(p, [bh.to_global(Vector3(BaggageHall.X0 + 1.4, 0, BagStore.DOOR_Z))])
	q = bh.to_local(p.global_position)
	_check(q.x < BaggageHall.X0 + 2.0, "along the strip to the storage room's door (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	var nd: Dictionary = bh.zones.control_door_n
	var cn := BhsZones.NORTH_DOOR_X
	await _walk(p, [bh.to_global(Vector3(cn, 0, BaggageHall.SOUTH - 1.0))])
	await _use(p, nd.use, "the control room's north door")
	await _wait(1.0)
	await _walk(p, [bh.to_global(Vector3(cn, 0, BaggageHall.SOUTH + 1.0)), bh.to_global(Vector3(-7.0, 0, -8.6))])
	q = bh.to_local(p.global_position)
	_check(BhsZones.CONTROL.has_point(Vector2(q.x, q.z)), "into the control room by its north door (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	var ed: Dictionary = bh.zones.control_door
	await _walk(p, [bh.to_global(Vector3(-7.0, 0, -2.6)), bh.to_global(Vector3(-5.4, 0, -1.55))])
	await _use(p, ed.use, "the control room's east door")
	await _wait(1.0)
	await _walk(p, [bh.to_global(Vector3(-3.0, 0, -1.55)), bh.to_global(Vector3(0, 0, -3.0))])
	q = bh.to_local(p.global_position)
	_check(absf(q.y) < 0.2 and q.z > -4.0 and q.x > -1.0, "out by its east door, back in the lobby by the lift (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [bh.to_global(Vector3(-0.5, 0, -1.3))])
	await _use(p, lift.cars[1].call, "lift call (B1)")
	await _until(func(): return lift.doors_open and not lift.busy, 8.0, "lift doors open at B1")
	await _walk(p, [bh.to_global(Vector3(0, 0, -0.5)), c1.global_transform * Vector3(0.2, 0, -0.9)])
	_check(lift.is_inside(1), "in the car at B1")
	await _use(p, lift.cars[1].go, "lift panel (4F)")
	await _until(func(): return lift.at == 0 and lift.doors_open and not lift.busy, 30.0, "the car goes back up to 4F, open")
	_check(lift.is_inside(0), "carried up in the car")
	# the airport's arrivals floors (ArrivalHall): ride on down to 2F and 1F, step out on each, ride back up to 4F
	var ah := t.arrival_hall
	for f: int in [2, 1]:
		var i := lift.floors.find(f)
		await _use(p, lift.cars[lift.at].buttons[f], "lift panel (%dF)" % f)
		await _until(func(): return lift.at == i and lift.doors_open and not lift.busy, 30.0, "the car comes to %dF, open" % f)
		_check(lift.is_inside(i), "carried to %dF in the car" % f)
		var ci: Node3D = lift.cars[i].root
		await _walk(p, [ci.global_transform * Vector3(0, 0, 0.6), ci.global_transform * Vector3(0, 0, 3.0)])
		var aq := ah.to_local(p.global_position)
		_check(ArrivalHall.in_hall(p.global_position) and absf(aq.y - (ArrivalHall.F2 if f == 2 else 0.0)) < 0.2, "out on the arrivals floor at %dF (%s)" % [f, str(aq.snapped(Vector3.ONE * 0.1))])
		_check(t.zone_at(p.global_position) == "arrivals" and p.zone_override == "", "in the arrivals zone (%s / %s)" % [t.zone_at(p.global_position), p.zone_override])
		if f == 2:
			await _arrivals_escalators(p, ah)
		await _walk(p, [ci.global_transform * Vector3(-0.5, 0, 1.3)])
		await _use(p, lift.cars[i].call, "lift call (%dF)" % f)
		await _until(func(): return lift.doors_open and not lift.busy, 8.0, "lift doors open at %dF" % f)
		await _walk(p, [ci.global_transform * Vector3(0, 0, 0.5), ci.global_transform * Vector3(0.2, 0, -0.9)])
		_check(lift.is_inside(i), "back in the car at %dF" % f)
	await _use(p, lift.cars[lift.at].buttons[4], "lift panel (4F)")
	await _until(func(): return lift.at == 0 and lift.doors_open and not lift.busy, 30.0, "the car goes back up to 4F, open")
	_check(lift.is_inside(0), "carried back up to 4F")
	await _walk(p, [c0.global_transform * Vector3(0, 0, 0.6), hall.to_global(far + Vector3(0, 0, -3.0))])
	_check(hall.contains(p.global_position) and absf(hall.to_local(p.global_position).y) < 0.2, "back out in the corridor")
	_check(p.zone_override == "servicehall", "back in the corridors' zone (%s)" % p.zone_override)
	# ---- the stairs: barred at 4F only (the way down), 3F / 2F / 1F doors locked; once the gate is open, down to B1,
	# through its door straight into the baggage hall (carried through the doorway), and back up
	_check(hall.stair_gates.size() == 1, "one iron gate on the stairs, at 4F (%d)" % hall.stair_gates.size())
	var west := (StairCore.X0 + StairCore.WELL[0]) * 0.5
	var east := (StairCore.WELL[1] + StairCore.X1) * 0.5
	var land_z := (StairCore.GATE_Z + StairCore.ZS) * 0.5
	var mid_z := (StairCore.ZN + StairCore.MID_S) * 0.5
	# (the stair hall stands in its own frame, set into the corridors by StairCore.XF: st maps its points)
	var st := func(v: Vector3) -> Vector3: return hall.to_global(StairCore.hall_of(v))
	var gap_x := (StairCore.OPEN[0] + StairCore.OPEN[1]) * 0.5          # where W comes through
	var crossed := []
	t.stairs.carried.connect(func(to: int): crossed.append(to))
	p.teleport(Transform3D(Basis(Vector3.UP, PI), hall.to_global(Vector3(-23.65, 0.05, -14.0))))
	await _settle()
	await _walk(p, [hall.to_global(Vector3(-23.65, 0, -11.6)), st.call(Vector3(gap_x, 0, land_z))])
	await _use(p, hall.stair_gates[0].use, "the 4F gate")
	await _wait(2.6)
	_check(_thoughts == Terminal.PADLOCK_THOUGHT, "the padlocked gate: \"잠겨있다.\" (%s)" % str(_thoughts))
	await _try_walk(p, [st.call(Vector3(west, 0, StairCore.LAND_N - 1.5))])
	q = hall.to_local(p.global_position)
	_check(absf(q.y) < 0.25 and StairCore.local_of(q).z > StairCore.GATE_Z, "the 4F gate keeps you on the landing (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# its padlock opened (as with the right numbers): it swings open
	StairCore.unlock_gate(hall.stair_gates[0])
	await _wait(5.6)
	_check(hall.stair_gates[0].open and (hall.stair_gates[0].block as StaticBody3D).collision_layer == 0, "the 4F gate's padlock opens and so does it")
	# down: both flights of every floor (no bars below 4F), the 1F door locked on the way
	var route := []
	for k in StairCore.FLOORS:
		route.append(st.call(Vector3(west, 0, StairCore.LAND_N + 0.2)))
		route.append(st.call(Vector3(west, 0, mid_z)))
		route.append(st.call(Vector3(east, 0, mid_z)))
		route.append(st.call(Vector3(east, 0, land_z)))
		if k <= 2:
			# 3F's door is locked; 2F's and 1F's open onto the airport's arrivals floors (ArrivalHall)
			var fl := 3 - k
			route.append(st.call(Vector3(StairCore.DOOR_X, 0, StairCore.ZS - 0.6)))
			await _walk(p, route)
			route = []
			q = hall.to_local(p.global_position)
			_check(absf(q.y + (k + 1) * StairCore.FLOOR_H) < 0.25, "down the stairs to %dF (at %s)" % [fl, str(q.snapped(Vector3.ONE * 0.1))])
			if k == 0:
				var door_3f := _door_near(hall, st.call(Vector3(StairCore.DOOR_X, -StairCore.FLOOR_H, StairCore.ZS + 0.1)))
				_check(door_3f != null, "a door at 3F")
				if door_3f:
					await _use(p, door_3f, "the 3F door")
					await _wait(1.0)
					q = hall.to_local(p.global_position)
					_check(StairCore.local_of(q).z < StairCore.ZS, "the 3F door is locked (still on the landing at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
			else:
				await _arrivals_door(p, t.stairs_2f if fl == 2 else t.stairs_1f, fl)
			route.append(st.call(Vector3(east, 0, land_z)))
	route.append(st.call(Vector3(StairCore.DOOR_X, 0, StairCore.ZS - 0.5)))
	await _walk(p, route)
	q = hall.to_local(p.global_position)
	_check(absf(q.y - StairCore.BOTTOM) < 0.25, "down the stairs to B1 (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	var sd: StairCore = t.stairs
	var sf0 := sd.frame(0)
	var sf1 := sd.frame(1)
	_check(sd.sides.size() == 2 and not sd.is_open, "the B1 door, shut")
	await _use(p, sd.sides[0].door.use, "the B1 door")
	await _wait(0.8)
	_check(sd.is_open and (sd.sides[1].door.leaf as Node3D).rotation.y > 1.4, "the B1 door opens, the hall's side with it")
	# (one step through the doorway: no room between the doors, you are in the hall)
	await _try_walk(p, [sf0 * Vector3(0, 0, 1.2)], 3.0)
	_check(sd.side == 1 and BaggageHall.in_hall(p.global_position), "through the B1 door straight into the baggage hall (%s)" % str(p.global_position.snapped(Vector3.ONE * 0.1)))
	var lq := sf1.affine_inverse() * p.global_position
	_check(lq.z > 0.3 and lq.z < 1.0 and absf(lq.x) < 0.5, "carried to the same spot through the hall's door (%s)" % str(lq.snapped(Vector3.ONE * 0.01)))
	await _walk(p, [sf1 * Vector3(0, 0, 2.0)])
	_check(BaggageHall.in_hall(p.global_position), "out into the baggage hall by the stairs (%s)" % str(p.global_position.snapped(Vector3.ONE * 0.1)))
	_check(crossed == [1], "crossed down by the stairs (%s)" % str(crossed))
	# it shuts behind you by itself, both sides
	await _until(func(): return not sd.is_open and absf((sd.sides[0].door.leaf as Node3D).rotation.y) < 0.01, 6.0, "the B1 door shuts behind you")
	# up: back through the door, both flights of every floor, into the corridor
	await _walk(p, [sf1 * Vector3(0.0, 0, 0.9)])
	await _use(p, sd.sides[1].door.use, "the B1 door from the hall")
	await _wait(0.8)
	await _try_walk(p, [sf1 * Vector3(0, 0, -1.4)], 3.0)
	_check(sd.side == 0 and absf(hall.to_local(p.global_position).y - StairCore.BOTTOM) < 0.3, "back through it onto the stairs at B1 (%s)" % str(p.global_position.snapped(Vector3.ONE * 0.1)))
	route = [sf0 * Vector3(0, 0, -0.9)]
	for k in StairCore.FLOORS:
		route.append(st.call(Vector3(east, 0, land_z)))
		route.append(st.call(Vector3(east, 0, mid_z)))
		route.append(st.call(Vector3(west, 0, mid_z)))
		route.append(st.call(Vector3(west, 0, StairCore.LAND_N + 0.2)))
	route.append(st.call(Vector3(gap_x, 0, land_z)))
	await _walk(p, route)
	q = hall.to_local(p.global_position)
	_check(absf(q.y) < 0.25, "up the stairs to 4F (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [hall.to_global(Vector3(-23.65, 0, -11.2)), hall.to_global(Vector3(-23.65, 0, -13.5))])
	_check(hall.contains(p.global_position) and absf(hall.to_local(p.global_position).y) < 0.2, "back in the corridor by the stairs")
	_check(crossed == [1, 0], "crossed back up by the stairs (%s)" % str(crossed))
	# ---- the power room (PowerRoom): its door opens, and the lift panel's handle gives the lift its power back
	var pr := hall.power_room
	pr.set_on(false, true)
	pr.can_throw = Callable()        # (the room's own handle, not the story's wait for the kit: the story test covers that)
	lift.set_powered(false)
	p.teleport(Transform3D(Basis(), hall.to_global(Vector3(-11.15, 0.05, -14.6))))
	await _settle()
	await _walk(p, [hall.to_global(Vector3(PowerRoom.WALL_X - 1.05, 0, PowerRoom.DOOR_Z))])
	await _use(p, pr.door.use, "the power room's door")
	await _wait(1.0)
	_check(pr.door.open, "the power room's door opened")
	await _walk(p, [hall.to_global(Vector3(PowerRoom.WALL_X + 0.75, 0, PowerRoom.DOOR_Z + 0.2)), hall.to_global(Vector3(PowerRoom.WALL_X + 2.0, 0, PowerRoom.DOOR_Z))])
	_check(PowerRoom.contains_local(hall.to_local(p.global_position)) and hall.contains(p.global_position), "in the power room")
	await _use(p, pr.lever_use, "the lift panel's handle")
	await _wait(0.8)
	_check(pr.on and lift.powered and not lift.locked, "the lift has its power back")
	await _walk(p, [hall.to_global(Vector3(PowerRoom.WALL_X + 0.75, 0, PowerRoom.DOOR_Z + 0.2)), hall.to_global(Vector3(PowerRoom.WALL_X - 1.05, 0, PowerRoom.DOOR_Z))])
	_check(hall.to_local(p.global_position).x < -10.1, "back out of the power room")
	# ---- the records room at E's end (ArchiveRoom): its door opens, in up the first aisle and across, and out
	var ad: Dictionary = hall.doors_by["자료실"]
	p.teleport(Transform3D(Basis(), hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0.05, -18.5))))
	await _settle()
	await _walk(p, [hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0, -20.6))])
	p.look_at_point((ad.root as Node3D).global_position + Vector3(0, 1.1, 0), 0.05)
	await get_tree().create_timer(0.25).timeout
	_check(p.current_interactable == ad.use, "[E] reaches the records room's door")
	(ad.use as Interactable).interact()
	await _wait(1.0)
	_check(ad.open, "the records room's door opened")
	var a1: float = ArchiveRoom.AISLES[0]
	var back := ArchiveRoom.ROW_Z - ArchiveRoom.BAYS * ArchiveRoom.BAY - 0.7   # (the cross aisle along the back)
	await _walk(p, [hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0, -22.4)), hall.to_global(Vector3(a1, 0, -24.0)),
		hall.to_global(Vector3(a1, 0, back)), hall.to_global(Vector3(ArchiveRoom.AISLES[2], 0, back))])
	q = hall.to_local(p.global_position)
	_check(ArchiveRoom.contains_local(q) and q.z < -31.5 and hall.contains(p.global_position), "up the records room's first aisle to the back (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [hall.to_global(Vector3(ArchiveRoom.AISLES[2], 0, -22.4)), hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0, -22.4)),
		hall.to_global(Vector3(ArchiveRoom.DOOR_X, 0, -19.5))])
	q = hall.to_local(p.global_position)
	_check(q.z > -20.0 and absf(q.y) < 0.2, "back out of the records room (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	Engine.time_scale = 1.0
	print("[lift] %s" % ("PASS" if _bad == 0 else "FAIL (%d)" % _bad))
	get_tree().quit(0 if _bad == 0 else 1)


## Is a hall-local point inside (or past) one of the hall's walls?
func _in_wall(q: Vector3) -> bool:
	return q.x <= BaggageHall.X0 or q.x >= BaggageHall.X1 or q.z <= BaggageHall.Z0 or q.z >= BaggageHall.Z1


## Where a player stands to use line `n`'s station (hall-local): 1.35 m out in front of its panel.
func _front(n: int) -> Vector3:
	var st: Array = BaggageHall.STATIONS[n]
	return (st[0] as Vector3) + Basis(Vector3.UP, st[1]) * Vector3(0, 0, 1.35)


## Presses a line's station (aimed at like a player): the warning comes first, then it runs and its bags move along
## (and the belts' pattern); pressed again it stops.
func _run_line(p: Player, ln: BhsLine, what: String) -> void:
	_check(not ln.running and not ln.starting, "%s stands still at first" % what)
	await _use(p, ln.use, "%s's station" % what)
	_check(ln.starting and not ln.running, "%s: the start-up warning first" % what)
	await _until(func(): return ln.running and ln.run > 0.95, 10.0, "%s runs after the warning" % what)
	var at := {}
	for b: Dictionary in ln.bags:
		at[b.n] = (b.n as Node3D).global_position
	var t0 := ln.travel
	await _wait(3.0)
	var moved := 0.0
	for n in at:        # (untyped: bags that went into the wall are freed)
		if is_instance_valid(n):
			moved = maxf(moved, (n as Node3D).global_position.distance_to(at[n]))
	_check(moved > 1.5 and ln.travel - t0 > 1.5, "%s: its bags ride along (%.1f m, belt %.1f m)" % [what, moved, ln.travel - t0])
	await _use(p, ln.use, "%s's station (stop)" % what)
	await _until(func(): return not ln.running and ln.run < 0.05, 10.0, "%s stops" % what)


func _check(ok: bool, what: String) -> void:
	print("[lift] %s: %s" % [what, "ok" if ok else "FAILED"])
	if not ok:
		_bad += 1


func _settle() -> void:
	await get_tree().create_timer(0.4).timeout


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _until(cond: Callable, limit: float, what: String) -> void:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < limit * 1000.0 / SPEED:
		await get_tree().process_frame
	_check(cond.call(), what)


## Aims at `it` like a player and presses [E]: fails the check if the ray does not reach it (then presses it anyway).
func _use(p: Player, it: Interactable, what: String) -> void:
	p.look_at_point(it.global_position, 0.05)
	# (the ray is cast in the player's physics step: wait for it, up to a second of game time, so a slow frame does
	# not count as a miss)
	var t0 := Time.get_ticks_msec()
	await get_tree().create_timer(0.25).timeout
	while p.current_interactable != it and Time.get_ticks_msec() - t0 < 1000.0 / SPEED:
		await get_tree().physics_frame
	_check(p.current_interactable == it, "[E] reaches %s" % what)
	it.interact()


## Walks `pts` through the player's own physics; logs where it got stuck.
func _walk(p: Player, pts: Array) -> void:
	p.walk_path(pts, 1.8)
	var dist := 0.0
	var from := p.global_position
	for q: Vector3 in pts:
		dist += Vector2(from.x, from.z).distance_to(Vector2(q.x, q.z))
		from = q
	var limit := (dist / 1.8 + 8.0) * 1000.0 / SPEED
	var t0 := Time.get_ticks_msec()
	while p.walking() and Time.get_ticks_msec() - t0 < limit:
		await get_tree().process_frame
	if p.walking():
		print("[lift] walk stuck at %s" % str(p.global_position.snapped(Vector3.ONE * 0.1)))
		p.teleport(p.global_transform)
		_bad += 1


## Tries to walk `pts` (where something should stop you): gives up after `secs` without counting it a failure.
func _try_walk(p: Player, pts: Array, secs := 4.0) -> void:
	p.walk_path(pts, 1.8)
	var t0 := Time.get_ticks_msec()
	while p.walking() and Time.get_ticks_msec() - t0 < secs * 1000.0 / SPEED:
		await get_tree().process_frame
	p.teleport(p.global_transform)


## The door Interactable nearest `at` (global) within a metre, or null.
## On the arrivals floors' 1F by the lift: out from under the mezzanine into the lobby, up the escalator pair's west
## unit onto the 2F, across and back down the east unit, and back to the lift.
func _arrivals_escalators(p: Player, ah: ArrivalHall) -> void:
	# from the lift on 2F west along the walkway into the gate lounge, down the north escalator into immigration,
	# round the foot and up the south one, back to the lift
	var g := func(x: float, y: float, z: float) -> Vector3: return ah.to_global(Vector3(x, y, z))
	var top := ArrivalHall.ESC_TOP_X + 2.5
	var foot := ArrivalHall.ESC_FOOT_X - 2.6
	var zn: float = ArrivalHall.ESC_Z[0]
	var zs: float = ArrivalHall.ESC_Z[1]
	await _walk(p, [g.call(20.0, ArrivalHall.F2, -9.0), g.call(top, ArrivalHall.F2, -9.0), g.call(top, ArrivalHall.F2, zn), g.call(foot, 0, zn)])
	var aq := ah.to_local(p.global_position)
	_check(absf(aq.y) < 0.2 and aq.x < ArrivalHall.ESC_FOOT_X, "down the north escalator into immigration (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [g.call(foot, 0, zs), g.call(top, ArrivalHall.F2, zs)])
	aq = ah.to_local(p.global_position)
	_check(absf(aq.y - ArrivalHall.F2) < 0.2 and aq.x > ArrivalHall.ESC_TOP_X, "back up the south escalator to the gate lounge (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	# the 2F right round the well (west gallery, south, east), then down one of the lobby's escalators and up the other
	var f2: float = ArrivalHall.F2
	await _walk(p, [g.call(top, f2, -9.0), g.call(-5.6, f2, -8.6), g.call(-5.2, f2, 5.5), g.call(-5.2, f2, 9.6), g.call(10.0, f2, 9.5)])
	aq = ah.to_local(p.global_position)
	_check(absf(aq.y - f2) < 0.2 and aq.z > ArrivalHall.WELL_S and aq.x > 9.0, "round by the west gallery onto the south one (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [g.call(17.6, f2, 9.5), g.call(22.4, f2, 9.5), g.call(22.4, f2, -9.0), g.call(18.0, f2, -9.0)])
	aq = ah.to_local(p.global_position)
	_check(absf(aq.y - f2) < 0.2 and aq.z < ArrivalHall.WALK_Z, "on by the east gallery back to the north walkway (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	var xl: float = ArrivalHall.LOBBY_ESC_X[0]
	var xr: float = ArrivalHall.LOBBY_ESC_X[1]
	var zf: float = ArrivalHall.LOBBY_ESC_FOOT_Z + 3.2
	await _walk(p, [g.call(xr, f2, -8.8), g.call(xr, 0, zf)])
	aq = ah.to_local(p.global_position)
	_check(absf(aq.y) < 0.2 and aq.z > ArrivalHall.LOBBY_ESC_FOOT_Z, "down the lobby's right escalator to the 1F (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [g.call(xl, 0, zf), g.call(xl, f2, -8.8)])
	aq = ah.to_local(p.global_position)
	_check(absf(aq.y - f2) < 0.2 and aq.z < ArrivalHall.WALK_Z, "back up the left one to the 2F (at %s)" % str(aq.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [g.call(20.0, ArrivalHall.F2, -9.0), g.call(22.0, ArrivalHall.F2, -10.3)])

## Through the stair hall's 2F or 1F door onto the arrivals floor (ArrivalHall), out a few steps, the door shutting
## behind, and back through it onto the landing.
func _arrivals_door(p: Player, sd: StairCore, fl: int) -> void:
	var t: Terminal = world.terminal
	var sf0 := sd.frame(0)
	var sf1 := sd.frame(1)
	var crossed := []
	var cb := func(to: int): crossed.append(to)
	sd.carried.connect(cb)
	_check(not sd.is_open, "the %dF door, shut" % fl)
	await _use(p, sd.sides[0].door.use, "the %dF door" % fl)
	await _wait(0.8)
	_check(sd.is_open, "the %dF door opens" % fl)
	await _try_walk(p, [sf0 * Vector3(0, 0, 1.2)], 3.0)
	_check(sd.side == 1 and ArrivalHall.in_hall(p.global_position), "through the %dF door onto the arrivals floor (%s)" % [fl, str(p.global_position.snapped(Vector3.ONE * 0.1))])
	await _walk(p, [sf1 * Vector3(0, 0, 2.5)])
	var aq := t.arrival_hall.to_local(p.global_position)
	_check(absf(aq.y - (ArrivalHall.F2 if fl == 2 else 0.0)) < 0.2 and t.zone_at(p.global_position) == "arrivals", "out on the arrivals floor at %dF by the stairs' door (%s)" % [fl, str(aq.snapped(Vector3.ONE * 0.1))])
	await _until(func(): return not sd.is_open, 6.0, "the %dF door shuts behind you" % fl)
	await _walk(p, [sf1 * Vector3(0, 0, 0.9)])
	await _use(p, sd.sides[1].door.use, "the %dF door from the arrivals floor" % fl)
	await _wait(0.8)
	await _try_walk(p, [sf1 * Vector3(0, 0, -1.4)], 3.0)
	_check(sd.side == 0 and not ArrivalHall.in_hall(p.global_position), "back through it onto the stairs at %dF" % fl)
	_check(crossed == [1, 0], "crossed out and back by the %dF door (%s)" % [fl, str(crossed)])
	sd.carried.disconnect(cb)
	await _walk(p, [sf0 * Vector3(0, 0, -0.9)])

func _door_near(hall: ServiceHall, at: Vector3) -> Interactable:
	var best: Interactable = null
	var bd := 1.0
	for it: Interactable in hall.find_children("*", "Interactable", true, false):
		var dd := it.global_position.distance_to(at + Vector3(0, 1.05, 0))
		if dd < bd:
			bd = dd
			best = it
	return best


## B1's two high transfer conveyors (BhsGantry.transfers): running from the start, their bags riding along.
func _transfers(bh: BaggageHall) -> void:
	_check(bh.gantry.transfers.size() == 2, "two transfer conveyors (%d)" % bh.gantry.transfers.size())
	for ln: BhsLine in bh.gantry.transfers:
		var nm := str(ln.name)
		_check(ln.running and ln.travel > 5.0, "%s has been running since the start (%.0f m)" % [nm, ln.travel])
		_check(ln.bags.size() >= 6, "%s carries bags (%d)" % [nm, ln.bags.size()])
		var bag: Dictionary = ln.bags[ln.bags.size() / 2]
		var n: Node3D = bag.n
		var was := n.global_position
		var t0 := ln.travel
		await _until(func(): return ln.travel - t0 > 1.0, 4.0, "%s runs on" % nm)
		_check(is_instance_valid(n) and was.distance_to(n.global_position) > 0.9, "%s: its bags ride along (%.2f m)" % [nm, was.distance_to(n.global_position)])


## B1's walks in the air (BhsGantry), walked like a player from the line control desk on the deck and back to it.
func _gantry(p: Player, bh: BaggageHall) -> void:
	var g := func(x: float, y: float, z: float) -> Vector3: return bh.to_global(Vector3(x, y, z))
	var l1 := BhsGantry.L1
	var l2 := BhsGantry.L2
	var w1x := BhsGantry.W1.get_center().x
	var n1z := BhsGantry.N1.get_center().y
	var e1x := BhsGantry.E1.get_center().x
	var sux := (float(BhsGantry.SU[0]) + float(BhsGantry.SU[1])) * 0.5
	var u2z := BhsGantry.U2.get_center().y
	var s3x := (float(BhsGantry.S3[0]) + float(BhsGantry.S3[1])) * 0.5
	var s1x := (float(BhsGantry.S1[0]) + float(BhsGantry.S1[1])) * 0.5
	var q: Vector3
	# W1 north, N1 east, up SU, U1 north, U2 east, down S3
	await _walk(p, [g.call(5.0, l1, -8.2), g.call(w1x, l1, -8.2), g.call(w1x, l1, n1z), g.call(sux, l1, n1z)])
	q = bh.to_local(p.global_position)
	_check(absf(q.y - l1) < 0.25 and absf(q.z - n1z) < 0.7, "along W1 onto the bridge N1 (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	await _walk(p, [g.call(sux, l2, float(BhsGantry.SU[4]) - 0.6), g.call(sux, l2, u2z), g.call(s3x, l2, u2z)])
	q = bh.to_local(p.global_position)
	_check(absf(q.y - l2) < 0.25 and q.x > BhsGantry.U2.end.x - 1.5, "up SU, along U1 and U2 by the far wall (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	var s3foot: float = BhsGantry.S3[2]
	await _walk(p, [g.call(s3x, 0.0, s3foot + 0.6)])
	q = bh.to_local(p.global_position)
	_check(absf(q.y) < 0.2 and q.z > s3foot, "down S3 into the north-east corner (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# back up S3, U2, U1, down SU, west on N1, down S1
	await _walk(p, [g.call(s3x, l2, u2z), g.call(sux, l2, u2z), g.call(sux, l2, float(BhsGantry.SU[4]) - 0.6),
		g.call(sux, l1, n1z), g.call(s1x, l1, n1z)])
	var s1foot: float = BhsGantry.S1[2]
	await _walk(p, [g.call(s1x, 0.0, s1foot - 0.6)])
	q = bh.to_local(p.global_position)
	_check(absf(q.y) < 0.2 and q.z < s1foot, "down S1 into the problem bags (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
	# back up S1, east along N1, south along E1 onto the deck by the desk
	await _walk(p, [g.call(s1x, l1, n1z), g.call(e1x, l1, n1z), g.call(e1x, l1, -8.6), g.call(7.9, l1, -8.4)])
	q = bh.to_local(p.global_position)
	_check(absf(q.y - l1) < 0.25 and BaggageHall.DECK.has_point(Vector2(q.x, q.z)), "back over N1 and E1 onto the deck (at %s)" % str(q.snapped(Vector3.ONE * 0.1)))
