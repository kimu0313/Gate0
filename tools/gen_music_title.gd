extends SceneTree
## The title screen's music (user, 2026-12-11: "음악도 공항 공포랑 어울리는 브금 넣어줘 게임 메인화면에서"): a 64 s
## seamless loop synthesised here — nothing recorded but the game's own boarding announcement. Writes
## assets/audio/sfx/title_dread_loop.wav (stereo, 32 kHz, 16-bit), its loudness matched to the old menu_music_loop.wav so
## Menu.MUSIC_DB still holds.
##   godot --headless --path . --script res://tools/gen_music_title.gd     then   godot --headless --path . --import
##
## An airport at night with nobody in it, in D minor, four chords of 16 s (Dm add9 → B♭maj7 → Gm with its ♭6 → A7♭9,
## which falls back into the Dm at the loop):
##   a low D drone (two voices beating against each other, its timbre slowly opening and closing; the A a fifth above
##   coming and going; a sub D) and the strip lights' 120 Hz hum;
##   a slow pad on the chords, every note two detuned voices;
##   the PA chime — D F A, a little flat, sagging as it rings — at 6 s, far off in a hall reverb; at 36 s it comes again
##   wrong (D F A♭, slower, flatter), and the boarding announcement follows from the ceiling speakers, slowed, thin
##   and repeated by the speakers further down the hall;
##   a jet going over far away (18–34 s) and another, further (50–62 s); the air handling's rumble; a door somewhere
##   (29.5 s, 58.5 s); a thin metallic shimmer over the third and fourth chords.
## The tonal layers, the noise, and the reverb are made at 8 kHz and brought up to 32 kHz; the chime and the voice are
## made at 32 kHz. Everything is laid into circular buffers (events wrap round), the drone's pitches are whole cycles a
## loop, the noise beds are crossfaded over the seam, and the reverb runs over the loop twice (the second pass, with
## the first's tail in it, is kept) — so the loop has no seam.

const SR := 32000
const LO := 8000
const LOOP := 64.0
const OUT := "res://assets/audio/sfx/title_dread_loop.wav"
const REF := "res://assets/audio/sfx/menu_music_loop.wav"
const VOICE := "res://assets/audio/voice/pa_v2_boarding_start.wav"
const TBL := 4096

var NL := int(LOOP * LO)
var N := int(LOOP * SR)
var lo_l := PackedFloat32Array()
var lo_r := PackedFloat32Array()
var send := PackedFloat32Array()        # mono, 8 kHz, into the reverb
var hi_l := PackedFloat32Array()        # 32 kHz dry: the chime, the voice
var hi_r := PackedFloat32Array()
var rng := RandomNumberGenerator.new()


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	rng.seed = 1987
	for a: PackedFloat32Array in [lo_l, lo_r, send]:
		a.resize(NL)
	for a: PackedFloat32Array in [hi_l, hi_r]:
		a.resize(N)
	_drone()
	_hum()
	_pads()
	_shimmer(34.0, 12.0, _hz(87), 0.010, -0.4)      # E♭6 over the Gm(♭6)
	_shimmer(50.0, 12.0, _hz(82) * 0.997, 0.009, 0.45)   # B♭5, a hair flat, over the A7♭9
	_rumble()
	_jet(18.0, 16.0, 240.0, 720.0, 0.11, -0.9, 0.9)
	_jet(50.0, 12.0, 190.0, 430.0, 0.06, 0.8, -0.2)
	_thud(29.5, 0.32, -0.5, 1.0)
	_thud(58.5, 0.16, 0.6, 1.2)
	# the chime: D5 F5 A5, then wrong: D5 F5 A♭5, slower, flatter
	var flat := pow(2.0, -28.0 / 1200.0)
	for k in 3:
		_bell(6.0 + k * 0.68, [_hz(74), _hz(77), _hz(81)][k] * flat, 0.2, 0.15, 0.9, 2.4, -18.0)
	var flatter := pow(2.0, -75.0 / 1200.0)
	for k in 3:
		_bell(36.0 + k * 0.95, [_hz(74), _hz(77), _hz(80)][k] * flatter, 0.19, 0.25, 1.0, 2.9, -45.0)
	_voice(38.9)
	print("layers %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	var rev := _reverb()
	print("reverb %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_mix_and_save(rev)
	print("done %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()


static func _hz(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


## A frequency that makes whole cycles over the loop (so a voice that runs the whole loop meets itself at the seam).
func _whole(f: float) -> float:
	return roundf(f * LOOP) / LOOP


## One cycle of the partials [[n, amp], …], peak 1.
static func _table(partials: Array) -> PackedFloat32Array:
	var t := PackedFloat32Array()
	t.resize(TBL)
	var peak := 0.0
	for i in TBL:
		var v := 0.0
		for p: Array in partials:
			v += float(p[1]) * sin(TAU * float(p[0]) * i / TBL)
		t[i] = v
		peak = maxf(peak, absf(v))
	for i in TBL:
		t[i] /= peak
	return t


# --------------------------------------------------------------------------------------------
# the tonal layers (8 kHz)

## The low D: two voices 1/8 Hz apart, each crossfading between a dark and a bright cycle at its own slow rate; the A
## a fifth above coming and going; a sub D.
func _drone() -> void:
	var dark := []
	var bright := []
	for n in range(1, 7):
		dark.append([n, 1.0 / n * exp(-0.35 * (n - 1))])
	for n in range(1, 13):
		bright.append([n, 1.0 / n * exp(-0.1 * (n - 1))])
	var td := _table(dark)
	var tb := _table(bright)
	var root := _whole(_hz(38))
	for v in 2:
		var f := root + (0.125 if v == 0 else -0.125)
		var inc := f * TBL / LO
		var ph := rng.randf() * TBL
		var gl := 0.85 if v == 0 else 0.55
		var gr := 0.55 if v == 0 else 0.85
		var k := 3 if v == 0 else 2                # the timbre's turns a loop
		var off := 0.0 if v == 0 else 1.7
		for i in NL:
			var t := float(i) / LO
			var m := 0.5 + 0.5 * sin(TAU * k * t / LOOP + off)
			var idx := int(ph) & (TBL - 1)
			var s := td[idx] * (1.0 - m) + tb[idx] * m * 0.8
			var a := 0.15 * (1.0 + 0.22 * sin(TAU * t / LOOP + off * 2.0))
			lo_l[i] += s * a * gl
			lo_r[i] += s * a * gr
			send[i] += s * a * 0.08
			ph += inc
			if ph >= TBL:
				ph -= TBL
	# the fifth (A2) and the sub (D1)
	var tf := _table([[1, 1.0], [2, 0.3], [3, 0.12]])
	for e: Array in [[_whole(_hz(45)), 0.06, 2, 0.95, 0.5], [_whole(_hz(26)), 0.11, 1, 0.3, 0.0]]:
		var inc: float = float(e[0]) * TBL / LO
		var ph := 0.0
		for i in NL:
			var t := float(i) / LO
			var a: float = float(e[1]) * (1.0 - float(e[3]) * (0.5 + 0.5 * cos(TAU * int(e[2]) * t / LOOP + float(e[4]))))
			var s := tf[int(ph) & (TBL - 1)] * a
			lo_l[i] += s
			lo_r[i] += s
			ph += inc
			if ph >= TBL:
				ph -= TBL


## The strip lights' hum, very low: 120 Hz and its harmonics (mains at 60 Hz), flickering in level.
func _hum() -> void:
	for i in NL:
		var t := float(i) / LO
		var a := 0.007 * (1.0 + 0.3 * sin(TAU * 5.0 * t / LOOP))
		var s := (sin(TAU * 120.0 * t) + 0.45 * sin(TAU * 240.0 * t) + 0.2 * sin(TAU * 360.0 * t)) * a
		lo_l[i] += s * 0.7
		lo_r[i] += s


## The pad: four chords of 16 s, each swelling in over 6 s from 3 s before its bar and out over 6 s into the next
## (the last runs round into the first). Every note two voices 5 cents apart, spread across.
func _pads() -> void:
	var tp := _table([[1, 1.0], [2, 0.16], [3, 0.11], [4, 0.04], [5, 0.035]])
	var chords := [[50, 57, 65, 76], [46, 53, 62, 69], [43, 50, 58, 63], [45, 52, 55, 61, 70]]
	for c in chords.size():
		var notes: Array = chords[c]
		for ni in notes.size():
			var pan := -0.7 + 1.4 * ni / maxf(1.0, notes.size() - 1.0)
			var f := _hz(int(notes[ni]))
			var amp := 0.05 * (0.75 if int(notes[ni]) > 72 else 1.0)
			for d: float in [-5.0, 5.0]:
				_tone(tp, f * pow(2.0, d / 1200.0), 16.0 * c - 3.0, 22.0, 6.0, 6.0, amp, clampf(pan + d * 0.04, -1.0, 1.0), 0.35)


## A tone from `table` at `f`, from `start` (s, wraps round the loop) for `length`, faded in and out (raised cosine),
## with a slow swell of its own; `send_amt` of it into the reverb.
func _tone(table: PackedFloat32Array, f: float, start: float, length: float, fin: float, fout: float, amp: float, pan: float, send_amt: float) -> void:
	var gl := cos((pan + 1.0) * PI * 0.25)
	var gr := sin((pan + 1.0) * PI * 0.25)
	var inc := f * TBL / LO
	var ph := rng.randf() * TBL
	var s0 := int(start * LO)
	var n := int(length * LO)
	var sw := rng.randf() * TAU
	for i in n:
		var t := float(i) / LO
		var e := 1.0
		if t < fin:
			e = 0.5 - 0.5 * cos(PI * t / fin)
		elif t > length - fout:
			e = 0.5 - 0.5 * cos(PI * (length - t) / fout)
		e *= 1.0 + 0.18 * sin(TAU * 0.11 * t + sw)
		var s := table[int(ph) & (TBL - 1)] * e * amp
		var j := posmod(s0 + i, NL)
		lo_l[j] += s * gl
		lo_r[j] += s * gr
		send[j] += s * send_amt
		ph += inc
		if ph >= TBL:
			ph -= TBL


## Two thin sines 3 Hz apart (a slow beat), high, swelling over `length`: something metal ringing a long way off.
func _shimmer(start: float, length: float, f: float, amp: float, pan: float) -> void:
	var gl := cos((pan + 1.0) * PI * 0.25)
	var gr := sin((pan + 1.0) * PI * 0.25)
	var s0 := int(start * LO)
	var n := int(length * LO)
	for i in n:
		var t := float(i) / LO
		var e := pow(sin(PI * t / length), 2.0)
		var s := (sin(TAU * f * t) + sin(TAU * (f + 3.1) * t)) * 0.5 * e * amp
		var j := posmod(s0 + i, NL)
		lo_l[j] += s * gl
		lo_r[j] += s * gr
		send[j] += s * 0.6


# --------------------------------------------------------------------------------------------
# noise (8 kHz)

## The air handling: brown noise, low-passed, each side its own, breathing slowly; crossfaded over the seam.
func _rumble() -> void:
	var xf := 2 * LO
	for side in 2:
		var buf := PackedFloat32Array()
		buf.resize(NL + xf)
		var b := 0.0
		var lp := 0.0
		for i in NL + xf:
			b = b * 0.996 + rng.randf_range(-1.0, 1.0) * 0.06
			lp += 0.09 * (b - lp)
			buf[i] = lp
		for i in NL:
			var v := buf[i]
			if i < xf:
				var w := float(i) / xf
				v = buf[i] * w + buf[NL + i] * (1.0 - w)
			var t := float(i) / LO
			v *= 0.2 * (1.0 + 0.3 * sin(TAU * 2.0 * t / LOOP + side))
			if side == 0:
				lo_l[i] += v
			else:
				lo_r[i] += v
			send[i] += v * 0.1


## A jet going over far away: noise through a band-pass that rises from `f0` to `f1` and back, swelling in and out,
## moving across from `p0` to `p1`.
func _jet(start: float, length: float, f0: float, f1: float, amp: float, p0: float, p1: float) -> void:
	var s0 := int(start * LO)
	var n := int(length * LO)
	var st := [[0.0, 0.0], [0.0, 0.0]]
	var lowb := [0.0, 0.0]
	var g := 0.0
	var a1 := 0.0
	var a2 := 0.0
	var a3 := 0.0
	var kq := 1.0 / 1.3
	for i in n:
		var t := float(i) / length / LO
		if i % 32 == 0:
			var fc := f0 + (f1 - f0) * pow(sin(PI * t), 2.0)
			g = tan(PI * fc / LO)
			a1 = 1.0 / (1.0 + g * (g + kq))
			a2 = g * a1
			a3 = g * a2
		var e := pow(sin(PI * t), 1.6) * amp
		var p := lerpf(p0, p1, t)
		var gl := cos((p + 1.0) * PI * 0.25)
		var gr := sin((p + 1.0) * PI * 0.25)
		var j := posmod(s0 + i, NL)
		for side in 2:
			var x := rng.randf_range(-1.0, 1.0)
			lowb[side] = lowb[side] * 0.995 + x * 0.05
			var ic: Array = st[side]
			var v3 := x - float(ic[1])
			var v1 := a1 * float(ic[0]) + a2 * v3
			var v2 := float(ic[1]) + a2 * float(ic[0]) + a3 * v3
			ic[0] = 2.0 * v1 - float(ic[0])
			ic[1] = 2.0 * v2 - float(ic[1])
			var s := (v1 * 0.8 + float(lowb[side]) * 0.9) * e
			if side == 0:
				lo_l[j] += s * gl
			else:
				lo_r[j] += s * gr
			send[j] += s * 0.25


## A heavy door shutting somewhere in the building: a falling sub thump and a dull knock, mostly reverb.
func _thud(start: float, amp: float, pan: float, send_amt: float) -> void:
	var gl := cos((pan + 1.0) * PI * 0.25)
	var gr := sin((pan + 1.0) * PI * 0.25)
	var s0 := int(start * LO)
	var n := int(4.0 * LO)
	var ph := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / LO
		var f := 38.0 + 16.0 * exp(-t / 0.15)
		ph += TAU * f / LO
		lp += 0.12 * (rng.randf_range(-1.0, 1.0) - lp)
		var s := (sin(ph) * exp(-t / 0.7) + lp * 2.2 * exp(-t / 0.07)) * (1.0 - exp(-t / 0.003)) * amp
		var j := posmod(s0 + i, NL)
		lo_l[j] += s * gl
		lo_r[j] += s * gr
		send[j] += s * send_amt


# --------------------------------------------------------------------------------------------
# 32 kHz: the chime and the voice

## One chime note: an FM bell (modulator 1.4 x, its brightness dying away) with a partial at 2.76 x, `decay` s,
## sagging `glide` cents as it rings.
func _bell(start: float, f: float, amp: float, pan: float, send_amt: float, decay: float, glide: float) -> void:
	var gl := cos((pan + 1.0) * PI * 0.25)
	var gr := sin((pan + 1.0) * PI * 0.25)
	var s0 := int(start * SR)
	var length := minf(decay * 3.2, 9.0)
	var n := int(length * SR)
	var c := glide * log(2.0) / 1200.0
	var pc := 0.0
	var pm := 0.0
	var pp := 0.0
	for i in n:
		var t := float(i) / SR
		var ft := f * (1.0 + c * t / length)
		pc += TAU * ft / SR
		pm += TAU * ft * 1.4 / SR
		pp += TAU * ft * 2.76 / SR
		var idx := 1.8 * exp(-t / 0.5) + 0.25
		var e := (1.0 - exp(-t / 0.004)) * exp(-t / decay)
		var s := (sin(pc + idx * sin(pm)) * e + 0.3 * sin(pp) * e * exp(-t / (decay * 0.3))) * amp
		var j := posmod(s0 + i, N)
		hi_l[j] += s * gl
		hi_r[j] += s * gr
		send[j >> 2] += s * send_amt * 0.25


## The boarding announcement from the ceiling speakers: read from the game's own clip, slowed and lowered, band-passed
## like a cheap horn speaker, a little overdriven, and repeated by speakers further down the hall.
func _voice(start: float) -> void:
	var src := _read_wav(VOICE)
	if src.is_empty():
		push_warning("no voice clip")
		return
	var data: PackedFloat32Array = src.data
	var rate: float = float(src.rate) / SR * 0.84
	var n := int(data.size() / rate)
	var dry := PackedFloat32Array()
	dry.resize(n)
	var hp := _svf(450.0, 0.75)
	var lp := _svf(2600.0, 0.75)
	var hs := [0.0, 0.0]
	var ls := [0.0, 0.0]
	for i in n:
		var p := i * rate
		var k := int(p)
		var fr := p - k
		var x := data[k] + (data[mini(k + 1, data.size() - 1)] - data[k]) * fr
		# high-pass then low-pass (state-variable, TPT)
		var v3 := x - float(hs[1])
		var v1 := float(hp[0]) * float(hs[0]) + float(hp[1]) * v3
		var v2 := float(hs[1]) + float(hp[1]) * float(hs[0]) + float(hp[2]) * v3
		hs[0] = 2.0 * v1 - float(hs[0])
		hs[1] = 2.0 * v2 - float(hs[1])
		var h := x - float(hp[3]) * v1 - v2
		v3 = h - float(ls[1])
		v1 = float(lp[0]) * float(ls[0]) + float(lp[1]) * v3
		v2 = float(ls[1]) + float(lp[1]) * float(ls[0]) + float(lp[2]) * v3
		ls[0] = 2.0 * v1 - float(ls[0])
		ls[1] = 2.0 * v2 - float(ls[1])
		var e := minf(1.0, minf(i / (0.25 * SR), (n - i) / (0.4 * SR)))
		dry[i] = tanh(v2 * 2.2) / 2.2 * e
	# the speakers: nearest first, then two further down the hall
	for sp: Array in [[0.0, 0.11, -0.3, 0.7], [0.13, 0.06, 0.5, 0.9], [0.29, 0.035, -0.75, 1.0]]:
		var gl := cos((float(sp[2]) + 1.0) * PI * 0.25)
		var gr := sin((float(sp[2]) + 1.0) * PI * 0.25)
		var s0 := int((start + float(sp[0])) * SR)
		for i in n:
			var s: float = dry[i] * float(sp[1])
			var j := posmod(s0 + i, N)
			hi_l[j] += s * gl
			hi_r[j] += s * gr
			send[j >> 2] += s * float(sp[3]) * 0.25


## TPT state-variable filter coefficients [a1, a2, a3, k] for `fc` at SR, damping `k` (1/Q).
static func _svf(fc: float, k: float) -> Array:
	var g := tan(PI * fc / SR)
	var a1 := 1.0 / (1.0 + g * (g + k))
	return [a1, g * a1, g * g * a1, k]


## A 16-bit PCM wav as {rate, channels, data (the first channel, -1..1)}.
static func _read_wav(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var b := f.get_buffer(f.get_length())
	var p := 12
	var rate := 0
	var ch := 1
	var out := PackedFloat32Array()
	while p + 8 <= b.size():
		var id := b.slice(p, p + 4).get_string_from_ascii()
		var size := b.decode_u32(p + 4)
		if id == "fmt ":
			ch = b.decode_u16(p + 10)
			rate = b.decode_u32(p + 12)
		elif id == "data":
			var frames := size / (2 * ch)
			out.resize(frames)
			for i in frames:
				out[i] = b.decode_s16(p + 8 + i * 2 * ch) / 32768.0
		p += 8 + size + (size & 1)
	return {"rate": rate, "channels": ch, "data": out}


# --------------------------------------------------------------------------------------------
## A dark hall reverb on the send (8 kHz): pre-delay, two diffusing all-passes, a four-line feedback delay network with
## a Hadamard mix and damping in the loop (RT60 ~5.5 s). Run over the loop twice; the second pass is kept, so the tail
## of the loop's end rings on into its start. Returns [left, right].
func _reverb() -> Array:
	var rt := 5.5
	var l0 := PackedFloat32Array()
	var l1 := PackedFloat32Array()
	var l2 := PackedFloat32Array()
	var l3 := PackedFloat32Array()
	l0.resize(1777)
	l1.resize(2129)
	l2.resize(2459)
	l3.resize(2851)
	var g0 := pow(10.0, -3.0 * 1777 / (LO * rt))
	var g1 := pow(10.0, -3.0 * 2129 / (LO * rt))
	var g2 := pow(10.0, -3.0 * 2459 / (LO * rt))
	var g3 := pow(10.0, -3.0 * 2851 / (LO * rt))
	var pre := PackedFloat32Array()
	pre.resize(400)
	var pp := 0
	var a0 := PackedFloat32Array()
	var a1 := PackedFloat32Array()
	a0.resize(225)
	a1.resize(341)
	var out_l := PackedFloat32Array()
	var out_r := PackedFloat32Array()
	out_l.resize(NL)
	out_r.resize(NL)
	var d0 := 0.0
	var d1 := 0.0
	var d2 := 0.0
	var d3 := 0.0
	var p0 := 0
	var p1 := 0
	var p2 := 0
	var p3 := 0
	var q0 := 0
	var q1 := 0
	var dc := 0.55
	for round_ in 2:
		for n in NL:
			var x := pre[pp]
			pre[pp] = send[n]
			pp = (pp + 1) % 400
			# diffusion
			var dd := a0[q0]
			var y := dd - 0.65 * x
			a0[q0] = x + 0.65 * y
			q0 = (q0 + 1) % 225
			x = y
			dd = a1[q1]
			y = dd - 0.65 * x
			a1[q1] = x + 0.65 * y
			q1 = (q1 + 1) % 341
			x = y
			var o0 := l0[p0]
			var o1 := l1[p1]
			var o2 := l2[p2]
			var o3 := l3[p3]
			var m0 := 0.5 * (o0 + o1 + o2 + o3)
			var m1 := 0.5 * (o0 - o1 + o2 - o3)
			var m2 := 0.5 * (o0 + o1 - o2 - o3)
			var m3 := 0.5 * (o0 - o1 - o2 + o3)
			d0 += dc * (m0 * g0 - d0)
			d1 += dc * (m1 * g1 - d1)
			d2 += dc * (m2 * g2 - d2)
			d3 += dc * (m3 * g3 - d3)
			l0[p0] = d0 + x
			l1[p1] = d1 - x
			l2[p2] = d2 + x
			l3[p3] = d3 - x
			p0 = (p0 + 1) % 1777
			p1 = (p1 + 1) % 2129
			p2 = (p2 + 1) % 2459
			p3 = (p3 + 1) % 2851
			if round_ == 1:
				out_l[n] = o0 + 0.5 * o2
				out_r[n] = o1 + 0.5 * o3
	return [out_l, out_r]


# --------------------------------------------------------------------------------------------
## Up to 32 kHz (linear, then a gentle low-pass for the images; the low-pass warmed up on the loop's last samples so
## it meets itself), the 32 kHz layers on top, a breath of tape hiss, the level matched to the old title music's
## (RMS), the peaks rounded off; saved.
func _mix_and_save(rev: Array) -> void:
	var rl: PackedFloat32Array = rev[0]
	var rr: PackedFloat32Array = rev[1]
	var wet := 0.55
	var out := PackedFloat32Array()
	out.resize(N * 2)
	var fl := 0.0
	var fr_ := 0.0
	var a := 0.5          # one-pole at 32 kHz ≈ 3.5 kHz
	var warm := 4096
	for round_ in 2:
		var from := N - warm if round_ == 0 else 0
		for n in range(from, N):
			var i := n >> 2
			var f := float(n & 3) * 0.25
			var i2 := i + 1 if i + 1 < NL else 0
			var vl := lo_l[i] + rl[i] * wet
			var vr := lo_r[i] + rr[i] * wet
			vl += (lo_l[i2] + rl[i2] * wet - vl) * f
			vr += (lo_r[i2] + rr[i2] * wet - vr) * f
			fl += a * (vl - fl)
			fr_ += a * (vr - fr_)
			if round_ == 1:
				out[n * 2] = fl + hi_l[n] + rng.randf_range(-1.0, 1.0) * 0.0025
				out[n * 2 + 1] = fr_ + hi_r[n] + rng.randf_range(-1.0, 1.0) * 0.0025
	# level: the old title music's RMS
	var ref := _read_wav_rms(REF)
	var sum := 0.0
	for v in out:
		sum += v * v
	var rms := sqrt(sum / out.size())
	var gain := ref / maxf(rms, 1e-6) if ref > 0.0 else 0.25 / maxf(rms, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(out.size() * 2)
	var peak := 0.0
	for i in out.size():
		var v := out[i] * gain
		var av := absf(v)
		if av > 0.7:
			v = signf(v) * (0.7 + 0.25 * tanh((av - 0.7) / 0.25))
		peak = maxf(peak, absf(v))
		bytes.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = true
	w.data = bytes
	var err := w.save_to_wav(ProjectSettings.globalize_path(OUT))
	print("%s: %s (%.1f s, rms %.4f -> ref %.4f, gain %.2f, peak %.3f)" % [OUT, "ok" if err == OK else "error %d" % err, LOOP, rms, ref, gain, peak])


## The RMS of a 16-bit wav (all channels).
static func _read_wav_rms(path: String) -> float:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return 0.0
	var b := f.get_buffer(f.get_length())
	var p := 12
	while p + 8 <= b.size():
		var id := b.slice(p, p + 4).get_string_from_ascii()
		var size := b.decode_u32(p + 4)
		if id == "data":
			var cnt := size / 2
			var sum := 0.0
			for i in range(0, cnt, 3):
				var v := b.decode_s16(p + 8 + i * 2) / 32768.0
				sum += v * v
			return sqrt(sum / (cnt / 3.0))
		p += 8 + size + (size & 1)
	return 0.0
