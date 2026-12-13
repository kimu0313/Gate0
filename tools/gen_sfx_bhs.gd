extends SceneTree
## Synthesizes the B1 baggage hall's line sounds (BhsLine; GDScript like gen_sfx_lift.gd: no Python on every machine):
##   bhs_horn            the start-up warning before a line moves: three blasts of a buzzing two-tone sounder
##   bhs_motor_start     a line's drive coming on: the contactor's clunk, the motor's hum and whine winding up, the
##                       rollers starting to rumble
##   bhs_motor_stop      the drive switched off: the contactor's click, everything winding down, the belt settling
##   bhs_conveyor_loop   a belt conveyor running close up, seamless: rollers rumbling, their bearings ticking, the
##                       splice thumping over the drum once a second, the motor's hum and a faint whine
##   steam_hiss_loop     steam escaping from a drain or a pipe stub, seamless (the hall after the 2026-12-10 photo)
## Dry and close; the engine adds the room. Written to assets/audio/sfx; import after:
##   godot --headless --path . --script res://tools/gen_sfx_bhs.gd
##   godot --headless --path . --import

const SR := 44100
const OUT := "res://assets/audio/sfx/"


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7731
	_save("bhs_horn", _horn())
	_save("bhs_motor_start", _motor_ramp(rng, true))
	_save("bhs_motor_stop", _motor_ramp(rng, false))
	_save("bhs_conveyor_loop", _conveyor(rng))
	var rs := RandomNumberGenerator.new()
	rs.seed = 7741
	_save("steam_hiss_loop", _steam(rs))
	quit()


## Three blasts of an industrial sounder: a buzzing tone warbling between two pitches, hard on and off.
func _horn() -> PackedFloat32Array:
	var length := 2.6
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var s := float(i) / SR
		var k := fmod(s, 0.85)
		var on := 1.0 if k < 0.6 else 0.0
		var env := on * minf(1.0, k / 0.01) * minf(1.0, (0.6 - k) / 0.02)
		var f := 470.0 if fmod(s, 0.25) < 0.125 else 590.0
		ph += TAU * f / SR
		var v := 0.0
		for h in [1, 3, 5, 7, 9]:
			v += sin(ph * h) / float(h)
		out[i] = clampf(v * 1.3, -1.0, 1.0) * env
	return _normalize(out, 0.75)


## The drive winding up (`up`) or down: hum and whine sweep with the motor's speed, the rollers' rumble with it.
func _motor_ramp(rng: RandomNumberGenerator, up: bool) -> PackedFloat32Array:
	var length := 2.4 if up else 2.8
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	var wh := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var a := 1.0 - exp(-TAU * 160.0 / SR)
	for i in n:
		var s := float(i) / SR
		var sp := 0.0       # the motor's speed, 0..1
		if up:
			sp = clampf((s - 0.08) / 1.6, 0.0, 1.0)
			sp = 1.0 - pow(1.0 - sp, 2.2)
		else:
			sp = clampf(1.0 - (s - 0.05) / 2.3, 0.0, 1.0)
			sp = sp * sp
		ph += TAU * (6.0 + 44.0 * sp) / SR
		wh += TAU * (260.0 + 900.0 * sp) / SR
		var hum := (sin(ph) * 0.5 + sin(ph * 2.0) * 0.35 + sin(ph * 3.0) * 0.15) * (0.25 + 0.75 * sp)
		var whine := sin(wh) * 0.05 * sp
		lp1 += a * (rng.randf_range(-1.0, 1.0) - lp1)
		lp2 += a * (lp1 - lp2)
		var rumble := lp2 * 3.0 * sp
		var v := hum * 0.55 + whine + rumble
		# the contactor: a hard click and a low clunk right at the start
		if s < 0.12:
			v += sin(TAU * 70.0 * s) * exp(-s / 0.03) * 0.9 + rng.randf_range(-1.0, 1.0) * exp(-s / 0.004) * 0.6
		if not up and s > 2.35:
			var t := s - 2.35
			v += sin(TAU * 55.0 * t) * exp(-t / 0.05) * 0.5
		out[i] = v * minf(1.0, (length - s) / 0.05)
	return _normalize(out, 0.7)


## A belt over rollers, close up, seamless over 4 s: rumble, bearing ticks, the splice over the drum each second.
func _conveyor(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var length := 4.0
	var x := 0.1
	var n := int(SR * (length + x))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var lp1 := 0.0
	var lp2 := 0.0
	var hp := 0.0
	var prev := 0.0
	var a := 1.0 - exp(-TAU * 180.0 / SR)
	for i in n:
		var s := float(i) / SR
		lp1 += a * (rng.randf_range(-1.0, 1.0) - lp1)
		lp2 += a * (lp1 - lp2)
		var rumble := lp2 * 4.0 * (0.8 + 0.2 * sin(TAU * 0.5 * s))
		var hum := sin(TAU * 50.0 * s) * 0.18 + sin(TAU * 100.0 * s) * 0.12 + sin(TAU * 150.0 * s) * 0.05
		var whine := sin(TAU * 1100.0 * s + 0.4 * sin(TAU * 3.0 * s)) * 0.012
		var hiss := rng.randf_range(-1.0, 1.0)
		hp = 0.97 * (hp + hiss - prev)
		prev = hiss
		raw[i] = rumble + hum + whine + hp * 0.012
	# the rollers' bearings: small dry ticks, a little uneven
	var t := 0.02
	while t < length + x - 0.05:
		var at := int(SR * t)
		var f := rng.randf_range(1800.0, 3200.0)
		var amp := rng.randf_range(0.04, 0.12)
		for j in int(SR * 0.012):
			if at + j < n:
				var u := float(j) / SR
				raw[at + j] += sin(TAU * f * u) * amp * exp(-u / 0.0025)
		t += rng.randf_range(0.14, 0.26)
	# the belt's splice going over the drum: a soft thump once a second
	for k in int(length + x):
		var at := int(SR * (k + 0.37))
		for j in int(SR * 0.16):
			if at + j < n:
				var u := float(j) / SR
				raw[at + j] += sin(TAU * 62.0 * u) * 0.35 * exp(-u / 0.035)
	var xn := int(SR * x)
	var out := raw.slice(0, n - xn)
	for j in xn:
		var w := float(j) / xn
		out[j] = raw[j] * w + raw[n - xn + j] * (1.0 - w)
	return _normalize(out, 0.55)


## Steam escaping from a drain or a pipe stub, seamless: a soft broad hiss that breathes, a little sputter and
## gurgle under it.
func _steam(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var length := 5.0
	var x := 0.4
	var n := int(SR * (length + x))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var lp := 0.0
	var hp := 0.0
	var prev := 0.0
	var g1 := 0.0
	var g2 := 0.0
	var a := 1.0 - exp(-TAU * 5200.0 / SR)
	var ag := 1.0 - exp(-TAU * 140.0 / SR)
	var ph := rng.randf() * TAU
	for i in n:
		var s := float(i) / SR
		var w := rng.randf_range(-1.0, 1.0)
		lp += a * (w - lp)
		hp = 0.985 * (hp + lp - prev)
		prev = lp
		var breathe := 0.72 + 0.18 * sin(TAU * 0.23 * s + ph) + 0.1 * sin(TAU * 0.61 * s + ph * 2.0)
		g1 += ag * (rng.randf_range(-1.0, 1.0) - g1)
		g2 += ag * (g1 - g2)
		raw[i] = hp * 0.5 * breathe + g2 * 1.6 * (0.6 + 0.4 * sin(TAU * 0.37 * s))
	# sputters: short bursts of louder hiss
	var t := 0.3
	while t < length + x - 0.3:
		var at := int(SR * t)
		var ln := int(SR * rng.randf_range(0.05, 0.18))
		var amp := rng.randf_range(0.15, 0.35)
		for j in ln:
			if at + j < n:
				var u := float(j) / ln
				raw[at + j] += rng.randf_range(-1.0, 1.0) * amp * sin(PI * u)
		t += rng.randf_range(0.5, 1.4)
	var xn := int(SR * x)
	var out := raw.slice(0, n - xn)
	for j in xn:
		var k := float(j) / xn
		out[j] = raw[j] * k + raw[n - xn + j] * (1.0 - k)
	return _normalize(out, 0.5)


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
	print("%s: %s (%.2f s)" % [sound_name, "ok" if err == OK else "error %d" % err, float(buf.size()) / SR])
