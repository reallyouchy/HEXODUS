"""Gives every line icon the same finish: a body that fades from light to dark behind its lines, and a thin dark edge
around them, so that it reads on see-through panels and on open ground. Everything stays white, and the game tints it.
Safe to run again: only the lines are read back. Run it after tools/icons.py, production.py or state_icons.py."""
import glob, re, sys
from pathlib import Path
HEAD = '<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{w}" viewBox="0 0 {v} {v}">'
SHAPE = re.compile(r'<(path|circle|rect|ellipse|polyline|polygon|line)\b([^>]*?)/>')
KEEP = re.compile(r'\s(stroke(?:-[a-z]+)?|fill(?:-[a-z]+)?)="[^"]*"')

def closed(d):
    """The parts of a path that come back to where they began."""
    out = []
    # A part that starts with a small m counts from the end of the one before, so such paths are taken whole or not at all.
    if re.search(r'(?<!^)m', d.strip()[1:]): return d if d.strip()[-1] in 'zZ' and len(re.findall('[zZ]', d)) == len(re.findall('[mM]', d)) else ''
    for part in re.findall(r'M[^M]*', d):
        for k in re.split(r'(?<=[zZ])', part):
            k = k.strip()
            if not k.startswith('M'): continue
            nums = [float(n) for n in re.findall(r'-?\d*\.?\d+', k)]
            ring = 'A' in k and len(nums) > 8 and abs(nums[0] - nums[-2]) < .1 and abs(nums[1] - nums[-1]) < .1
            if k[-1] in 'zZ' or ring: out.append(k)
    return ' '.join(out)

def finish(path):
    s = Path(path).read_text()
    if '<image' in s or 'Gradient' in s and 'id="line"' not in s: return False
    v = float(re.search(r'viewBox="0 0 ([\d.]+)', s).group(1))
    m = re.search(r'<g id="line"[^>]*>(.*)</g></svg>', s, re.S)
    inner = m.group(1) if m else s
    if not m and re.search(r'(fill|stroke)="#(?!f{3,6}")', s): return False
    wide = re.search(r'stroke-width="([\d.]+)"', s[m.start():] if m else s)
    wide = float(wide.group(1)) if wide else 1.8 * v / 32
    line, body = [], []
    for tag, rest in SHAPE.findall(inner):
        solid = bool(re.search(r'fill="(white|#f{3,6})"', rest))
        bare = KEEP.sub('', rest).strip()
        # A part drawn smaller keeps the heavier line it was given to make up for it.
        own = re.search(r'\sstroke-width="([\d.]+)"', rest)
        if own and 'scale(' in rest: bare += f' stroke-width="{own.group(1)}"'
        line.append(f'<{tag} {bare}{" fill=" + chr(34) + "white" + chr(34) if solid else ""}/>')
        if solid: continue
        if tag == 'path':
            d = closed(re.search(r'\bd="([^"]*)"', bare).group(1))
            if d: body.append('<path ' + re.sub(r'\bd="[^"]*"', f'd="{d}"', bare) + '/>')
        elif tag in ('circle', 'rect', 'ellipse', 'polygon'): body.append(f'<{tag} {bare}/>')
    if not line: return False
    # Signs without a body, like a cross or an arrow, are plain heavy strokes: an edge would only dull them.
    if not m: wide = max(wide * 1.1, v * (.062 if body else .078))
    thin = v * (.034 if body else 0.0)
    ends = 'stroke-linejoin="round" stroke-linecap="round"'
    size = 96
    Path(path).write_text(HEAD.format(w=size, v=f'{v:g}')
        + f'<defs><linearGradient id="g" gradientUnits="userSpaceOnUse" x1="0" y1="{v*.08:g}" x2="0" y2="{v*.95:g}"><stop offset="0" stop-color="white" stop-opacity=".6"/><stop offset="1" stop-color="white" stop-opacity=".2"/></linearGradient></defs>'
        + f'<g stroke="#04181b" stroke-opacity="{.4 if body else 0}" stroke-width="{wide + thin:.2f}" {ends} fill="none">' + ''.join(x.replace(' fill="white"', '') for x in line if 'scale(' not in x) + '</g>'
        + (f'<g fill="url(#g)" fill-rule="evenodd">' + ''.join(body) + '</g>' if body else '')
        + f'<g id="line" stroke="white" stroke-width="{wide:.2f}" {ends} fill="none">' + ''.join(line) + '</g></svg>')
    return True

if __name__ == '__main__':
    n = 0
    for d in sys.argv[1:] or ['icons', 'production', 'knowledge', 'civilizations', 'states']:
        for f in sorted(glob.glob(f'art/{d}/*.svg')):
            if finish(f): n += 1
            else: print('left as it is:', f)
    print(n, 'icons finished')
