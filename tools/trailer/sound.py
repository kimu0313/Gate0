"""The teasers' sound: music and drums synthesised here, the game's own recordings, the narration in trailers/_work/audio.
blender -b --factory-startup --python tools/trailer/sound.py -- a|b   (Blender's Python has numpy and aud)"""
import glob, os, sys, wave
import aud
import numpy as np

SR = 48000
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
WORK = os.path.join(ROOT, "trailers", "_work")
rng = np.random.default_rng(1987)
_cache = {}


def load(name):
    """A recording as (n, 2) floats at SR."""
    if name in _cache:
        return _cache[name]
    hits = [f for d in ("assets/audio/sfx", "assets/audio/voice", "trailers/_work/audio") for f in glob.glob(os.path.join(ROOT, d, name + ".*")) if not f.endswith(".import")]
    s = aud.Sound(hits[0])
    x, sr = s.data().astype(np.float64), int(s.specs[0])
    x = x[: sr * 30]
    if x.shape[1] == 1:
        x = np.repeat(x, 2, axis=1)
    if sr != SR:
        n = int(len(x) * SR / sr)
        f = np.fft.rfft(x, axis=0)
        g = np.zeros((n // 2 + 1, 2), complex)
        m = min(len(f), len(g))
        g[:m] = f[:m]
        x = np.fft.irfft(g, n, axis=0) * n / len(x)
    _cache[name] = x
    return x


def speed(x, rate):
    """Played faster or slower, pitch and all; `rate` a number or a curve over the output."""
    if np.isscalar(rate):
        pos = np.arange(int(len(x) / rate)) * rate
    else:
        pos = np.cumsum(rate)
        pos = pos[pos < len(x) - 1]
    return np.stack([np.interp(pos, np.arange(len(x)), x[:, c]) for c in range(2)], axis=1)


def band(x, lo=0.0, hi=24000.0, order=3):
    f = np.fft.rfft(x, axis=0)
    w = np.fft.rfftfreq(len(x), 1 / SR)
    g = np.ones(len(w))
    if lo > 0:
        g *= 1 / np.sqrt(1 + (lo / np.maximum(w, 1e-3)) ** (2 * order))
    if hi < 24000:
        g *= 1 / np.sqrt(1 + (w / hi) ** (2 * order))
    return np.fft.irfft(f * (g[:, None] if x.ndim == 2 else g), len(x), axis=0)


def room(x, sec, wet, dark=3500.0, dry=1.0, pre=0.012):
    n = int(sec * SR)
    ir = rng.standard_normal((n, 2)) * np.exp(-6.9 * np.arange(n) / n)[:, None]
    ir = band(ir, 120, dark, 2)
    ir /= np.sqrt((ir ** 2).sum(axis=0))
    m = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, m, axis=0) * np.fft.rfft(ir, m, axis=0), m, axis=0)
    y = np.roll(y, int(pre * SR), axis=0) * wet
    y[: len(x)] += x * dry
    return y


def fade(x, a=0.004, b=0.02):
    x = x.copy()
    i, j = min(int(a * SR), len(x)), min(int(b * SR), len(x))
    if i:
        x[:i] *= np.linspace(0, 1, i)[:, None]
    if j:
        x[-j:] *= np.linspace(1, 0, j)[:, None]
    return x


def cut(name, start=0.0, dur=None, rate=1.0):
    x = load(name)[int(start * SR):]
    if rate != 1.0:
        x = speed(x, rate)
    return x if dur is None else x[: int(dur * SR)]


def loop(name, dur, start=0.0, rate=1.0):
    x = load(name)
    if rate != 1.0:
        x = speed(x, rate)
    n, i = int(dur * SR), int(start * SR)
    return np.take(x, (np.arange(n) + i) % len(x), axis=0)


def put(mix, x, t, db=0.0, pan=0.0):
    i = int(t * SR)
    if i < 0:
        x, i = x[-i:], 0
    x = x[: max(len(mix) - i, 0)]
    g = 10 ** (db / 20) * np.array([np.sqrt(1 - pan), np.sqrt(1 + pan)])
    mix[i: i + len(x)] += x * g


def st(x):
    return np.stack([x, x], axis=1)


def tt(dur):
    return np.arange(int(dur * SR)) / SR


def hz(note):
    names = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    n = names[note[0]] + (1 if "#" in note else -1 if "b" in note else 0)
    return 440.0 * 2 ** ((n + 12 * (int(note[-1]) + 1) - 69) / 12)


# ---------------------------------------------------------------- instruments
def glock(f, dur=0.7):
    t = tt(dur)
    return st((np.sin(2 * np.pi * f * t + 1.6 * np.sin(2 * np.pi * f * 3.5 * t) * np.exp(-t * 9)) * np.exp(-t * 5.5) + 0.3 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 14)) * 0.5)


def brass(f, dur):
    t = tt(dur)
    e = np.minimum(t / 0.02, 1) * np.minimum((dur - t) / 0.05, 1)
    out = 0
    for d in (-0.004, 0.0, 0.005):
        out = out + np.sin(2 * np.pi * f * (1 + d) * t + 2.2 * np.exp(-t * 6) * np.sin(2 * np.pi * f * (1 + d) * t))
    return st(out / 3 * e * 0.5)


def bass(f, dur):
    t = tt(dur)
    return st(np.tanh(2.2 * np.sin(2 * np.pi * f * t + 1.1 * np.exp(-t * 12) * np.sin(2 * np.pi * 2 * f * t))) * np.exp(-t * 3) * np.minimum((dur - t) / 0.02, 1) * 0.6)


def musicbox(f, dur=2.2, bend=0.0):
    t = tt(dur)
    f2 = f * (1 + bend * np.sin(2 * np.pi * 0.7 * t + f) * 0.012)
    ph = 2 * np.pi * np.cumsum(f2) / SR
    x = np.sin(ph) * np.exp(-t * 3.2) + 0.45 * np.sin(ph * 2.76) * np.exp(-t * 7) + 0.25 * np.sin(ph * 5.4) * np.exp(-t * 16)
    x[: int(0.012 * SR)] += rng.standard_normal(int(0.012 * SR)) * 0.12 * np.linspace(1, 0, int(0.012 * SR))
    return st(x * 0.45)


def kick(low=48.0, dur=0.45, top=160.0):
    t = tt(dur)
    return st(np.tanh(1.8 * np.sin(2 * np.pi * (low * t + (top - low) / 28 * (1 - np.exp(-t * 28)))) * np.exp(-t * 8)) * 0.8)


def snare(dur=0.22):
    t = tt(dur)
    n = band(rng.standard_normal((len(t), 2)), 1200, 9000)
    return n * np.exp(-t * 17)[:, None] * 0.55 + st(np.sin(2 * np.pi * 190 * t) * np.exp(-t * 26) * 0.4)


def hat(dur=0.06):
    t = tt(dur)
    return band(rng.standard_normal((len(t), 2)), 7000) * np.exp(-t * 70)[:, None] * 0.35


def taiko(power=1.0):
    t = tt(1.3)
    body = np.sin(2 * np.pi * (52 * t + 2.6 * (1 - np.exp(-t * 20)))) * np.exp(-t * 5.2)
    skin = band(rng.standard_normal((len(t), 2)), 90, 900) * np.exp(-t * 20)[:, None]
    return np.tanh((st(body) * 1.5 + skin * 0.9) * power)


def boom(dur=3.0, f=38.0):
    t = tt(dur)
    x = np.sin(2 * np.pi * (f * t + 2.4 * (1 - np.exp(-t * 9)))) * np.exp(-t * 1.9)
    return np.tanh(st(x) * 1.7 + band(rng.standard_normal((len(t), 2)), 40, 260) * np.exp(-t * 6)[:, None] * 0.8)


def drone(dur, freqs, seed=0, bright=700.0):
    t = tt(dur)
    r = np.random.default_rng(seed)
    out = np.zeros((len(t), 2))
    for f in freqs:
        for c in range(2):
            for d in (-0.35, 0.0, 0.4):
                saw = ((f + d + 0.1 * c) * t + r.random()) % 1.0 * 2 - 1
                out[:, c] += saw * (0.6 + 0.4 * np.sin(2 * np.pi * (0.07 + 0.05 * r.random()) * t + r.random() * 6))
    return band(out, 28, bright, 2) / (len(freqs) * 3)


def scrape(dur, f0, f1, seed=0):
    """Bowed strings sliding: a cluster rising to the cut."""
    t = tt(dur)
    r = np.random.default_rng(seed)
    out = np.zeros((len(t), 2))
    for i in range(9):
        f = f0 * (f1 / f0) ** (t / dur) * 2 ** (r.uniform(-0.16, 0.16)) * (1 + 0.006 * np.sin(2 * np.pi * r.uniform(5, 8) * t + i))
        ph = np.cumsum(f) / SR + r.random()
        out[:, i % 2] += (ph % 1.0) * 2 - 1
    return band(out, 300, 6500, 2) * ((t / dur) ** 1.6)[:, None] * 0.22


def snow(dur, lo=500, hi=9000):
    return band(rng.standard_normal((int(dur * SR), 2)), lo, hi) * 0.4


def pa(x, wet=0.55, sec=2.6):
    """Out of a horn speaker down a hall."""
    x = np.tanh(band(x, 420, 3000) * 3.2) * 0.5
    return room(x, sec, wet, 2600, 0.6)


def finish(mix, name, ceiling=0.89, drive=1.0):
    mix = band(mix, 24, 20000, 2) * drive
    # a limiter: the gain follows the loudest 5 ms, back in 120 ms
    peak = np.abs(mix).max(axis=1)
    k = int(0.005 * SR)
    pad = np.pad(peak, (k, k))
    hold = np.max(np.lib.stride_tricks.sliding_window_view(pad, 2 * k + 1), axis=1)[: len(peak)] if len(peak) < 3e6 else peak
    want = np.minimum(1.0, ceiling / np.maximum(hold, 1e-9))
    g = np.empty_like(want)
    rel, cur = np.exp(-1 / (0.12 * SR)), 1.0
    step = 48                                      # (in blocks of 1 ms)
    for i in range(0, len(want), step):
        w = want[i: i + step].min()
        cur = min(w, 1 - (1 - cur) * rel ** step)
        g[i: i + step] = cur
    g = np.convolve(g, np.ones(k) / k, mode="same")
    mix = np.clip(mix * g[:, None], -ceiling, ceiling)
    path = os.path.join(WORK, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((mix * 32767).astype("<i2").tobytes())
    q = [20 * np.log10(np.sqrt((mix[i: i + SR] ** 2).mean()) + 1e-6) for i in range(0, len(mix), SR)]
    print("[sound] %s %.2f s peak %.2f rms per s: %s" % (name, len(mix) / SR, np.abs(mix).max(), " ".join("%d" % v for v in q)))


F = 1 / 30.0

# ---------------------------------------------------------------- 1 · the promotional film
MELODY = [("E5", 0, .5), ("G5", .5, .5), ("C6", 1, .75), ("G5", 1.75, .25), ("A5", 2, .5), ("G5", 2.5, .5), ("E5", 3, 1),
          ("F5", 4, .5), ("A5", 4.5, .5), ("C6", 5, .75), ("A5", 5.75, .25), ("B5", 6, .5), ("A5", 6.5, .5), ("G5", 7, 1),
          ("E5", 8, .5), ("G5", 8.5, .5), ("C6", 9, .75), ("G5", 9.75, .25), ("A5", 10, .5), ("B5", 10.5, .5), ("C6", 11, .5), ("D6", 11.5, .5),
          ("E6", 12, 1), ("C6", 13, 1), ("G5", 14, .5), ("A5", 14.5, .5), ("B5", 15, 1), ("C6", 16, 2)]
CHORDS = [("C3", "E4", "G4", "C5"), ("A2", "E4", "A4", "C5"), ("F2", "F4", "A4", "C5"), ("G2", "D4", "G4", "B4")]


def jingle(beat=0.45, bars=5):
    m = np.zeros((int((bars * 4 + 2) * beat * SR), 2))
    for n, b, d in MELODY:
        put(m, glock(hz(n) * 2, 0.8), b * beat, -8)
        put(m, brass(hz(n), d * beat * 0.95), b * beat, -9)
    for h in range(bars * 2):
        ch = CHORDS[h % 4]
        for b in range(2):
            at = (h * 2 + b) * beat
            for n in ch[1:]:
                put(m, brass(hz(n), beat * 0.32), at + beat * 0.5, -17, 0.35)
            put(m, bass(hz(ch[0]), beat * 0.45), at, -8)
            put(m, bass(hz(ch[0]) * (1.5 if b else 2), beat * 0.45), at + beat * 0.5, -10)
            put(m, kick(), at, -8)
            put(m, hat(), at, -14)
            put(m, hat(), at + beat * 0.5, -11)
            if b:
                put(m, snare(), at, -9)
    return m


def film_a():
    N = 870 * F
    mix = np.zeros((int(N * SR), 2))
    # ---- the commercial (one tape: the song and the man on it slow down together)
    tape = jingle() * 0.62
    say = np.zeros_like(tape)
    put(say, band(cut("ad1"), 180, 7000), 0.12, 7.5)
    put(say, band(cut("ad2"), 180, 7000), 3.62, 7.0)
    e = np.convolve(np.abs(say).max(axis=1), np.ones(4800) / 4800, mode="same")
    tape *= (1 - 0.6 * np.clip(e * 9, 0, 1))[:, None]
    tape = tape + say
    n = int(8.2 * SR)
    t = np.arange(n) / SR
    k = np.clip((t - 6.3) / 1.9, 0, 1)
    rate = 1 + 0.004 * np.sin(2 * np.pi * 0.9 * t) + 0.0015 * np.sin(2 * np.pi * 7.3 * t) - 0.78 * k ** 0.8 + 0.2 * k * np.sin(2 * np.pi * 3.1 * t)
    tape = speed(tape, np.maximum(rate, 0.12))[:n]
    tape = np.tanh(band(tape, 140, 6800, 2) * 1.5) * 0.62
    put(mix, fade(tape, 0.01, 0.004), 0.0, 0)
    put(mix, fade(snow(8.2, 1500, 9000), 0.01, 0.004), 0.0, -31)
    for at, rt, db in ((6.42, 1.0, 6), (7.0, 0.78, 8), (7.6, 0.55, 11)):
        x = np.tanh(band(cut("kkut", 0.12, 0.6, rt)[: int(0.6 / rt * SR)], 160, 3800) * 3.0) * 0.45
        put(mix, fade(x[: int((8.2 - at) * SR)], 0.004, 0.004), at, db - 4)
    grow = snow(1.9, 300, 7000) * (np.linspace(0, 1, int(1.9 * SR)) ** 2)[:, None]
    put(mix, fade(grow, 0.0, 0.003), 6.3, -9)
    for at in (6.55, 7.15, 7.7):
        put(mix, fade(cut("glitch", 0, 0.4)), at, -13)
    put(mix, fade(drone(1.9, (41.2, 43.6), 3, 260) * (np.linspace(0, 1, int(1.9 * SR)) ** 1.5)[:, None], 0, 0.004), 6.3, 5)
    # ---- what happened
    put(mix, boom(3.2), 8.4, -1)
    put(mix, room(taiko(1.4), 2.2, 0.5), 9.13, -3)
    put(mix, fade(drone(11.0, (36.7, 55.0, 73.4, 77.8), 5, 330), 1.5, 0.3), 8.6, -7)
    # the hall wakes
    for i, at in enumerate((0.2, 0.67, 1.13, 1.6)):
        put(mix, room(cut("switch_heavy"), 2.4, 0.9, 3000), 10.2 + at, 2 + i, (-0.3, 0.3, -0.15, 0.1)[i])
        put(mix, room(taiko(0.8), 1.8, 0.5, 1800), 10.2 + at, -10 + i)
    put(mix, fade(loop("hum_light_loop", 3.6), 1.2, 0.2), 10.4, -16)
    put(mix, fade(cut("bhs_motor_start", 0, 2.2), 0.01, 0.3), 12.45, -8)
    put(mix, fade(loop("bhs_conveyor_loop", 2.6), 0.5, 0.5), 12.6, -9)
    # the jingle, as a music box, in the minor and out of true
    slow = 0.52
    low = {"E": "Eb", "A": "Ab", "B": "Bb"}
    box = np.zeros((int(9.0 * SR), 2))
    for nt, b, d in MELODY[:15]:
        nn = low.get(nt[0], nt[0]) + nt[-1]
        if b * slow < 7.6:
            put(box, musicbox(hz(nn) * (0.94 if b > 5 else 1.0), 2.2, 1.0), b * slow + rng.uniform(-0.012, 0.03), -6 - rng.uniform(0, 3), rng.uniform(-0.25, 0.25))
    put(mix, fade(room(band(box, 200, 5200), 2.8, 0.5, 4000), 0.01, 0.5)[: int(7.9 * SR)], 11.1, -7)
    # the camera
    put(mix, fade(loop("radio_static_loop", 1.4), 0.004, 0.004), 13.6, -15)
    put(mix, cut("glitch", 0, 0.15), 13.6, -12)
    put(mix, room(cut("bone_crack_1"), 1.4, 0.35), 14.65, 1)
    put(mix, room(cut("bone_crack_2"), 1.4, 0.35), 14.78, -2)
    # the torch
    put(mix, fade(loop("breath_loop", 4.0), 0.3, 0.05), 15.0, -7)
    for i in range(6):
        put(mix, cut("heartbeat_loop", 0, 0.9), 15.0 + i * 0.68, -9 + i)
    for i, (off, on) in enumerate(((36, 42), (62, 67), (84, 88), (100, 103))):
        put(mix, cut("ui_click", 0, 0.1), 15 + off * F, 2)
        put(mix, fade(cut("bag_rustle_loop", 0.3 * i, (on - off) * F + 0.25), 0.01, 0.12), 15 + off * F, -5 + 2 * i, 0.15)
        put(mix, cut("ui_click", 0, 0.1), 15 + on * F, 2)
        hit = scrape(0.9, 620 + 160 * i, 560 + 160 * i, i)[::-1]
        put(mix, room(hit, 1.6, 0.5, 5000), 15 + on * F, -6 + 2.6 * i)
        put(mix, taiko(0.9), 15 + on * F, -11 + 3 * i)
    put(mix, cut("ui_click", 0, 0.1), 15 + 113 * F, 2)
    put(mix, fade(scrape(3.8, 180, 900, 11), 0.2, 0.004), 15.0, -9)
    # do not look away
    put(mix, boom(1.6, 42), 19.0, -4)
    put(mix, fade(room(load("door_slam"), 1.6, 0.7)[::-1][-int(1.0 * SR):], 0.3, 0.004), 19.0, -7)
    put(mix, cut("creature_croak_1"), 19.15, -10)
    # ---- the chase: 150 a minute
    z, bt = 20.0, 0.4
    for i in range(10):
        put(mix, room(taiko(1.7), 1.1, 0.28, 3000), z + i * bt, -2.5)
        put(mix, snare(0.3), z + i * bt + 0.2, -13)
        for j in range(4):
            put(mix, hat(), z + i * bt + j * 0.1, -13 - 3 * (j % 2))
        for j in range(2):
            f = hz(("D2", "D2", "Eb2", "D2", "F2", "Eb2", "D2", "Ab2", "D2", "Eb2")[i])
            tb = tt(0.19)
            b = np.tanh(5 * np.sin(2 * np.pi * f * tb + 2 * np.sin(2 * np.pi * f * 0.5 * tb))) * np.exp(-tb * 6)
            put(mix, band(st(b), 40, 1900, 2) * 0.5, z + i * bt + j * 0.2, -8)
    for i in (8.5, 9, 9.25, 9.5, 9.75):
        put(mix, taiko(1.5), z + i * bt, -7)
    put(mix, fade(scrape(4.0, 240, 2100, 4), 0.1, 0.003), z, -3)
    put(mix, fade(loop("lift_alarm_loop", 0.8, 0.2), 0.004, 0.02), 20.0, -9)
    put(mix, fade(loop("lift_alarm_loop", 0.4, 0.2), 0.004, 0.02), 22.8, -9)
    put(mix, cut("lift_bang", 0, 0.6), 20.0, -5)
    put(mix, cut("glass_crack"), 613 * F, 2)
    put(mix, cut("glass_shatter"), 622 * F, 3)
    put(mix, cut("glass_shatter", 0.02), 690 * F, 0)
    for i in range(3):
        put(mix, cut("footstep_tile_%d" % (i % 3 + 1)), 624 * F + i * 0.17, 3)
        put(mix, cut("footstep_metal_%d" % (i % 2 + 1)), 636 * F + i * 0.17, 0)
    put(mix, cut("breath_run_1", 0.05, 0.8), 20.8, -3)
    put(mix, fade(cut("zombie_roar", 0.3, 0.86), 0.02, 0.05), 648 * F, -4)
    put(mix, room(cut("door_slam"), 1.0, 0.3), 680 * F, 2)
    put(mix, fade(cut("monster_scream", 0, 0.8, 0.92), 0.02, 0.003), 696 * F, -5)
    # ---- nothing … and him again
    x = np.tanh(band(cut("bye", 0.1, 1.2), 200, 3600) * 3) * 0.5
    x = speed(x, 0.8 + 0.03 * np.sin(2 * np.pi * 2.3 * np.arange(int(1.6 * SR)) / SR) - 0.12 * np.linspace(0, 1, int(1.6 * SR)) ** 3)
    put(mix, fade(room(x, 1.2, 0.18, 3000)[: int(1.45 * SR)], 0.004, 0.02), 24.33, 0)
    put(mix, fade(loop("radio_static_loop", 1.5), 0.004, 0.003), 24.3, -21)
    for i, nt in enumerate(("Eb5", "G5", "C6")):
        put(mix, fade(musicbox(hz(nt) * 0.93, 1.2, 2.0)[: int((25.8 - 24.4 - i * 0.42) * SR)], 0, 0.004), 24.4 + i * 0.42, -13)
    s = cut("monster_scream", 0, 0.6)
    put(mix, fade(s, 0.0, 0.004), 25.8, 1)
    put(mix, fade(cut("stinger_hit", 0, 0.6), 0.0, 0.004), 25.8, 2)
    put(mix, fade(boom(0.6, 45), 0.0, 0.004), 25.8, 1)
    # ---- the title
    put(mix, boom(2.4, 36), 26.6, 0)
    put(mix, room(taiko(1.6), 2.0, 0.6), 26.6, -4)
    for i, nt in enumerate(("Eb5", "G5", "C6", "G5")):
        put(mix, room(musicbox(hz(nt) * 0.97 * (1 - 0.012 * i), 1.6, 1.6), 1.8, 0.5), 27.1 + i * 0.36, -8)
    put(mix, fade(drone(2.4, (36.7, 38.9, 73.4), 8, 300), 0.02, 1.2), 26.6, -4)
    mix[int(24.0 * SR): int(24.3 * SR)] *= np.linspace(1, 0.0, int(24.3 * SR) - int(24.0 * SR))[:, None] ** 3 * 0.35
    mix[int(26.4 * SR): int(26.6 * SR)] = 0
    mix[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR))[:, None]
    finish(mix, "sound_a.wav")


# ---------------------------------------------------------------- 2 · the first night shift
def film_b():
    N = 852 * F
    mix = np.zeros((int(N * SR), 2))
    put(mix, snow(N, 1800, 9000), 0, -42)                                 # the tape itself
    put(mix, fade(loop("office_room_tone_loop", 18.6, 5), 0.6, 0.02), 0.4, 3)
    put(mix, band(cut("switch_heavy"), 200, 5000), 0.05, -14)
    # the corridor
    put(mix, fade(loop("hum_light_loop", 2.6), 0.2, 0.01), 2.0, -14)
    for i, at in enumerate((0.55, 1.65, 2.5)):
        put(mix, room(cut("footstep_tile_%d" % (i + 1)), 1.7, 0.45, 3200), 2.0 + at, -1, -0.12 + 0.24 * (i % 2))
    # the manager and his screens
    t = tt(1.4)
    put(mix, fade(st(np.sin(2 * np.pi * 120 * t) * 0.3 + np.sin(2 * np.pi * 240 * t) * 0.12 + np.sin(2 * np.pi * 7800 * t) * 0.02), 0.01, 0.01), 4.6, -20)
    put(mix, fade(loop("radio_static_loop", 1.4), 0.01, 0.01), 4.6, -29)
    put(mix, cut("ui_click"), 5.2, -10, 0.2)
    put(mix, cut("ui_click"), 5.45, -12, 0.2)
    # the tap somebody left running
    put(mix, fade(room(loop("tap_water_loop", 1.3), 0.5, 0.25), 0.005, 0.01)[: int(1.3 * SR)], 6.0, -5)
    # him, asleep
    put(mix, fade(band(cut("npc_sigh", 0.3, 1.5), 90, 4500), 0.15, 0.1), 7.3, 14)
    put(mix, cut("amb_creak_1", 0, 1.4), 7.6, -8)
    # only me
    put(mix, fade(drone(4.9, (55.0, 58.3), 21, 210), 1.6, 0.004), 8.5, -9)
    # the records room
    put(mix, room(cut("door_open"), 1.3, 0.35), 10.84, -3)
    put(mix, fade(cut("gate_open_creak", 0.7, 1.1, 1.25), 0.05, 0.3), 10.95, -17)
    n = int(1.75 * SR)
    tz = np.arange(n) / SR
    whine = sum(np.sin(2 * np.pi * np.cumsum(f * (1 + 0.05 * tz)) / SR) for f in (1480.0, 1568.0, 1571.0, 2093.0)) / 4
    put(mix, fade(room(st(whine * (tz / 1.75) ** 2), 1.0, 0.4)[:n], 0.0, 0.003), 11.65, -15)
    put(mix, fade(loop("whisper_loop", 1.75, 2.0), 0.7, 0.003), 11.65, -12)
    # the ceiling camera
    z = 13.4
    put(mix, fade(st(sum(np.sin(2 * np.pi * 60 * k * tt(5.65)) / k for k in (1, 2, 3, 5)) * 0.25), 0.003, 0.003), z, -15)
    put(mix, fade(loop("radio_static_loop", 5.65), 0.003, 0.003), z, -24)
    for i, at in enumerate((0, 36, 72, 108)):
        put(mix, fade(snow(0.13, 700, 8000), 0.002, 0.05), z + at * F, -7 + i)
        put(mix, cut("switch_heavy", 0, 0.3), z + at * F, -15)
    for i, at in enumerate((1.2, 2.4, 3.6)):                                # (lower and closer with each)
        put(mix, fade(drone(1.2 if i < 2 else 2.05, (41.2, 43.7, 61.7)[: i + 1], 30 + i, 180 + 120 * i), 0.25, 0.003), z + at, -9 + 3.5 * i)
    for f, m in ((9, 4), (20, 2), (33, 2), (40, 8)):
        put(mix, fade(cut("flicker_zap", 0, m * F), 0.002, 0.01), 17.0 + f * F, -9)
    put(mix, fade(cut("breath_loop", 0.2, 1.5, 0.7), 0.4, 0.01), 17.1, -12)
    put(mix, fade(cut("stinger_hit", 0, 0.46, 0.8), 0, 0.003), 18.6, 0)
    put(mix, fade(cut("creature_croak_1", 0, 0.46, 0.7), 0, 0.003), 18.6, 3)
    put(mix, fade(cut("glitch", 0, 0.46), 0, 0.003), 18.6, -3)
    mix[int(19.07 * SR): int(19.8 * SR)] *= 0.12
    # behind me?
    z = 19.8
    put(mix, fade(loop("breath_loop", 3.2, 0.1), 0.1, 0.25), z, -7)
    put(mix, room(cut("footstep_tile_1"), 1.6, 0.4, 3000), z + 0.3, -4)
    put(mix, room(band(cut("footstep_tile_2", 0, None, 0.7), 40, 1400), 2.4, 1.0, 1200, 0.5), z + 0.95, 1, -0.2)
    put(mix, band(cut("cloth_change", 0.1, 0.9), 200, 5000), z + 1.15, -9)
    put(mix, cut("heartbeat_loop", 0, 0.9), z + 1.9, -9)
    put(mix, cut("heartbeat_loop", 0, 0.9), z + 2.6, -6)
    put(mix, band(cut("cloth_change", 0.1, 0.5), 200, 5000), z + 2.75, -8)
    put(mix, fade(cut("creature_croak_2", 0, 0.45, 0.62), 0.01, 0.02), z + 3.12, -4)
    s = 23.42
    put(mix, fade(cut("monster_scream", 0, 0.52, 1.0), 0, 0.003), s, 0)
    put(mix, fade(cut("zombie_roar", 0.35, 0.52), 0, 0.003), s, -4)
    put(mix, fade(cut("stinger_hit", 0, 0.52), 0, 0.003), s, 2)
    put(mix, fade(snow(10 * F, 200, 9000), 0.001, 0.004), 718 * F, 0)
    mix[int(728 * F * SR): int(748 * F * SR)] = 0
    # the gate is calling
    z = 748 * F
    put(mix, snow(N - z, 1800, 9000), z, -42)
    put(mix, fade(drone(3.4, (41.2, 61.7, 65.4), 44, 240), 0.8, 1.2), z, -9)
    put(mix, fade(pa(cut("pa_chime_wrong", 0, 2.0, 0.9), 0.8)[: int(3.3 * SR)], 0.05, 0.8), z + 0.05, -14)
    put(mix, fade(pa(cut("gate", 0.05, None, 0.92), 0.6)[: int(2.6 * SR)], 0.01, 0.5), z + 0.95, -3)
    mix[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR))[:, None]
    finish(mix, "sound_b.wav")


if sys.argv[-1] == "a":
    film_a()
else:
    film_b()
