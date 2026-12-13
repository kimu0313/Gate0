extends SceneTree
## Synthesizes the records room's peeking figure whipping in behind the rack (Peeker; GDScript like gen_sfx_cloth.gd:
## no Python on every machine):
##   peek_swish   ~0.55 s: a fast close "샥" — a breathy rush of air through a band sweeping down (fast in, longer
##                tail), a dry scrape of skin and cloth along the rack's upright under it, and a faint knock of the
##                hand leaving the steel at the start
## Dry and close; the engine adds the room. Written to assets/audio/sfx; import after:
##   godot --headless --path . --script res://tools/gen_sfx_peek.gd
##   godot --headless --path . --import

const SR := 44100
const OUT := "res://assets/audio/sfx/"


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1103
	_save("peek_swish", _swish(rng))
	quit()


func _swish(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(SR * 0.55)
	var buf := PackedFloat32Array()
	buf.resize(n)
	# the rush: white noise through a state-variable band-pass whose centre sweeps 2.6 kHz -> 420 Hz
	var low := 0.0
	var band := 0.0
	for i in n:
		var t := float(i) / SR
		var u := t / 0.55
		var fc := lerpf(2600.0, 420.0, pow(u, 0.55))
		var f := 2.0 * sin(PI * fc / SR)
		var q := 0.55
		var x := rng.randf_range(-1.0, 1.0)
		var high := x - low - q * band
		band += f * high
		low += f * band
		var env := smoothstep(0.0, 0.045, t) * exp(-maxf(t - 0.05, 0.0) / 0.11)
		buf[i] += band * env * 1.4
	# the scrape: rough grain (sparse clicks) through a brighter band, mostly in the first 0.2 s
	var lp := 0.0
	var prev := 0.0
	for i in int(SR * 0.24):
		var t := float(i) / SR
		var g := 0.0
		if rng.randf() < 0.08:
			g = rng.randf_range(-1.0, 1.0)
		lp += (g - lp) * 0.35
		var hp := lp - prev
		prev = lp
		var env := smoothstep(0.0, 0.02, t) * (1.0 - smoothstep(0.08, 0.24, t))
		buf[i] += hp * env * 0.9
	# the knock: a short damped low tone with a click
	for i in int(SR * 0.08):
		var t := float(i) / SR
		buf[i] += (sin(TAU * 190.0 * t) * 0.5 + sin(TAU * 610.0 * t) * 0.18) * exp(-t / 0.018) * 0.35
	return _normalize(buf, 0.8)


func _normalize(buf: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var m := 0.0
	for v in buf:
		m = maxf(m, absf(v))
	if m > 0.0:
		for i in buf.size():
			buf[i] = buf[i] / m * peak
	# a few ms of fade at both ends
	var fade := int(SR * 0.004)
	for i in fade:
		var k := float(i) / fade
		buf[i] *= k
		buf[buf.size() - 1 - i] *= k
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
