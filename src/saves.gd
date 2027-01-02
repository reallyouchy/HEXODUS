extends RefCounted
## Every game ever saved, each in a file of its own. A campaign has an id from its first turn on, and its autosave carries
## that id, so a new game can never write over an old one. Saves made by hand are new files too. Beside each lies a small
## card with what the list shows, so that the list need not read whole worlds.
const DIR = "user://saves/"
const OLD = ["campaign", "slot1", "slot2", "slot3"]
const MAGIC = "GCPF"

static func new_id(): return "%d%04d" % [int(Time.get_unix_time_from_system()), Time.get_ticks_usec() % 10000]

static func id_of(sim):
 if not sim.options.has("campaign"): sim.options.campaign = new_id()
 return sim.options.campaign

static func auto(sim): return "saves/auto-" + id_of(sim)
static func path(slot): return "user://" + slot + ".sav"
static func card(slot): return "user://" + slot + ".card"

## The world goes to a second file first and takes its place only once it is whole, so a crash never costs a save.
static func write(sim, slot, name = ""):
 DirAccess.make_dir_recursive_absolute(DIR)
 var to = path(slot)
 var f = FileAccess.open_compressed(to + ".new", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
 if not f: return false
 f.store_var(sim.state())
 var sound = f.get_error() == OK
 f.close()
 if not sound: return false
 if FileAccess.file_exists(to): DirAccess.remove_absolute(to)
 if DirAccess.rename_absolute(to + ".new", to) != OK: return false
 note(slot, about(sim.players, sim.active, sim.turn, sim.options, name))
 return true

static func read(slot):
 var at = path(slot)
 # A save caught between the old file and the new one.
 if not FileAccess.file_exists(at): at += ".new"
 var f = FileAccess.open(at, FileAccess.READ)
 if not f: return null
 var packed = f.get_length() > 4 and f.get_buffer(4).get_string_from_ascii() == MAGIC
 f.close()
 f = FileAccess.open_compressed(at, FileAccess.READ, FileAccess.COMPRESSION_ZSTD) if packed else FileAccess.open(at, FileAccess.READ)
 return f.get_var(false) if f else null

## What a game of so many turns an age is called.
const LENGTHS = {20: "Blitz", 30: "Quick", 40: "Standard", 60: "Epic"}
## Nothing for a story, or for a campaign from before every age was as long as the others.
static func length(options):
 if not options is Dictionary or not options.get("even", false) or options.get("scenario"): return ""
 return LENGTHS.get(roundi(float(options.get("span", 600)) / 15.0), "")

static func about(players, active, turn, options, name = ""):
 var f = players[clampi(active, 0, players.size() - 1)]
 return {"civ": f.civ, "age": f.age, "turn": turn, "name": name, "length": length(options), "id": options.get("campaign", "") if options is Dictionary else "", "when": int(Time.get_unix_time_from_system())}

static func note(slot, info):
 var f = FileAccess.open(card(slot), FileAccess.WRITE)
 if f: f.store_string(JSON.stringify(info))

## What the list shows of one save, or null when there is none to read.
static func info(slot):
 if not FileAccess.file_exists(path(slot)) and not FileAccess.file_exists(path(slot) + ".new"): return null
 if FileAccess.file_exists(card(slot)):
  var got = JSON.parse_string(FileAccess.get_file_as_string(card(slot)))
  # The three old slots are written over by older versions of the game, which leave the card as it was.
  if got is Dictionary and got.has("turn") and (slot not in OLD or got.when >= FileAccess.get_modified_time(path(slot)) - 5):
   for k in ["civ", "age", "turn", "when"]: got[k] = int(got[k])
   return got
 var a = read(slot)
 if not a is Array or a.size() < 16 or not a[3] is Array or a[3].is_empty(): return null
 var out = about(a[3], a[9], a[11], a[17] if a.size() >= 18 else {})
 out.when = FileAccess.get_modified_time(path(slot))
 note(slot, out)
 return out

static func names():
 var out = OLD.filter(func(k): return FileAccess.file_exists(path(k)))
 var d = DirAccess.open(DIR)
 if d: for k in d.get_files():
  var slot = "saves/" + k.trim_suffix(".new").trim_suffix(".sav")
  if (k.ends_with(".sav") or k.ends_with(".sav.new")) and slot not in out: out.append(slot)
 return out

## Every save, the newest first: [slot, what it holds].
static func all():
 var out = []
 for k in names():
  var i = info(k)
  if i: out.append([k, i])
 out.sort_custom(func(a, b): return a[1].when > b[1].when if a[1].when != b[1].when else a[0] > b[0])
 return out

static func any(): return not names().is_empty()
static func newest(id = ""):
 for e in all(): if id == "" or e[1].id == id: return e[0]
 return ""

static func by_hand(slot): return not slot.begins_with("saves/auto-") and slot != "campaign"

static func fresh(sim): return "saves/%s-%s" % [id_of(sim), new_id()]

static func forget(slot):
 for at in [path(slot), path(slot) + ".new", card(slot)]: if FileAccess.file_exists(at): DirAccess.remove_absolute(at)

## Going back to an earlier save starts a branch of its own, so the turns played after it are kept as well.
static func branch(sim, slot):
 if slot == auto(sim): return
 var later = info(auto(sim))
 if later and later.turn > sim.turn or slot in OLD: sim.options.campaign = new_id()
