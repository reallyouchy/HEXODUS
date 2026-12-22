extends Node
const Almanac = preload("res://src/almanac.gd")
## Crossfade a small set of independent, non-musical loops.
var playing = {}
var targets = {}
var timer = 0.0
const BEDS = {
 "Taiga": "boreal", "Forest": "boreal", "Jungle": "canopy", "Monsoon forest": "canopy", "Tundra": "ridgewind",
 "Ice": "ridgewind", "Sea ice": "ridgewind", "Marsh": "reedbed", "Swamp": "reedbed", "Bog": "reedbed", "Mangroves": "reedbed", "Wetland": "reedbed", "Lake": "brook",
 "Desert": "dunes", "Steppe": "dunes"
}
func _ready():
 for bus_name in ["Ambience", "Foley"]:
  if AudioServer.get_bus_index(bus_name) < 0:
   AudioServer.add_bus()
   var id = AudioServer.bus_count - 1
   AudioServer.set_bus_name(id, bus_name)
   AudioServer.add_bus_effect(id, AudioEffectLimiter.new())

func add_layer(key, strength):
 targets[key] = maxf(targets.get(key, 0.0), strength)

func mix_field(g, sim, enabled, gain, delta):
 timer -= delta
 if timer <= 0.0 or not enabled:
  timer = 0.32
  targets.clear()
  if enabled and g.range_now < 16.0 and g.center_id in sim.p.seen:
   var focus = g.center_id
   var tile = g.w.tiles[focus]
   for i in [focus] + tile.adj:
    if i not in sim.p.seen: continue
    var t = g.w.tiles[i]
    var strength = 1.0 if i == focus else 0.28
    var bed = BEDS.get(t.bio, "tideline" if t.water else "meadow")
    if t.kind == "Volcano": bed = "caldera"
    elif t.kind == "Mountains": add_layer("ridgewind", strength * 0.78)
    var cold = Almanac.heat(sim.turn, t) < 0.28
    if cold and not t.water:
     add_layer("ridgewind", strength * 0.68)
     strength *= 0.4
    if not t.water and Almanac.rain(sim.turn, t) > 0.78: add_layer("showers", strength * 0.16)
    if bed in ["meadow", "boreal", "canopy", "reedbed"] and Almanac.heat(sim.turn, t) > 0.36:
     add_layer("crickets", strength * g.night * 0.79)
     strength *= 1.0 - 0.73 * g.night
    add_layer(bed, strength)
    if t.river >= 0 and t.bio != "Ice": add_layer("brook", 0.78 if i == focus else 0.32)
    var c = sim.city_at(i)
    if c:
     var stage = sim.stage(c)
     var key = "embers" if stage == 0 else ("workyard" if stage < 4 else "foundry")
     add_layer(key, 0.94 if i == focus else 0.29)
   if g.local_weather != "":
    add_layer("ridgewind" if g.local_weather == "Snow" else "showers", 1.0)
   var keys = targets.keys()
   keys.sort_custom(func(a, b): return targets[a] > targets[b])
   for j in range(5, keys.size()): targets.erase(keys[j])
  for k in targets:
   if playing.has(k) or targets[k] < 0.025 or playing.size() >= 8: continue
   var voice = AudioStreamPlayer.new()
   voice.stream = load("res://audio/%s.ogg" % k)
   voice.stream.loop = true
   voice.bus = "Ambience"
   voice.volume_db = -70.0
   add_child(voice)
   voice.play(fmod(g.time, voice.stream.get_length()))
   playing[k] = voice
 for k in playing.keys():
  var voice = playing[k]
  var target = targets.get(k, 0.0) * gain * (1.0 - smoothstep(4.5, 16.0, g.range_now))
  var value = lerpf(db_to_linear(voice.volume_db), target * 0.157, 1.0 - exp(-delta * 2.1))
  voice.volume_db = linear_to_db(maxf(1e-05, value))
  if target <= 0.001 and value < 0.0009:
   voice.stop()
   voice.queue_free()
   playing.erase(k)
