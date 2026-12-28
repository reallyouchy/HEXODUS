"""The band: every instrument the leaders' themes are played on, a handful of notes each, from the MuseScore General soundfont (MIT).
Needs fluidsynth, ffmpeg and the soundfont (apt install fluidsynth musescore-general-soundfont).
Run from the project root: python3 tools/band.py [name ...], then godot --headless --script tools/band.gd to pack them."""
import os, struct, subprocess, sys, wave
from concurrent.futures import ThreadPoolExecutor
import numpy as np
FONT = '/usr/share/sounds/sf3/MuseScore_General.sf3'
OUT = 'build/band'
SR = 32000
# name: [layers of (bank, program, gain, semitones), lowest, highest, step, held or not, seconds]
# Held instruments sound as long as they are asked to: the last part of each note is joined to itself in a loop.
H, D = True, False
BAND = {
 # winds
 'ney': ([(0, 77, .55, 0), (0, 73, .6, 0), (0, 75, .35, 0)], 57, 88, 3, H, 3.6), 'flute': ([(0, 73, 1, 0)], 60, 94, 4, H, 3.6), 'recorder': ([(0, 74, 1, 0)], 60, 91, 4, H, 3),
 'shakuhachi': ([(0, 77, 1, 0)], 55, 88, 3, H, 3.6), 'panflute': ([(0, 75, 1, 0)], 57, 88, 4, H, 3), 'ocarina': ([(0, 79, 1, 0)], 60, 88, 4, H, 3), 'whistle': ([(0, 78, .6, 0), (0, 72, .7, 0)], 67, 96, 4, H, 3),
 'piccolo': ([(0, 72, 1, 0)], 74, 103, 5, H, 3), 'oboe': ([(0, 68, 1, 0)], 58, 88, 4, H, 3.6), 'english_horn': ([(0, 69, 1, 0)], 52, 80, 4, H, 3.6), 'duduk': ([(0, 69, .6, 0), (0, 71, .6, 0)], 50, 81, 4, H, 3.6),
 'shawm': ([(0, 111, 1, 0)], 55, 86, 4, H, 3), 'clarinet': ([(0, 71, 1, 0)], 50, 88, 4, H, 3.6), 'bassoon': ([(0, 70, 1, 0)], 34, 70, 5, H, 3.6), 'bagpipe': ([(0, 109, 1, 0)], 50, 81, 5, H, 3),
 'reedpipe': ([(0, 111, .4, 0), (0, 20, .7, 0)], 43, 79, 5, H, 3), 'didgeridoo': ([(0, 57, .35, 0), (0, 70, .7, 0), (0, 58, .5, 0)], 26, 45, 5, H, 4), 'conch': ([(0, 60, .8, 0), (0, 58, .4, 0)], 41, 67, 5, H, 3.6),
 # brass
 'trumpet': ([(0, 56, 1, 0)], 54, 86, 4, H, 3), 'horn': ([(0, 60, 1, 0)], 38, 77, 5, H, 3.6), 'trombone': ([(0, 57, 1, 0)], 36, 70, 5, H, 3), 'tuba': ([(0, 58, 1, 0)], 26, 55, 5, H, 3), 'brass': ([(0, 61, 1, 0)], 40, 82, 5, H, 3),
 # bowed
 'violin': ([(0, 40, 1, 0)], 55, 96, 4, H, 3.6), 'viola': ([(0, 41, 1, 0)], 48, 81, 4, H, 3.6), 'cello': ([(0, 42, 1, 0)], 36, 72, 4, H, 3.6), 'contrabass': ([(0, 43, 1, 0)], 28, 55, 5, H, 3.6), 'fiddle': ([(0, 110, 1, 0)], 48, 88, 4, H, 3.6),
 'erhu': ([(0, 110, .6, 0), (0, 40, .4, 0), (0, 111, .12, 0)], 55, 88, 3, H, 3.6), 'morin': ([(0, 110, .6, 0), (0, 42, .7, 0)], 40, 76, 4, H, 3.6),
 'violins': ([(20, 49, 1, 0)], 55, 96, 5, H, 4), 'violins2': ([(25, 49, 1, 0)], 55, 91, 5, H, 4), 'violas': ([(30, 49, 1, 0)], 48, 81, 5, H, 4), 'celli': ([(40, 49, 1, 0)], 36, 70, 5, H, 4), 'basses': ([(50, 49, 1, 0)], 24, 55, 5, H, 4),
 'spiccato': ([(0, 48, 1, 0)], 36, 91, 5, D, .9), 'tremolo': ([(0, 44, 1, 0)], 40, 91, 5, H, 3.6), 'pizzicato': ([(0, 45, 1, 0)], 31, 91, 5, D, 1.3),
 # plucked and struck
 'harp': ([(0, 46, 1, 0)], 28, 98, 5, D, 3.2), 'lyre': ([(0, 46, .5, 0), (0, 24, .7, 0)], 40, 86, 5, D, 2.4), 'oud': ([(0, 24, .7, 0), (0, 106, .3, 0), (0, 32, .25, 0)], 38, 79, 4, D, 2.2), 'guitar': ([(0, 24, 1, 0)], 40, 84, 5, D, 2.8),
 'mandolin': ([(16, 25, 1, 0)], 50, 90, 5, D, 1.6), 'sitar': ([(0, 104, 1, 0)], 43, 82, 5, D, 3), 'koto': ([(0, 107, 1, 0)], 43, 88, 5, D, 2.6), 'guzheng': ([(0, 107, .7, 0), (0, 46, .5, 0)], 40, 91, 5, D, 3), 'shamisen': ([(0, 106, 1, 0)], 45, 84, 5, D, 1.4),
 'pipa': ([(0, 106, .5, 0), (8, 107, .4, 0), (0, 24, .4, 0)], 45, 88, 5, D, 1.6), 'dulcimer': ([(0, 15, 1, 0)], 45, 93, 5, D, 2.4), 'harpsichord': ([(0, 6, 1, 0)], 36, 88, 5, D, 2.2), 'piano': ([(0, 0, 1, 0)], 28, 100, 6, D, 3.6), 'kalimba': ([(0, 108, 1, 0)], 50, 91, 5, D, 1.6),
 'marimba': ([(0, 12, 1, 0)], 38, 88, 5, D, 1.4), 'xylophone': ([(0, 13, 1, 0)], 60, 98, 6, D, 1), 'celesta': ([(0, 8, 1, 0)], 60, 103, 6, D, 2.2), 'glockenspiel': ([(0, 9, 1, 0)], 72, 105, 6, D, 2.4), 'gamelan': ([(0, 11, .6, 0), (0, 14, .3, 0), (0, 9, .25, -12)], 45, 91, 5, D, 3.2),
 'bell': ([(0, 14, 1, 0)], 53, 79, 5, D, 4.5), 'gongs': ([(8, 14, .5, 0), (0, 14, .5, -12)], 36, 60, 6, D, 5), 'steel_guitar': ([(0, 25, 1, 0)], 40, 84, 5, D, 2.6), 'hawaiian': ([(8, 26, 1, 0)], 45, 84, 5, D, 2.6), 'banjo': ([(0, 105, 1, 0)], 48, 86, 5, D, 1.5),
 'upright': ([(0, 32, 1, 0)], 26, 55, 5, D, 2), 'timpani': ([(0, 47, 1, 0)], 36, 57, 3, D, 2.6),
 # keys and voices
 'organ': ([(0, 19, 1, 0)], 31, 91, 6, H, 3), 'harmonium': ([(0, 20, 1, 0)], 40, 84, 6, H, 3), 'accordion': ([(0, 21, 1, 0)], 48, 88, 5, H, 3), 'choir': ([(0, 52, 1, 0)], 41, 84, 5, H, 4), 'oohs': ([(0, 53, 1, 0)], 45, 84, 5, H, 4), 'voice': ([(0, 85, .7, 0), (0, 53, .5, 0)], 52, 84, 4, H, 3.6),
 'throat': ([(0, 57, .3, 0), (0, 67, .3, 0), (0, 52, .5, 0), (0, 109, .15, 0)], 31, 50, 5, H, 4),
 # amplified
 'clean_guitar': ([(0, 27, 1, 0)], 40, 86, 5, D, 2.6), 'muted_guitar': ([(0, 28, 1, 0)], 38, 74, 5, D, .6), 'lead_guitar': ([(0, 30, .55, 0), (0, 29, .55, 0)], 50, 90, 4, H, 3.6), 'power_guitar': ([(0, 30, .6, 0), (0, 29, .4, 0), (0, 30, .45, 7)], 36, 60, 4, H, 3.6),
 'e_bass': ([(0, 34, .6, 0), (0, 33, .6, 0)], 26, 57, 5, D, 1.8), 'e_piano': ([(0, 4, 1, 0)], 40, 88, 6, D, 3), 'rock_organ': ([(0, 18, 1, 0)], 40, 84, 6, H, 3.6),
 # what is still to come
 'synth_pad': ([(0, 89, .8, 0), (0, 94, .4, 0)], 36, 84, 6, H, 5), 'synth_glass': ([(0, 92, .6, 0), (0, 98, .4, 0)], 48, 90, 6, H, 5), 'synth_bass': ([(0, 38, .6, 0), (0, 39, .6, 0)], 24, 55, 5, D, 1.4), 'synth_pluck': ([(0, 90, .5, 0), (0, 80, .25, 0)], 48, 96, 6, D, .5), 'synth_lead': ([(20, 81, .5, 0), (0, 81, .4, 0), (0, 80, .15, 0)], 52, 91, 5, H, 3), 'synth_voice': ([(0, 54, .8, 0), (0, 91, .4, 0)], 48, 84, 5, H, 4),
}
# name: [(kit, note, gain)] or an instrument of the band as (program, note, gain), then how fast it is played back, seconds, loudness in dB
KIT = {
 'dum': ([(0, 64, 1), (48, 36, .5)], .72, 1.1, 0), 'tek': ([(0, 62, 1)], 1.12, .5, 1), 'ka': ([(0, 60, .8), (0, 62, .4)], 1.0, .4, -1), 'riq': ([(0, 54, 1)], 1.0, .5, -3), 'zill': ([(0, 80, .6), (0, 53, .5)], 1.5, .9, -5), 'clap': ([(0, 39, 1)], .92, .5, -2), 'shaker': ([(0, 70, 1)], .9, .3, -5), 'rattle': ([(0, 69, 1)], .8, .4, -5),
 'stick': ([(0, 75, 1)], .8, .4, -4), 'wood': ([(0, 77, 1)], .85, .4, -3), 'agogo': ([(0, 68, 1)], .9, .8, -5), 'conga': ([(0, 63, 1)], 1, .8, -2), 'conga_low': ([(0, 64, 1)], .9, .9, -1), 'bongo': ([(0, 60, 1)], 1.0, .5, -1),
 'tom': ([(48, 45, 1)], .9, 1.2, -1), 'tom_low': ([(48, 41, 1)], .8, 1.5, 0), 'taiko': ([(-116, 48, 1), (48, 35, .4)], .9, 2, 1), 'taiko_high': ([(-116, 60, 1)], 1.05, 1.2, -2), 'bass_drum': ([(48, 35, 1), (48, 36, .6)], .95, 2, 1), 'snare': ([(48, 38, 1)], 1, .7, -2), 'side': ([(48, 40, 1)], 1, .5, -3),
 'crash': ([(48, 49, 1), (48, 57, .5)], 1, 3.4, -5), 'ride': ([(0, 51, 1)], 1, 1.6, -13), 'hat': ([(0, 42, 1)], 1, .25, -9), 'gong': ([(0, 52, 1), (48, 49, .4)], .45, 4.5, -5), 'swell': ([(-119, 60, 1)], .55, 3.2, -8), 'triangle': ([(0, 81, 1)], 1, 1.8, -9), 'castanet': ([(-1155, 60, 1)], 1, .4, -3),
 'r_kick': ([(16, 36, 1)], 1, .6, 0), 'r_snare': ([(16, 38, 1)], 1, .7, -2), 'r_hat': ([(16, 42, 1)], 1, .25, -10), 'r_crash': ([(16, 49, 1)], 1, 2.6, -6), 'r_tom': ([(16, 45, 1)], .95, 1, -3),
 'e_kick': ([(25, 36, 1)], 1, .9, 1), 'e_snare': ([(25, 38, .8), (24, 38, .5)], 1, .5, -5), 'e_hat': ([(25, 42, 1)], 1, .2, -8), 'e_open': ([(25, 46, 1)], 1, .6, -9), 'e_clap': ([(25, 39, 1)], 1, .5, -4), 'e_tom': ([(25, 45, 1)], .8, 1, -4),
}

# Instruments of the future, made here from nothing: name: [lowest, highest, step, held or not, seconds]
FUTURE = {'supersaw': [43, 91, 6, H, 4.5], 'neon': [48, 96, 6, H, 4], 'sub': [24, 48, 6, H, 3], 'reese': [26, 56, 6, H, 4.5], 'acid': [30, 72, 6, D, .7], 'pulse': [48, 102, 6, D, .5], 'fm_bell': [55, 103, 6, D, 2.8], 'shimmer': [43, 85, 6, H, 6], 'vowel': [43, 79, 6, H, 5]}
def saws(f, n, voices, spread, shape, seed=1):
    """Saw waves a little out of tune with each other. shape(hz, t) is how much of each overtone is let through as time goes by."""
    t = np.arange(n) / SR; rng = np.random.default_rng(seed); x = np.zeros(n)
    for v in range(voices):
        g = f * 2 ** (spread * (0 if voices == 1 else (v / (voices - 1) * 2 - 1)) / 1200); k = 1
        while k * g < 13000: x += np.sin(2 * np.pi * k * g * t + rng.uniform(0, 6.283)) / k * shape(k * g, t); k += 1
    return x
def gate(fc, peak=0.0): return lambda hz, t: 1 / np.sqrt(1 + (hz / fc(t)) ** 6) + peak * np.exp(-(np.log2(hz / fc(t)) * 3) ** 2)
def future(name, m, sec):
    f = 440 * 2 ** ((m - 69) / 12); n = int(sec * SR); t = np.arange(n) / SR; swell = np.minimum(1, t / .02)
    if name == 'supersaw': return saws(f, n, 7, 14, gate(lambda t: 5200 + 1200 * np.sin(1.4 * t)), m) * swell
    if name == 'neon': return (saws(f, n, 2, 7, gate(lambda t: 2600 + 3200 * np.exp(-t * 5), .5), m) + .35 * np.sin(np.pi * f * t)) * swell
    if name == 'sub': return np.tanh(1.6 * np.sin(2 * np.pi * f * t) + .25 * np.sin(4 * np.pi * f * t)) * np.minimum(1, t / .008)
    if name == 'reese': return np.tanh(saws(f, n, 3, 22, gate(lambda t: 700 + 380 * np.sin(2.2 * t), .3), m) * .9) + .5 * np.sin(2 * np.pi * f * t)
    if name == 'acid': return np.tanh(1.4 * saws(f, n, 1, 0, gate(lambda t: 180 + 3000 * np.exp(-t * 13), 1.3), m)) * np.exp(-t * 4.5) * np.minimum(1, t / .003)
    if name == 'pulse': return saws(f, n, 3, 9, gate(lambda t: 500 + 6500 * np.exp(-t * 15), .6), m) * np.exp(-t * 8) * np.minimum(1, t / .002)
    if name == 'fm_bell': return np.sin(2 * np.pi * f * t + 2.6 * np.exp(-t * 3.2) * np.sin(2 * np.pi * f * 3.5 * t)) * np.exp(-t * 2) + .4 * np.sin(4 * np.pi * f * t + 1.2 * np.exp(-t * 6) * np.sin(2 * np.pi * f * 7 * t)) * np.exp(-t * 3)
    if name == 'shimmer':
        x = np.zeros(n); rng = np.random.default_rng(m)
        for k, a in ((1, 1), (2, .7), (3, .3), (4, .4), (6, .16), (8, .14)):
            for v in (-5, 0, 6): x += a * np.sin(2 * np.pi * f * k * 2 ** (v / 1200) * t + rng.uniform(0, 6.283)) * (.6 + .4 * np.sin(rng.uniform(.6, 2.2) * t + rng.uniform(0, 6.283))) * (f * k < 12000)
        return x * np.minimum(1, t / .25)
    # A voice of glass and wire, whose vowel drifts from ah to oh to ee and back.
    w = lambda t: .5 + .5 * np.sin(1.3 * t - 1.5); form = lambda hz, t: np.exp(-((hz - (750 - 430 * w(t))) / 130) ** 2) + .7 * np.exp(-((hz - (1150 + 1000 * w(t))) / 200) ** 2) + .35 * np.exp(-((hz - 2900) / 320) ** 2) + .05
    return saws(f, n, 3, 8, form, m) * np.minimum(1, t / .09)
def spark(name):
    """The drums and noises of the future: [sound, loudness in dB]."""
    rng = np.random.default_rng(7); T = lambda s: np.arange(int(s * SR)) / SR; tone = lambda f: np.sin(2 * np.pi * np.cumsum(f) / SR)
    def hiss(n, lo, hi):
        f = np.fft.rfft(rng.standard_normal(n)); hz = np.fft.rfftfreq(n, 1 / SR); return np.fft.irfft(f * np.exp(-(lo / (hz + 1)) ** 4) / (1 + (hz / hi) ** 6), n)
    if name == 'f_kick': t = T(.7); return np.tanh(1.8 * tone(46 + 190 * np.exp(-t * 32)) * np.exp(-t * 5.5)) + .3 * hiss(len(t), 2500, 9000) * np.exp(-t * 200), 2
    if name == 'f_snare': t = T(.6); return hiss(len(t), 900, 11000) * (np.exp(-t * 14) + .5 * (t < .16)) + .9 * tone(185 + 90 * np.exp(-t * 40)) * np.exp(-t * 18), -3
    if name == 'f_hat': t = T(.12); return hiss(len(t), 7000, 15000) * np.exp(-t * 55), -10
    if name == 'f_open': t = T(.45); return hiss(len(t), 6000, 15000) * np.exp(-t * 9), -11
    if name == 'f_tom': t = T(.8); return np.tanh(1.5 * tone(70 + 170 * np.exp(-t * 9)) * np.exp(-t * 4.5)), -1
    if name == 'glitch': t = T(.3); return np.sign(tone(900 + 700 * np.sign(np.sin(2 * np.pi * 31 * t)))) * (np.sin(2 * np.pi * 17 * t) > .2) * np.exp(-t * 9) + .4 * hiss(len(t), 3000, 12000) * (np.sin(2 * np.pi * 43 * t) > .5), -13
    if name == 'zap': t = T(.7); return tone(160 + 3800 * np.exp(-t * 11)) * np.exp(-t * 5), -11
    if name == 'impact': t = T(4); return np.tanh(1.6 * tone(34 + 60 * np.exp(-t * 5)) * np.exp(-t * 1.3)) + .35 * hiss(len(t), 60, 900) * np.exp(-t * 2.2), 0
    t = T(4.2); g = (t / 4.2) ** 2.4; b = np.arange(len(t)); x = np.zeros(len(t))
    for i in range(12): x += hiss(len(t), 300 * 1.38 ** i, 420 * 1.38 ** i) * np.exp(-((t / 4.2 * 12 - i) / 1.4) ** 2)
    return (x + .12 * tone(120 + 900 * (t / 4.2) ** 3)) * g * np.minimum(1, (4.2 - t) / .05), -6
SPARKS = ['f_kick', 'f_snare', 'f_hat', 'f_open', 'f_tom', 'glitch', 'zap', 'impact', 'riser']

def vlq(n):
    out = [n & 127]
    while n > 127: n >>= 7; out.insert(0, n & 127 | 128)
    return bytes(out)
def play(name, notes, hold, gap, layers, vel=100):
    """One take: every note in turn, each layer on a channel of its own. layers: (channel, bank, program, gain, semitones)."""
    ev = []
    for ch, bank, prog, gain, st in layers: ev += [(0, bytes((0xB0 | ch, 0, bank))), (0, bytes((0xC0 | ch, prog))), (0, bytes((0xB0 | ch, 7, 127))), (0, bytes((0xB0 | ch, 11, min(127, int(127 * gain ** .5)))))]
    for i, m in enumerate(notes):
        for ch, bank, prog, gain, st in layers:
            k = m[ch] if isinstance(m, dict) else m + st
            if k is None: continue
            ev += [(.1 + i * (hold + gap), bytes((0x90 | ch, k, vel))), (.1 + i * (hold + gap) + hold, bytes((0x80 | ch, k, 0)))]
    ev.sort(key=lambda e: e[0]); body = b''; last = 0
    for t, b in ev: k = round(t * 1000); body += vlq(k - last) + b; last = k
    body += vlq(int(gap * 1000)) + b'\xff\x2f\x00'
    mid = f'{OUT}/{name}.mid'; wav = f'{OUT}/{name}.wav'
    open(mid, 'wb').write(b'MThd' + struct.pack('>IHHH', 6, 0, 1, 500) + b'MTrk' + struct.pack('>I', len(body)) + body)
    subprocess.run(['fluidsynth', '-ni', '-q', '-R', '0', '-C', '0', '-g', '.5', '-r', str(SR), '-o', 'synth.midi-bank-select=gs', '-o', 'synth.dynamic-sample-loading=1', '-F', wav, FONT, mid], check=True, capture_output=True)
    w = wave.open(wav); x = np.frombuffer(w.readframes(w.getnframes()), '<i2').reshape(-1, 2).mean(1) / 32768; os.remove(wav); os.remove(mid)
    return [x[int((.1 + i * (hold + gap)) * SR):int((.1 + (i + 1) * (hold + gap)) * SR)] for i in range(len(notes))]
def loud(x):
    """How loud a note seems: the loudest 300 ms, with the lows counted for less, as the ear does."""
    f = np.fft.rfft(x, len(x) * 2); hz = np.fft.rfftfreq(len(x) * 2, 1 / SR) + 1e-9
    f *= hz ** 2 / (hz ** 2 + 150 ** 2) * np.where(hz > 1500, 1.25, 1); y = np.fft.irfft(f)[:len(x)] ** 2
    n = min(len(y), int(.3 * SR)); c = np.concatenate(([0], np.cumsum(y))); return np.sqrt(np.max(c[n:] - c[:-n]) / n + 1e-12)
def trim(x):
    top = np.abs(x).max()
    if top < 1e-5: return None
    i = max(0, int(np.argmax(np.abs(x) > top * .02)) - 32); return x[i:]
def ring(x, sec):
    """Join a held note to itself: the best matching place near the end is melted into the start of the loop."""
    n = min(len(x), int(sec * SR)); c = int(.3 * SR); a = int(sec * .45 * SR); best = (-2, 0); ref = x[a - c:a]
    for e in range(n - int(.35 * SR), n, 2):
        s = x[e - c:e]; r = float(ref @ s / (np.linalg.norm(ref) * np.linalg.norm(s) + 1e-9))
        if r > best[0]: best = (r, e)
    r, e = best; w = np.linspace(0, 1, c); r = max(r, 0); g = np.sqrt(w ** 2 + (1 - w) ** 2 + 2 * w * (1 - w) * r)
    y = x[:e].copy(); y[e - c:e] = (y[e - c:e] * (1 - w) + ref * w) / g
    return y, a / SR, best[0]
def ogg(path, x, q=1):
    raw = (np.clip(x, -1, 1) * 32767).astype('<i2').tobytes()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', str(q), path], input=raw, check=True)
def make(name):
    layers, lo, hi, step, held, sec = BAND[name] if name in BAND else [None] + FUTURE[name]; notes = list(range(lo, hi + 1, step)); os.makedirs(f'{OUT}/{name}', exist_ok=True); rs = []
    for f in os.listdir(f'{OUT}/{name}'): os.remove(f'{OUT}/{name}/{f}')
    takes = play(name, notes, sec + .4 if held else sec, .3, [(i, b, p, g, st) for i, (b, p, g, st) in enumerate(layers)]) if layers else [future(name, m, sec + (.4 if held else 0)) for m in notes]
    for m, x in zip(notes, takes):
        x = trim(x)
        if x is None: print('silent', name, m); continue
        start = 0
        if held: x, start, r = ring(x, sec); rs.append(r)
        else: x = x[:int(sec * SR)]; f = int(min(.5, sec * .3) * SR); x[-f:] *= np.linspace(1, 0, f) ** 1.5
        x = x * .11 / loud(x); top = np.abs(x).max(); x[:16] *= np.linspace(0, 1, 16)
        if top > .95: x = np.tanh(x / .95 * 1.0) * .95 if top < 1.6 else x * .95 / top
        ogg(f'{OUT}/{name}/{m}_{start:.5f}.ogg', x)
    return f'{name}: {len(takes)} notes' + (f', loops match {min(rs):.2f} to {max(rs):.2f}' if rs else '')
def hit(name):
    if name in SPARKS:
        x, db = spark(name); x[-400:] *= np.linspace(1, 0, 400); return keep(name, x, db)
    parts, rate, sec, db = KIT[name]; x = np.zeros(int(sec * SR * rate * 1.05) + SR)
    for i, (kit, note, gain) in enumerate(parts):
        ch, bank, prog = (9, 0, kit) if kit >= 0 else (0, 0, -kit) if kit > -1000 else (0, 8, -kit - 1040)
        y = play(f'kit_{name}{i}', [note], sec * rate + .3, .5, [(ch, bank, prog, 1, 0)], 110)[0]; y = y[:len(x)]; x[:len(y)] += y / (np.abs(y).max() + 1e-9) * gain
    x = trim(x)
    if x is None: return 'silent ' + name
    n = min(int(sec * SR), int(len(x) / rate) - 2); x = np.interp(np.arange(n) * rate, np.arange(len(x)), x)
    f = int(min(.6, sec * .4) * SR); x[-f:] *= np.linspace(1, 0, f) ** 2; x[:8] *= np.linspace(0, 1, 8)
    return keep(name, x, db)
def keep(name, x, db):
    x = x * .16 / loud(np.pad(x, (0, SR // 2))); top = np.abs(x).max(); x = x if top < .95 else x * .95 / top
    os.makedirs(f'{OUT}/kit', exist_ok=True)
    for f in os.listdir(f'{OUT}/kit'):
        if f.rsplit('_', 1)[0] == name: os.remove(f'{OUT}/kit/{f}')
    ogg(f'{OUT}/kit/{name}_{db}.ogg', x)
    return None

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); want = sys.argv[1:]
    with ThreadPoolExecutor(4) as ex:
        for r in list(ex.map(make, [n for n in [*BAND, *FUTURE] if not want or n in want])) + list(ex.map(hit, [n for n in [*KIT, *SPARKS] if not want or 'kit' in want])):
            if r: print(r)
