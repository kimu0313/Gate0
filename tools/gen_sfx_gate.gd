extends SceneTree
## The 4F stair gate's sounds (user, 2026-12-07: "계단 철창 열쇠 풀 때 쇠 잘그락 거리는 소리 넣어줘. 안열리고 흔들때도
## 진짜 쇠 잘그락 거리는 소리로 넣어주고. 그리고 철창 열릴떄 끼익 거리면서 녹슨 쇠 문 열리는 소리로 해줘"), modal
## synthesis — every knock is a bank of damped partials struck at once (the leaf's square tube frame, its round bars,
## the chain's links, the brass padlock), the hinge's creak a stick-slip pulse train through the leaf's resonances:
##   gate_rattle_1..3   shaken while padlocked (StairCore / Terminal.rattle: pushed out at 0.04 s the chain snaps taut
##                      and the padlock knocks the bars, pulled back at 0.11 s the leaf bangs into its frame — every
##                      0.27 s, three times), the chain jangling between
##   gate_key           the key ring jingling, the key scraping into the padlock over its pins, a stiff rusty turn in
##                      two clicks, the shackle springing open (0.72 s)
##   gate_chain_off     the chain slithering off round the bars, the padlock hitting the concrete (0.32 s) and
##                      bouncing, the chain landing in a heap
##   gate_creak         the rusty hinges as it swings open (StairCore.unlock_gate, 1.7 s): the pin breaking free in a
##                      groan, a long squeal while it swings fastest, groaning again as it slows, a last creak
## And the escape hammer's (user, 2026-12-08: the lift's escape hammer breaks the escape box's glass, then the stair
## gate's padlock — Hammer, Lift._build_escape, StairCore.hit_gate / break_gate):
##   hammer_take        snapped out of its two spring clips, the head ringing a little in the hand
##   hammer_swing       the swish of a blow (0.16 s: Hammer.smash plays it as the blow starts, 0.095 s before it lands)
##   glass_knock        a fist on the escape box's glass (no hammer): a dull thump, the pane buzzing in its frame
##   glass_crack        the point going in: the strike, the pane and the box ringing, a crack racing out, a few chips
##   glass_shatter      the second blow: the pane bursting, its pieces raining onto the car's floor (0.3–0.75 s)
##   padlock_hit_1..2   steel on the padlock: a clang, the chain jumping on the bars, the lock swinging back into them
##   padlock_break      the blow that snaps the shackle: a brittle crack, half the shackle ringing off and landing
## Dry and close, like the other sources (the engine adds the room). Written to assets/audio/sfx; import them after:
##   godot --headless --path . --script res://tools/gen_sfx_gate.gd [-- gate | -- hammer]   (one set only)
##   godot --headless --path . --import

const SR := 44100
const OUT := "res://assets/audio/sfx/"
## The leaf: its square tube frame and the weight of it [frequency, gain, decay s].
const LEAF := [[138.0, 0.3, 0.16], [231.0, 0.42, 0.26], [392.0, 0.6, 0.4], [611.0, 0.52, 0.48], [1047.0, 0.45, 0.52],
	[1583.0, 0.34, 0.44], [2297.0, 0.26, 0.36], [3141.0, 0.17, 0.28], [4418.0, 0.1, 0.18]]
## The padlock's brass body.
const LOCK := [[1340.0, 0.6, 0.07], [2860.0, 0.45, 0.05], [5120.0, 0.25, 0.03], [760.0, 0.3, 0.045]]
## The hinges and the leaf they carry, for the creak.
const HINGE := [[163.0, 0.45, 0.03], [318.0, 0.7, 0.025], [541.0, 1.0, 0.022], [887.0, 0.85, 0.02], [1236.0, 0.6, 0.016],
	[1790.0, 0.5, 0.012], [2480.0, 0.35, 0.01], [3390.0, 0.22, 0.008]]

## The hammer's small steel head.
const HEAD := [[2900.0, 0.6, 0.05], [5300.0, 0.5, 0.035], [8100.0, 0.3, 0.02], [1850.0, 0.3, 0.03]]
## The escape box's pane (0.28 x 0.3 m, 3 mm, held in a steel frame: damped).
const GLASS := [[1240.0, 0.35, 0.03], [2210.0, 0.5, 0.04], [3480.0, 0.55, 0.045], [5120.0, 0.5, 0.04], [7300.0, 0.35, 0.03],
	[9600.0, 0.2, 0.02]]
## The steel box behind it.
const BOX := [[420.0, 0.4, 0.05], [910.0, 0.5, 0.05], [1630.0, 0.35, 0.04]]

var rng := RandomNumberGenerator.new()


func _init() -> void:
	var only := OS.get_cmdline_user_args()
	if only.is_empty() or only.has("gate"):
		rng.seed = 7311
		for v in 3:
			_save("gate_rattle_%d" % (v + 1), _rattle(v))
		_save("gate_key", _key())
		_save("gate_chain_off", _chain_off())
		_save("gate_creak", _creak())
	if only.is_empty() or only.has("hammer"):
		rng.seed = 9127
		_save("hammer_take", _hammer_take())
		_save("hammer_swing", _swing())
		_save("glass_knock", _glass_knock())
		_save("glass_crack", _glass_crack())
		_save("glass_shatter", _glass_shatter())
		for v in 2:
			_save("padlock_hit_%d" % (v + 1), _padlock_hit(v))
		_save("padlock_break", _padlock_break())
	quit()


# --------------------------------------------------------------------------------------------
## Out of its clips: a plastic snap at each, the head ringing faintly, the grip taken.
func _hammer_take() -> PackedFloat32Array:
	var out := _buf(0.55)
	_scrape(out, 0.0, 0.1, 0.06, 1500.0)
	_strike(out, 0.02, 0.9, [[2400.0, 1.0, 0.012], [4100.0, 0.6, 0.008], [6600.0, 0.3, 0.005]], 0.05, 0.0015)
	_strike(out, 0.078, 0.6, [[2650.0, 1.0, 0.01], [4400.0, 0.6, 0.007], [7000.0, 0.25, 0.004]], 0.05, 0.0012)
	_strike(out, 0.03, 0.12, HEAD, 0.02, 0.0)
	_strike(out, 0.085, 0.08, HEAD, 0.02, 0.0)
	_thud(out, 0.13, 0.22, 180.0, 0.03)
	return _normalize(_fade_tail(out), 0.6)


## The swish of a blow: noise through a band that sweeps up and back down, swelling to the middle.
func _swing() -> PackedFloat32Array:
	var out := _buf(0.17)
	var fcs := [[0.0, 320.0], [0.07, 1350.0], [0.16, 520.0]]
	var amps := [[0.0, 0.0], [0.045, 0.65], [0.08, 1.0], [0.13, 0.3], [0.165, 0.0]]
	var q := 1.3
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	for i in out.size():
		var s := float(i) / SR
		var w := TAU * _curve(fcs, s) / SR
		var alpha := sin(w) / (2.0 * q)
		var x := rng.randf_range(-1.0, 1.0)
		var y := (alpha * x - alpha * x2 + 2.0 * cos(w) * y1 - (1.0 - alpha) * y2) / (1.0 + alpha)
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		out[i] = y * _curve(amps, s)
	return _normalize(_fade_tail(out), 0.5)


## A fist on the glass: the knuckles' dull thump, the pane buzzing short in its frame, the box behind.
func _glass_knock() -> PackedFloat32Array:
	var out := _buf(0.4)
	_thud(out, 0.008, 0.7, 140.0, 0.04)
	var damped := []
	for m: Array in GLASS:
		damped.append([m[0], m[1], float(m[2]) * 0.35])
	_strike(out, 0.008, 0.35, damped, 0.03, 0.001)
	_strike(out, 0.01, 0.25, BOX, 0.03, 0.0)
	return _normalize(_fade_tail(out), 0.6)


## The point going into the glass: the strike, the pane and the box ringing, a crack racing out from it (a run of
## tiny bright ticks), the crushed point's crunch, a few chips falling.
func _glass_crack() -> PackedFloat32Array:
	var out := _buf(0.7)
	var t := 0.004
	_strike(out, t, 1.0, HEAD, 0.03, 0.001)
	_strike(out, t, 0.8, GLASS, 0.04, 0.002)
	_strike(out, t, 0.35, BOX, 0.03, 0.0)
	_crunch(out, t, 0.35, 0.01)
	for c in 44:
		var tc := t + 0.002 + 0.09 * pow(rng.randf(), 1.7)
		var f := rng.randf_range(5000.0, 12000.0)
		_strike(out, tc, rng.randf_range(0.12, 0.42), [[f, 1.0, rng.randf_range(0.002, 0.006)], [f * 0.63, 0.4, 0.004]], 0.0, 0.0003)
	for c in 4:
		var f := rng.randf_range(6000.0, 10000.0)
		_strike(out, rng.randf_range(0.18, 0.45), rng.randf_range(0.04, 0.09), [[f, 1.0, 0.012], [f * 1.6, 0.4, 0.008]], 0.0, 0.0003)
	return _normalize(_fade_tail(out), 0.85)


## The pane bursting: the blow, a white burst of breaking, hundreds of shards ringing, a few bigger pieces, then the
## pieces raining onto the car's stone floor as they land (the shards fall 0.3–0.5 s: Lift.escape_shatter).
func _glass_shatter() -> PackedFloat32Array:
	var out := _buf(1.3)
	var t := 0.004
	_strike(out, t, 1.0, HEAD, 0.03, 0.001)
	_strike(out, t, 0.7, GLASS, 0.04, 0.002)
	_strike(out, t, 0.3, BOX, 0.03, 0.0)
	_crunch(out, t, 0.8, 0.05)
	for c in 260:
		var tc := t + 0.18 * pow(rng.randf(), 1.8)
		var f := rng.randf_range(2500.0, 12000.0)
		_strike(out, tc, rng.randf_range(0.05, 0.32), [[f, 1.0, rng.randf_range(0.008, 0.05)], [f * 1.6, 0.4, 0.01]], 0.0, 0.0002)
	for c in 10:
		var f := rng.randf_range(1500.0, 3500.0)
		_strike(out, t + rng.randf_range(0.0, 0.08), 0.25, [[f, 1.0, rng.randf_range(0.06, 0.12)], [f * 2.3, 0.5, 0.05]], 0.0, 0.0006)
	for c in 70:
		var tc := 0.3 + 0.45 * pow(rng.randf(), 1.3)
		var f := rng.randf_range(3000.0, 11000.0)
		var a := rng.randf_range(0.05, 0.25) * (1.0 - (tc - 0.3) / 0.6)
		_strike(out, tc, a, [[f, 1.0, rng.randf_range(0.004, 0.02)], [rng.randf_range(700.0, 1300.0), 0.25, 0.006]], 0.0, 0.0004)
	return _normalize(_fade_tail(out), 0.9)


## Steel on the padlock: a clang (the hammer's head and the lock ringing longer than a knock), the chain jumping on the
## bars, the leaf knocking in its frame, the lock swinging back into the bars.
func _padlock_hit(v: int) -> PackedFloat32Array:
	var out := _buf(0.9)
	var a: float = [1.0, 0.93][v]
	var t := 0.004
	var lock := []
	for m: Array in LOCK:
		lock.append([float(m[0]) * (1.0 + 0.03 * v), m[1], float(m[2]) * 1.7])
	_strike(out, t, a * 0.9, HEAD, 0.03, 0.0012)
	_strike(out, t, a, lock, 0.03, 0.002)
	_jangle(out, t + 0.004, 0.12, 14, a * 0.4)
	_clank(out, t + 0.012, a * 0.3)
	_jangle(out, t + 0.12, 0.1, 8, a * 0.25)
	_strike(out, t + 0.17 + rng.randf_range(0.0, 0.03), a * 0.25, LOCK, 0.05, 0.001)
	return _normalize(_fade_tail(out), 0.85)


## The blow that breaks it: the clang, a brittle snap, half the shackle ringing off across the landing and landing
## (0.43 s: StairCore.break_gate's flight) with a bounce. (gate_chain_off plays with it: the chain and the lock.)
func _padlock_break() -> PackedFloat32Array:
	var out := _buf(1.0)
	var t := 0.004
	_strike(out, t, 0.9, HEAD, 0.03, 0.0012)
	_strike(out, t, 1.0, LOCK, 0.03, 0.002)
	_crunch(out, t + 0.003, 0.9, 0.004)
	_strike(out, t + 0.003, 0.7, [[6200.0, 1.0, 0.03], [9400.0, 0.6, 0.02], [3800.0, 0.5, 0.04]], 0.02, 0.0)
	_strike(out, t + 0.01, 0.35, [[4700.0, 1.0, 0.18], [7900.0, 0.45, 0.1]], 0.01, 0.0)
	_jangle(out, t + 0.006, 0.08, 10, 0.35)
	_strike(out, 0.43, 0.3, [[3900.0, 1.0, 0.03], [6100.0, 0.5, 0.02]], 0.02, 0.001)
	_thud(out, 0.43, 0.12, 200.0, 0.02)
	_strike(out, 0.52, 0.12, [[3950.0, 1.0, 0.025], [6200.0, 0.5, 0.015]], 0.02, 0.0008)
	return _normalize(_fade_tail(out), 0.9)


## A white burst of breaking: noise, its lows taken off, gone in `dec` s.
func _crunch(out: PackedFloat32Array, t: float, amp: float, dec: float) -> void:
	var i0 := int(t * SR)
	var prev := 0.0
	for j in mini(int(dec * 6.0 * SR), out.size() - i0):
		var s := float(j) / SR
		var x := rng.randf_range(-1.0, 1.0)
		out[i0 + j] += (x - prev) * 0.5 * amp * exp(-s / dec)
		prev = x


# --------------------------------------------------------------------------------------------
## Shaken three times on its chain.
func _rattle(v: int) -> PackedFloat32Array:
	var out := _buf(1.5)
	var scale: float = [1.0, 0.9, 1.06][v]
	for k in 3:
		var t := 0.04 + k * 0.27 + rng.randf_range(-0.005, 0.005)
		var a: float = scale * [1.0, 0.86, 0.72][k] * rng.randf_range(0.9, 1.05)
		# pushed out: the chain snaps taut round the jamb, the padlock knocks against the bars
		_clank(out, t, a * 0.5)
		_jangle(out, t - 0.006, 0.07, 16, a * 0.38)
		_strike(out, t + 0.012, a * 0.45, LOCK, 0.05, 0.001)
		# pulled back: the leaf bangs into its frame, the chain swings, the padlock swings into the bars
		var tb := t + 0.07
		_clank(out, tb, a * 0.85)
		_jangle(out, tb + 0.008, 0.13, 10, a * 0.24)
		_strike(out, tb + 0.05 + rng.randf_range(0.0, 0.02), a * 0.28, LOCK, 0.05, 0.001)
	return _normalize(_fade_tail(out), 0.78)


## The key out, in, turned; the shackle springs.
func _key() -> PackedFloat32Array:
	var out := _buf(1.3)
	# the key ring jingling as it comes up to the lock
	for c in 18:
		var t := 0.02 + 0.22 * pow(rng.randf(), 1.2)
		var f := rng.randf_range(3200.0, 7800.0)
		_strike(out, t, rng.randf_range(0.08, 0.24), [[f, 1.0, rng.randf_range(0.03, 0.09)], [f * 1.53, 0.4, 0.03]], 0.0, 0.0005)
	# into the padlock: a scrape over the pins
	_scrape(out, 0.24, 0.17, 0.5, 3600.0)
	for c in 5:
		_strike(out, 0.25 + c * 0.028 + rng.randf_range(-0.004, 0.004), 0.24,
			[[rng.randf_range(4200.0, 5600.0), 1.0, 0.012], [2100.0, 0.4, 0.015]], 0.02, 0.0004)
	# a stiff, rusty turn: grit, two clicks
	_scrape(out, 0.44, 0.22, 0.45, 1900.0)
	_strike(out, 0.5, 0.45, [[2150.0, 1.0, 0.03], [4380.0, 0.6, 0.02], [980.0, 0.4, 0.03]], 0.03, 0.0008)
	_strike(out, 0.62, 0.55, [[2230.0, 1.0, 0.035], [4510.0, 0.6, 0.02], [1010.0, 0.4, 0.03]], 0.03, 0.0008)
	# the shackle springs open: a sharp clack and its ring, the chain shifting on the bars
	_strike(out, 0.72, 1.0, [[2210.0, 0.8, 0.18], [4730.0, 0.5, 0.12], [6900.0, 0.25, 0.06], [1340.0, 0.5, 0.08],
		[880.0, 0.15, 0.12]], 0.0, 0.0012)
	_jangle(out, 0.73, 0.16, 9, 0.3)
	return _normalize(_fade_tail(out), 0.7)


## The chain off round the bars, the padlock and the chain on the floor.
func _chain_off() -> PackedFloat32Array:
	var out := _buf(1.8)
	# slipping off: links running over steel, now and then a bar struck
	_scrape(out, 0.0, 0.3, 0.35, 2800.0)
	for c in 36:
		_link(out, 0.3 * rng.randf(), rng.randf_range(0.15, 0.45))
	for c in 5:
		var f := rng.randf_range(1800.0, 3400.0)
		_strike(out, rng.randf_range(0.02, 0.28), 0.2, [[f, 1.0, 0.25], [f * 2.76, 0.35, 0.12], [f * 5.4, 0.12, 0.05]], 0.0, 0.0005)
	# the padlock hits the concrete and bounces once
	_floor_hit(out, 0.32, 1.0)
	_floor_hit(out, 0.47, 0.35)
	# the chain landing in a heap (duller: the floor damps the links)
	for c in 24:
		var t := 0.3 + 0.24 * pow(rng.randf(), 1.6)
		_strike(out, t, rng.randf_range(0.1, 0.4), [[rng.randf_range(1800.0, 5200.0), 1.0, rng.randf_range(0.006, 0.02)],
			[rng.randf_range(600.0, 1100.0), 0.5, 0.012]], 0.0, 0.0008)
	return _normalize(_fade_tail(out), 0.72)


## The rusty hinges: an impulse every time the pin catches and lets go — f times a second — rung through the
## hinge's and the leaf's modes. Slow, it groans tick by tick; fast, the ticks fuse into a squeal.
func _creak() -> PackedFloat32Array:
	var out := _buf(2.9)
	var n := out.size()
	var exc := PackedFloat32Array()
	exc.resize(n)
	var freq := [[0.0, 12.0], [0.12, 20.0], [0.34, 52.0], [0.46, 130.0], [0.56, 420.0], [0.74, 600.0], [0.95, 690.0],
		[1.15, 630.0], [1.32, 510.0], [1.45, 370.0], [1.55, 150.0], [1.7, 58.0], [1.95, 26.0], [2.2, 16.0]]
	var amp := [[0.0, 0.0], [0.04, 0.55], [0.3, 0.8], [0.5, 0.9], [0.65, 1.0], [1.1, 1.0], [1.4, 0.85], [1.6, 0.72],
		[1.85, 0.45], [2.1, 0.22], [2.25, 0.0]]
	var ph := 0.0
	var drift := 0.0
	for i in n:
		var s := float(i) / SR
		var a := _curve(amp, s)
		if a <= 0.0:
			continue
		var f := _curve(freq, s)
		drift = clampf(drift + rng.randf_range(-1.0, 1.0) * 0.004 - drift * 0.0015, -0.07, 0.07)   # the pin sticking unevenly
		var fj := f * (1.0 + drift + 0.03 * sin(TAU * 5.7 * s) + 0.015 * sin(TAU * 13.1 * s))
		ph += fj / SR
		if ph >= 1.0:
			ph -= 1.0
			exc[i] += a * rng.randf_range(0.7, 1.3) * clampf(sqrt(45.0 / f), 0.22, 1.0)
		exc[i] += rng.randf_range(-1.0, 1.0) * a * 0.012                     # rust grit
	for m: Array in HINGE:
		var w := TAU * float(m[0]) / SR
		var r := exp(-1.0 / (float(m[2]) * SR))
		var c1 := 2.0 * r * cos(w)
		var c2 := -r * r
		var g := float(m[1]) * sin(w)        # (an impulse rings at m[1])
		var y1 := 0.0
		var y2 := 0.0
		for i in n:
			var y := exc[i] * g + c1 * y1 + c2 * y2
			y2 = y1
			y1 = y
			out[i] += y
	# the slips themselves, a bright buzz at the stick-slip rate (band-limited 180 Hz – 3.5 kHz) so the squeal's pitch
	# carries between the resonances: mixed at half the rung sound's loudness over the squeal
	var direct := PackedFloat32Array()
	direct.resize(n)
	var lp := 0.0
	var hp := 0.0
	var prev := 0.0
	var a_lp := 1.0 - exp(-TAU * 3500.0 / SR)
	var a_hp := exp(-TAU * 180.0 / SR)
	for i in n:
		lp += (exc[i] - lp) * a_lp
		hp = a_hp * (hp + lp - prev)
		prev = lp
		direct[i] = hp
	var r0 := int(0.56 * SR)
	var r1 := int(1.45 * SR)
	var e_res := 0.0
	var e_dir := 0.0
	for i in range(r0, r1):
		e_res += out[i] * out[i]
		e_dir += direct[i] * direct[i]
	var mix := 0.5 * sqrt(e_res / maxf(e_dir, 1e-12))
	for i in n:
		out[i] += direct[i] * mix
	# the leaf leaving its stop, and settling on its hinges as it comes to rest (under the creak, which sets the level)
	_normalize(out, 1.0)
	for i in n:                              # (the slips' spikes rounded off: denser, grittier, louder for its peak)
		out[i] = tanh(out[i] * 3.0) / tanh(3.0) * 0.8
	_clank(out, 0.015, 0.07)
	_thud(out, 1.74, 0.08, 110.0, 0.06)
	return _normalize(_fade_tail(out), 0.82)


# --------------------------------------------------------------------------------------------
## Struck partials at `t0`: modes [[frequency, gain, decay s]], each frequency off by up to `jitter`, a noise click
## `click` s long on top.
func _strike(out: PackedFloat32Array, t0: float, amp: float, modes: Array, jitter := 0.0, click := 0.002) -> void:
	var i0 := int(t0 * SR)
	if i0 < 0 or i0 >= out.size():
		return
	for m: Array in modes:
		var f: float = float(m[0]) * (1.0 + rng.randf_range(-jitter, jitter))
		var dec: float = m[2]
		var e: float = float(m[1]) * amp
		var k := exp(-1.0 / (dec * SR))
		var w := TAU * f / SR
		var ph := rng.randf_range(0.0, 0.6)
		var cnt := mini(int(dec * 7.0 * SR), out.size() - i0)
		for j in cnt:
			out[i0 + j] += sin(ph + w * j) * e
			e *= k
	var nc := int(click * SR)
	for j in mini(nc, out.size() - i0):
		out[i0 + j] += rng.randf_range(-1.0, 1.0) * amp * 0.5 * (1.0 - float(j) / nc)


## The leaf knocking: its tube frame, a few of its round bars ringing, the weight of it.
func _clank(out: PackedFloat32Array, t: float, amp: float) -> void:
	_strike(out, t, amp, LEAF, 0.03, 0.003)
	for b in 4:
		var f := rng.randf_range(1800.0, 3600.0)
		_strike(out, t + rng.randf_range(0.0, 0.006), amp * 0.18, [[f, 1.0, 0.35], [f * 2.76, 0.4, 0.2], [f * 5.4, 0.15, 0.1]], 0.0, 0.0)
	_thud(out, t, amp * 0.5, 95.0, 0.07)


## One link knocking another.
func _link(out: PackedFloat32Array, t: float, amp: float) -> void:
	var f := rng.randf_range(2400.0, 6800.0)
	_strike(out, t, amp, [[f, 1.0, rng.randf_range(0.012, 0.04)], [f * rng.randf_range(1.45, 1.9), 0.6, rng.randf_range(0.008, 0.025)],
		[rng.randf_range(900.0, 1600.0), 0.35, 0.02]], 0.0, 0.0008)


## A chain jangling: `count` link knocks over `dur` s, bunched toward the start.
func _jangle(out: PackedFloat32Array, t0: float, dur: float, count: int, amp: float) -> void:
	for c in count:
		_link(out, t0 + dur * pow(rng.randf(), 1.4), amp * rng.randf_range(0.3, 1.0))


## A low knock: a body at `f` and a dull thump of noise.
func _thud(out: PackedFloat32Array, t: float, amp: float, f: float, dec: float) -> void:
	var i0 := int(t * SR)
	var lp := 0.0
	for j in mini(int(dec * 6.0 * SR), out.size() - i0):
		var s := float(j) / SR
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.08
		out[i0 + j] += (sin(TAU * f * s) * exp(-s / dec) + lp * 2.0 * exp(-s / 0.012)) * amp


## The padlock on concrete.
func _floor_hit(out: PackedFloat32Array, t: float, amp: float) -> void:
	_thud(out, t, amp * 0.7, 160.0, 0.035)
	_strike(out, t, amp * 0.6, LOCK, 0.05, 0.002)


## Metal scraping on metal: grainy noise rung through one resonance at `f`, swelling and fading over `dur` s.
func _scrape(out: PackedFloat32Array, t0: float, dur: float, amp: float, f: float) -> void:
	var i0 := int(t0 * SR)
	var cnt := mini(int(dur * SR), out.size() - i0)
	var w := TAU * f / SR
	var r := 0.985
	var y1 := 0.0
	var y2 := 0.0
	var grain := 0.0
	for j in cnt:
		var s := float(j) / cnt
		if rng.randf() < 0.004:
			grain = 1.0
		grain *= 0.995
		var x := rng.randf_range(-1.0, 1.0) * sin(PI * s) * (0.4 + 0.9 * grain)
		var y := x * (1.0 - r) * 2.0 * sin(w) + 2.0 * r * cos(w) * y1 - r * r * y2
		y2 = y1
		y1 = y
		out[i0 + j] += y * amp * 12.0


## A piecewise-linear curve through [[t, value], …].
func _curve(pts: Array, t: float) -> float:
	if t <= pts[0][0]:
		return pts[0][1]
	for k in range(1, pts.size()):
		if t <= pts[k][0]:
			var a: Array = pts[k - 1]
			var b: Array = pts[k]
			return lerpf(a[1], b[1], (t - a[0]) / (b[0] - a[0]))
	return pts[-1][1]


func _buf(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * SR))
	return b


func _fade_tail(buf: PackedFloat32Array) -> PackedFloat32Array:
	var nf := int(0.03 * SR)
	for j in nf:
		buf[buf.size() - 1 - j] *= float(j) / nf
	return buf


func _normalize(buf: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var m := 0.0
	for v in buf:
		m = maxf(m, absf(v))
	if m > 0.0:
		for i in buf.size():
			buf[i] = buf[i] / m * peak
	return buf


func _save(sound_name: String, buf: PackedFloat32Array) -> void:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = false
	w.data = bytes
	var path := ProjectSettings.globalize_path(OUT + sound_name + ".wav")
	var err := w.save_to_wav(path)
	# (loudness per 50 ms, to see the shape: the peak window and where it falls)
	var win := int(0.05 * SR)
	var best := 0.0
	var at := 0
	for s in range(0, buf.size() - win, win):
		var e := 0.0
		for j in win:
			e += buf[s + j] * buf[s + j]
		e = sqrt(e / win)
		if e > best:
			best = e
			at = s
	print("%s: %s (%.2f s, loudest 50 ms rms %.3f at %.2f s)" % [sound_name, "ok" if err == OK else "error %d" % err,
		float(buf.size()) / SR, best, float(at) / SR])
