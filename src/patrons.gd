extends RefCounted
## Great people while they live among a people, and the ground each of them needs under their feet to act.

## What each kind gives for as long as they have not acted: [bonus as in the policies, words].
const PASSIVE = {
"Scientist": [{"sch": 1}, "+1 science in every settlement"], "Artist": [{"cult": 1}, "+10% influence in every settlement"], "Engineer": [{"prod": 1}, "+1 industry in every settlement"],
"Merchant": [{"gold": 1}, "+1 gold in every settlement"], "Prophet": [{"cult": 1}, "+10% influence in every settlement"], "Statesman": [{"loyal": 1}, "+1 loyalty a turn in every settlement"],
"General": [{"pow": 3}, "+3 power for every combat unit"], "Admiral": [{"pow": 2}, "+2 power for every combat unit"], "Explorer": [{"food": 1}, "+1 food in every settlement"], "Astronaut": [{"sch": 2}, "+2 science in every settlement"]}

const PLACES = {
"Scientist": ["Library", "School", "University", "Observatory", "Laboratory", "Research lab", "Quantum lab"],
"Engineer": ["Workshop", "Watermill", "Foundry", "Factory", "Electronics plant", "Sawmill"],
"Merchant": ["Market", "Harbor", "Bank", "National bank", "Stock exchange"],
"Prophet": ["Temple", "Sacred site"],
"General": ["Barracks", "City walls"],
"Admiral": ["Harbor"],
"Writing": ["Amphitheater", "Library", "Theater", "University"],
"Music": ["Amphitheater", "Theater", "Temple", "Broadcast tower"],
"Painting": ["Temple", "Museum", "Manor", "University"]}

static func passive(sim, k): return PASSIVE[sim.PEOPLE[k][0]][1]

## The list of buildings that suit this person: artists go by the first thing they are known for.
static func craft(sim, k):
 var kind = sim.PEOPLE[k][0]
 if kind != "Artist": return kind
 var works = sim.Treasures.works_of(k)
 var what = sim.Treasures.kind(works[0]) if works else "Painting"
 return what if PLACES.has(what) else "Painting"

static func known(sim, f, craft_): return PLACES.get(craft_, []).filter(func(b): return sim.has(sim.BUILD[b][0], f))

static func either(list): return " or ".join(list) if list.size() < 3 else ", ".join(list.slice(0, -1)) + " or " + list[-1]

## Where this person must stand, in words.
static func place(sim, f, k):
 var kind = craft(sim, k)
 match kind:
  "Astronaut": return "on a launch pad, or in a settlement with a spaceport"
  "Explorer": return "outside your own territory"
  "Statesman": return "in your capital"
 var open = known(sim, f, kind)
 if open.is_empty(): return "in one of your settlements"
 var words = "in a settlement with a " + either(open.slice(-3).map(func(b): return b.to_lower()))
 if kind == "General": words += ", or beside two of your troops"
 if kind == "Prophet": words += ", or on a stone circle"
 return words

## "" once the person stands where they can act.
static func missing(sim, u):
 var f = sim.players[u.owner]
 var t = sim.world.tiles[u.at]
 var c = sim.city_at(u.at)
 if c and c.owner != u.owner: c = null
 var kind = craft(sim, u.person)
 var fine = false
 match kind:
  "Astronaut": fine = t.owner == u.owner and t.improvement == sim.Projects.PAD or c != null and "Spaceport" in c.built
  "Explorer": fine = t.owner != u.owner
  "Statesman": fine = c != null and (sim.is_capital(c) or sim.capital(f.id) == null)
  _:
   var open = known(sim, f, kind)
   fine = c != null and (open.is_empty() or open.any(func(b): return b in c.built))
   if kind == "General": fine = fine or sim.units.filter(func(v): return v.owner == u.owner and v != u and sim.Warfare.fights(sim, v) and sim.world.near(v.at, u.at) < 1.5).size() >= 2
   if kind == "Prophet": fine = fine or t.improvement in ["Stone circle", "Earth tomb"] and t.owner in [-1, u.owner]
 return "" if fine else "Must stand " + place(sim, f, u.person)
