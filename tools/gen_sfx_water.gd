extends SceneTree
## Synthesizes the cleaning closet's tap (GDScript like gen_sfx_cloth.gd: no Python on every machine):
##   tap_water_loop  ~3.2 s, seamless: tap water falling into a steel sink — a band of splashing hiss that flutters,
##                   many small bubbles popping, the basin's dull drum under it
##   tap_on          ~0.7 s: the lever's squeak, the water gushing in
##   tap_off         ~0.9 s: the lever's squeak, the stream cut, a few drips
## Dry and close; the engine adds the room. Written to assets/audio/sfx; import after:
##   godot --headless --path . --script res://tools/gen_sfx_water.gd
##   godot --headless --path . --import

const SR := 44100
const OUT := "res://assets/audio/sfx/"


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	_save("tap_water_loop", _loop(rng, 3.2))
	_save("tap_on", _on(rng))
	_save("tap_off", _off(rng))
	quit()


## `secs` of running water into a steel basin; `fade` extra rendered and folded back onto the start so the loop has no seam.
func _water(rng: RandomNumberGenerator, n: int, gain_env := PackedFloat32Array()) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var hp := 0.0
	var prev := 0.0
	var am := 0.5
	var y1 := 0.0
	var y2 := 0.0
	var w0 := TAU * 185.0 / SR
	var rr := 0.9965
	for i in n:
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.5
		lp2 += (lp - lp2) * 0.62
		hp = 0.985 * (hp + lp2 - prev)
		prev = lp2
		am += (rng.randf() - am) * 0.0025
		var hiss := hp * (0.45 + 0.75 * am)
		# the basin's drum, rung by the splashing
		var y := 2.0 * rr * cos(w0) * y1 - rr * rr * y2 + hiss * 0.02
		y2 = y1
		y1 = y
		var g := 1.0 if gain_env.is_empty() else gain_env[i]
		buf[i] = (hiss * 0.5 + y * 0.025) * g      # (the resonator rings ~300x its input: kept ~12 dB under the hiss)
	# bubbles: short sine chirps rising in pitch as they pop
	var count := int(float(n) / SR * 90.0)
	for k in count:
		var at := rng.randi_range(0, n - 1)
		var f0 := rng.randf_range(450.0, 2400.0)
		var dur := int(rng.randf_range(0.008, 0.035) * SR)
		var amp := rng.randf_range(0.04, 0.2) * (1.0 if gain_env.is_empty() else gain_env[at])
		var ph := 0.0
		for i in dur:
			if at + i >= n:
				break
			var t := float(i) / SR
			ph += TAU * f0 * (1.0 + t * 30.0) / SR
			buf[at + i] += sin(ph) * amp * exp(-float(i) / (dur * 0.3))
	return buf


func _loop(rng: RandomNumberGenerator, secs: float) -> PackedFloat32Array:
	var n := int(SR * secs)
	var fade := int(SR * 0.3)
	var buf := _water(rng, n + fade)
	for i in fade:
		var t := float(i) / fade
		buf[i] = buf[i] * sqrt(t) + buf[n + i] * sqrt(1.0 - t)
	buf.resize(n)
	return _normalize(buf, 0.55)


## The lever's squeak: a short wavering tone with a scrape of noise.
func _squeak(rng: RandomNumberGenerator, buf: PackedFloat32Array, at: int, f0: float, f1: float, secs: float, amp: float) -> void:
	var dur := int(secs * SR)
	var ph := 0.0
	for i in dur:
		if at + i >= buf.size():
			break
		var t := float(i) / dur
		var f := lerpf(f0, f1, t) * (1.0 + 0.03 * sin(t * 90.0))
		ph += TAU * f / SR
		var env := sin(PI * t) * (0.6 + 0.4 * sin(t * 47.0))
		buf[at + i] += (sin(ph) * 0.6 + sin(ph * 2.01) * 0.25 + rng.randf_range(-1.0, 1.0) * 0.15) * env * amp


func _on(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(SR * 0.7)
	var env := PackedFloat32Array()
	env.resize(n)
	for i in n:
		var t := float(i) / SR
		env[i] = clampf((t - 0.12) / 0.12, 0.0, 1.0) * (1.0 - smoothstep(0.5, 0.7, t)) * (1.0 + 0.35 * exp(-(t - 0.2) * 12.0))
	var buf := _water(rng, n, env)
	_squeak(rng, buf, int(0.0 * SR), 700.0, 980.0, 0.13, 0.25)
	return _normalize(buf, 0.6)


func _off(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(SR * 0.9)
	var env := PackedFloat32Array()
	env.resize(n)
	for i in n:
		var t := float(i) / SR
		env[i] = 1.0 - smoothstep(0.06, 0.2, t)
	var buf := _water(rng, n, env)
	_squeak(rng, buf, int(0.02 * SR), 950.0, 720.0, 0.12, 0.25)
	# a few drips into the bowl
	for d: Array in [[0.38, 1500.0, 0.35], [0.61, 1750.0, 0.25], [0.83, 1380.0, 0.18]]:
		var at := int(float(d[0]) * SR)
		var ph := 0.0
		for i in int(0.05 * SR):
			if at + i >= n:
				break
			var t := float(i) / SR
			ph += TAU * float(d[1]) * (1.0 + t * 18.0) / SR
			buf[at + i] += sin(ph) * float(d[2]) * exp(-t / 0.012)
	return _normalize(buf, 0.55)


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
