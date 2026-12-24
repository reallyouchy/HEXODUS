extends Node
const Almanac = preload("res://src/almanac.gd")
## Crossfade a small set of independent, non-musical loops.
var playing = {}
var targets = {}
var timer = 0.0
var veil = AudioEffectLowPassFilter.new()
const BEDS = {
 "Taiga": "boreal", "Forest": "boreal", "Jungle": "canopy", "Tundra": "ridgewind",
 "Ice": "ridgewind", "Sea ice": "ridgewind", "Marsh": "reedbed", "Swamp": "reedbed", "Bog": "reedbed", "Mangroves": "reedbed", "Wetland": "reedbed", "Lake": "brook",
 "Desert": "dunes"
}
## Places with a voice of their own.
const VOICES = {42: "rainforest", 44: "rainforest", 56: "rainforest", 51: "floodplain", 17: "seabirds", 27: "seabirds", 34: "seabirds", 45: "seabirds", 47: "seabirds", 54: "seabirds", 55: "seabirds"}
func _ready():
 for bus_name in ["Ambience", "Foley"]:
  if AudioServer.get_bus_index(bus_name) < 0:
   AudioServer.add_bus()
   var id = AudioServer.bus_count - 1
   AudioServer.set_bus_name(id, bus_name)
   AudioServer.add_bus_effect(id, AudioEffectLimiter.new())
   if bus_name == "Ambience":
    veil.cutoff_hz = 18000.0
    AudioServer.add_bus_effect(id, veil, 0)

func add_layer(key, strength):
 targets[key] = maxf(targets.get(key, 0.0), strength)

func mix_field(g, sim, enabled, gain, delta):
 timer -= delta
 if timer <= 0.0 or not enabled:
  timer = 0.32
  targets.clear()
  if enabled and g.range_now < 20.0 and g.center_id in sim.p.seen:
   var focus = g.center_id
   var tile = g.w.tiles[focus]
   for i in [focus] + tile.adj:
    if i not in sim.p.seen: continue
    var t = g.w.tiles[i]
    var strength = 1.0 if i == focus else 0.28
    var bed = BEDS.get(t.bio, "tideline" if t.water else "meadow")
    if t.has("amazon") or VOICES.has(t.get("natural_id", -1)): add_layer("rainforest" if t.has("amazon") else VOICES[t.natural_id], strength * (1.0 - 0.45 * g.night))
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
   for j in range(7, keys.size()): targets.erase(keys[j])
   # Air thins with height: the land grows faint and dull, high wind takes over, then only a low hum.
   if enabled: add_layer("ridgewind", 0.7)
  if enabled: add_layer("orbits", 1.0)
  for k in targets:
   if playing.has(k) or targets[k] < 0.025 or playing.size() >= 12: continue
   var voice = AudioStreamPlayer.new()
   voice.stream = load("res://audio/%s.ogg" % k)
   voice.stream.loop = true
   voice.bus = "Ambience"
   voice.volume_db = -70.0
   add_child(voice)
   voice.play(fmod(g.time, voice.stream.get_length()))
   playing[k] = voice
 # Close to the ground sound is bright and near; a few kilometres up only the low notes carry.
 var near = pow(1.0 - smoothstep(2.4, 12.0, g.range_now), 1.6) * 1.25
 var open = 1.0 - smoothstep(3.0, 14.0, g.range_now)
 veil.cutoff_hz = lerpf(veil.cutoff_hz, 320.0 * pow(56.0, open), 1.0 - exp(-delta * 4.0))
 for k in playing.keys():
  var voice = playing[k]
  var target = targets.get(k, 0.0) * gain * near
  if k == "orbits": target = targets.get(k, 0.0) * gain * smoothstep(13.0, 30.0, g.range_now) * 0.55
  elif k == "ridgewind": target = targets.get(k, 0.0) * gain * maxf(near, 0.8 * smoothstep(5.0, 10.0, g.range_now) * (1.0 - smoothstep(12.0, 22.0, g.range_now)))
  if k == "orbits": voice.pitch_scale = 0.5
  var value = lerpf(db_to_linear(voice.volume_db), target * 0.157, 1.0 - exp(-delta * 2.1))
  voice.volume_db = linear_to_db(maxf(1e-05, value))
  if target <= 0.001 and value < 0.0009:
   voice.stop()
   voice.queue_free()
   playing.erase(k)
