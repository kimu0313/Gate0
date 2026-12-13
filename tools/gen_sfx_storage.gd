extends SceneTree
## Synthesizes the B1 sounds of the baggage story (BaggageStory, BagStore, Ntt; GDScript like gen_sfx_bhs.gd: no Python
## on every machine):
##   printer_dot        a dot-matrix printer printing a few lines: the head's buzz across and back, the paper's step
##   locker_knock_1..3  someone knocking from inside a steel locker: knuckles on thin sheet steel, hollow and ringing
##   locker_scrape      a locker bank dragged a little on concrete: steel grinding, a judder, a stop
##   bag_rustle_loop    bags shifting against each other, seamless: nylon rubbing, zips ticking, a buckle now and then
##   bag_settle_1..3    a heap of bags settling: a soft thump, a slither, a zip pull
## Dry and close; the engine adds the room. Written to assets/audio/sfx; import after:
##   godot --headless --path . --script res://tools/gen_sfx_storage.gd
##   godot --headless --path . --import

const SR := 44100
const OUT := "res://assets/audio/sfx/"


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23170
	_save("printer_dot", _printer(rng))
	for k in 3:
		_save("locker_knock_%d" % (k + 1), _knock(rng, k))
	_save("locker_scrape", _scrape(rng))
	_save("bag_rustle_loop", _rustle(rng, 4.0, true))
	for k in 3:
		_save("bag_settle_%d" % (k + 1), _settle(rng, k))
	quit()


static func _lp(state: Array, x: float, cutoff: float) -> float:
	var a := 1.0 - exp(-TAU * cutoff / SR)
	state[0] += (x - state[0]) * a
	return state[0]


## The head buzzing across a line (each dot a click on a 1.6 kHz carrier), the carriage returning, the paper stepping.
func _printer(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var length := 3.4
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := [0.0]
	var line := 0.62
	for i in n:
		var s := float(i) / SR
		var k := fmod(s, line)
		var v := 0.0
		if k < 0.48:
			# dots: a fast pulse train, its density wandering with the characters
			var dot := fmod(s * 1650.0, 1.0)
			var dense := 0.5 + 0.5 * sin(s * 37.0 + floorf(s / line) * 2.1) * sin(s * 11.0)
			if dot < 0.18 and rng.randf() < 0.55 + 0.4 * dense:
				v += rng.randf_range(-1.0, 1.0) * 0.9
			v += sin(TAU * 1650.0 * s) * 0.08 * dense
		elif k < 0.56:
			# the paper's step motor: a short whirr
			v += sin(TAU * 310.0 * s) * 0.35 * sin(PI * (k - 0.48) / 0.08)
			v += rng.randf_range(-1.0, 1.0) * 0.08
		v += rng.randf_range(-1.0, 1.0) * 0.015
		out[i] = _lp(lp, v, 5200.0) * minf(1.0, s / 0.02) * minf(1.0, (length - s) / 0.1)
	return _normalize(out, 0.7)


## Two or three knocks from the inside of a thin steel box: a dull knuckle thud, the panel's ring (a few modes, slowly
## dying), a rattle of the door in its frame.
func _knock(rng: RandomNumberGenerator, variant: int) -> PackedFloat32Array:
	var hits: Array = [[0.0, 0.32, 0.6], [0.0, 0.24], [0.0, 0.5, 0.74]][variant]
	var length := float(hits[hits.size() - 1]) + 0.9
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var modes := [[183.0, 1.0, 9.0], [297.0, 0.6, 12.0], [431.0, 0.45, 16.0], [612.0, 0.3, 22.0], [889.0, 0.18, 30.0]]
	for h: float in hits:
		var gain := rng.randf_range(0.75, 1.0)
		var tune := rng.randf_range(0.96, 1.04)
		var start := int(h * SR)
		var lp := [0.0]
		for i in range(start, n):
			var t := float(i - start) / SR
			var v := 0.0
			# the knuckle: a low thud of filtered noise, 20 ms
			if t < 0.03:
				v += _lp(lp, rng.randf_range(-1.0, 1.0), 900.0) * (1.0 - t / 0.03) * 2.2
			for m: Array in modes:
				v += sin(TAU * float(m[0]) * tune * t) * float(m[1]) * exp(-t * float(m[2]))
			# the door rattling in its frame just after
			if t > 0.02 and t < 0.09 and rng.randf() < 0.08:
				v += rng.randf_range(-1.0, 1.0) * 0.6 * (1.0 - (t - 0.02) / 0.07)
			out[i] += v * gain * 0.5
	return _normalize(out, 0.85)


## A steel locker bank shoved along concrete: grinding noise through a band of resonances, juddering, then still.
func _scrape(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var length := 1.9
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := [0.0]
	var lp2 := [0.0]
	var ph := 0.0
	for i in n:
		var s := float(i) / SR
		var env := smoothstep(0.0, 0.08, s) * (1.0 - smoothstep(1.25, 1.55, s))
		var judder := 0.55 + 0.45 * sin(TAU * 13.0 * s + sin(TAU * 3.1 * s) * 2.0)
		var grit := rng.randf_range(-1.0, 1.0)
		var body := _lp(lp, grit, 1400.0) - _lp(lp2, grit, 220.0)
		ph += TAU * (96.0 + 18.0 * sin(TAU * 2.3 * s)) / SR
		var squeal := sin(ph * 7.0) * 0.12 * judder
		var v := (body * 1.6 + squeal + sin(ph) * 0.25) * env * judder
		# the stop: a heavy knock as it settles
		var t := s - 1.52
		if t > 0.0:
			v += (sin(TAU * 74.0 * t) * 1.2 + sin(TAU * 211.0 * t) * 0.4) * exp(-t * 14.0)
		out[i] = v
	return _normalize(out, 0.8)


## Bags rubbing and shifting: nylon/cordura rustle (band-limited noise in slow swells), zip teeth ticking, a buckle's
## clink now and then. `loop`: its ends cross-faded so it repeats seamlessly.
func _rustle(rng: RandomNumberGenerator, length: float, loop: bool) -> PackedFloat32Array:
	var n := int(SR * length)
	var out := PackedFloat32Array()
	out.resize(n)
	var hp := [0.0]
	var lp := [0.0]
	var swell_ph := rng.randf() * TAU
	var next_zip := 0.2
	var zip_end := 0.0
	var next_clink := 1.3
	for i in n:
		var s := float(i) / SR
		var swell := 0.35 + 0.65 * pow(0.5 + 0.5 * sin(TAU * s / length * 3.0 + swell_ph) * sin(TAU * s / length * 5.0), 1.5)
		var w := rng.randf_range(-1.0, 1.0)
		var band := _lp(lp, w, 3800.0) - _lp(hp, w, 600.0)
		var v := band * swell * 0.9
		if s > next_zip:
			zip_end = s + rng.randf_range(0.15, 0.4)
			next_zip = s + rng.randf_range(0.6, 1.4)
		if s < zip_end and fmod(s * rng.randf_range(160.0, 220.0), 1.0) < 0.12:
			v += rng.randf_range(-1.0, 1.0) * 0.5
		var t := s - next_clink
		if t > 0.0:
			v += sin(TAU * 2350.0 * t) * 0.35 * exp(-t * 40.0) + sin(TAU * 3720.0 * t) * 0.2 * exp(-t * 60.0)
			if t > 0.15:
				next_clink = s + rng.randf_range(1.1, 2.2)
		out[i] = v
	if loop:
		var xf := int(SR * 0.35)
		for i in xf:
			var a := float(i) / xf
			out[i] = out[i] * a + out[n - xf + i] * (1.0 - a)
		out.resize(n - xf)
	return _normalize(out, 0.55)


## A heap of luggage settling: a soft heavy thump, a slither of fabric, a zip's pull.
func _settle(rng: RandomNumberGenerator, variant: int) -> PackedFloat32Array:
	var length := 1.2
	var n := int(SR * length)
	var out := _rustle(rng, length, false)
	var lp := [0.0]
	var at: float = [0.05, 0.0, 0.18][variant]
	for i in n:
		var s := float(i) / SR
		out[i] *= 0.5 * (1.0 - smoothstep(0.4, 1.1, s))
		var t := s - at
		if t > 0.0:
			var thud := _lp(lp, rng.randf_range(-1.0, 1.0), 260.0) * 4.0 + sin(TAU * 62.0 * t) * 0.9
			out[i] += thud * exp(-t * 11.0)
	return _normalize(out, 0.8)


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
