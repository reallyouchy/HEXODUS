"""Original music and sound for HEXODUS, synthesized from scratch with numpy.

Age themes loop seamlessly (reverb is applied by circular convolution, so each track's tail
wraps into its head). Leader motifs are short phrases in each civilization's mode. Sound
effects cover disasters, storms, the congress and cinematic stings.

Run: python3 tools/music.py   (writes audio/*.ogg through ffmpeg)
"""
import numpy as np, wave, subprocess, os, sys

SR = 32000
OUT = os.path.abspath('audio')
rng = np.random.default_rng(7)

def hz(midi): return 440. * 2 ** ((midi - 69) / 12.)

def env(n, a, d, s, r, sr=SR):
    a = max(1, int(a*sr)); d = max(1, int(d*sr)); r = max(1, int(r*sr))
    sus = max(0, n - a - d - r)
    e = np.concatenate([np.linspace(0, 1, a), np.linspace(1, s, d), np.full(sus, s), np.linspace(s, 0, r)])
    return e[:n] if len(e) >= n else np.pad(e, (0, n - len(e)))

def lowpass(x, cutoff):
    a = np.exp(-2*np.pi*cutoff/SR)
    y = np.empty_like(x); acc = 0.
    # one-pole filter, vectorised in blocks via cumulative trick
    b = 1 - a
    for i in range(len(x)):
        acc = b*x[i] + a*acc; y[i] = acc
    return y

def lp_fast(x, cutoff):
    # frequency-domain lowpass (circular, fine for loops)
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR)
    X *= 1 / np.sqrt(1 + (f/cutoff)**4)
    return np.fft.irfft(X, len(x))

def pluck(f, dur, bright=.5, decay=.996):
    n = int(dur*SR); p = max(2, int(SR/f))
    buf = rng.uniform(-1, 1, p) * bright + rng.uniform(-1, 1, p)*(1-bright)*.3
    out = np.empty(n)
    for i in range(n):
        out[i] = buf[i % p]
        j = i % p
        buf[j] = decay * .5 * (buf[j] + buf[(j+1) % p])
    return out * env(n, .002, .05, .8, min(.3, dur*.3))

def flute(f, dur, vib=5.):
    n = int(dur*SR); t = np.arange(n)/SR
    ph = 2*np.pi*f*t + .012*f/vib*np.sin(2*np.pi*vib*t)*(t > .25)
    x = np.sin(ph) + .25*np.sin(2*ph) + .08*np.sin(3*ph)
    breath = lp_fast(rng.normal(0, 1, n), 2500) * .06
    return (x + breath) * env(n, .08, .1, .85, .25)

def pad(freqs, dur, cutoff=1800, det=.006):
    n = int(dur*SR); t = np.arange(n)/SR; x = np.zeros(n)
    for f in freqs:
        for d in (-det, 0, det):
            ph = (f*(1+d)*t) % 1.
            x += (2*ph - 1) * .3
    x = lp_fast(x, cutoff)
    return x * env(n, dur*.3, .1, .9, dur*.35) / max(1, len(freqs))

def bell(f, dur):
    n = int(dur*SR); t = np.arange(n)/SR
    x = sum(a*np.sin(2*np.pi*f*m*t)*np.exp(-t*k) for m, a, k in ((1, 1, 1.2), (2.76, .5, 2.), (5.4, .25, 3.5), (8.9, .12, 5)))
    return x * env(n, .002, .02, 1., .1)

def drum(dur, f0=90., noise=.3):
    n = int(dur*SR); t = np.arange(n)/SR
    f = f0*(1 + 1.5*np.exp(-t*30))
    x = np.sin(2*np.pi*np.cumsum(f)/SR) * np.exp(-t*9) + noise*rng.normal(0, 1, n)*np.exp(-t*35)
    return x

def strings(f, dur, cutoff=2600):
    n = int(dur*SR); t = np.arange(n)/SR
    ph = (f*t + .003*np.sin(2*np.pi*5.5*t)) % 1.
    x = (2*ph - 1) + .5*(2*((f*1.003*t) % 1.) - 1)
    return lp_fast(x, cutoff) * env(n, .35, .2, .85, .5) * .5

def place(track, sig, at):
    i = int(at*SR) % len(track)
    n = len(sig)
    end = i + n
    if end <= len(track):
        track[i:end] += sig
    else:
        k = len(track) - i
        track[i:] += sig[:k]
        track[:n-k] += sig[k:]

def reverb(x, secs=2.2, mix=.3):
    n = len(x); t = np.arange(int(secs*SR))/SR
    ir = rng.normal(0, 1, len(t)) * np.exp(-t*3/secs)
    ir = lp_fast(np.pad(ir, (0, n-len(ir))) if n > len(ir) else ir[:n], 5000)
    wet = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir), n)
    wet /= np.max(np.abs(wet)) + 1e-9
    return x*(1-mix) + wet*mix*np.max(np.abs(x))

def master(x, gain=.8):
    x = x / (np.max(np.abs(x)) + 1e-9)
    x = np.tanh(x*1.2) / np.tanh(1.2)
    return x * gain

def write(name, x):
    os.makedirs(OUT, exist_ok=True)
    wav = f'/tmp/{name}.wav'
    with wave.open(wav, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1)*32000).astype(np.int16).tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '3',
                    os.path.join(OUT, name + '.ogg')], check=True)
    print('wrote', name, round(len(x)/SR, 1), 's')

SCALES = {'phrygian': (0, 1, 3, 5, 7, 8, 10), 
 'dorian': [0, 2, 3, 5, 7, 9, 10], 'aeolian': [0, 2, 3, 5, 7, 8, 10], 'ionian': [0, 2, 4, 5, 7, 9, 11],
 'mixolydian': [0, 2, 4, 5, 7, 9, 10], 'phrygdom': [0, 1, 4, 5, 7, 8, 10], 'penta': [0, 2, 4, 7, 9],
 'minpenta': [0, 3, 5, 7, 10], 'double': [0, 1, 4, 5, 7, 8, 11], 'lydian': [0, 2, 4, 6, 7, 9, 11]}

def note(root, scale, deg):
    s = SCALES[scale]; o, d = divmod(deg, len(s))
    return root + 12*o + s[d]

def melody(bars, beats, scale, root, rs, step_bias=.75):
    """A gentle random walk over the scale, phrased in bars, returning (beat, degree, length)."""
    out = []; deg = rs.integers(0, 4); b = 0.
    while b < bars*beats:
        L = rs.choice([1, 1, 2, .5, .5, 3, 1.5]) if b % beats else rs.choice([2, 1, 3, 1.5])
        if rs.random() < step_bias: deg += rs.choice([-1, 1])
        else: deg += rs.choice([-3, -2, 2, 3, 4])
        deg = int(np.clip(deg, -2, 9))
        if (b + L) % (beats*4) == 0: deg = rs.choice([0, 4, 7])
        out.append((b, deg, L)); b += L
    return out

def age_track(name, seed, bpm, bars, scale, root, lead, chords, perc=None, padcut=1600, verb=.35):
    rs = np.random.default_rng(seed)
    beat = 60./bpm; total = bars*4*beat
    tr = np.zeros(int(total*SR))
    # chord bed
    for bar in range(bars):
        deg = chords[bar % len(chords)]
        fs = [hz(note(root - 12, scale, deg + k)) for k in (0, 2, 4)]
        place(tr, pad(fs, beat*4.2, padcut) * .35, bar*4*beat)
        place(tr, pad([hz(note(root - 24, scale, deg))], beat*4.2, 600) * .3, bar*4*beat)
    # melody
    for b, deg, L in melody(bars, 4, scale, root, rs):
        if rs.random() < .12: continue
        f = hz(note(root + 12, scale, deg))
        if lead == 'flute': s = flute(f, L*beat*1.05) * .32
        elif lead == 'pluck': s = pluck(f, L*beat + .6, .7) * .5
        elif lead == 'strings': s = strings(f, L*beat*1.1) * .35
        elif lead == 'bell': s = bell(f, L*beat + 1.5) * .3
        else: s = pluck(f, L*beat + .4, .3) * .5
        place(tr, s, b*beat)
    # percussion
    if perc:
        for k in range(bars*4):
            for off, kind in perc:
                t = (k + off)*beat
                if kind == 'low': place(tr, drum(.6, 70, .15)*.5, t)
                elif kind == 'hand': place(tr, drum(.25, 220, .5)*.22, t)
                elif kind == 'tick': place(tr, rng.normal(0, 1, 800)*np.exp(-np.arange(800)/120)*.08, t)
    tr = reverb(tr, 2.6, verb)
    write(name, master(tr, .7))

RULERS = {'Washington': 'ionian 60 flute',
    'Charlemagne': 'dorian 55 horn',
    'Saladin': 'phrygdom 57 pluck',
    'Suleyman': 'double 59 strings',
    'Akbar': 'mixolydian 62 kora',
    'Nobunaga': 'minpenta 62 flute',
    'Bolivar': 'aeolian 62 pluck',
    'Catherine': 'aeolian 60 strings',
    'Boudicca': 'minpenta 52 horn',
    'Sejong': 'penta 64 flute',
    'Gajah': 'penta 57 bell',
    'Hiawatha': 'minpenta 64 flute',
    'Nzinga': 'minpenta 60 kora',
    'Justinian': 'phrygian 55 strings',
    'Frederick': 'aeolian 67 flute',
    'Isabella': 'phrygdom 64 pluck',
    'Harun': 'double 62 pluck',
    'Sargon': 'phrygian 57 horn',
    'Ashurbanipal': 'double 55 kora',
    'Gilgamesh': 'minpenta 50 horn',
    'Nebuchadnezzar': 'phrygdom 60 bell',
    'Jayavarman': 'penta 60 bell',
    'Kupe': 'ionian 57 flute',
    'Hammurabi': 'phrygian 62 pluck',
    'Ramses': 'double 58 horn',
    'Pericles': 'dorian 64 pluck',
    'Leonidas': 'phrygian 52 horn',
    'QinShiHuang': 'penta 52 bell',
    'Julius': 'mixolydian 55 horn',
    'Ezana': 'penta 62 kora',
    'Dido': 'phrygdom 62 kora',
    'PedroII': 'ionian 64 strings',
    'Attila': 'aeolian 50 horn',
    'JohnII': 'dorian 60 strings',
    'William': 'ionian 62 bell',
    'David': 'phrygdom 62 pluck',
    'Quanah': 'minpenta 59 flute',
    'Lincoln': 'ionian 57 strings',
    'Darius': 'double 57 horn',
    'Timur': 'phrygdom 55 horn',
    'MariaTheresa': 'ionian 65 strings',
    'Samudragupta': 'penta 64 pluck',
    'Rajaraja': 'double 64 pluck',
    'Tamar': 'dorian 57 horn',
    'Casimir': 'dorian 62 bell',
    'Askia': 'minpenta 62 kora',
    'Gustavus': 'aeolian 60 horn',
    'Cnut': 'aeolian 57 kora',
    'Ram': 'penta 67 bell',
    'Otto': 'dorian 52 horn',
    'Stephen': 'dorian 64 horn',
    'Conqueror': 'mixolydian 52 strings',
    'Mansur': 'phrygdom 60 pluck',
    'Pakal': 'minpenta 55 flute', 'Augustus': 'ionian 59 horn', 'Ashoka': 'lydian 60 kora', 'Genghis': 'minpenta 50 strings', 'Elizabeth': 'dorian 65 pluck2',
    'Shaka': 'penta 53 kora', 'Napoleon': 'aeolian 60 horn'}
def motif(name, seed, scale, root, voice, drone=True):
    rs = np.random.default_rng(seed)
    beat = .42; dur = 9.
    tr = np.zeros(int(dur*SR))
    if drone: place(tr, pad([hz(root - 24), hz(root - 17)], dur, 700) * .4, 0)
    b = 0.
    for k in range(9):
        deg = [0, 2, 4, 3, 1, 4, 5, 4, 0][k] + (rs.integers(-1, 2) if 0 < k < 8 else 0)
        L = [1, 1, 2, 1, 1, 2, 1, 1, 4][k]
        f = hz(note(root + 12, scale, deg))
        if voice == 'flute': s = flute(f, L*beat*1.1) * .35
        elif voice == 'horn': s = strings(f*.5, L*beat*1.2, 1400) * .5
        elif voice == 'bell': s = bell(f, L*beat + 1.2) * .35
        else: s = pluck(f, L*beat + .8, .8 if voice == 'kora' else .5) * .55
        place(tr, s, .3 + b*beat); b += L
    n = len(tr); tr *= np.minimum(1, (n - np.arange(n)) / (SR*1.5))
    write(name, master(reverb(tr, 2., .3), .65))

def disasters():
    """Wind, water, fire, wings and a falling star. Each fades in and out so that it can end anywhere."""
    def bed(sec): n = int(SR*sec); t = np.arange(n)/SR; return n, t, np.minimum(1, t/.7) * np.minimum(1, (sec - t)/1.6), rng.normal(0, 1, n)
    slow = lambda n, rate: np.interp(np.arange(n), np.linspace(0, n, max(4, int(n/SR*rate))), rng.uniform(0, 1, max(4, int(n/SR*rate))))
    n, t, env, w = bed(9)
    howl = np.zeros(n)
    for f, a in ((210, 1.), (340, .7), (520, .4)):
        ph = np.cumsum(2*np.pi*f*(1 + .35*(slow(n, 1.1) - .5))/SR); howl += a*np.sin(ph + lp_fast(w, 30)*2)*slow(n, 1.6)**2
    write('gale', master((lp_fast(w, 420)*1.6*(.5 + slow(n, 1.3)) + howl*.13)*env, .7))
    n, t, env, w = bed(8); swell = np.interp(t, (0, 2.6, 4.2, 5.2, 8), (.12, .45, 1, .75, .2))
    write('surf', master((lp_fast(w, 240)*2.2 + (w - lp_fast(w, 1500))*.22*(.4 + slow(n, 7)))*swell*env, .85))
    n, t, env, w = bed(8); crack = np.zeros(n)
    for k in range(260):
        at = rng.integers(0, n - 2000); m = int(rng.uniform(150, 1400)); crack[at:at + m] += rng.normal(0, 1, m)*np.exp(-np.arange(m)/(m*.18))*rng.uniform(.2, 1.4)
    write('blaze', master((lp_fast(w, 180)*3.2*(.6 + .6*slow(n, 3)) + crack*.55)*env, .75))
    n, t, env, w = bed(7.5); buzz = np.zeros(n)
    for k in range(16):
        f = rng.uniform(150, 260); ph = np.cumsum(2*np.pi*f*(1 + .05*slow(n, 6))/SR); buzz += np.sign(np.sin(ph))*slow(n, 2)**2
    write('swarm', master((lp_fast(buzz, 1500)*.4 + (w - lp_fast(w, 3000))*.5*(.4 + .6*slow(n, 9)))*env, .5))
    n = int(SR*2.6); t = np.arange(n)/SR; w = rng.normal(0, 1, n); roar = np.interp(t, (0, 1.9, 2.4, 2.6), (.03, 1, .8, 0))
    ph = np.cumsum(2*np.pi*np.interp(t, (0, 2.6), (900, 160))/SR)
    write('meteor', master((lp_fast(w, 900) + .16*np.sin(ph))*roar, .8))
    n = SR*5; t = np.arange(n)/SR; w = rng.normal(0, 1, n)
    boom = np.sin(2*np.pi*(26*t + 22*(1 - np.exp(-t*5))/5*1.6))*np.exp(-t*1.1)*1.4 + lp_fast(w, 130)*4*np.exp(-t*1.3) + w*np.exp(-t*16)
    write('impact', master(boom, .95))

def sfx():
    n = SR*3; t = np.arange(n)/SR
    rumble = lp_fast(rng.normal(0, 1, n), 90) * (1 - np.exp(-t*4)) * np.exp(-t*.9)
    rumble += .3*np.sin(2*np.pi*38*t)*np.exp(-t*1.2)
    write('quake', master(rumble, .9))
    n = SR*4; t = np.arange(n)/SR
    crack = rng.normal(0, 1, n) * np.exp(-t*14) * .9
    roll = lp_fast(rng.normal(0, 1, n), 300) * np.exp(-t*.8) * (1 - np.exp(-t*8))
    write('thunder', master(crack + roll*1.4, .85))
    disasters()
    n = int(SR*1.2); t = np.arange(n)/SR
    g = np.zeros(n)
    for at in (0, .35):
        k = int(at*SR); m = n - k
        g[k:] += (np.sin(2*np.pi*180*t[:m]) + .5*rng.normal(0, 1, m)) * np.exp(-t[:m]*28)
    write('gavel', master(g, .8))
    n = SR*3; t = np.arange(n)/SR
    sw = lp_fast(rng.normal(0, 1, n), 900) * np.sin(np.pi*t/3)**2
    write('whoosh', master(sw, .6))
    st = np.zeros(SR*6)
    for m in (50, 57, 62, 66, 69):
        place(st, strings(hz(m), 5., 2200)*.4, 0)
    place(st, bell(hz(81), 4.)*.5, .1)
    place(st, drum(1.5, 55, .1)*.6, 0)
    write('sting', master(reverb(st, 2.5, .4), .8))
    n = SR*2; t = np.arange(n)/SR
    chirp = np.sin(2*np.pi*(600 + 900*t)*t)*np.exp(-t*3)*(t < 1.)
    write('signal', master(reverb(chirp, 1.5, .4), .5))

def main():
    want = sys.argv[1:]
    def on(k): return not want or k in want
    if on('ages'):
        age_track('age_stone', 1, 72, 20, 'minpenta', 62, 'flute', [0, 0, 3, 4], [(0, 'low'), (2.5, 'hand'), (3, 'hand')], 1200, .4)
        age_track('age_bronze', 2, 84, 22, 'phrygdom', 57, 'pluck', [0, 1, 0, 6], [(0, 'low'), (1.5, 'hand'), (2, 'hand')], 1500, .35)
        age_track('age_medieval', 3, 76, 20, 'dorian', 62, 'pluck2', [0, 3, 0, 4], [(0, 'low')], 1300, .45)
        age_track('age_renaissance', 4, 88, 22, 'ionian', 60, 'strings', [0, 5, 3, 4], None, 2200, .35)
        age_track('age_industrial', 5, 96, 24, 'aeolian', 57, 'pluck', [0, 5, 2, 6], [(0, 'low'), (1, 'tick'), (2, 'low'), (3, 'tick')], 2000, .3)
        age_track('age_modern', 6, 100, 24, 'dorian', 55, 'bell', [0, 3, 5, 4], [(0, 'low'), (.5, 'tick'), (1, 'tick'), (1.5, 'tick'), (2.5, 'low'), (3, 'tick')], 2600, .3)
        age_track('age_space', 7, 60, 16, 'lydian', 60, 'bell', [0, 1, 4, 0], None, 1400, .55)
    if on('motifs'):
        for i, (k, scale, root, voice) in enumerate([
            ('Cleopatra', 'double', 62, 'pluck'), ('Alexander', 'dorian', 62, 'horn'), ('Mansa', 'penta', 60, 'kora'),
            ('Tomyris', 'aeolian', 57, 'horn'), ('Pachacuti', 'minpenta', 64, 'flute'), ('WuZetian', 'penta', 62, 'pluck'),
            ('Kamehameha', 'ionian', 60, 'kora'), ('Harald', 'aeolian', 52, 'horn'), ('Warden', 'minpenta', 57, 'flute'),
            ('Envoy', 'mixolydian', 62, 'bell'), ('Cyrus', 'double', 60, 'strings'), 
            ('Moctezuma', 'minpenta', 57, 'flute'), ('Amanirenas', 'phrygdom', 59, 'kora')] + [(k, *(int(x) if x.isdigit() else x for x in v.split())) for k, v in RULERS.items()]):
            if want and k not in want and want != ['motifs']: continue
            motif('leader_' + k, 40 + i, scale, root, voice)
    if on('sfx'): sfx()
    elif on('disasters'): disasters()

if __name__ == "__main__": main()
