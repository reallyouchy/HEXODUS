"""Builds the leader court figures: python tools/court.py [Keys]. Needs bpy and HUMAN_DATA (see figures.py).

Each ruler is a sculpted face and body, a cut costume and regalia, on one shared skeleton, with five actions.
"""
import bpy, sys, os, random, lean
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from figures import *
from mathutils import Euler
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../art/court')
FPS = 30
GOLD = 'd2a03c'; IRON = '8d9298'; BRONZE = 'a8743a'; SILVER = 'c3c8cc'; WHITE = 'f1ebde'; EBONY = '1d1512'; WOOD = '5a3a22'
AF, AS, CA = 'african', 'asian', 'caucasian'
def f(**k): return {a.replace('__', '/').replace('_', '-').replace('-S-', '_'): b for a, b in k.items()}
def face(**k):
    """nose_hump_incr=.5 -> nose/nose-hump-incr; pairs of features use a ~ for the side."""
    out = {}
    for a, b in k.items():
        p = a.split('_')[0]; r = a.replace('_', '-')
        if p in ('eye', 'cheek'): out[('eyes/~-' if p == 'eye' else 'cheek/~-') + r] = b
        elif p == 'ear': out['ears/~-' + r] = b
        elif p == 'brows': out['eyebrows/eyebrows-' + r[6:]] = b
        else: out[p + '/' + r] = b
    return out

# sex, races, age 0-1, muscle, weight, skin texture, skin tint, eye colour, brows, brow dye, face, idle, tempo, prop
LEADERS = {
 'Cleopatra': dict(sex='f', race={CA: .7, AF: .3}, age=.05, muscle=.45, weight=.42, skin='young_caucasian_female2', tint='e2b994', eye='darkbrown', brow='eyebrow007', dye='1a1310', idle='poised', tempo=.9, prop='',
    face=face(nose_hump_incr=.45, nose_point_down=.2, chin_prominent_incr=.25, head_oval=.6, eye_scale_incr=.35, mouth_lowerlip_volume_incr=.3)),
 'Alexander': dict(sex='m', race={CA: 1}, age=.0, muscle=.72, weight=.45, skin='young_caucasian_male', tint='f2d2b4', eye='blue', brow='eyebrow003', dye='6b4726', idle='restless', tempo=1.05, prop='spear',
    face=face(nose_greek_incr=.7, chin_prominent_incr=.35, head_rectangular=.3, eye_scale_incr=.2, mouth_upperlip_volume_incr=.3)),
 'Mansa': dict(sex='m', race={AF: 1}, age=.25, muscle=.6, weight=.6, skin='middleage_african_male', tint='c8a58e', eye='blackbrown', brow='eyebrow006', dye='14100d', idle='generous', tempo=.8, prop='staff',
    face=face(cheek_volume_incr=.3, head_oval=.5, nose_width3_incr=.2)),
 'Tomyris': dict(sex='f', race={CA: .55, AS: .45}, age=.2, muscle=.72, weight=.45, skin='young_caucasian_female', tint='e6bd99', eye='green', brow='eyebrow009', dye='4a2a16', idle='mighty', tempo=1.0, prop='spear',
    face=face(cheek_bones_incr=.6, chin_width_incr=.25, nose_hump_incr=.25, eye_corner2_up=.3)),
 'Pachacuti': dict(sex='m', race={AS: .7, CA: .3}, age=.3, muscle=.7, weight=.5, skin='middleage_asian_male', tint='c99a74', eye='darkbrown', brow='eyebrow002', dye='14100e', idle='stately', tempo=.85, prop='staff',
    face=face(nose_hump_incr=.9, nose_scale_vert_incr=.3, cheek_bones_incr=.6, head_square=.4, ear_lobe_incr=.8)),
 'WuZetian': dict(sex='f', race={AS: 1}, age=.18, muscle=.4, weight=.5, skin='young_asian_female', tint='fbe2d0', eye='darkbrown', brow='eyebrow011', dye='15100f', idle='sleeves', tempo=.75, prop='',
    face=face(head_round=.45, eye_epicanthus_in=.3, mouth_scale_horiz_decr=.3, mouth_lowerlip_volume_incr=.35, cheek_volume_incr=.35)),
 'Kamehameha': dict(sex='m', race={AS: .5, AF: .25, CA: .25}, age=.3, muscle=.9, weight=.72, skin='middleage_asian_male', tint='a87450', eye='darkbrown', brow='eyebrow006', dye='120d0b', idle='mighty', tempo=.95, prop='spear',
    face=face(head_square=.6, nose_width3_incr=.5, nose_scale_horiz_incr=.4, chin_width_incr=.4, mouth_scale_horiz_incr=.3)),
 'Harald': dict(sex='m', race={CA: 1}, age=.35, muscle=.85, weight=.6, skin='middleage_caucasian_male', tint='f0cdb4', eye='ice', brow='eyebrow010', dye='a9713a', idle='boisterous', tempo=1.0, prop='axe',
    face=face(head_square=.4, nose_scale_vert_incr=.3, cheek_bones_incr=.4, brows_trans_down=.3)),
 'Cyrus': dict(sex='m', race={CA: .85, AS: .15}, age=.3, muscle=.6, weight=.5, skin='middleage_caucasian_male', tint='d6aa84', eye='brown', brow='eyebrow004', dye='1b1310', idle='generous', tempo=.8, prop='staff',
    face=face(nose_hump_incr=.7, nose_scale_vert_incr=.2, eye_scale_incr=.2, head_oval=.4)),
 'Moctezuma': dict(sex='m', race={AS: .75, CA: .25}, age=.25, muscle=.72, weight=.42, skin='young_asian_male', tint='b9835c', eye='blackbrown', brow='eyebrow002', dye='120e0c', idle='stately', tempo=.85, prop='staff',
    face=face(nose_hump_incr=.7, cheek_bones_incr=.7, head_diamond=.3, mouth_lowerlip_volume_incr=.3)),
 'Amanirenas': dict(sex='f', race={AF: 1}, age=.2, muscle=.75, weight=.55, skin='middleage_african_female', tint='a88672', eye='blackbrown', brow='eyebrow009', dye='0f0b09', idle='mighty', tempo=.9, prop='sword',
    face=face(cheek_bones_incr=.5, chin_prominent_incr=.25, forehead_scale_vert_incr=.3)),
 'Pakal': dict(sex='m', race={AS: .8, CA: .2}, age=.15, muscle=.6, weight=.42, skin='young_asian_male', tint='bb865e', eye='blackbrown', brow='eyebrow001', dye='130e0c', idle='stately', tempo=.75, prop='scepter',
    face=face(nose_hump_incr=1., nose_scale_vert_incr=.4, forehead_trans_backward=.8, mouth_lowerlip_volume_incr=.5, ear_lobe_incr=.6)),
 'Augustus': dict(sex='m', race={CA: 1}, age=.15, muscle=.58, weight=.42, skin='young_caucasian_male2', tint='f4d6bc', eye='grey', brow='eyebrow003', dye='7d5a34', idle='stately', tempo=.85, prop='scroll',
    face=face(nose_hump_incr=.4, chin_prominent_incr=.25, head_triangular=.4, cheek_bones_incr=.45, ear_wing_incr=.4, mouth_scale_horiz_decr=.2)),
 'Ashoka': dict(sex='m', race={CA: .55, AF: .25, AS: .2}, age=.2, muscle=.6, weight=.52, skin='middleage_caucasian_male', tint='b27f58', eye='brown', brow='eyebrow004', dye='15100d', idle='generous', tempo=.75, prop='',
    face=face(eye_scale_incr=.35, head_oval=.6, mouth_lowerlip_volume_incr=.4, ear_lobe_incr=.7, nose_scale_vert_incr=.15)),
 'Genghis': dict(sex='m', race={AS: 1}, age=.4, muscle=.8, weight=.65, skin='middleage_asian_male', tint='e0aa80', eye='brownlight', brow='eyebrow010', dye='1a1412', idle='mighty', tempo=.95, prop='sword',
    face=face(cheek_bones_incr=.8, head_round=.5, chin_width_incr=.4, brows_trans_down=.35, nose_width2_incr=.3)),
 'Elizabeth': dict(sex='f', race={CA: 1}, age=.35, muscle=.35, weight=.35, skin='middleage_caucasian_female', tint='fff4ee', eye='darkbrown', brow='eyebrow007', dye='b98a62', idle='poised', tempo=.8, prop='',
    face=face(nose_hump_incr=.75, nose_scale_vert_incr=.4, forehead_scale_vert_incr=.6, head_oval=.7, mouth_lowerlip_volume_decr=.35, mouth_upperlip_volume_decr=.4, eye_eyefold_angle_down=.3, chin_prominent_incr=.2)),
 'Shaka': dict(sex='m', race={AF: 1}, age=.0, muscle=1., weight=.45, skin='young_african_male', tint='b89078', eye='blackbrown', brow='eyebrow006', dye='0e0a08', idle='restless', tempo=1.15, prop='assegai',
    face=face(cheek_bones_incr=.4, chin_width_incr=.2, forehead_nubian_incr=.4)),
 'Napoleon': dict(sex='m', race={CA: 1}, age=.3, muscle=.45, weight=.68, skin='middleage_caucasian_male', tint='f8dcc8', eye='bluegreen', brow='eyebrow003', dye='3a281c', idle='waistcoat', tempo=.95, prop='',
    face=face(head_square=.35, nose_greek_incr=.5, nose_scale_vert_incr=.15, chin_prominent_incr=.4, cheek_volume_incr=.3, mouth_scale_horiz_decr=.25)),
 'Warden': dict(sex='m', race={CA: .6, AS: .4}, age=.6, muscle=.7, weight=.55, skin='old_caucasian_male', tint='dab394', eye='grey', brow='eyebrow010', dye='8f8880', idle='crossed', tempo=.9, prop='axe', face=face(nose_hump_incr=.5)),
 'Envoy': dict(sex='f', race={CA: .5, AF: .5}, age=.1, muscle=.5, weight=.45, skin='young_african_female', tint='d2a88a', eye='brown', brow='eyebrow009', dye='1a120e', idle='poised', tempo=.95, prop='scroll', face=face(head_oval=.4)),
}

def E(x=0, y=0, z=0): return Euler((x, y, z), 'XYZ').to_quaternion()
def mirror(v): return (v[0], -v[1], -v[2])
def smooth(t): t = max(0., min(1., t)); return t*t*(3 - 2*t)

# How each face is set when nobody has yet said anything.
SET = {
 'stern': {'eyebrows-~-down': .16, 'mouth-compression': .22, 'nose-compression': .1},
 'fierce': {'eyebrows-~-down': .34, 'nose-~-dilatation': .3, 'mouth-compression': .15, 'nose-compression': .15},
 'proud': {'eyebrows-~-extern-up': .4, 'mouth-elevation': .2, 'mouth-compression': .1},
 'grave': {'eyebrows-~-inner-up': .4, 'mouth-compression': .1},
 'wry': {'eyebrows-~-extern-up': .35, 'mouth-corner-puller': .35},
 'warm': {'eyebrows-~-inner-up': .2, 'mouth-corner-puller': .45},
}
MOODS = dict(Cleopatra='wry', Alexander='stern', Mansa='warm', Tomyris='fierce', Pachacuti='proud', WuZetian='proud', Kamehameha='fierce', Harald='fierce', Cyrus='warm', Moctezuma='grave', Amanirenas='fierce', Pakal='proud', Augustus='stern', Ashoka='grave', Genghis='stern', Elizabeth='proud', Shaka='fierce', Napoleon='stern', Warden='stern', Envoy='wry', David='grave',
 Quanah='grave', Lincoln='grave', Darius='proud', Timur='fierce', MariaTheresa='warm', Samudragupta='warm', Rajaraja='proud', Tamar='proud', Casimir='warm', Askia='grave', Gustavus='fierce', Cnut='wry', Ram='warm', Otto='stern', Stephen='grave', Conqueror='stern', Mansur='proud',
 Washington='stern', Charlemagne='proud', Saladin='grave', Suleyman='proud', Akbar='wry', Nobunaga='fierce', Bolivar='grave', Catherine='wry', Boudicca='fierce', Sejong='warm', Gajah='stern', Hiawatha='grave', Nzinga='proud', Justinian='grave', Theodora='proud', Frederick='wry', Isabella='grave', Ferdinand='stern', Harun='wry', Sargon='stern', Ashurbanipal='fierce', Gilgamesh='fierce', Nebuchadnezzar='proud', Jayavarman='warm', Kupe='stern', Hammurabi='grave', Ramses='proud', Pericles='stern', Leonidas='fierce', QinShiHuang='stern', Julius='wry', Ezana='grave', Dido='grave', PedroII='warm', Attila='fierce', JohnII='stern', William='grave')
def ideal(L):
    """As a court painter would have them: in their prime, and at their best weight."""
    if L.get('ideal'): return
    L['ideal'] = True; L['age'] = L['age'] * .45; L['weight'] = .47 + (L['weight'] - .5) * .5; L['muscle'] = max(L['muscle'], .6 if L['sex'] == 'm' else .5)
    if L['age'] < .3: L['skin'] = L['skin'].replace('middleage', 'young').replace('old', 'young')
def settle(key, L):
    """A likeness in its finest light. What marks each face stays, at half strength, over fine bones and clear eyes."""
    m = L['sex'] == 'm'; a = L['age']; out = {k: w * (.8 if L.get('true') else .55 if m else .45) for k, w in L['face'].items() if 'eye-bag' not in k and 'laugh' not in k}
    for k, w in SET[MOODS.get(key, 'stern')].items(): out['unit:' + k] = w * (.62 if m else .5)
    def more(k, w): out[k] = out.get(k, 0) + w
    # Shared by all: open eyes, high cheekbones, a clean jaw and an easy mouth.
    more('eyes/~-eye-scale-incr', .2 if m else .34); more('eyes/~-eye-height2-incr', .1 if m else .14); more('eyes/~-eye-bag-decr', .5); more('cheek/~-cheek-bones-incr', .38); more('cheek/~-cheek-inner-decr', .28 if m else .16)
    more('head/head-fat-decr', .4); more('head/head-age-decr', .5); more('unit:mouth-corner-puller', .03 if m else .08); more('mouth/mouth-angles-up', .06); more('neck/neck-double-decr', .5); more('nose/nose-hump-decr', .2)
    if m and L.get('true'): more('chin/chin-bones-incr', .16); more('eyebrows/eyebrows-trans-forward', .06); more('nose/nose-point-width-decr', .15); more('neck/neck-scale-vert-incr', .15)
    elif m:
        more('chin/chin-bones-incr', .32); more('chin/chin-prominent-incr', .22); more('chin/chin-width-incr', .12); more('eyebrows/eyebrows-trans-forward', .08); more('head/head-rectangular', .14); more('nose/nose-point-width-decr', .25); more('nose/nose-width3-decr', .2)
        more('torso/torso-vshape-incr', .3); more('neck/neck-scale-vert-incr', .2); more('neck/neck-scale-depth-decr', .08)
    else:
        more('head/head-oval', .4); more('head/head-scale-horiz-decr', .16); more('chin/chin-width-decr', .35); more('chin/chin-jaw-drop-decr', .2); more('chin/chin-prominent-incr', .1); more('eyebrows/eyebrows-trans-up', .35)
        more('nose/nose-volume-decr', .35); more('nose/nose-scale-horiz-decr', .28); more('nose/nose-point-up', .2); more('nose/nose-width3-decr', .3); more('eyes/~-eye-corner2-up', .2)
        more('mouth/mouth-lowerlip-volume-incr', .35); more('mouth/mouth-upperlip-volume-incr', .4); more('mouth/mouth-cupidsbow-incr', .3); more('neck/neck-scale-vert-incr', .35); more('neck/neck-scale-horiz-decr', .15)
    return out

STANCES = {
 # Arm poses (upperarm, forearm, hand) as world-axis eulers, all written for the left arm and
 # mirrored for the right. X<0 raises forward; Y<0 swings out; after a forward bend, Z<0 turns inward.
 'poised':   dict(L=((-.1, -.15, 0), (-1.15, 0, -.7), (0, 0, 0)), R=((-.35, -.05, 0), (-1.45, 0, -.55), (.0, 0, 0))),
 'restless': dict(L=((.25, -.6, 0), (0, 1.75, 0), (0, 0, 0)), R=((-.05, -.05, 0), (-.25, 0, 0), (0, 0, 0))),
 'generous': dict(L=((-.2, -.12, 0), (-.75, 0, -.2), (0, 0, 0)), R=((-.15, -.5, 0), (-1.0, 0, .1), (.95, 0, 0))),
 'crossed':  dict(L=((-.45, 0, 0), (-1.5, 0, -1.25), (0, 0, 0)), R=((-.4, 0, 0), (-1.42, 0, -1.1), (.3, 0, 0))),
 'stately':  dict(L=((.05, -.08, 0), (-.3, 0, 0), (0, 0, 0)), R=((-.15, -.18, 0), (-.85, 0, 0), (1., 0, 0))),
 'sleeves':  dict(L=((-.3, -.05, 0), (-1.3, 0, -.8), (0, 0, 0)), R=((-.3, -.05, 0), (-1.3, 0, -.8), (0, 0, 0))),
 'mighty':   dict(L=((.25, -.65, 0), (0, 1.8, 0), (0, 0, 0)), R=((-.12, -.72, 0), (-1.12, 0, .2), (0, 0, 0))),
 'waistcoat': dict(L=((.28, -.12, 0), (-.5, 0, .9), (0, 0, 0)), R=((-.32, -.04, 0), (-1.5, 0, -1.05), (.2, 0, 0))),
 'boisterous': dict(L=((.2, -.55, 0), (0, 1.65, 0), (0, 0, 0)), R=((.2, -.55, 0), (0, 1.65, 0), (0, 0, 0))),
}

def pose_at(fig, action, t, dur):
    """Return {bone: (quat_world_relative, scale, loc)} at time t in seconds."""
    L = fig.L; st = STANCES[L['idle']]; tempo = L['tempo']; m = fig.m
    P = {}
    def put(b, q, sc=None, lo=None):
        q0, s0, l0 = P.get(b, (Quaternion(), None, None))
        P[b] = (q @ q0 if q else q0, sc or s0, lo or l0)
    w = 2*pi/dur
    # Base stance arms.
    UL, FL, HL = st['L']; UR, FR, HR = st['R']
    held = L['prop'] in ('spear', 'assegai', 'staff') and L['idle'] in ('restless', 'boisterous')
    if held: UR, FR, HR = (-.1, -.72, 0), (-1.38, 0, .1), (0, 0, 0)
    arms = {'L': [list(UL), list(FL), list(HL)], 'R': [list(mirror(UR)), list(mirror(FR)), list(mirror(HR))]}
    # Breathing and weight shift, scaled by personality.
    br = sin(w*t*round(dur/3.2 + .5))
    sway = sin(w*t)
    spine = [.02*br, .03*sway*tempo, 0]; chest = [.015*br, 0, .02*sway]; head = [0, 0, 0]; neck = [0, 0, 0]
    hips = [0, .025*sway*tempo, .015*sway]
    jaw = 1.; jawx = 1.; brow = [0, 0, 0]; browz = 0.; eye = 1.
    def blink(c):
        nonlocal eye
        d = abs(t - c)
        if d < .09: eye = min(eye, .1 + d/.09*.9)
    # Head glance pattern (periodic in dur).
    head[2] += .18*sin(w*t + .6)*tempo
    head[0] += .05*sin(2*w*t)
    if action == 'Idle':
        for c in (dur*.27, dur*.81): blink(c)
        kind = L['idle']
        if kind == 'restless':
            spine[1] += .05*sin(2*w*t); head[2] += .15*sin(3*w*t)
            arms['R'][0][0] += -.15*sin(w*t)
        elif kind == 'poised':
            head[1] += .1*sin(w*t + 1.); arms['R'][1][0] += -.12*sin(w*t)
        elif kind == 'generous':
            arms['L'][0][1] += -.15*smooth(.5 + .5*sin(w*t)); arms['R'][0][1] += .15*smooth(.5 + .5*sin(w*t))
        elif kind == 'crossed':
            head[0] += -.05; head[2] += .12*sin(w*t*2)
            brow = [0, 0, 0]; browz = -.004
        elif kind == 'mighty':
            chest[0] += -.04*br; spine[0] += -.03
        elif kind == 'boisterous':
            spine[1] += .07*sway; head[1] += .08*sway; chest[2] += .05*sin(w*t*2)
        elif kind == 'sleeves':
            head[0] += -.03; neck[0] += .02*sin(w*t)
    elif action == 'Talk':
        blink(dur*.55)
        jaw = 1 + 1.6*max(0., sin(w*t*5)) * (.6 + .4*sin(w*t*2.3))
        jawx = 1. - .1*(jaw - 1)
        head[0] += .07*sin(w*t*3); head[2] += .1*sin(w*t*2)
        g = smooth(.5 + .5*sin(w*t*2))
        side = 'L' if L['prop'] else 'R'
        if L['idle'] == 'sleeves':
            neck[0] += .05*sin(w*t*2)
        elif L['idle'] == 'crossed':
            head[2] += .1*sin(w*t*3)
        else:
            arms[side][0][0] += -.45*g; arms[side][1][0] += -.5*g
            arms[side][0][1] += (-.25 if side == 'L' else .25)*g
            arms[side][2][2] += (.3 if side == 'L' else -.3)*g
        brow = [0, 0, 0]; browz = .004*sin(w*t*2)
    elif action == 'Greet':
        k = smooth(t/(dur*.3)) * (1 - smooth((t - dur*.7)/(dur*.3)))
        blink(dur*.85)
        kind = L['idle']
        if kind in ('sleeves', 'poised', 'stately', 'generous'):
            spine[0] += .2*k; neck[0] += .12*k; head[0] += .14*k  # bow
            if kind == 'generous':
                arms['L'][0][1] += -.7*k; arms['R'][0][1] += .7*k; arms['L'][1][0] += .5*k; arms['R'][1][0] += .5*k
        elif kind in ('restless', 'mighty'):
            if L['prop']: arms['R'][0][0] -= .5*k; arms['R'][1][0] += .45*k; arms['R'][0][1] += .25*k  # raise the weapon in salute
            else: arms['R'] = [[-1.1*k + arms['R'][0][0]*(1-k), .1, 0], [-1.6*k, 0, (.9*k)], [0, 0, 0]]
            head[0] += .08*k; chest[0] += -.05*k
        elif kind == 'crossed':
            head[0] += .25*k*sin(min(pi, t/dur*2*pi*1.5)); brow = [0, 0, 0]
        elif kind == 'boisterous':
            arms['R'] = [[-.3*k, .1 + 1.9*k, 0], [-.4*k, 0, .6*k*sin(w*t*4)], [0, 0, 0]]  # big wave
            spine[1] += .08*k; browz = .008*k; jaw = 1 + 1.2*k
        browz += .005*k
    elif action == 'Angry':
        k = smooth(t/(dur*.25)) * (1 - smooth((t - dur*.75)/(dur*.25)))
        brow = [0, .35*k, 0]; browz = -.006*k; eye = 1 - .25*k
        jaw = 1 + .5*k*(1 + sin(w*t*6)); jawx = 1 + .25*k
        spine[0] += .1*k; head[0] += .1*k
        kind = L['idle']
        if kind in ('restless', 'boisterous', 'mighty'):
            arms['R'] = [[-1.2*k, .25*k, 0], [-.2*k, 0, .0], [0, 0, 0]]  # point / brandish
            spine[1] += -.1*k
        elif kind in ('sleeves', 'poised'):
            head[2] += .35*k; head[0] += -.15*k; spine[2] += .2*k  # cold turn away, chin up
        elif kind == 'crossed':
            arms['R'] = [[-1.5*k, .2, 0], [-.4*k, 0, 0], [0, 0, 0]]  # raise the axe
        else:
            arms['R'][0][0] += -.35*k*abs(sin(w*t*3)); head[2] += .2*k*sin(w*t*3)  # staff thump
    elif action == 'Pleased':
        k = smooth(t/(dur*.25)) * (1 - smooth((t - dur*.75)/(dur*.25)))
        browz = .008*k; jawx = 1 + .35*k; jaw = 1 + .3*k; eye = 1 - .3*k
        head[1] += .12*k*sin(w*t); head[0] += -.08*k*sin(w*t*2)
        kind = L['idle']
        if kind == 'boisterous':
            spine[0] += .12*k*sin(w*t*6); chest[0] += .08*k*sin(w*t*6); jaw = 1 + 1.5*k*abs(sin(w*t*6))  # belly laugh
        elif kind == 'generous':
            arms['R'] = [[-.6*k, .1, 0], [-1.7*k, 0, .9*k], [0, 0, 0]]  # hand to heart
        elif kind in ('restless', 'mighty'):
            spine[1] += .1*k*sin(w*t*3); arms['L'][0][1] += -.5*k
        else:
            head[0] += .1*k  # gracious nod
    P['hips'] = (E(*hips), None, None)
    P['spine'] = (E(*spine), None, None)
    P['chest'] = (E(*chest), None, None)
    P['neck'] = (E(*neck), None, None)
    P['head'] = (E(*head), None, None)
    for n in ('L', 'R'):
        u, f, h = arms[n]
        P['upperarm.'+n] = (E(*u), None, None)
        P['forearm.'+n] = (E(*f), None, None)
        P['hand.'+n] = (E(*h), None, None)
        P['eye.'+n] = (Quaternion(), (1, 1, max(.08, eye)), None)
        sgn = 1 if n == 'L' else -1
        P['brow.'+n] = (E(brow[0], sgn*brow[1], 0), None, (0, 0, browz))
    P['jaw'] = (Quaternion(), (jawx, 1, jaw), None)
    return P

ACTIONS = [('Idle', 4.8), ('Talk', 2.4), ('Greet', 2.2), ('Angry', 2.4), ('Pleased', 2.2)]


class Fig:
    def __init__(s, key, L): s.key = key; s.L = L; s.m = L['sex'] == 'm'

    def build(s):
        L = s.L; ideal(L); h = Human(L['sex'], L['race'], L['age'], L['muscle'], L['weight'], shape=settle(s.key, L), height=1.71 if s.m else 1.645)
        h.pose(grip=('R',) if L['prop'] else (), curl=.42); t = Tailor(h); s.h = h; s.t = t
        J = h.joint; s.hip = J('upperleg01.L').z; s.waist = J('spine04').z + .03; s.ribs = J('spine03').z; s.bust = J('spine02').z + .02; s.sh = J('upperarm01.L'); s.neck = J('neck01'); s.eye = J('eye.L')
        s.knee = J('lowerleg01.L').z; s.ankle = J('foot.L').z; s.grip = h.palm('R')
        t.face('eyes_high-poly', mat='Eye|' + dict(hazel='brownlight').get(L['eye'], L['eye'])); t.face('eyelashes_eyelashes0' + ('1' if not s.m else '2'), '120d0b', 'Lash|eyelashes0' + ('1' if not s.m else '2')); t.face('eyebrows_' + L['brow'], L['dye'], 'Lash|' + L['brow']); t.face('teeth_teeth_base', 'e8dcc8', 'Teeth|')
        getattr(s, s.key.lower())(t); s.prop(t)

    # ---- patterns shared by several wardrobes
    def bodice(s, col, d=.008, low=None, neck=.09, sleeve=0., vee=0., mat='cloth', smooth=2, fold=.002, deep=0.):
        """Fitted top. sleeve: 0 none, 1 to the elbow, 2 to the wrist. neck: opening radius, vee: depth of the front opening."""
        low = s.waist - .06 if low is None else low; N = s.neck
        def sel(p, b):
            if b.startswith(('upperarm', 'forearm')):
                k = s.arm(p, b[-1]); return k <= sleeve
            if b not in ('hips', 'spine', 'chest', 'clav.L', 'clav.R', 'neck', 'thigh.L', 'thigh.R'): return False
            if p.z < low: return False
            q = hypot(p.x, (p.y - N.y) * .9)
            if p.z > N.z - .045 and q < neck: return False
            if b == 'neck' and p.z > N.z - .01: return False
            if vee and p.y < N.y and p.z > N.z - .05 - vee and abs(p.x) < neck * .95 * (p.z - (N.z - .05 - vee)) / vee: return False
            return True
        s.t.shell(sel, d, col, mat, smooth, fold)
    def arm(s, p, n):
        S, E, Q = s.h.joint('upperarm01.' + n), s.h.joint('lowerarm01.' + n), s.h.joint('wrist.' + n); a = (p - S).dot(E - S) / (E - S).length_squared; return a if a < 1 else 1 + max(0, (p - E).dot(Q - E) / (Q - E).length_squared)
    def cuff(s, n, t0, t1, col, d=.006, mat='metal'): s.t.shell(lambda p, b: b.endswith('.' + n) and b.startswith(('upperarm', 'forearm')) and t0 <= s.arm(p, n) <= t1, d, col, mat, 1, 0)
    def collar(s, r0, r1, col, d=.012, mat='metal', y=.0, squash=1.):
        N = s.neck + Vector((0, y, 0)); g = lambda p: Vector((p.x, p.y - N.y, (p.z - N.z) * squash)).length
        s.t.shell(lambda p, b: b in ('chest', 'clav.L', 'clav.R', 'neck', 'upperarm.L', 'upperarm.R') and r0 < g(p) < r1 and p.z < N.z + .02, d, lambda p: col(g(p), p) if callable(col) else col, mat, 2, 0)
    def beads(s, r, col, size=.008, n=44, mat='metal', y=0., drop=0., span=pi):
        """A string of beads lying on whatever is worn."""
        for i in range(n):
            a = -span + 2 * span * (i + .5) / n; z = s.neck.z - .012 - drop * (.5 + .5 * cos(a)) ** 1.4 - r * .35 * (.5 + .5 * cos(a)); q = min(s.t.radius(a, z, s.neck.y), .105 + drop * .35 + r); s.t.ball((sin(a) * q, s.neck.y - cos(a) * q, z), size, col(i) if callable(col) else col, mat, 'chest', 8, 6)
    def round(s, p, n):
        """The angle of a point about the arm, nought at the front."""
        S = s.h.joint('upperarm01.' + n); ax = (s.h.joint('lowerarm01.' + n) - S).normalized(); u = Vector((0, -1, 0)); u = (u - ax * u.dot(ax)).normalized(); return atan2((p - S).dot(ax.cross(u)), (p - S).dot(u))
    def over(s, n, top, low): return lambda p, b: b in ('upperarm.' + n, 'clav.' + n) and top <= s.arm(p, n) <= low and abs(p.x) > abs(s.sh.x) - .045
    def straps(s, n, col, gap, low=.42, d=.022, k=20):
        """Leather strips hanging over the shoulder, moving with it."""
        cut = lambda p: abs((s.round(p, n) * k / tau) % 1 - .5)
        s.t.shell(s.over(n, -.14, low), d + .008, lambda p: GOLD if s.arm(p, n) > low - .06 else gap if cut(p) > .43 else col, 'leather', 2, 0, hide=False, fine=2, relief=lambda p: -.005 if cut(p) > .43 else 0)
    def plates(s, n, cols, rows, mat='metal', low=.66, d=.024, k=0):
        """Overlapping lames that follow the shoulder."""
        at = lambda p: (s.arm(p, n) + .34) / (low + .34) * rows
        s.t.shell(s.over(n, -.34, low), d, lambda p: mixc(c := cols[int(max(0, at(p)) + ((s.round(p, n) * k / tau) // 1 if k else 0)) % len(cols)], '17110c', .55 if at(p) % 1 < .12 else .0), mat, 2, 0, hide=False, fine=2, relief=lambda p: .008 * (at(p) % 1))
    def belt(s, z, w, col, d=.02, mat='cloth', buckle=None):
        t = s.t; n = 72; t.rings([(z + w / 2, t.loop(z, d, n)), (z + w * .3, t.loop(z, d + .006, n)), (z - w * .3, t.loop(z, d + .006, n)), (z - w / 2, t.loop(z, d, n))], col, mat, 'hips', thick=1)
        if buckle: t.ball((0, -t.torso(0, z) - d - .008, z), (.03, .01, .028), buckle, 'metal', 'hips')
    def trousers(s, col, low=None, d=.012, mat='cloth'):
        s.t.shell(lambda p, b: b in ('hips', 'thigh.L', 'thigh.R', 'shin.L', 'shin.R') and p.z < s.waist + .03 and p.z > (low or s.ankle + .05), d, col, mat, 3, .004)
    def boots(s, col, top=None, d=.012, mat='leather'):
        s.t.shell(lambda p, b: b.startswith(('shin', 'thigh')) and p.z < (top or s.ankle + .22), d, col, mat, 2, 0)
        for n in 'LR':
            a = s.h.joint('foot.' + n); b = s.h.joint('toe3-1.' + n); s.t.tube([a + Vector((0, .05, -.03)), a + Vector((0, .0, -.035)), b + Vector((0, 0, .0)), b + Vector((0, -.06, -.012))], [.045, .052, .05, .03], col, mat, 'shin.' + n, 14, flat=.8)
    def sandals(s, col):
        for n in 'LR':
            for z in (.03, .07, .11): s.t.shell(lambda p, b, z=z: b == 'shin.' + n and abs(p.z - s.ankle - z) < .011, .005, col, 'leather', 0, 0, hide=False)
    def earring(s, col, r=.012, drop=.0, mat='metal'):
        for q in (1, -1):
            e = max((v for v in s.t.V if v[0] * q > 0 and abs(v[2] - s.eye.z + .035) < .02), key=lambda v: v[0] * q); c = Vector(e) + Vector((q * .004, 0, -.006)); s.t.ball(c, (r * .5, r, r), col, mat)
            if drop: s.t.ball(c - Vector((0, 0, drop)), (r * .6, r * .6, drop * .55), col, mat)
    def hair(s, name, dye, tex=None, lift=0., **more):
        """name: one of the older cuts, or a style of groom.py."""
        import groom; t = s.t; st = groom.OLD.get(name, name)
        if st == 'long' and s.m: more.setdefault('length', .30)
        t.groom(st, dye, **more); c = t.top.y; z = t.brow; col = groom.dye(dye)
        if name == 'elvs_double_mh_braid':
            for q in (1, -1): P = [Vector((q * .058, c + .085, z - .085)), Vector((q * .085, c + .06, z - .16)), Vector((q * .105, c + .02, z - .25))] + [Vector((q * (.11 - .004 * i), -t.radius(q * .75, z - .33 - .07 * i, 0) * .72 - .012, z - .33 - .07 * i)) for i in range(5)]; t.braid(P, [.016, .017, .018, .017, .016, .014, .011, .006], col, 'chest')
        if name.startswith('elvs_reverse') or 'bun_brown' in name:
            y, zz, r = (c + .098, z - .052, .030) if name.startswith('elvs') else (c + .098, z + .058, .030); P = [Vector((sin(a) * r, y + .012 * (1 + sin(a * .5)), zz + cos(a) * r)) for a in np.linspace(0, tau, 13)]; t.braid(P, [.0135] * 13, col, 'head'); t.ball((0, y + .006, zz), (.022, .016, .022), col, 'hairball', n=14, m=10)
    def cap_hair(s, col, low=.03, d=.006, back=-.02, mat='fur'):
        """Close-cropped hair, combed out from the whorl."""
        t = s.t; deep = t.scalp(); t.groom('crop', col); return lambda p: deep(p) > .004
    def plume(s, base, tip, w, col, tipcol=None, bone='head', curve=.0, n=16):
        """One feather: a vaned blade with a quill."""
        a, b = Vector(base), Vector(tip); ax = (b - a); L = ax.length; u = ax.normalized(); side = u.cross(Vector((0, 1, 0))); side = side.normalized() if side.length > .1 else Vector((1, 0, 0)); fw = side.cross(u); V = []; F = []; C = []
        for i in range(n + 1):
            t = i / n; c = a + ax * t + fw * curve * L * t * t; q = w * (sin(pi * min(1, .12 + .88 * t)) ** .6) * (1 - .25 * (i % 2) * t); k = lin(tipcol or col) if t > .72 else lin(col)
            for e, z in ((-1, .3), (0, 0), (1, .3)): V.append(c + side * e * q + fw * -z * q * .5); C.append(tuple(x * (1 if e else .72) for x in k))
        for i in range(n):
            for j in (0, 1): q = i * 3 + j; F += [(q, q + 1, q + 4, q + 3), (q + 3, q + 4, q + 1, q)]
        s.t.add(V, F, C, 'feather', bone, solid=False)

    # ---- the wardrobes
    def cleopatra(s, t):
        lapis, red = '1f4f9c', 'b5332a'; pleat = lambda p: mixc('fbf6ea', 'd9cfba', .5 + .5 * sin(atan2(p.x, -p.y) * 60))
        s.bodice(pleat, .005, neck=.14, vee=.1, fold=0); t.skirt(s.waist, .03, .09, pleat, 34, .008, cy=.0); s.belt(s.waist - .01, .05, GOLD, .012, 'metal')
        t.ribbon([(.02, s.waist - .02), (.05, .7), (.06, .4), (.05, .2)], .075, lambda p: red if abs(p.x - .03) < .024 else GOLD, d=.012, bone='hips'); t.ribbon([(-.1, s.waist - .02), (-.12, .75), (-.13, .55)], .05, lapis, d=.012, bone='hips')
        ring = lambda g, p: (GOLD, lapis, GOLD, 'b5332a', GOLD, '2f8f86', GOLD)[int((g - .06) / .0175) % 7] if int(atan2(p.x, -p.y) * 24) % 2 or int((g - .06) / .0175) % 2 == 0 else mixc(GOLD, '7a4a12', .4)
        s.collar(.06, .185, ring, .012); [s.beads(.075, GOLD, .0075, 34, drop=.075)]
        for n in 'LR': s.cuff(n, .5, .62, GOLD); s.cuff(n, 1.72, 1.86, lambda p: lapis if int(p.z * 160) % 3 == 0 else GOLD)
        s.hair('toigo_blunt_bob_with_bangs', '17120f'); z = t.brow
        t.crown([(.016, .021), (.005, .025), (-.006, .021)], GOLD)
        e = t.top; f0 = Vector((0, e.y - t.skull(0, z, e.y) - .024, z)); t.tube([f0 + Vector((0, .004, -.01)), f0 + Vector((0, -.012, .02)), f0 + Vector((0, -.004, .04)), f0 + Vector((0, -.022, .052))], [.007, .009, .008, .005], GOLD); t.ball(f0 + Vector((0, -.004, .035)), (.013, .004, .016), lapis)
        for i in range(24): a = pi * (.25 + 1.5 * i / 23); q = .112; t.ball((sin(a) * q, e.y - cos(a) * q * 1.05, z - .06 - .02 * (i % 3)), .005, GOLD, n=6, m=4)
        s.earring(GOLD, .011, .03); s.makeup = dict(lip='a8343a', kohl=1.)
    def alexander(s, t):
        low = s.waist - .02
        s.bodice('8d2430', .008, sleeve=.55, low=s.hip - .02); t.skirt(s.waist - .03, s.knee + .08, .07, 'a02a35', 20, .012)
        # Muscle cuirass with a gilded border and gorgon.
        s.bodice(lambda p: GOLD if p.z < s.waist + .012 or abs(hypot(p.x, p.y - s.neck.y) - .12) < .014 and p.z > s.sh.z - .02 else mixc('b98d4b', 'e2c27c', max(0, min(1, (p.z - 1.1) * 2))), .02, low=s.waist - .01, neck=.115, mat='metal', smooth=1, fold=0)
        for row, z1 in ((0, s.waist - .17), (1, s.waist - .23)):
            for i in range(22): a = tau * i / 22 + row * .14; r = t.radius(a, s.waist - .06, 0) + .004 + row * -.004; r2 = r + .035; m = 'efe3c8' if row == 0 else 'b53a3c'; t.tube([(sin(a) * r, -cos(a) * r, s.waist - .015), (sin(a) * r2, -cos(a) * r2, z1)], .023, m, 'leather', 'hips', 8, flat=.22); t.ball((sin(a) * r2, -cos(a) * r2, z1), (.014, .014, .016), GOLD, 'metal', 'hips', 8, 5)
        f0 = s.bust + .02; r = t.radius(0, f0, 0); t.ball((0, -r - .004, f0), (.032, .014, .034), GOLD, 'metal', 'chest'); [t.tube([(cos(a) * .026, -r - .012, f0 + sin(a) * .028), (cos(a + .2) * .042, -r - .016, f0 + sin(a + .2) * .044)], [.005, .002], GOLD, 'metal', 'chest', 6) for a in np.linspace(0, tau, 12, False)]
        for n, q in (('L', 1), ('R', -1)):
            s.straps(n, 'efe3c8', '8d2430')
        t.cloak(s.sh.z + .035, .16, .17, lambda p: GOLD if p.z < .2 else '9a1f2e', arc=1.75, folds=11, lining='6b1420'); [t.ball((q * .105, s.neck.y - .055, s.sh.z + .035), (.022, .012, .022), GOLD, 'metal', 'chest') for q in (1, -1)]
        s.belt(s.waist + .0, .035, '6b3a22', .03, 'leather', GOLD); s.boots('7a4a2a', s.ankle + .2)
        s.hair('short03', '94693a'); t.ring_locks(lambda p, d=t.scalp(): d(p) > .002, '94693a', 620, .045)
        t.crown([(.022, .018), (.012, .022), (.002, .018)], GOLD); s.makeup = {}
    def mansa(s, t):
        W = 'f4ecdc'; trim = lambda p: GOLD if (abs(p.x) < .06 and p.z > .7 and p.y < 0 and (int(p.z * 70) % 4 == 0 or abs(abs(p.x) - .05) < .008)) or p.z < .09 else W
        s.bodice(trim, .014, neck=.085, sleeve=.3, fold=.004); t.skirt(s.waist + .02, .03, .15, trim, 15, .03, d=.03)
        for n in 'LR': t.sleeve(n, .095, .2, -.12, 1.55, lambda p: GOLD if False else W, drop=.17, folds=6, amp=.012, lining='e3c98a')
        s.collar(.06, .15, lambda g, p: GOLD if int(g * 130) % 3 else '7a4a14', .024); s.beads(.09, GOLD, .013, 34, drop=.14); s.beads(.08, '2a4f8e', .009, 34, drop=.07)
        t.cloak(s.sh.z + .04, .12, .2, lambda p: GOLD if abs(p.z - .2) < .03 or abs(p.z - .27) < .008 else '23407f', arc=1.5, folds=9)
        t.crown([(.092, .012, .5), (.084, .016, .72), (.062, .02, .9), (.03, .022), (-.012, .018)], W, 'cloth', cap=True)
        for k in range(5): t.crown([(.010 + k * .013, .024 - k * .001), (.002 + k * .013, .029 - k * .001), (-.007 + k * .013, .024 - k * .001)], (W, 'e6dac2')[k % 2], 'cloth')
        # A tall gold crown rises from the turban.
        z = t.brow; t.crown([(.076, .014, .96), (.062, .02, .98), (.046, .02)], GOLD)
        for i in range(16): a = tau * i / 16; r = t.skull(a, z, t.top.y) + .013; t.tube([(sin(a) * r, t.top.y - cos(a) * r, z + .07), (sin(a) * r * 1.03, t.top.y - cos(a) * r * 1.03, z + .098 + .016 * (i % 2 == 0))], [.009, .002], GOLD, n=6)
        t.ball((0, t.top.y - t.skull(0, z, t.top.y) - .02, z + .058), (.012, .008, .015), 'b8283a', 'gem'); t.beard('120e0c', .035, 1300); s.earring(GOLD, .012); [s.cuff(n, 1.8, 1.92, GOLD) for n in 'LR']; s.makeup = {}
    def tomyris(s, t):
        B, G = '6b2338', GOLD; dots = lambda p: G if p.z < s.knee + .1 or abs(p.x) < .012 and p.y < 0 else woven('rose', 1.5, int(p.z * 42) % 3 == 0 and int(atan2(p.x, -p.y) * 14) % 2 == 0, B, G)
        s.trousers('8c5a34'); s.bodice(dots, .014, neck=.075, sleeve=1.95, low=s.waist - .04, fold=.003); t.skirt(s.waist, s.knee + .07, .09, dots, 11, .014, open=.12); s.boots('5a3520', s.ankle + .24)
        # Scale cuirass.
        for k in range(9):
            z = s.waist + .02 + k * .03
            for i in range(34): a = tau * (i + .5 * (k % 2)) / 34; r = t.torso(a, z, 0) + .024; t.ball((sin(a) * r, -cos(a) * r, z), (.017, .017, .021), mixc('c08a3c', 'f0cf7a', (i * 7 + k) % 5 / 5), 'metal', 'chest' if z > s.ribs else 'spine', 6, 4, Quaternion((0, 0, 1), a))
        s.belt(s.waist - .0, .06, '4a2a1a', .024, 'leather', G); s.beads(.08, G, .01, 34, drop=.03)
        t.cloak(s.sh.z + .04, .5, .1, '3f5a4a', arc=1.6, folds=9, lining='7a5a3a'); t.tuft([(Vector((sin(a) * (r := min(.19, t.radius(a, s.sh.z + .02, 0) + .0)), -cos(a) * r, s.sh.z + .045 - .02 * abs(cos(a)))), Vector((sin(a), -cos(a), -.2))) for a in np.linspace(.7, tau - .7, 520)], '7a4c2c', 'fur', 'chest', .055, .007, .8, .2)
        s.hair('elvs_double_mh_braid', '7b3a1c')
        t.crown([(.33, .0, .06, .05), (.27, .0, .16, .04), (.18, .0, .42, .02), (.1, .006, .8), (.04, .016), (-.014, .02)], lambda p: G if int((p.z - t.brow) * 46) % 4 == 0 else B, 'cloth', cap=True); t.crown([(.022, .022), (.008, .027), (-.008, .022)], G)
        for q in (1, -1): t.tube([(q * .085, t.top.y, t.brow + .01), (q * .1, t.top.y - .01, t.brow - .08), (q * .085, t.top.y - .02, t.brow - .17)], .015, B, 'cloth', 'head', 8, flat=.35); t.tube([(q * .06, t.top.y - .1, t.brow + .02), (q * .1, t.top.y - .1, t.brow + .1), (q * .06, t.top.y - .09, t.brow + .16)], [.009, .007, .002], G)
        s.earring(G, .012, .02); s.makeup = dict(lip='a34a44', kohl=.5)
    def pachacuti(s, t):
        def tocapu(p):
            a = int(floor(atan2(p.x, -p.y) * 5.2)); b = int(p.z * 17); f0 = (atan2(p.x, -p.y) * 5.2) % 1; g = (p.z * 17) % 1; c = ('b52a2a', 'e6c04a', '1d1a1e', 'f0e8d6', '6b2a5a')[(a * 3 + b * 2) % 5]; return ('f0e8d6', 'b52a2a', 'e6c04a')[(a + b) % 3] if .3 < f0 < .7 and .3 < g < .7 else c
        band = lambda p: tocapu(p) if s.waist - .02 < p.z < s.waist + .1 else ('e6c04a' if int(p.z * 90) % 4 == 0 else 'b52a2a') if p.z < s.knee + .1 else '8f1f24' if p.z < s.waist + .3 else tocapu(p)
        s.bodice(band, .014, neck=.08, sleeve=.45, vee=.03); t.skirt(s.waist + .02, s.knee + .04, .035, band, 9, .008, d=.016); s.collar(.055, .125, lambda g, p: GOLD if int(g * 150) % 3 else 'a86f1c', .018)
        r = t.radius(0, s.bust, 0); t.ball((0, -r - .008, s.bust), (.075, .012, .075), GOLD, 'metal', 'chest', 28); [t.tube([(cos(a) * .07, -r - .012, s.bust + sin(a) * .07), (cos(a) * .1, -r - .01, s.bust + sin(a) * .1)], [.008, .002], GOLD, 'metal', 'chest', 6) for a in np.linspace(0, tau, 20, False)]
        t.cloak(s.sh.z + .04, .22, .13, lambda p: tocapu(p) if p.z < .42 else 'e9ddc4', arc=1.45, folds=8, lining='b52a2a')
        for n in 'LR': s.cuff(n, 1.6, 1.9, GOLD); t.shell(lambda p, b, n=n: b == 'shin.' + n and abs(p.z - s.knee + .06) < .03, .012, 'b52a2a', 'fur', 1); s.cuff(n, .55, .62, GOLD)
        s.sandals('7a4a2a'); s.hair('bob01', '100c0b')
        for k in range(4): t.crown([(.018 + k * .013, .016), (.01 + k * .013, .022), (.002 + k * .013, .016)], ('b52a2a', 'e6c04a', '1d5a4a', 'b52a2a')[k], 'cloth')
        c = t.top.y; z = t.brow; r = t.skull(0, z, c) + .022; t.tuft([(Vector((x, c - r + x * x * 3, z + .012)), Vector((0, -.25, -1))) for x in np.linspace(-.055, .055, 90)], 'c22b2b', 'fur', 'head', .045, .004, .2, .05)
        t.plate([(cos(a) * .034, sin(a) * .04) for a in np.linspace(0, tau, 24, False)], GOLD, 'metal', 'head', .006, lambda x, y, k: Vector((x, c - r - .006 - k, z + .062 + y))); [s.plume((x, c - r + .004, z + .09), (x * 2.2, c - r + .01, z + .3 - abs(x) * 1.6), .017, k, 'f4efe2') for x, k in ((-.02, '1b1a20'), (0, 'f4efe2'), (.02, 'b52a2a'))]
        s.earring(GOLD, .024); s.makeup = {}
    def wuzetian(s, t):
        R, G = '9c1f26', GOLD; phoenix = lambda p: G if abs(abs(p.x) - .012) < .006 and p.y < -.02 else woven('damask', .9, sin(p.x * 60 + 3 * sin(p.z * 22)) + sin(p.z * 55 + 2 * sin(p.x * 30)) > 1.35, R, G)
        s.bodice('f3e6cc', .006, neck=.09, vee=.12, sleeve=1.9); s.bodice(phoenix, .018, neck=.105, vee=.22, sleeve=.3, fold=.003); t.skirt(s.bust - .06, .0, .2, phoenix, 13, .02, d=.02)
        for n in 'LR': t.sleeve(n, .085, .19, -.12, 1.75, lambda p: phoenix(p), drop=.32, folds=5, amp=.01, lining='2c5c6e')
        N = s.neck; [t.ribbon([(q * 1.9, N.z + .012, .8), (q * 1.1, N.z - .02), (q * .55, N.z - .09), (q * .12, s.bust - .04), (-q * .05, s.bust - .1)], .055, lambda p: G if int((p.x + p.z) * 90) % 5 == 0 else '1f5a52', d=.012, bone='chest') for q in (1, -1)]
        t.ribbon([(a, s.bust - .1) for a in np.linspace(-pi, pi, 14)], .1, lambda p: G if abs(p.z - s.bust + .1) > .036 or int(atan2(p.x, -p.y) * 9) % 2 == 0 else '1f5a52', d=.02); t.ribbon([(0, s.bust - .14), (.02, .8), (.0, .5), (.02, .25)], .07, '1f5a52', d=.02, bone='hips')
        s.hair('rehmanpolanski_hair_bun_brown', '0f0b0b'); e = t.top; z = t.brow
        for c, r in (((0, .03, .1), (.075, .07, .055)), ((0, .035, .16), (.055, .05, .045)), ((.062, .035, .1), (.04, .055, .05)), ((-.062, .035, .1), (.04, .055, .05))): t.ball(Vector((c[0], e.y + c[1], z + c[2])), r, '100c0c', 'hairball', n=20, m=12)
        # Phoenix crown: gold filigree, hanging pearls and pins.
        t.crown([(.075, .0, .9), (.06, .022, .98), (.03, .03), (.018, .028)], G); r = t.skull(0, z, e.y) + .034
        for i in range(-4, 5): h = .115 - abs(i) * .012; t.tube([(i * .02, e.y - r + abs(i) * .008, z + .05), (i * .026, e.y - r - .006 + abs(i) * .01, z + .05 + h * .6), (i * .031, e.y - r + .012 + abs(i) * .012, z + .05 + h)], [.007, .011, .002], G, n=6); t.ball((i * .026, e.y - r - .012 + abs(i) * .01, z + .05 + h * .6), .006, ('b8283a', '2f8f8a')[i % 2], 'gem', n=8, m=6)
        for q in (1, -1):
            for k in range(3):
                x = q * (.085 + .022 * k); t.tube([(q * .06, e.y + .02, z + .1), (x, e.y - .01, z + .12 - .015 * k), (x + q * .03, e.y - .015, z + .1 - .02 * k)], .003, G, n=5)
                for j in range(6): t.ball((x + q * .03, e.y - .015, z + .085 - .02 * k - .014 * j), .0048, 'f3ecdf' if j % 2 else G, 'gem', n=6, m=5)
        s.earring('2f8f8a', .009, .035, 'gem'); s.makeup = dict(lip='c0202c', cheek='e88a86', mark='c0202c', kohl=.6)
    def kamehameha(s, t):
        Y, R = 'e8b52c', 'b8232b'; crescent = lambda p: R if (abs(sin(atan2(p.x, -p.y) * 3)) * .22 + .55 < p.z < abs(sin(atan2(p.x, -p.y) * 3)) * .22 + .72) or p.z > s.sh.z - .02 or p.z < .34 else Y
        t.cloak(s.sh.z + .045, .22, .19, crescent, 'feather', arc=2.05, folds=6, amp=.012, lining='5a3a22'); s.belt(s.waist - .03, .11, R, .014, 'cloth'); t.skirt(s.waist - .06, s.hip - .22, .02, lambda p: Y if int(p.z * 60) % 5 == 0 else R, 7, .008); t.ribbon([(0, s.waist - .04), (.0, s.hip - .1), (0, s.knee + .02)], .16, lambda p: Y if abs(abs(p.x) - .05) < .012 else R, d=.016, bone='hips')
        s.beads(.1, 'e9ddc2', .009, 40, 'bone', drop=.1); t.tube([(0, -t.radius(0, s.bust, 0) - .03, s.bust + .03), (0, -t.radius(0, s.bust, 0) - .035, s.bust - .01), (0, -t.radius(0, s.bust, 0) - .055, s.bust - .02)], [.014, .012, .005], 'f2e8d0', 'bone', 'chest', 10)
        for n in 'LR': s.cuff(n, 1.78, 1.9, 'e9ddc2', mat='bone')
        s.cap_hair('15100e'); c = t.top.y; z = t.brow
        t.crown([(.115, .012, .42), (.1, .02, .68), (.06, .03, .92), (.02, .032), (-.016, .026)], R, 'feather', cap=True); t.crown([(-.004, .034), (-.014, .037), (-.024, .032)], Y, 'feather')
        # The tall crest of the mahiole, front to nape.
        n = 26; V = []; F = []; P = []
        for i in range(n + 1):
            a = -1.0 + 2.75 * i / n; r = .148 + .0 * a; h = .055 + .05 * sin(pi * min(1, .15 + .8 * i / n)); y0, z0 = c - sin(a) * -1 * 0 - cos(a + .55) * .0, 0; d = Vector((0, -cos(a + .95) * 1.08, sin(a + .95) * .95)); o = Vector((0, c, z - .015)); P.append((o + d * (r - .03), o + d * (r + h)))
        for (p, q) in P:
            for x in (-.017, .017): V += [p + Vector((x, 0, 0)), q + Vector((x * .75, 0, 0))]
        for i in range(n): b = i * 4; F += [(b, b + 4, b + 5, b + 1), (b + 2, b + 3, b + 7, b + 6), (b + 1, b + 5, b + 7, b + 3)]
        F += [(0, 1, 3, 2), (n * 4, n * 4 + 2, n * 4 + 3, n * 4 + 1)]; F += [tuple(reversed(f)) for f in F]; t.add(V, F, lambda p: Y if (p - Vector((0, c, z - .015))).length > .175 else R, 'feather', 'head'); s.makeup = {}
    def harald(s, t):
        s.trousers('4a4038'); s.bodice('6b2a26', .012, sleeve=1.9, low=s.hip - .05); mail = '7f858b'
        s.bodice(mail, .02, neck=.075, sleeve=.8, low=s.hip, mat='mail', fold=.002); t.skirt(s.waist - .02, s.knee + .14, .05, mail, 10, .012, mat='mail'); t.skirt(s.waist - .04, s.knee + .07, .05, '6b2a26', 12, .012, d=.006); s.belt(s.waist, .055, '4a2c1a', .032, 'leather', GOLD); s.boots('4a2f1e', s.ankle + .2)
        t.cloak(s.sh.z + .05, .18, .16, '27405c', arc=1.7, folds=9, lining='1b2c40'); t.tuft([(Vector((sin(a) * (r := .155 + .05 * abs(sin(a)) + .02 * j), s.neck.y - cos(a) * r * .85, s.sh.z + .07 - .025 * j)), Vector((sin(a), -cos(a), .15))) for j in range(3) for a in np.linspace(.35, tau - .35, 420)], lambda p: '8a7a6a' if s.t.r.random() < .5 else '4f443a', 'fur', 'chest', .075, .008, .8, .25); t.ball((.1, s.neck.y - .12, s.sh.z + .01), (.03, .014, .03), GOLD, 'metal', 'chest')
        for n in 'LR': s.cuff(n, 1.5, 1.9, '5a3a24', .016, 'leather'); s.cuff(n, 1.62, 1.68, GOLD, .02)
        s.hair('long01', 'b0793e'); t.beard('b87a3c', .085, 1300, low=.02)
        for q in (1, -1): m = t.mouth; t.tube([(q * .02, m.y + .0, m.z - .05), (q * .022, m.y - .012, m.z - .11), (q * .02, m.y - .01, m.z - .17)], [.012, .011, .006], 'b87a3c', 'hairball', 'jaw', 8); t.ball((q * .022, m.y - .012, m.z - .13), .012, GOLD, 'metal', 'jaw', 10, 6)
        c = t.top.y; z = t.brow; t.crown([(.12, .006, .3), (.108, .012, .6), (.07, .02, .9), (.03, .022), (.004, .02)], '9aa0a6', cap=True); t.crown([(.018, .025), (.004, .03), (-.01, .025)], GOLD); t.ball((0, c, z + .13), (.016, .016, .02), GOLD)
        r = t.skull(0, z, c) + .03; t.tube([(0, c - r, z + .01), (0, c - r - .008, z - .035), (0, c - r - .002, z - .062)], [.012, .012, .015], GOLD, flat=.5); t.tube([(0, c - r + .004, z + .02), (0, c - .09, z + .1), (0, c, z + .13), (0, c + .1, z + .09), (0, c + .12, z + .02)], .009, GOLD); s.makeup = {}
    def cyrus(s, t):
        P, G = '4b2a72', GOLD; rose = lambda p: G if p.z < .07 else woven('rose', 1., hypot((atan2(p.x, -p.y) * 6) % 1 - .5, (p.z * 13) % 1 - .5) < .2, P, G)
        s.bodice(rose, .014, neck=.08, sleeve=.3); t.skirt(s.waist + .01, .03, .1, rose, 17, .024, d=.022)
        for n in 'LR': t.sleeve(n, .09, .19, -.12, 1.7, rose, drop=.2, folds=7, amp=.014, lining='e9dcc0'); s.cuff(n, 1.8, 1.93, G)
        s.belt(s.waist, .07, 'e9dcc0', .03, 'cloth', G); t.ribbon([(.03, s.waist - .02), (.05, .7), (.04, .4), (.05, .16)], .1, lambda p: G if int(p.z * 60) % 6 == 0 else 'e9dcc0', d=.02, bone='hips'); s.collar(.055, .15, lambda g, p: G if int(g * 120) % 3 else '2c6f8a', .024)
        s.beads(.1, 'e9dcc0', .009, 36, 'gem', drop=.12); t.cloak(s.sh.z + .04, .1, .2, lambda p: G if p.z < .16 else 'e9dcc0', arc=1.35, folds=9)
        s.hair('bob01', '15100e'); curls = [(p, (n0 * .4 + Vector((0, .1, -1))).normalized()) for p, n0 in t.scatter(lambda p: p.y > t.top.y + .02 and s.neck.z + .05 < p.z < s.eye.z + .03, 500)]; t.tuft(curls, '17110e', length=.045, wide=.008, fall=.1, curl=.9); t.beard('17110e', .1, 3200, low=.015)
        c = t.top.y; m = t.mouth; [t.ball((x * .016, m.y + .004 + x * x * .0024, m.z - .06 - .02 * j), .0085, '1d1512', 'hairball', 'jaw', 8, 6) for j in range(5) for x in range(-3 + j // 2, 4 - j // 2)]
        t.crown([(.15, .02, 1.0), (.14, .026, 1.0), (.03, .022), (-.012, .02)], G, cap=True, n=64); z = t.brow
        for i in range(32): a = tau * i / 32; r = t.skull(a, z, c) + .026; t.tube([(sin(a) * r, c - cos(a) * r, z + .0), (sin(a) * (r + .003), c - cos(a) * (r + .003), z + .142)], .0065, mixc(G, '8a5a14', .25 * (i % 2)), n=6)
        for i in range(12): a = tau * i / 12; r = t.skull(a, z, c) + .022; t.plate([(-.02, 0), (.02, 0), (.02, .016), (.01, .016), (.01, .03), (-.01, .03), (-.01, .016), (-.02, .016)], G, 'metal', 'head', .008, lambda x, y, k, a=a, r=r: Vector((sin(a) * (r + k) + cos(a) * x, c - cos(a) * (r + k) + sin(a) * x, z + .146 + y)))
        s.earring(G, .013, .02); s.makeup = dict(kohl=.5)
    def himiko(s, t):
        W, R = 'f7f3ea', 'b8262c'
        s.bodice(W, .008, neck=.085, vee=.09, sleeve=1.9); s.bodice(W, .018, neck=.1, vee=.18, sleeve=.3); t.skirt(s.waist + .04, .0, .13, lambda p: mixc(R, '7d1418', .5 + .5 * sin(atan2(p.x, -p.y) * 22)), 22, .016, d=.03)
        for n in 'LR': t.sleeve(n, .085, .2, -.12, 1.8, lambda p: R if False else W, drop=.36, folds=4, amp=.01, lining='d8433f')
        N = s.neck; [t.ribbon([(q * 1.9, N.z + .01, .8), (q * 1.1, N.z - .02), (q * .55, N.z - .09), (q * .1, s.bust - .06), (-q * .08, s.waist + .05)], .045, lambda p: R if abs(p.x) % .02 < .004 else W, d=.01, bone='chest') for q in (1, -1)]; t.ribbon([(a, s.waist + .05) for a in np.linspace(-pi, pi, 14)], .06, R, d=.028)
        [t.ribbon([(q * .08, s.waist + .04), (q * .13, .85), (q * .1, .62)], .035, R, d=.03, bone='hips') for q in (1, -1)]
        jade = '3f9a72'; s.beads(.085, lambda i: jade if i % 3 else 'f2eee2', .009, 36, 'gem', drop=.12)
        for i in (-2, -1, 0, 1, 2): a = i * .26; z = s.bust + .005 + .02 * abs(i); r = t.radius(a, z, 0) + .012; t.tube([(sin(a) * r, -cos(a) * r, z + .02), (sin(a) * r + .01, -cos(a) * r - .004, z), (sin(a) * r - .002, -cos(a) * r, z - .02)], [.011, .009, .002], jade, 'gem', 'chest', 8)
        s.hair('long01', '0e0a0a'); c = t.top.y; z = t.brow; t.crown([(.024, .018), (.01, .022), (-.004, .018)], GOLD); r = t.skull(0, z, c) + .02
        t.ball((0, c - r - .004, z + .055), (.042, .006, .042), 'f0d890', 'metal', n=28); [t.tube([(cos(a) * .042, c - r, z + .055 + sin(a) * .042), (cos(a) * (.066 + .014 * (k % 2)), c - r + .003, z + .055 + sin(a) * (.066 + .014 * (k % 2)))], [.006, .0015], GOLD, n=5) for k, a in enumerate(np.linspace(0, tau, 20, False))]
        for q in (1, -1):
            t.tube([(q * .05, c - r + .012, z + .01), (q * .1, c - .07, z + .06), (q * .09, c - .07, z + .14)], [.006, .005, .002], GOLD, n=6)
            for j in range(9): t.ball((q * .098, c - .05, z - .012 - .014 * j), .005, (jade, GOLD, 'f2eee2')[j % 3], 'gem', n=6, m=5)
        s.makeup = dict(lip='c0202c', cheek='f0a09a', kohl=.5, mark='c0202c')
    def moctezuma(s, t):
        T, G = '147f74', GOLD; edge = lambda p: ('c23a2a', G, '147f74')[int(p.z * 80) % 3] if p.z < s.knee + .1 else 'efe6d2'
        t.cloak(s.sh.z + .04, .16, .14, lambda p: G if p.z < .2 else woven('rose', .6, hypot((atan2(p.x, p.y) * 5) % 1 - .5, (p.z * 7) % 1 - .5) < .26, T, 'c23a2a'), arc=1.75, folds=9, lining='c23a2a'); s.belt(s.waist - .02, .1, 'c23a2a', .016, 'cloth', G); t.skirt(s.waist - .05, s.knee + .06, .03, edge, 9, .01); t.ribbon([(0, s.waist - .02), (0, s.hip - .1), (0, s.knee)], .14, lambda p: G if abs(abs(p.x) - .045) < .01 or int(p.z * 40) % 5 == 0 else T, d=.014, bone='hips')
        s.collar(.06, .2, lambda g, p: (G, T, 'c23a2a', G, '1c4f6e')[int((g - .06) / .028) % 5], .014, 'gem'); r = t.radius(0, s.bust, 0); t.ball((0, -r - .008, s.bust), (.05, .012, .05), G, 'metal', 'chest', 24); t.ball((0, -r - .02, s.bust), (.02, .008, .02), T, 'gem', 'chest')
        for n in 'LR':
            s.cuff(n, .5, .66, G); s.cuff(n, 1.6, 1.9, lambda p: T if int(p.z * 110) % 3 == 0 else G); S = s.h.joint('upperarm01.' + n).lerp(s.h.joint('lowerarm01.' + n), .56); q = 1 if n == 'L' else -1
            for i in range(5): s.plume(S + Vector((q * .05, -.03 + .015 * i, 0)), S + Vector((q * (.13 - .01 * abs(i - 2)), -.05 + .025 * i, -.12)), .014, T, 'e8c84a', 'upperarm.' + n)
            t.shell(lambda p, b, n=n: b == 'shin.' + n and s.ankle + .03 < p.z < s.ankle + .16, .008, G, 'metal', 1)
        s.sandals('7a4a2a'); s.hair('bob01', '100c0b'); c = t.top.y; z = t.brow
        t.crown([(.05, .031), (.03, .038), (-.008, .032)], G); r = t.skull(0, z, c)
        for i in range(-4, 5): t.ball((i * .021, c - r - .024 + i * i * .0022, z + .022), .009, (T, 'c23a2a')[i % 2], 'gem', n=8, m=6)
        # The great fan of quetzal plumes.
        for layer, (L, w, col, tip, m) in enumerate(((.5, .019, '0f8a5e', '2fc08a', 31), (.33, .018, '1c5fa8', '39b0c8', 25), (.22, .017, 'c23a2a', 'e8c84a', 21))):
            for i in range(m): a = (i / (m - 1) - .5) * 2.75; b = Vector((sin(a) * .1, c - .01 + layer * -.014, z + .035 + cos(a) * .045)); l = L * (1 - .16 * abs(sin(a)) + .04 * (i % 2)); s.plume(b, b + Vector((sin(a) * l, .1 - .02 * layer, cos(a) * l)), w, col, tip, curve=.12)
        s.earring(T, .02, 0, 'gem'); t.ball((0, t.mouth.y - .001, t.mouth.z - .02), .006, G, 'metal', 'jaw', 8, 6); s.makeup = {}
    def amanirenas(s, t):
        W, G = 'efe4cc', GOLD; fringe = lambda p: ('a8322c', '1f4a7a', G)[int(p.z * 70) % 3] if p.z < .16 else W
        s.bodice(fringe, .008, neck=.13, vee=.08); t.skirt(s.waist, .05, .09, fringe, 19, .014); t.ribbon([(-.75, s.sh.z + .02), (-.45, s.bust + .04), (.1, s.ribs), (.8, s.waist), (1.1, s.hip - .1), (1.0, .55)], .16, lambda p: G if int((p.x * .6 + p.z) * 60) % 6 == 0 else 'a8322c', d=.014, folds=3)
        s.collar(.06, .175, lambda g, p: (G, '1f4a7a', G, 'a8322c')[int((g - .06) / .02) % 4], .016); s.beads(.09, G, .012, 32, drop=.06); s.belt(s.waist, .05, G, .02, 'metal')
        for n in 'LR': s.cuff(n, .48, .64, G); s.cuff(n, 1.5, 1.88, lambda p: '1f4a7a' if int(p.z * 90) % 4 == 0 else G)
        sel = s.cap_hair('14100e', .02, .012); t.tuft([(p, n0) for p, n0 in t.scatter(lambda p: sel(p), 1500)], '14100e', length=.012, wide=.005, fall=.2, curl=.9); c = t.top.y; z = t.brow; t.crown([(.03, .018), (.012, .022), (-.008, .018)], G); r = t.skull(0, z, c) + .02
        for x in (-.02, .02): b = Vector((x, c - r, z)); t.tube([b, b + Vector((0, -.016, .025)), b + Vector((0, -.004, .05)), b + Vector((0, -.024, .066))], [.008, .011, .009, .005], G)
        for q in (1, -1): t.tube([(q * .03, c + .1, z + .01), (q * .05, c + .13, z - .1), (q * .055, c + .12, z - .22)], .012, 'a8322c', 'cloth', 'head', 6, flat=.3)
        s.earring(G, .017, .02)
        # The eye she lost at war.
        E = s.h.joint('eye.L'); 
        t.shell(lambda p, b: p.y < c - .02 and Vector((p.x - E.x, 0, p.z - E.z + .004)).length < .03 and p.x > .004, .006, '2a1c14', 'leather', 1, hide=False); s.makeup = dict(lip='8a3a34', scar=1., kohl=.6)
    def pakal(s, t):
        J, G = '2f9a74', GOLD; net = lambda p: woven('net', 1., (int(atan2(p.x, -p.y) * 9 + p.z * 24) + int(atan2(p.x, -p.y) * 9 - p.z * 24)) % 2, 'e9dfc4', J)
        s.belt(s.waist - .02, .09, J, .018, 'gem', G); t.skirt(s.waist - .05, s.knee + .05, .04, net, 8, .008); t.ribbon([(0, s.waist - .02), (0, s.hip - .1), (0, s.knee + .0)], .12, lambda p: 'b53a2c' if abs(p.x) < .03 else J, d=.014, bone='hips')
        s.collar(.06, .2, lambda g, p: J if (int(g * 62) + int(atan2(p.x, -p.y) * 11)) % 2 else mixc(J, 'c9ecd8', .5), .015, 'gem'); r = t.radius(0, s.bust - .01, 0); t.ball((0, -r - .008, s.bust - .01), (.034, .014, .042), J, 'gem', 'chest')
        for n in 'LR': s.cuff(n, 1.45, 1.92, lambda p: J if int(p.z * 100) % 2 else mixc(J, 'c9ecd8', .4), .008, 'gem'); s.cuff(n, .52, .62, J, .008, 'gem'); t.shell(lambda p, b, n=n: b == 'shin.' + n and s.ankle + .03 < p.z < s.ankle + .14, .008, J, 'gem', 1)
        t.cloak(s.sh.z + .03, .3, .1, lambda p: ('c99a4a' if hypot((atan2(p.x, p.y) * 9) % 1 - .5, (p.z * 16) % 1 - .5) > .28 else '3a2415'), 'fur', arc=1.3, folds=5)
        s.sandals('7a4a2a'); sel = s.cap_hair('14100e'); c = t.top.y; z = t.brow; t.crown([(.045, .016), (.024, .022), (-.006, .018)], J, 'gem'); r = t.skull(0, z, c)
        t.ball((0, c - r - .022, z + .04), (.026, .014, .034), 'e9dfc4', 'bone'); [t.ball((q * .012, c - r - .034, z + .045), .006, '1a1410', 'gem', n=8, m=6) for q in (1, -1)]
        t.tuft([(Vector((x, c + .0, z + .085)), Vector((x * 2, .3, 1))) for x in np.linspace(-.05, .05, 160)], '14100e', length=.17, wide=.008, fall=1., curl=.1)
        for i in range(19): a = (i / 18 - .5) * 2.0; b = Vector((sin(a) * .07, c + .03, z + .07 + cos(a) * .03)); l = .42 - .06 * abs(a) + .03 * (i % 2); s.plume(b, b + Vector((sin(a) * l * .9, .2, cos(a) * l)), .018, '12835a', '35b88a', curve=.35)
        s.earring(J, .024, .03, 'gem'); s.makeup = {}
    def augustus(s, t):
        W, P = 'f6f1e6', '6b1f4a'; s.bodice(lambda p: P if abs(abs(p.x) - .055) < .014 and p.y < 0 else W, .008, neck=.095, sleeve=.75, fold=.003); t.skirt(s.waist, s.ankle + .1, .05, W, 18, .012); s.sandals('8a4a2a')
        # Toga praetexta: overlapping swags from the left shoulder, under the right arm and back.
        edge = lambda k: (lambda p: W); 
        for k in range(6): q = k / 5; t.ribbon([(2.3 - .1 * q, s.sh.z + .0 - .02 * q), (1.1 - .1 * q, s.sh.z + .05), (.5 - .05 * q, s.bust + .1 - .05 * q), (-.1, s.ribs + .06 - .1 * q), (-.9, s.waist + .06 - .16 * q), (-1.9, s.waist + .05 - .18 * q), (-2.8, s.waist + .1 - .1 * q)], .11, W if k else W, d=.01 + .003 * k, thick=.012, folds=2, n=54)
        t.ribbon([(1.0, s.sh.z + .055), (.42, s.bust + .04), (-.12, s.ribs - .06), (-.95, s.waist - .11), (-1.9, s.waist - .14)], .035, P, d=.026, n=54)
        t.skirt(s.waist + .03, .1, .12, lambda p: P if p.z < .14 else W, 12, .03, d=.034); t.ribbon([(.85, s.sh.z + .06), (.75, s.bust), (.62, s.waist), (.55, .75), (.5, .4)], .17, lambda p: P if p.x > .16 and False else W, d=.03, thick=.02, folds=3)
        t.cloak(s.sh.z + .045, .14, .1, W, arc=1.1, folds=8)
        s.hair('short03', '8a6238'); c = t.top.y; z = t.brow
        for q in (1, -1):
            for i in range(13):
                a = q * (.25 + i * .19); r = t.skull(a, z + .015, c) + .02; b = Vector((sin(a) * r, c - cos(a) * r, z + .012 + .004 * i))
                for e in (-1, 1): d = Vector((-sin(a) * .1 - q * cos(a) * .0, 0, 0)); tan = Vector((q * -cos(a), q * -sin(a), 0)); t.tube([b, b + tan * .02 + Vector((sin(a) * .008, -cos(a) * .008, e * .012)), b + tan * .042 + Vector((sin(a) * .004, -cos(a) * .004, e * .016))], [.003, .0095, .001], mixc(GOLD, 'f2dc90', .3 * (i % 2)), 'metal', 'head', 6, flat=.3)
        s.makeup = {}
    def ashoka(s, t):
        W, O, G = 'efe4c8', 'd07a24', GOLD; dh = lambda p: O if p.z < .2 or int(p.z * 14) % 5 == 0 and False else W
        t.skirt(s.waist - .02, .07, .06, dh, 15, .026); t.ribbon([(0, s.waist), (.03, .75), (.02, .45), (.04, .2)], .11, lambda p: O if abs(p.x) > .035 else G, d=.016, bone='hips', folds=3); s.belt(s.waist - .02, .07, G, .02, 'metal', 'b8283a')
        for k in range(3): t.ribbon([(2.2, s.sh.z + .03), (1.15, s.sh.z + .05), (.55, s.bust + .06 - .03 * k), (-.1, s.ribs - .03 * k), (-.95, s.waist + .02 - .03 * k), (-2.0, s.waist + .02)], .085, lambda p: G if k == 0 and int((p.x - p.z) * 50) % 9 == 0 else O, d=.008 + .003 * k, thick=.01, folds=2, n=50)
        t.ribbon([(1.0, s.sh.z + .055), (.95, s.bust), (.95, s.waist), (.9, .7), (.9, .42)], .13, O, d=.02, thick=.014, folds=3)
        s.collar(.06, .145, lambda g, p: G if int(g * 140) % 3 else 'b8283a', .012); s.beads(.09, 'f2ead6', .008, 40, 'gem', drop=.1); s.beads(.1, G, .009, 40, drop=.16)
        for n in 'LR':
            s.cuff(n, .4, .54, G); s.cuff(n, 1.74, 1.9, G); q = 1 if n == 'L' else -1; S = s.h.joint('upperarm01.' + n).lerp(s.h.joint('lowerarm01.' + n), .42); t.tube([S + Vector((q * .055, -.01, .0)), S + Vector((q * .06, -.01, .05))], [.018, .002], G, 'metal', 'upperarm.' + n, 8)
        s.hair('bob01', '120d0b'); t.beard('140f0c', .012, 1200, full=False); c = t.top.y; z = t.brow
        t.crown([(.25, .0, .12), (.235, .0, .2), (.19, .004, .42), (.13, .01, .68), (.07, .02, .92), (.03, .026), (-.01, .022)], lambda p: 'b8283a' if int((p.z - z) * 44) % 3 == 1 and int(atan2(p.x, c - p.y) * 5) % 2 else G, cap=True); [t.crown([(h + .008, .012 - h * .02, k), (h, .02 - h * .02, k), (h - .008, .012 - h * .02, k)], mixc(G, 'fff0b8', .25)) for h, k in ((.075, .9), (.135, .67), (.195, .42))]
        t.ball((0, c, z + .265), (.012, .012, .02), 'b8283a', 'gem'); t.ball((0, c - t.skull(0, z, c) - .03, z + .045), (.016, .01, .022), '1f7f6a', 'gem'); s.earring(G, .015, .028); s.makeup = dict(tilak='c0342a')
    def genghis(s, t):
        B, G = '29527e', GOLD; clouds = lambda p: woven('damask', 1.25, sin(p.x * 44 + 2 * sin(p.z * 30)) + sin(p.z * 40 + 2 * sin(p.x * 26)) > 1.45, B, G)
        s.trousers('4a3a2c'); s.bodice(clouds, .02, neck=.08, sleeve=1.95, low=s.waist - .04, fold=.004); t.skirt(s.waist, s.ankle + .16, .11, clouds, 10, .018, d=.024, open=.05); s.boots('3a2618', s.ankle + .25)
        t.ribbon([(1.35, s.sh.z + .0), (.9, s.bust + .05), (.2, s.bust + .06), (-.12, s.neck.z - .03)], .05, 'b3382e', d=.012, bone='chest'); [t.ribbon([(.55, .9), (.5, .6), (.48, .35)], .04, 'b3382e', d=.012, bone='hips')]
        # Lamellar shoulders and chest.
        for k in range(6):
            z = s.bust + .07 - .034 * k
            for i in range(30): a = tau * i / 30; r = t.torso(a, z, 0) + .034; t.tube([(sin(a) * r, -cos(a) * r, z + .02), (sin(a) * (r + .004), -cos(a) * (r + .004), z - .018)], .0135, mixc('5a4632', '8a6a44', (i + k) % 3 / 3), 'leather', 'chest', 6, flat=.3)
        for n, q in (('L', 1), ('R', -1)):
            S = s.h.joint('upperarm01.' + n)
            s.plates(n, ['5a4632', '8a6238', 'a07a44'], 6, 'leather', k=21)
            s.cuff(n, 1.4, 1.88, '4a2f1e', .026, 'leather')
        s.belt(s.waist, .06, '3a2618', .036, 'leather', G); [t.ball((sin(a) * (r := t.torso(a, s.waist, 0) + .046), -cos(a) * r, s.waist), (.018, .018, .02), G, 'metal', 'hips', 8, 6) for a in np.linspace(.4, tau - .4, 14)]
        fur = lambda p: '6b4a30' if t.r.random() < .5 else '3f2a1b'; t.tuft([(Vector((sin(a) * (r := .125 + .045 * abs(sin(a)) + .018 * j), s.neck.y - cos(a) * r * .9, s.sh.z + .085 - .022 * j)), Vector((sin(a), -cos(a), .2))) for j in range(3) for a in np.linspace(.25, tau - .25, 260)], fur, 'fur', 'chest', .06, .007, .8, .25)
        s.cap_hair('15100e'); c = t.top.y; z = t.brow - .018; t.crown([(.19, .0, .1), (.17, .0, .18), (.125, .004, .5), (.08, .012, .85), (.03, .02), (.01, .02)], lambda p: G if int(atan2(p.x, c - p.y) * 1.9 + 20) % 2 and p.z < z + .12 and abs(p.z - z - .09) < .012 else B, 'cloth', cap=True); t.ball((0, c, z + .2), .016, 'b3382e', 'gem')
        t.tuft([(Vector((sin(a) * (r := t.skull(a, z + .01, c) + .018), c - cos(a) * r, z + .0 + .014 * j)), Vector((sin(a), -cos(a), .5))) for j in range(4) for a in np.linspace(0, tau, 190, False)], fur, 'fur', 'head', .024, .006, 1.0, .3)
        for q in (1, -1): t.tube([(q * .078, c + .03, z - .02), (q * .1, c + .02, z - .12), (q * .09, c - .03, z - .22)], [.012, .013, .006], '15100e', 'hairball', 'head', 8)
        t.beard('1a1412', .06, 900, full=False); m = t.mouth; [t.tuft([(Vector((q * (.004 + .001 * i), m.y - .001 + i * .0004, m.z + .0145 - i * .0002)), Vector((q * 1, -.12, -.35 - i * .02))) for i in range(34)], '1a1412', length=.045, wide=.0035, fall=1.1, curl=.05) for q in (1, -1)]; s.makeup = {}
    def elizabeth(s, t):
        W, R, G = 'f1e8d6', '7d1f2e', 'd8b055'; emb = lambda p: woven('damask', 1.3, hypot((p.x * 17 + p.z * 17) % 1 - .5, (p.x * 17 - p.z * 17) % 1 - .5) < .2, W, G)
        s.bodice(emb, .014, low=s.waist - .1, neck=.12, sleeve=.1, smooth=4, fold=0); t.skirt(s.waist - .02, .0, .3, emb, 16, .02, d=.02, pinch=-.55); t.skirt(s.waist + .0, .0, .33, lambda p: G if p.z < .05 else R, 14, .022, d=.03, pinch=-.55, open=1.15)
        for n in 'LR': t.sleeve(n, .1, .062, -.1, 1.85, lambda p: emb(p), folds=9, amp=.008); t.sleeve(n, .1, .112, -.1, .34, R, folds=9, amp=.007); s.cuff(n, 1.86, 1.97, W, .02, 'lace')
        for i in range(9): z = s.sh.z - .04 - i * .042; r = t.radius(0, z, 0); t.ball((0, -r - .008, z), .011, ('b8283a', 'f5f0e4')[i % 2], 'gem', 'chest' if z > s.ribs else 'spine', 10, 8)
        for q in (.62, 1.1): s.beads(.06 + .03 * q, 'f7f2e8', .0068, 60, 'gem', drop=.15 * q)
        # The great figure-of-eight ruff, and a wired veil behind.
        N = s.neck; n = 280; V = []; F = []; W2 = []; C = []
        for j in range(5):
            u = j / 4
            for i in range(n): a = tau * i / n; r = .062 + .115 * u; w = .02 * sin(a * 34) * (.35 + .65 * u); V.append(Vector((sin(a) * r, N.y - .012 - cos(a) * r, N.z + .035 + .02 * u + w - .02 * cos(a) * u))); C.append(mixc('d8d0c2', 'fffdf6', u))
        for j in range(4):
            for i in range(n): k = (i + 1) % n; F += [(j * n + i, j * n + k, (j + 1) * n + k, (j + 1) * n + i), (j * n + i, (j + 1) * n + i, (j + 1) * n + k, j * n + k)]
        t.add(V, F, C, 'lace', 'neck'); t.ribbon([(a, N.z + .03) for a in np.linspace(-pi, pi, 12)], .04, 'f1e8d6', d=.006, bone='neck')
        sel = lambda p: p.z > s.eye.z + .062 + (0 if p.y < t.top.y - .05 else -.06 if p.y > t.top.y else -.03) and p.y < t.top.y + .12; roots = t.scatter(sel, 1500); c = t.top.y; z = t.brow
        s.hair('elvs_reverse_french_braid_bun', '7c4430')
        for i in range(0): 
            a = -2.2 + 4.4 * (i % 24) / 23; k = i // 24; r = t.skull(a, z + .03, c) + .008 - .006 * k; b = Vector((sin(a) * r * (1 - .13 * k), c - cos(a) * r * (1 - .16 * k), z + .03 + .02 * k - .03 * max(0, abs(a) - 1.1))); t.ball(b, (.017, .017, .0165), mixc('a8481c', 'd06a2c', t.r.random()), 'hairball', n=10, m=7)
        for i in range(17): a = -1.5 + 3 * i / 16; r = t.skull(a, z, c); t.ball((sin(a) * (r + .016) * .93, c - cos(a) * (r + .016) * .93, z + .046 - .02 * abs(sin(a))), .0062, 'f7f2e8', 'gem', n=8, m=6)
        for i in range(9): a = -.95 + 1.9 * i / 8; b = Vector((sin(a) * (r := t.skull(a, z, c) + .016) * .92, c - cos(a) * r * .92, z + .05 - .018 * abs(sin(a)))); h = .05 if i % 2 == 0 else .028; t.tube([b, b + Vector((sin(a) * .02, 0, h))], [.006, .002], GOLD, n=6); t.ball(b + Vector((sin(a) * .02, 0, h)), .006, ('b8283a', 'f7f2e8')[i % 2], 'gem', n=8, m=6)
        s.earring('f7f2e8', .008, .024, 'gem'); s.makeup = dict(lip='b03036', pale=1.)
    def shaka(s, t):
        leo = lambda p: '2a1a10' if hypot((atan2(p.x, -p.y) * 7 + int(p.z * 22) * .5) % 1 - .5, (p.z * 22) % 1 - .5) < .27 else 'cf9a50'; tails = lambda p: 'efe6d4' if t.r.random() < .55 else ('b98a50' if t.r.random() < .5 else '3a281a')
        s.belt(s.waist - .04, .07, leo, .014, 'fur'); r0 = lambda a, z: t.torso(a, z, 0) + .02; t.tuft([(Vector((sin(a) * r0(a, z), -cos(a) * r0(a, z), z)), Vector((sin(a) * .15, -cos(a) * .15, -1))) for z in (s.waist - .03, s.waist - .06) for a in np.linspace(0, tau, 330, False)], tails, 'fur', 'hips', .36, .014, .1, .05, seg=5)
        s.collar(.07, .175, lambda g, p: leo(p), .014, 'fur'); t.tuft([(Vector((sin(a) * (r := min(.2, t.radius(a, s.sh.z - .07, 0) + .004)), -cos(a) * r, s.sh.z - .055 - .04 * cos(a / 1) * .5)), Vector((sin(a) * .2, -cos(a) * .2, -1))) for a in np.linspace(-1.5, 1.5, 150)], tails, 'fur', 'chest', .13, .011, .1, .05)
        s.beads(.08, lambda i: ('c0342a', 'f2ead6', '1f6a4a')[i // 3 % 3], .008, 46, 'gem', drop=.02)
        claws = np.linspace(-1.0, 1.0, 13); [t.tube([(sin(a) * (r := t.radius(a, z := s.bust + .075 + .05 * abs(a), 0) + .008), -cos(a) * r, z), (sin(a) * (r + .008), -cos(a) * (r + .008), z - .022), (sin(a) * r, -cos(a) * r, z - .042)], [.006, .005, .001], 'efe0bc', 'bone', 'chest', 6) for a in claws]
        for n in 'LR':
            for j, b, A, B0 in ((.5, 'upperarm.', 'upperarm01.', 'lowerarm01.'), (.22, 'shin.', 'lowerleg01.', 'foot.')):
                P = s.h.joint(A + n).lerp(s.h.joint(B0 + n), j); R = .058 if j == .5 else .062; t.tuft([(P + Vector((sin(a) * R, -cos(a) * R + (.0 if j == .5 else .01), 0)), Vector((sin(a) * .5, -cos(a) * .5, -1))) for a in np.linspace(0, tau, 110, False)], 'f2ead8', 'fur', b + n, .13 if j == .5 else .17, .011, .3, .08)
            s.cuff(n, 1.7, 1.86, lambda p: 'c0342a' if int(p.z * 120) % 3 == 0 else GOLD)
        sel = s.cap_hair('0f0b09', .025, .006); c = t.top.y; z = t.brow; t.tube([(sin(a) * (r := t.skull(a, z + .035, c) + .002), c - cos(a) * r, z + .045 + .004 * cos(a)) for a in np.linspace(0, tau, 25)], .012, '17100d', 'leather', fine=2); t.crown([(.022, .012), (.006, .019), (-.012, .012)], leo, 'fur')
        b = Vector((.0, c - t.skull(0, z, c) - .02, z + .01)); s.plume(b, b + Vector((.02, .03, .34)), .021, '3a4a78', '8a2a3a', curve=.1); [s.plume(Vector((q * .06, c - .07, z + .01)), Vector((q * .1, c - .03, z + .17)), .016, 'efe6d4', '1c1a20') for q in (1, -1)]
        for q in (1, -1): t.tube([(q * .088, c - .02, z), (q * .096, c - .025, z - .05), (q * .088, c - .03, z - .095)], .021, leo, 'fur', 'head', 8, flat=.4)
        s.makeup = {}
    def napoleon(s, t):
        B, W, R, G = '1e3a2c', 'f4efe2', '9c2430', 'd8b050'; B = '1f2f5a'
        s.trousers(W, d=.008); s.boots('15120f', s.knee + .02, .014); s.bodice(W, .012, neck=.07, sleeve=.1, low=s.waist - .1, smooth=4, fold=0)
        for i in range(8): z = s.bust + .04 - i * .042; r = t.radius(0, z, 0); t.ball((0, -r - .003, z), (.0075, .005, .0075), G, 'metal', 'chest' if z > s.ribs else 'spine', 8, 6)
        # Tailcoat: open front, high collar, gold oak-leaf lapels.
        front = lambda p: .085 + .05 * max(0, (s.bust - p.z)) * 2.2; sel = lambda p, b: (b in ('hips', 'spine', 'chest', 'clav.L', 'clav.R') and p.z > s.waist - .03 and p.z < s.neck.z + .0 and (p.y > -.0 or abs(p.x) > front(p))) or (b.startswith(('upperarm', 'forearm')) and s.arm(p, b[-1]) < 1.93)
        t.shell(sel, .024, lambda p: R if False else B, 'cloth', 3, .002); t.cloak(s.waist + .0, s.knee - .05, .06, B, arc=1.5, folds=4, amp=.012, d=.022, lining=R)
        for q in (1, -1):
            t.ribbon([(q * .9, s.neck.z - .012), (q * .62, s.sh.z - .02), (q * .62, s.bust), (q * .8, s.waist + .04), (q * .95, s.waist - .02)], .062, lambda p: G if abs(sin(p.z * 95)) > .72 else 'f4efe2', d=.012, bone='chest'); [t.ball((q * sin(a := .78) * (r := t.radius(a, z, 0) + .002), -cos(a) * r, z), (.009, .009, .009), G, 'metal', 'chest', 8, 6) for z in np.linspace(s.waist + .05, s.sh.z - .05, 7)]
            n = 'L' if q > 0 else 'R'; S = s.h.joint('upperarm01.' + n); c0 = S + Vector((-q * .01, 0, .055)); t.ball(c0, (.075, .055, .016), G, 'metal', 'clav.' + n, 20, 8); [t.tube([c0 + Vector((q * .045 + q * .034 * cos(a), .056 * sin(a), 0)), c0 + Vector((q * .056 + q * .038 * cos(a), .062 * sin(a), -.05))], .0052, mixc(G, 'fff0b0', .3 * (i % 2)), 'metal', 'upperarm.' + n, 5) for i, a in enumerate(np.linspace(-1.75, 1.75, 26))]; s.cuff(n, 1.62, 1.9, R, .034, 'cloth'); s.cuff(n, 1.6, 1.64, G, .038)
        t.rings([(s.neck.z + .055, [.077] * 40, 0, s.neck.y - .012), (s.neck.z + .02, [.083] * 40, 0, s.neck.y - .008), (s.neck.z - .02, [.098] * 40, 0, s.neck.y - .004)], lambda p: G if p.z > s.neck.z + .045 else R, 'cloth', 'neck', thick=1); t.rings([(s.neck.z + .062, [.069] * 40, 0, s.neck.y - .012), (s.neck.z, [.075] * 40, 0, s.neck.y - .01)], 'fbf8f0', 'cloth', 'neck', thick=1); t.ball((0, s.neck.y - .088, s.neck.z + .015), (.026, .016, .026), 'fbf8f0', 'cloth', 'neck')
        t.ribbon([(-1.05, s.sh.z - .02), (-.55, s.bust + .05), (.0, s.ribs + .02), (.75, s.waist + .02), (1.2, s.waist - .03)], .075, 'b02833', d=.012); a = .42; z = s.bust + .02; r = t.radius(a, z, 0) + .01; [t.tube([(sin(a) * r, -cos(a) * r, z), (sin(a) * r + cos(b) * .034, -cos(a) * r - .004, z + sin(b) * .034)], [.01, .002], SILVER, 'metal', 'chest', 6) for b in np.linspace(0, tau, 10, False)]; t.ball((sin(a) * r, -cos(a) * r - .008, z), .011, G, 'metal', 'chest')
        s.hair('short02', '3a281c'); c = t.top.y; z = t.brow; m = t.r; t.tuft([(Vector((x, c - t.skull(x * 8, z, c) - .001, z + .012)), Vector((.5, -.25, -.9))) for x in np.linspace(-.035, .03, 60)], '33231a', length=.036, wide=.0045, fall=.6, curl=.1)
        # Bicorne, worn side to side.
        V = []; F = []; nx, nz = 40, 14; H = lambda x: .128 * (1 - (abs(x) / .185) ** 2.6) + .02
        for side in (-1, 1):
            b = len(V)
            for i in range(nx + 1):
                x = (i / nx - .5) * .37; k = 1 - (abs(x) / .185) ** 2
                for j in range(nz + 1): v = j / nz; y = side * ((.108 * sqrt(max(0, k)) + .004) * (1 - .6 * v ** 1.6) + .02 * v * k); V.append(Vector((x, c + y, z + .012 + v * H(x) - .035 * (x / .185) ** 2 * (1 - v))))
            for i in range(nx):
                for j in range(nz): q = b + i * (nz + 1) + j; F += [(q, q + 1, q + nz + 2, q + nz + 1), (q, q + nz + 1, q + nz + 2, q + 1)]
        w = (nx + 1) * (nz + 1); F += [(i * (nz + 1) + nz, (i + 1) * (nz + 1) + nz, w + (i + 1) * (nz + 1) + nz, w + i * (nz + 1) + nz) for i in range(nx)]; F += [tuple(reversed(f)) for f in F]; t.add(V, F, '17161b', 'felt', 'head'); y = c - .1
        for r0, col in ((.022, 'b02833'), (.015, 'f4efe2'), (.008, '2a4a9c')): t.ball((.06, y + .035 - .003 * (3 - r0 * 130), z + .1), (r0, .006, r0), col, 'cloth'); 
        t.tube([(.06, y + .02, z + .1), (.055, y + .002, z + .05), (.05, y - .005, z + .015)], .004, G); s.makeup = {}
    def warden(s, t):
        s.trousers('5a4a38'); s.bodice('5a4a3a', .016, sleeve=1.8, low=s.hip - .04); t.skirt(s.waist, s.knee + .06, .05, '5a4a3a', 9, .014); s.belt(s.waist, .05, '3a2618', .03, 'leather', BRONZE); s.boots('3f2a1b'); t.tuft([(Vector((sin(a) * (r := .15 + .05 * abs(sin(a)) + .022 * j), s.neck.y - cos(a) * r * .9, s.sh.z + .07 - .03 * j)), Vector((sin(a), -cos(a), .1))) for j in range(4) for a in np.linspace(.2, tau - .2, 200)], lambda p: '6e645a' if t.r.random() < .5 else '433b34', 'fur', 'chest', .09, .013, .8, .25); t.cloak(s.sh.z + .04, .3, .12, '4a4238', arc=1.6, folds=7); s.hair('long01', '9a948c'); t.beard('a39d94', .09, 1300, low=.02); s.makeup = {}
    def envoy(s, t):
        C = '2c6f7a'; s.bodice(C, .012, neck=.09, sleeve=1.7, fold=.004); t.skirt(s.waist + .01, .04, .1, lambda p: 'e0b45a' if p.z < .1 else C, 14, .02, d=.018); t.ribbon([(1.1, s.sh.z + .04), (.5, s.bust + .02), (-.3, s.ribs), (-1.1, s.waist), (-1.0, .7)], .12, 'e8dcc2', folds=3); s.belt(s.waist, .04, 'e0b45a', .02, 'metal'); s.beads(.09, 'e0b45a', .008, 36, drop=.06); s.hair('elvs_reverse_french_braid_bun', '1a120e'); t.crown([(.012, .016), (.002, .02), (-.008, .016)], 'e0b45a'); s.earring('e0b45a', .009, .02); s.makeup = dict(lip='9c4a44')

    def prop(s, t):
        """Held along the grip, so it stands upright once the forearm is raised."""
        k = s.L['prop']; g = s.grip; U = Vector((0, -1, 0)); at = lambda d, x=0., z=0.: g + U * d + Vector((x, 0, z)); B = 'hand.R'
        if not k: return
        if k == 'scroll': t.tube([at(-.13), at(.13)], .021, 'efe2c4', 'cloth', B, 14); [t.tube([at(q * .13), at(q * .155)], .011, WOOD, 'leather', B, 8) for q in (-1, 1)]; return
        shaft = {'staff': (-1.02, .72, .014), 'spear': (-1.0, .95, .0125), 'assegai': (-.35, .42, .012), 'axe': (-.55, .52, .015), 'sword': (-.05, .06, .014), 'scepter': (-.3, .36, .012)}[k]
        rich = s.key in ('Mansa', 'Cyrus', 'Pakal'); t.tube([at(shaft[0]), at(0), at(shaft[1])], shaft[2], GOLD if rich else WOOD, 'metal' if rich else 'leather', B, 10)
        def blade(d0, L, w, th=.006, col=IRON, curve=0.):
            V = []; F = []; n = 14
            for i in range(n + 1): u = i / n; ww = w * (1 - u ** 3) if k == 'sword' else w * sin(pi * min(1, .2 + .8 * u)) ** .8 * (1 - u * .15); c = at(d0 + L * u, 0, curve * u * u); V += [c + Vector((0, 0, ww)), c + Vector((th, 0, 0)), c - Vector((0, 0, ww)), c - Vector((th, 0, 0))]
            for i in range(n):
                for j in range(4): q = (j + 1) % 4; F += [(i * 4 + j, i * 4 + q, i * 4 + 4 + q, i * 4 + 4 + j), (i * 4 + j, i * 4 + 4 + j, i * 4 + 4 + q, i * 4 + q)]
            t.add(V, F, col, 'metal', B, solid=False)
        if k in ('spear', 'assegai'): blade(shaft[1] - .02, .2 if k == 'spear' else .34, .024 if k == 'spear' else .032); t.tube([at(shaft[1] - .06), at(shaft[1] + .01)], [.016, .011], GOLD if s.key in ('Alexander', 'Tomyris') else BRONZE, 'metal', B, 10)
        if s.key == 'Kamehameha': [t.tube([at(.82 - .03 * i), at(.8 - .03 * i, 0, .03 * q)], [.007, .002], 'efe0bc', 'bone', B, 6) for i in range(5) for q in (1, -1)]
        if k == 'sword': blade(.075, .74, .021, curve=-.11 if s.key == 'Genghis' else 0.); t.tube([at(.065, 0, -.055), at(.07), at(.065, 0, .055)], .009, GOLD, 'metal', B, 8); t.ball(at(-.075), .018, GOLD, 'metal', B)
        if k == 'axe':
            pts = [(-.02, .03), (.0, .06), (.05, .13), (.11, .15), (.03, .165), (-.05, .165), (-.12, .15), (-.055, .13), (-.03, .06)]; t.plate(pts, 'b5bbc1', 'metal', B, .012, lambda x, y, q: at(.42 + x, q - .006, -y)); t.ball(at(.42), .025, GOLD, 'metal', B); t.ball(at(-.55), .02, GOLD, 'metal', B)
        if k == 'staff':
            if s.key == 'Mansa': t.ball(at(.75), .042, GOLD, 'metal', B, 16, 10); [t.tube([at(.7 - .1 * i), at(.66 - .1 * i)], [.022, .017], GOLD, 'metal', B, 12) for i in range(3)]
            elif s.key == 'Cyrus': t.ball(at(.74), (.03, .035, .03), 'b8283a', 'gem', B); t.tube([at(.66), at(.71)], [.018, .032], GOLD, 'metal', B, 12)
            elif s.key == 'Pachacuti':
                for i in range(6): a = tau * i / 6; t.tube([at(.72), at(.72, cos(a) * .06, sin(a) * .06)], [.022, .009], GOLD, 'metal', B, 8)
                t.tuft([(at(.66 - .012 * i, 0, 0), Vector((cos(i), .4, sin(i)))) for i in range(70)], lambda p: ('b52a2a', 'e6c04a', 'f0e8d6')[t.r.randrange(3)], 'fur', B, .07, .008, .6)
            else: t.ball(at(.75), (.04, .03, .04), '147f74', 'gem', B); [s.plume(at(.7), at(.92, .09 * i, .05 * i * i), .016, '0f8a5e', 'c23a2a', B) for i in (-2, -1, 0, 1, 2)]
        if k == 'scepter': t.ball(at(.38), (.03, .035, .03), '2f9a74', 'gem', B); [s.plume(at(.36), at(.5, .05 * i, 0), .012, '12835a', '35b88a', B) for i in (-1, 0, 1)]

    # ---- assembly
    def layout(s):
        J = s.h.joint; B = {}
        def bone(n, h, t, p=None): B[n] = (Vector(h), Vector(t), p)
        up = Vector((0, 0, .08)); bone('root', (0, 0, 0), (0, 0, .2)); c = J('spine05'); bone('hips', c, J('spine04'), 'root'); bone('spine', J('spine04'), J('spine02'), 'hips'); bone('chest', J('spine02'), J('neck01'), 'spine'); bone('neck', J('neck01'), J('head'), 'chest'); bone('head', J('head'), J('head') + Vector((0, 0, .18)), 'neck')
        for n in 'LR':
            bone('clav.' + n, J('clavicle.' + n), J('upperarm01.' + n), 'chest'); bone('upperarm.' + n, J('upperarm01.' + n), J('lowerarm01.' + n), 'clav.' + n); bone('forearm.' + n, J('lowerarm01.' + n), J('wrist.' + n), 'upperarm.' + n); bone('hand.' + n, J('wrist.' + n), J('finger3-1.' + n), 'forearm.' + n)
            bone('thigh.' + n, J('upperleg01.' + n), J('lowerleg01.' + n), 'hips'); bone('shin.' + n, J('lowerleg01.' + n), J('foot.' + n), 'thigh.' + n); e = J('eye.' + n)
            for b in ('eye', 'lid', 'low'): bone(b + '.' + n, e, e + up * .4, 'head')
            bone('brow.' + n, e + Vector((0, -.02, .03)), e + Vector((0, -.02, .06)), 'head'); q = 1 if n == 'L' else -1; bone('smile.' + n, (q * .028, s.t.mouth.y, s.t.mouth.z), (q * .028, s.t.mouth.y, s.t.mouth.z + .03), 'head')
        bone('jaw', J('jaw'), J('jaw') + up, 'head'); s.bones = B
    def skin(s):
        """What is left of the body once the hidden parts under cloth are dropped."""
        h = s.h; t = s.t; M = s.makeup; m = t.mouth
        if 'mark' in M: z = h.joint('eye.L').z + .034; p = t.body.ray_cast(Vector((0, -.4, z)), Vector((0, 1, 0)))[0]; t.ball(p + Vector((0, .0004, 0)), (.0036, .0012, .0068), M['mark'], 'leather', n=14, m=8)
        eL, eR = h.joint('eye.L'), h.joint('eye.R'); tint = lin(s.L['tint']); tint = mixc(tint, 'ffe8d8', .28) if 'african' in s.L['skin'] else tint; V = [Vector(v) for v in t.V]; C = []
        for p in V:
            c = tint
            if M.get('pale'): c = mixc(c, 'ffffff', .25)
            if p.y < t.top.y - .02 and abs(p.z - m.z) < .02:
                d = hypot(p.x / .0235, (p.z - m.z + .001) / (.0088 if p.z < m.z else .0072)); k = max(0, min(1, (1.12 - d) * 2.6)) * (p.y < m.y + .011)
                if k > 0: c = mixc(c, M.get('lip', '%02x%02x%02x' % tuple(int(255 * min(1, x * y)) for x, y in zip(tint, (.93, .7, .69)))), k * (.5 if 'lip' in M else .34))
            for e, q in ((eL, 1), (eR, -1)):
                if p.y > t.top.y - .03: continue
                d = hypot((p.x - e.x) / .019, (p.z - e.z) / .0125); k = max(0, 1 - abs(d - .95) * 2.6) * min(.62, M.get('kohl', .03 if s.m else .1) * .2); c = mixc(c, '2a1c16', k)
                if 'cheek' in M: d = hypot((p.x - e.x * 1.25) / .024, (p.z - e.z + .036) / .02); c = mixc(c, M['cheek'], max(0, 1 - d) * .55)
            if 'tilak' in M and abs(p.x) < .006 and eL.z + .014 < p.z < eL.z + .05 and p.y < t.top.y - .05: c = lin(M['tilak'])
            for deep, hue, most in getattr(t, 'roots', ()):
                if p.z > m.z - .02:
                    k = deep(p)
                    if k > -.004: c = mixc(c, tuple(x * .8 for x in hue), most * min(1, (k + .004) / .010))
            if getattr(t, 'shade', None) and p.y < t.top.y + .02 and p.z < eL.z: c = mixc(c, s.t.dye(t.shade[1](p) if callable(t.shade[1]) else t.shade[1]), .5 * t.shade[2](p) ** 1.5)
            C.append(c)
        g = [i for i in range(13380)]; F = []; U = []
        for f0, u in zip(h.faces, h.fuv):
            k = tuple(map(int, f0))
            if max(k) >= 13380 or k in t.hide: continue
            F.append(k); U.append([int(x) for x in u])
        t.parts.append((V, F, C, 'Skin|' + s.L['skin'], h.W[:13380], h.uv, U))
    def assemble(s):
        s.t.press(); s.layout(); s.skin(); t = s.t; bpy.ops.wm.read_factory_settings(use_empty=True); col = bpy.context.collection
        V = []; F = []; C = []; W = []; UV = []; slot = []; mats = []
        for v, f0, c, mat, w, uv, fuv in t.parts:
            # Two-sided cloth needs its own vertices behind, or the normals cancel.
            seen = set(); m = {}
            def vid(i, back):
                if (i, back) not in m: m[(i, back)] = len(V); V.append(v[i]); C.append(c[i]); W.append(w[i])
                return m[(i, back)]
            if mat not in mats: mats.append(mat)
            k = mats.index(mat); girth = max(.05, min(.34, sum(hypot(p.x, p.y) for p in v) / max(1, len(v)))) if '~' in mat else .16
            joints = {n: (s.h.joint('upperarm01.' + n), s.h.joint('lowerarm01.' + n), s.h.joint('wrist.' + n)) for n in 'LR'}
            for j, q in enumerate(f0):
                limb = None; big = max(w[q[0]], key=w[q[0]].get) if w[q[0]] else ''
                if big.startswith(('upperarm', 'forearm')): S0, E0, Q0 = joints[big[-1]]; limb = (S0, E0, 0.) if big[0] == 'u' else (E0, Q0, (E0 - S0).length)
                def lay(p, c):
                    A0, B0, off = limb; ax = (B0 - A0).normalized(); u = Vector((0, -1, 0)); u = (u - ax * u.dot(ax)).normalized(); r2 = ax.cross(u); g1 = atan2((p - A0).dot(r2), (p - A0).dot(u)); g2 = atan2((c - A0).dot(r2), (c - A0).dot(u)); g1 += tau * round((g2 - g1) / tau); return (g1 * .055, -(p - A0).dot(ax) - off)
                kk = tuple(sorted(q)); back = kk in seen; seen.add(kk); F.append([vid(i, back) for i in q]); slot.append(k)
                for a, i in enumerate(q):
                    if fuv is not None: x = uv[fuv[j][a]]; UV.append((float(x[0]), float(x[1])))
                    else: p = v[i]; g = atan2(p.x, -p.y); cg = sum((v[z] for z in q), Vector()) / len(q); gc = atan2(cg.x, -cg.y); g += tau * round((gc - g) / tau); UV.append((g * girth, p.z - hypot(p.x, p.y)) if not limb else lay(p, cg))
        # Ambient occlusion settles cloth, folds and faces against each other.
        solid = [i for i, k in enumerate(slot) if mats[k].split('|')[0] not in ('Hair', 'Lash', 'fur', 'hair', 'feather', 'lace', 'Eye')]; tree = BVHTree.FromPolygons(V, [F[i] for i in solid]); N = [Vector() for _ in V]
        for q in F: n = (V[q[1]] - V[q[0]]).cross(V[q[2]] - V[q[0]]); [N[i].__iadd__(n) for i in q]
        own = [0] * len(V)
        for q, k in zip(F, slot):
            for i in q: own[i] = k
        rays = []; [rays.append(Vector((cos(i * 2.4) * sqrt(1 - ((i + .5) / 20) ** 2), sin(i * 2.4) * sqrt(1 - ((i + .5) / 20) ** 2), (i + .5) / 20))) for i in range(20)]; pos = {}
        two = {i for i, k in enumerate(slot) if mats[k] in ('fur', 'hair', 'feather')}
        for i, p in enumerate(V):
            key = (round(p.x, 3), round(p.y, 3), round(p.z, 3), round(N[i].x, 5) > 0)
            if key not in pos:
                n = N[i].normalized() if N[i].length > 1e-12 else Vector((p.x, p.y, 0)).normalized(); q = Vector((0, 0, 1)).rotation_difference(n); o = p + n * .004; hit = 0.
                for r in rays: a = tree.ray_cast(o, q @ r, .16); hit += (1 - a[3] / .16) if a[0] and a[3] > .013 else 0  # a layer lying on another is not a shadow
                pos[key] = 1 - .8 * hit / len(rays)
        # One dark corner should not blot a whole fold: shade is shared with the neighbours before it is laid on.
        shade = [pos[(round(p.x, 3), round(p.y, 3), round(p.z, 3), round(N[i].x, 5) > 0)] for i, p in enumerate(V)]; ea = np.array([(a, b) for q, k in zip(F, slot) if mats[k].startswith(('cloth', 'leather', 'felt')) for a, b in zip(q, q[1:] + q[:1])] or [(0, 0)]); shade = np.array(shade)
        for _ in range(4): tot = np.zeros(len(V)); cnt = np.zeros(len(V)); np.add.at(tot, ea[:, 0], shade[ea[:, 1]]); np.add.at(tot, ea[:, 1], shade[ea[:, 0]]); np.add.at(cnt, ea[:, 0], 1); np.add.at(cnt, ea[:, 1], 1); shade = np.where(cnt > 0, shade * .4 + .6 * tot / np.maximum(cnt, 1), shade)
        for i in range(len(V)):
            k = max((.9 if max(W[i], key=W[i].get, default='').startswith('hand') else .72) if mats[own[i]].startswith('Skin') else .96 if mats[own[i]].startswith(('Eye', 'Lash')) else .8 if mats[own[i]] == 'lace' else .74 if mats[own[i]].startswith(('hair', 'Hair', 'fur')) else .5, float(shade[i])); C[i] = tuple(min(1, x) * k for x in C[i][:3]) + tuple(C[i][3:])
        arm_d = bpy.data.armatures.new(s.key + 'Rig'); arm = bpy.data.objects.new(s.key, arm_d); col.objects.link(arm); bpy.context.view_layer.objects.active = arm; arm.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); eb = {}
        for n, (h, tl, p) in s.bones.items(): b = arm_d.edit_bones.new(n); b.head = h; b.tail = tl; b.roll = 0; eb[n] = b
        for n, (h, tl, p) in s.bones.items():
            if p: eb[n].parent = eb[p]
        bpy.ops.object.mode_set(mode='OBJECT'); me = bpy.data.meshes.new(s.key + 'Body'); me.from_pydata([tuple(v) for v in V], [], F); 
        for m in mats: me.materials.append(bpy.data.materials.new(m))
        me.polygons.foreach_set('material_index', slot); me.polygons.foreach_set('use_smooth', [True] * len(F)); ca = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); L2 = lambda x: x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4
        ca.data.foreach_set('color', [y for c in C for y in (L2(c[0]), L2(c[1]), L2(c[2]), c[3] if len(c) > 3 else 1.)]); ul = me.uv_layers.new(name='UV'); ul.data.foreach_set('uv', [y for u in UV for y in u]); me.update()
        me.color_attributes.active_color = ca
        # Locks are lit as one soft mass: each strand borrows most of its normal from the head or limb it grows on.
        me.validate(clean_customdata=False); fine = {i for i, k in enumerate(slot) if mats[k] in ('hair', 'fur', 'hairball', 'Hair|strands')}; own2 = [0] * len(V)
        for i in fine:
            for v in F[i]: own2[v] = 1
        if fine and len(me.polygons) == len(F):
            hc = s.h.joint('head', 0) + Vector((0, -.005, .055)); S2 = []
            for i, (p, nn) in enumerate(zip(V, me.vertices)):
                g = Vector(nn.normal)
                if own2[i]:
                    b = max(W[i], key=W[i].get) if W[i] else 'head'; o = (p - hc if b in ('head', 'jaw', 'neck') or b.startswith('brow') else Vector((p.x, p.y, .02))).normalized(); g = (g if g.dot(o) > 0 else -g) * .42 + o * .58; g.normalize()
                S2.append(tuple(g))
            me.normals_split_custom_set_from_vertices(S2)
        for m in me.materials: 
            m.use_nodes = True; nt = m.node_tree; vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Color'; nt.links.new(vc.outputs[0], nt.nodes.get('Principled BSDF').inputs['Base Color'])
            if '~' in m.name: nt.links.new(vc.outputs[1], nt.nodes.get('Principled BSDF').inputs['Alpha'])
        body = bpy.data.objects.new(s.key + 'Body', me); col.objects.link(body); body.parent = arm
        groups = {n: body.vertex_groups.new(name=n) for n in s.bones if n != 'root'}
        for i, w in enumerate(W):
            top = sorted(w.items(), key=lambda kv: -kv[1])[:4]; tot = sum(x for _, x in top) or 1; [groups[b].add([i], x / tot, 'REPLACE') for b, x in top]
        body.modifiers.new('Rig', 'ARMATURE').object = arm; s.arm = arm; return arm

def girth(fig):
    """How far the dressed trunk reaches from its own axis, by angle and height, and a smooth reader of it."""
    if hasattr(fig, 'trunk_map'): return fig.trunk_map
    nz, na = 40, 36; z0, z1 = .45, fig.sh.z + .06; G = np.full((nz, na), .06); cy = fig.h.joint('spine03').y
    arms = ('upperarm', 'forearm', 'hand')
    for V, F, C, mat, W, uv, fuv in fig.t.parts:
        if mat.split('|')[0] in ('Hair', 'Lash', 'Eye', 'Teeth'): continue
        for p, w in zip(V, W):
            if not z0 < p.z < z1 or not w or max(w, key=w.get).startswith(arms) or p.y > cy + .12: continue
            r = hypot(p.x, p.y - cy)
            if r > .3: continue
            j = min(nz - 1, int((p.z - z0) / (z1 - z0) * nz)); i = int((atan2(p.x, -(p.y - cy)) % tau) / tau * na) % na; G[j, i] = max(G[j, i], r)
    P = np.pad(G, ((1, 1), (0, 0)), mode='edge'); G = np.maximum(G, np.maximum(P[2:], P[:-2]) * .97); G = (np.roll(G, 1, 1) + 2 * G + np.roll(G, -1, 1)) / 4
    def read(p):
        a = (atan2(p.x, -(p.y - cy)) % tau) / tau * na - .5; b = max(0, min(nz - 1.001, (p.z - z0) / (z1 - z0) * nz - .5)); i = int(floor(a)); j = int(b); u, v = a - i, b - j
        return (G[j, i % na] * (1 - u) + G[j, (i + 1) % na] * u) * (1 - v) + (G[j + 1, i % na] * (1 - u) + G[j + 1, (i + 1) % na] * u) * v
    fig.trunk_map = (read, cy, z1); return fig.trunk_map

def twist_of(q, ax):
    """The turn of q about ax, in radians."""
    v = Vector((q.x, q.y, q.z)).dot(ax); a = 2 * atan2(v, q.w); return (a + pi) % tau - pi

def natural(fig, P):
    """Keeps arms out of the body and joints inside what a person can do. The hands end where they were posed, or as near as cloth allows."""
    read, cy, top = girth(fig); J = fig.h.joint
    for n, s in (('L', 1), ('R', -1)):
        S0, E0, Q0, H0 = J('upperarm01.' + n), J('lowerarm01.' + n), J('wrist.' + n), J('finger3-1.' + n); a, b, c = E0 - S0, Q0 - E0, H0 - Q0
        U, F, H = P['upperarm.' + n][0], P['forearm.' + n][0], P['hand.' + n][0]; GH = U @ F @ H; du = (U @ a).normalized(); df = (U @ F @ b).normalized(); la, lb = a.length, b.length
        # A forearm folds to about 145 degrees and no further.
        bend = du.angle(df)
        if bend > 2.45: df = du.lerp(df, .5) if False else Quaternion(du.cross(df).normalized(), 2.45) @ du
        for _ in range(14):
            moved = False
            for k in (.55, .8, 1.):  # the upper arm rests beside the ribs, not in them
                p = S0 + du * la * k; r = Vector((p.x, p.y - cy, 0)); d = min(read(p), .24) + .034 * k - r.length
                if d > .002 and p.z < top: out = Vector((s, 0, 0)) if r.length < .02 or r.x * s < .02 else r.normalized(); du = (du + out * d * .6 / (la * k)).normalized(); moved = True
            e = S0 + du * la
            for k in (.3, .6, 1., 1.3):
                p = e + df * lb * k; r = Vector((p.x, p.y - cy, 0)); d = read(p) + (.046 if k < 1 else .038) - r.length
                if d > .002 and p.z < top - .02:
                    out = r.normalized() if r.length > .02 else Vector((0, -1, 0))
                    if out.y > .2 and df.y < .3: out = Vector((out.x, -.2, 0)).normalized()
                    df = (df + out * d * .7 / (lb * k)).normalized(); du = (du + out * d * .12 / la).normalized(); moved = True
            if not moved: break
        # The elbow is a hinge: the upper arm turns so the forearm folds forward of it.
        U2 = a.rotation_difference(du); h = du.cross(df)
        if h.length > .12:
            want = h.normalized(); have = U2 @ a.cross(Vector((0, -1, 0))).normalized(); have = (have - du * have.dot(du)).normalized(); t = atan2(du.dot(have.cross(want)), max(-1, min(1, have.dot(want)))); t = max(-1.05, min(1.05, t)) * min(1., (h.length - .12) / .4) * .7; U2 = Quaternion(du, t) @ U2
        F2 = (U2 @ b).rotation_difference(df) @ U2; H2 = F2.inverted() @ GH; ax = c.normalized()
        if H2.w < 0: H2.negate()
        # The forearm carries half the turn of the palm; the wrist only bends.
        t = twist_of(H2, b.normalized()); roll = max(-1.1, min(1.1, t * .6)); F3 = Quaternion(df, roll) @ F2; H3 = F3.inverted() @ GH
        if H3.w < 0: H3.negate()
        if H3.angle > .95: H3 = Quaternion().slerp(H3, .95 / H3.angle)
        P['upperarm.' + n] = (U2, None, None); P['forearm.' + n] = (U2.inverted() @ F3, None, None); P['hand.' + n] = (H3, None, None)
    return P

ACTIONS_NOTE = None
def animate(fig):
    arm = fig.arm; bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode='POSE'); rest = {b.name: b.matrix_local.to_quaternion() for b in arm.data.bones}
    for pb in arm.pose.bones: pb.rotation_mode = 'QUATERNION'
    arm.animation_data_create(); staff = fig.L['prop'] in ('spear', 'assegai', 'staff'); st = STANCES[fig.L['idle']]['R']; upright = -(pi / 2 + st[0][0] + st[1][0]) if fig.L['prop'] and fig.L['idle'] not in ('restless', 'crossed', 'boisterous') else 0
    for name, dur in ACTIONS:
        dur = dur / max(.6, min(1.4, fig.L['tempo'])) if name in ('Idle', 'Talk') else dur; act = bpy.data.actions.new(name); act.use_fake_user = True; arm.animation_data.action = act; frames = int(dur * FPS)
        for fr in range(0, frames + 1, 2):
            P = natural(fig, pose_at(fig, name, fr / FPS, dur)); shut = max(.05, 1 - P['eye.L'][1][2]); w, _, o = P['jaw'][1]; smile = w - 1; gaze = .1 * sin(tau * fr / FPS / dur * 2 + .4)
            for pb in arm.pose.bones:
                n = pb.name; g, _, side = n.partition('.'); q, sc, lo = P.get(n, (Quaternion(), None, None)); r = rest[n]; sg = 1 if side == 'L' else -1
                if g == 'jaw': q = E(.045 * max(0, o - 1)); lo = None
                elif g == 'eye': q = E(0, 0, gaze)
                elif g == 'lid': q = E(.62 * shut)
                elif g == 'low': q = E(-.12 * shut)
                elif g == 'smile': lo = (sg * .012 * smile, .004 * smile, (.018 if name != 'Angry' else -.008) * smile)
                elif g == 'hand' and side == 'R' and upright and not staff: q = E(max(-.75, min(.4, upright * .85))) if name not in ('Greet',) else E(max(-.75, min(.4, upright * .85)))
                elif n == 'hand.R' and staff and name != 'Angry':  # what stands on the ground is held upright
                    z = (P['upperarm.R'][0] @ P['forearm.R'][0]).inverted() @ E(-pi / 2 - .05, 0, 0)
                    if z.w < 0: z.negate()
                    q = Quaternion().slerp(z, min(1, 1.3 / max(z.angle, 1e-5)))
                pb.rotation_quaternion = r.inverted() @ q @ r; pb.scale = (1, 1, 1); pb.location = r.inverted() @ Vector(lo) if lo else (0, 0, 0); pb.keyframe_insert('rotation_quaternion', frame=fr + 1)
                if g in ('brow', 'smile'): pb.keyframe_insert('location', frame=fr + 1)
        arm.animation_data.action = None
    bpy.ops.object.mode_set(mode='OBJECT')
    for pb in arm.pose.bones: pb.rotation_quaternion = Quaternion(); pb.location = (0, 0, 0)

def slim(path, h=None):
    """Rewrites a figure with byte weights and short indices, and only the teeth a mouth can show. A third smaller, and it looks the same."""
    import json, struct
    b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); blob = b[28 + n:]; acc = j['accessors']; bv = j['bufferViews']; out = bytearray(); views = []
    kind = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; wide = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
    def read(i): a = acc[i]; v = bv[a['bufferView']]; w = wide[a['type']]; return np.frombuffer(blob, kind[a['componentType']], a['count'] * w, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, w)
    data = {i: read(i) for i in range(len(acc))}; target = {}; stride = set(); loose = []
    if h is not None:
        # The face is a mesh of its own, so that only it carries the shapes it acts with.
        from mathutils.kdtree import KDTree
        body = next(m for m in j['meshes']); own = [q for q in body['primitives'] if j['materials'][q['material']]['name'].split('|')[0] in ('Skin', 'Lash') or (data[q['attributes']['POSITION']][:, 1].min() > h.joint('neck01').z - .12 and j['materials'][q['material']]['name'] == 'hair')]
        acts = h.acts(); names = list(acts); B = np.stack([h.V[:13380, 0], h.V[:13380, 2], -h.V[:13380, 1]], 1); high = np.where(B[:, 1] > h.joint('neck01').z - .02)[0]; tree = KDTree(len(high)); [tree.insert(B[i], n) for n, i in enumerate(high)]; tree.balance(); F = h.faces[(h.faces < 13380).all(1)]; F = F[np.isin(F, high).all(1)]
        def norms(P): N = np.zeros_like(P); n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); [np.add.at(N, F[:, k], n) for k in range(4)]; return N / np.maximum(1e-12, np.linalg.norm(N, axis=1))[:, None]
        N0 = norms(B); turned = {a: norms(B + d) - N0 for a, d in acts.items()}
        if own:
            body['primitives'] = [q for q in body['primitives'] if q not in own]; j['meshes'].append({'name': 'Face', 'primitives': own, 'weights': [0.] * len(names), 'extras': {'targetNames': names}}); node = next(n for n in j['nodes'] if n.get('mesh') == 0); j['nodes'].append({**node, 'name': 'Face', 'mesh': len(j['meshes']) - 1})
            for n in j['nodes']:
                if j['nodes'].index(node) in n.get('children', []): n['children'].append(len(j['nodes']) - 1); break
            else: j['scenes'][0]['nodes'].append(len(j['nodes']) - 1)
    for m in j['meshes']:
        for q in m['primitives']:
            at = q['attributes']; idx = data[q['indices']].reshape(-1); name = j['materials'][q['material']]['name']; P = data[at['POSITION']]
            if name.startswith('Teeth'): t = idx.reshape(-1, 3); idx = t[(P[t][:, :, 2] > P[:, 2].max() - .02).all(1)].reshape(-1)
            used, idx = np.unique(idx, return_inverse=True); idx = idx.reshape(-1)
            for k, i in at.items():
                d = data[i][used]
                if k.startswith('WEIGHTS'):
                    d = d / np.maximum(d.sum(1, keepdims=True), 1e-9); r = np.floor(d * 255).astype(int); r[np.arange(len(r)), d.argmax(1)] += 255 - r.sum(1); d = r.astype('u1'); acc[i].update(componentType=5121, normalized=True)
                if k == 'COLOR_0' and d.dtype == np.uint16: d = ((d.astype(int) + 128) // 257).astype('u1'); acc[i].update(componentType=5121, normalized=True)
                if k == 'NORMAL': d = np.hstack([np.round(d / np.maximum(1e-9, np.linalg.norm(d, axis=1))[:, None] * 127), np.zeros((len(d), 1))]).astype('i1'); acc[i].update(componentType=5120, normalized=True); stride.add(i); acc[i].pop('min', None); acc[i].pop('max', None)
                data[i] = d; acc[i]['count'] = len(d); target[i] = 34962
                if 'min' in acc[i]: acc[i]['min'] = d.min(0).tolist(); acc[i]['max'] = d.max(0).tolist()
            if h is not None and q in own:
                P = P[used]; top = np.where(P[:, 1] > h.joint('neck01').z - .02)[0]; near = {}; D = {a: np.zeros_like(P) for a in names}; T = {a: np.zeros_like(P) for a in names}
                for i in top:
                    k = tuple(np.round(P[i], 4))
                    if k not in near: hit = tree.find_n(P[i], 1 if name.startswith('Skin') else 3); w = np.array([1 / (1e-4 + g[2]) for g in hit]); near[k] = (high[[g[1] for g in hit]], w / w.sum() * max(0., min(1., 1.25 - hit[0][2] / .05)))
                    b, w = near[k]
                    for a in names: D[a][i] = w @ acts[a][b]; T[a][i] = w @ turned[a][b]
                q['targets'] = [{} for _ in names]
                for n, a in enumerate(names): loose += [(q['targets'][n], 'POSITION', D[a]), (q['targets'][n], 'NORMAL', T[a] if name.startswith('Skin') else T[a] * 0)]
            short = len(used) < 65535; data[q['indices']] = idx.astype('<u2' if short else '<u4').reshape(-1, 1); acc[q['indices']].update(componentType=5123 if short else 5125, count=len(idx)); target[q['indices']] = 34963
    for i, a in enumerate(acc):
        while len(out) % 4: out.append(0)
        d = np.ascontiguousarray(data[i]); v = {'buffer': 0, 'byteOffset': len(out), 'byteLength': d.nbytes}
        if i in target: v['target'] = target[i]
        if i in stride: v['byteStride'] = 4
        views.append(v); out += d.tobytes(); a['bufferView'] = i; a.pop('byteOffset', None)
    def put(d):
        while len(out) % 4: out.append(0)
        views.append({'buffer': 0, 'byteOffset': len(out), 'byteLength': d.nbytes}); out.extend(d.tobytes()); return len(views) - 1
    for slot_, kind_, d in loose:  # only the points that move are written
        ix = np.where(np.abs(d).max(1) > (1.5e-4 if kind_ == 'POSITION' else .03))[0]; ix = ix if len(ix) else np.array([0]); v = d[ix].astype('<f4'); full = np.zeros_like(d); full[ix] = v
        acc.append({'componentType': 5126, 'count': len(d), 'type': 'VEC3', 'sparse': {'count': len(ix), 'indices': {'bufferView': put(ix.astype('<u4')), 'componentType': 5125}, 'values': {'bufferView': put(v)}}, 'min': full.min(0).tolist(), 'max': full.max(0).tolist()}); slot_[kind_] = len(acc) - 1
    j['bufferViews'] = views; j['extensionsUsed'] = sorted(set(j.get('extensionsUsed', [])) | {'KHR_mesh_quantization'}); out += b'\0' * (-len(out) % 4); j['buffers'] = [{'byteLength': len(out)}]; t = json.dumps(j, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4)
    with open(path, 'wb') as f: f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(out)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(out), 0x004E4942) + bytes(out))

def export(fig):
    os.makedirs(OUT, exist_ok=True); path = os.path.join(OUT, fig.key + '.glb')
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_yup=True, export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True, export_skins=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_apply=False)
    slim(path, getattr(fig, 'h', None)); lean.lean(path); print('wrote', path, os.path.getsize(path) // 1024, 'KB', sum(len(p[1]) for p in fig.t.parts), 'faces')

def main():
    keys = [a for a in sys.argv[1:] if a in LEADERS] or list(LEADERS)
    for k in keys:
        random.seed(sum(map(ord, k))); f0 = Fig(k, LEADERS[k]); f0.build(); f0.assemble(); animate(f0); export(f0)

if __name__ == '__main__': main()
