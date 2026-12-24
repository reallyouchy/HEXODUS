extends RefCounted
## Education. Every city has a level from 0 to 100 that moves a little each turn towards what its schools,
## scholars and books can support. The nation's level is the average over all its people, and it sets how
## fast the discovery in hand is studied.

## What a people that knows these things teaches everywhere, schools or not.
const LORE = {"Language": 3, "Writing": 6, "Arithmetic": 3, "Paper": 4, "Scholasticism": 5, "Printing Press": 8, "Scientific Method": 6, "Computers": 8}
const EASE = 0.1

## The level a city would reach in time. Every resident picks something up; what counts is scholarship beyond that.
static func aim(sim, c, scholarship):
 var each = maxf(0.0, scholarship - 0.65 * c.pop) / maxf(1.0, c.pop)
 var known = 0
 for k in LORE: known += LORE[k] * int(sim.has(k, sim.players[c.owner]))
 return clampf(70.0 * each / (each + 2.0) + known, 2.0, 100.0)

static func level(sim, c): return c.get("edu", maxf(2.0, 0.6 * nation(sim, sim.players[c.owner])))

static func turn(sim, c, scholarship):
 var now = level(sim, c)
 c.edu = lerpf(now, aim(sim, c, scholarship), EASE)

static func nation(sim, f):
 var sum = 0.0
 var folk = 0.0
 for c in sim.towns(f.id):
  if not c.has("edu"): continue
  sum += c.edu * c.pop
  folk += c.pop
 return sum / folk if folk else 2.0

## How many turns of work an untaught people gets through in one turn: one at nothing, two and a half at a hundred.
static func pace(sim, f): return (1.0 + 0.015 * nation(sim, f)) * sim.speed
