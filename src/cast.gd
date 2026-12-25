extends RefCounted
## Who stands on the stage for whom. A post's kind says how it plays (Envoy, Warden, Free); this says who it is.
## The company itself is written in tools/cast_*.py and lands in src/cast_data.gd.
const Data = preload("res://src/cast_data.gd")

static var ids = {}
static func lookup():
 if ids.is_empty():
  for k in Data.CARDS: if Data.CARDS[k].group != "governor": ids[Data.CARDS[k].group + ":" + Data.CARDS[k].name] = k
 return ids

## The canonical roster row decides, never the label a player may have changed.
static func of_post(sim, post):
 if post.type == "Free": return "FreeCity"
 return lookup().get(("state:" if post.type == "Envoy" else "clan:") + sim.Clans.row(post)[0], "")
static func of_person(name): return lookup().get("person:" + name, "")
static func of_governor(name, age): return "Gov%s%02d" % [name, clampi(age, 0, 14)]
static func card(k): return Data.CARDS.get(k, {})
static func portrait(k):
 var path = "res://art/faces/%s.webp" % k.to_lower()
 return path if ResourceLoader.exists(path) else ""
