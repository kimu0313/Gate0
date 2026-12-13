class_name Hammer
extends RefCounted
## The lift car's emergency escape hammer (user, 2026-12-08: "그 망치는 엘베안에 비상탈출용 망치로 넣어줘. 엘베
## 고장나면 플레이어가 비상탈출용 망치 집어서 비상레버 상자 부순다음에 레버 내리는걸로", and "계단에 있는 철장 열쇠푸는걸로
## 하지말자. 상호작용하면 망치로 부수는걸로"): the bus-style kind — a red plastic handle with a belt cutter at its foot, a
## steel head with a hardened point at either end — hanging in a clip beside the escape box (Lift._build_escape).
##
## model() builds one (in the clip, or in your hand); smash() is the swing seen from your eyes: you step up to what you
## are breaking and crouch to it if it is low (approach), the hammer comes up in a gloved hand at the right of the view,
## and each blow comes down on the middle of the view, where the thing is — `on_hit(k)` at each impact for the story's
## sounds and breakage.

const HANDLE := 0.235          # the handle, foot to the head's middle
const HEAD := 0.078            # the head's steel body, end to end (a point either side on top of that)
const TIP := 0.022
const REACH := 0.6             # how far from the eyes the point lands (approach stands you there)
const MIN_STAND := 0.42        # (the body's capsule is 0.32: nearer than this you would be in the thing)
const VM_LAYERS := 1 | Geo.VIS_SEALED     # lit in the corridors and by the lift car's own lamps alike


## The hammer: its handle along +Y from its foot (y 0), the head across it at the top, the points along ±Z (the
## striking one toward -Z). `layers` for every part (0: leave them).
static func model(parent: Node3D, layers := 0) -> Node3D:
	var h := Node3D.new()
	h.name = "EscapeHammer"
	parent.add_child(h)
	var red := Mats.std(Color(0.72, 0.06, 0.04), 0.42)
	var grip := Mats.std(Color(0.08, 0.08, 0.085), 0.8)
	var steel := Mats.std(Color(0.55, 0.56, 0.57), 0.28, 0.85)
	var tip_m := Mats.std(Color(0.78, 0.79, 0.8), 0.18, 0.9)
	# the handle: an oval red stem, a black rubber grip, the belt cutter at its foot (a hook round a blade)
	var stem := Geo.cyl(h, Vector3(0, HANDLE * 0.5 + 0.012, 0), 0.0135, HANDLE - 0.01, red, false, 12)
	stem.scale = Vector3(0.72, 1.0, 1.0)
	var rub := Geo.cyl(h, Vector3(0, 0.085, 0), 0.0158, 0.12, grip, false, 12)
	rub.scale = Vector3(0.74, 1.0, 1.0)
	for k in 5:
		var rib := Geo.cyl(h, Vector3(0, 0.035 + k * 0.024, 0), 0.0166, 0.004, grip, false, 12)
		rib.scale = Vector3(0.76, 1.0, 1.0)
	Geo.box(h, Vector3(0, 0.006, 0.004), Vector3(0.018, 0.016, 0.034), red, false)
	Geo.box(h, Vector3(0, 0.002, -0.006), Vector3(0.006, 0.006, 0.014), steel, false)        # the cutter's blade in its hook
	# the head: a red collar round a steel body, a hardened cone at either end
	Geo.box(h, Vector3(0, HANDLE, 0), Vector3(0.024, 0.036, 0.04), red, false)
	var body := Geo.cyl(h, Vector3(0, HANDLE, 0), 0.0105, HEAD, steel, false, 14)
	body.rotation.x = PI / 2
	for s: float in [-1.0, 1.0]:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.0105
		cone.height = TIP
		cone.radial_segments = 14
		cone.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = cone
		mi.material_override = tip_m
		h.add_child(mi)
		mi.position = Vector3(0, HANDLE, s * (HEAD * 0.5 + TIP * 0.5))
		mi.rotation.x = s * PI / 2                     # (its point out along ±Z)
	for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if layers != 0:
			mi.layers = layers
	return h


## Steps you up to `target` (a world point on the thing) and bends you down to it if it is low, so the hammer's point
## lands on it from REACH: you stand where `normal` (the thing's face, toward you; horizontal) points, or straight back
## along the way you came if none, and the view turns onto it. Awaitable; the caller holds the controls (cutscene).
static func approach(p: Player, target: Vector3, normal := Vector3.ZERO) -> void:
	var foot := p.global_position
	var dy := foot.y + Player.EYE_HEIGHT - target.y
	var drop := maxf(0.0, dy - 0.45)                   # crouching for what is low (the gate's padlock: about 0.3 m)
	var vdy := dy - drop
	var h := sqrt(maxf(REACH * REACH - vdy * vdy, MIN_STAND * MIN_STAND))
	var n := Vector3(normal.x, 0.0, normal.z)
	if n.length() < 0.1:
		n = Vector3(foot.x - target.x, 0.0, foot.z - target.z)
	n = n.normalized()
	var stand := Vector3(target.x, foot.y, target.z) + n * h
	_drop_to(p, drop, 0.4)
	if Vector2(stand.x - foot.x, stand.z - foot.z).length() > 0.08:
		p.walk_to(stand, 1.5)
		var t0 := Time.get_ticks_msec()
		while p.walking() and Time.get_ticks_msec() - t0 < 2200:
			await p.get_tree().process_frame
		p._walk_to = Vector3.INF                       # (stuck on something: swing from where you are)
		p._walk_path.clear()
	p.look_at_point(target, 0.25)
	await p.get_tree().create_timer(0.3).timeout


## Stands you up again after a crouch.
static func stand_up(p: Player) -> void:
	_drop_to(p, 0.0, 0.45)


## Eases your eye height to `v` (Player.view_drop) over `time` s, stopping one still under way (a blow straight after
## standing up, or the other way round).
static func _drop_to(p: Player, v: float, time: float) -> void:
	if p.has_meta("hammer_drop"):
		var old: Tween = p.get_meta("hammer_drop")
		if old and old.is_valid():
			old.kill()
	var tw := p.create_tween()
	tw.tween_property(p, "view_drop", v, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	p.set_meta("hammer_drop", tw)


## The swing, from your eyes: up it comes in a gloved hand at the right of the view, then `hits` blows on the middle of
## the view (`gap` s apart), on_hit(k) at each impact (k from 0), down out of view after the last. `aim` is how far
## the point is from the eyes (your distance to the thing). Awaitable.
static func smash(p: Player, hits: int, on_hit: Callable, aim := REACH, gap := 0.32) -> void:
	var cam := p.camera
	var hand := Node3D.new()
	hand.name = "HammerHand"
	cam.add_child(hand)
	var hm := model(hand, VM_LAYERS)
	hm.position = Vector3(0, -0.045, 0)               # (the hand round the grip)
	_glove(hand)
	var d := clampf(aim, 0.42, 0.85)
	# poses: [position, rotation] of the hand, in the camera's space (it looks down -Z)
	var low := [Vector3(0.34, -0.62, -0.3), Vector3(0.2, 0.0, -0.35)]
	var raised := [Vector3(0.21, -0.13, -0.27), Vector3(1.15, 0.12, -0.32)]
	var th := -0.42
	var tip := Vector3(0, (HANDLE - 0.045) * cos(th) + (HEAD * 0.5 + TIP) * sin(th), (HANDLE - 0.045) * sin(th) - (HEAD * 0.5 + TIP) * cos(th))
	var impact := [Vector3(0.0, 0.0, -d) - tip + Vector3(0.012, 0, 0), Vector3(th, 0.03, -0.06)]
	var recoil := [impact[0] + Vector3(0.03, 0.035, 0.06), Vector3(th + 0.38, 0.05, -0.1)]
	hand.position = low[0]
	hand.rotation = low[1]
	await _pose(hand, raised, 0.24, Tween.TRANS_SINE, Tween.EASE_OUT)
	for k in hits:
		if not is_instance_valid(hand):
			return
		if k > 0:
			await _pose(hand, raised, 0.2, Tween.TRANS_SINE, Tween.EASE_OUT)
		Snd.play("hammer_swing", -9.0, randf_range(0.95, 1.08), "SFX")
		await _pose(hand, impact, 0.095, Tween.TRANS_QUAD, Tween.EASE_IN)
		if not is_instance_valid(hand):
			return
		p.add_shake(0.07)
		on_hit.call(k)
		await _pose(hand, recoil, 0.07, Tween.TRANS_QUAD, Tween.EASE_OUT)
		if k < hits - 1:
			await p.get_tree().create_timer(gap).timeout
	await p.get_tree().create_timer(0.18).timeout
	if is_instance_valid(hand):
		await _pose(hand, low, 0.3, Tween.TRANS_SINE, Tween.EASE_IN)
		hand.queue_free()


static func _pose(hand: Node3D, pose: Array, time: float, trans: int, ease_t: int) -> void:
	if not is_instance_valid(hand):
		return
	var tw := hand.create_tween().set_parallel(true).set_trans(trans).set_ease(ease_t)
	tw.tween_property(hand, "position", pose[0], time)
	tw.tween_property(hand, "rotation", pose[1], time)
	await tw.finished


## A black work glove round the grip and the dark navy sleeve of the uniform running out of the view's corner.
static func _glove(hand: Node3D) -> void:
	var glove := Mats.std(Color(0.06, 0.06, 0.065), 0.85)
	var sleeve := Mats.std(Color(0.07, 0.09, 0.15), 0.9)
	var fist := Geo.box(hand, Vector3(0.006, 0.0, 0.004), Vector3(0.05, 0.075, 0.052), glove, false)
	fist.rotation.z = 0.08
	Geo.box(hand, Vector3(-0.02, 0.012, -0.012), Vector3(0.018, 0.05, 0.03), glove, false)      # the thumb over the grip
	# the forearm leaves the fist down and back (in the hand's space; struck, it runs back toward you, raised it hangs)
	var dir := Vector3(0.15, -0.8, 0.6).normalized()
	var wrist := Vector3(0.004, -0.045, 0.012)
	var along := Basis(Quaternion(Vector3.UP, dir))
	var cuff := Geo.cyl(hand, wrist + dir * 0.03, 0.029, 0.06, glove, false, 12)
	cuff.basis = along
	var arm := Geo.cyl(hand, wrist + dir * (0.06 + 0.22), 0.043, 0.44, sleeve, false, 12)
	arm.basis = along
	for mi: MeshInstance3D in hand.find_children("*", "MeshInstance3D", false, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = VM_LAYERS
