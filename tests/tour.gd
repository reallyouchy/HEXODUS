extends SceneTree
## Photographs of camps, towns, armies, routes and panels from one staged campaign. xvfb-run -a godot --script tests/tour.gd
var app
var tick = 0
var hub = 0
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
 root.size = Vector2i(1152, 648)
 app = load("res://Main.tscn").instantiate()
 root.add_child.call_deferred(app)

func grab(name):
 root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.86)
 print("saved ", name)

func look(id, r):
 app.g.focus(id, true)
 app.g.range_now = r
 app.g.distance = r

func stage():
 var sim = app.sim
 var w = sim.world
 hub = sim.cities[0].at
 for i in w.tiles.size(): if w.tiles[i].p.distance_to(w.tiles[hub].p) < 0.75:
  sim.p.seen[i] = true
  sim.p.vision[i] = true
 sim.p.tech = sim.lore.order.duplicate()
 return w.patch(hub, 3).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind not in ["Mountains", "Volcano"] and i != hub)

func _process(_delta):
 tick += 1
 if tick % 10 == 0: print("tick ", tick, " ", Time.get_ticks_msec())
 match tick:
  6: app.open("Setup")
  9: app.launch()
  40:
   app.sim.p.tech.append("Fire")
   app.sim.p.tech.append("Shelter")
   var u = app.sim.units[0]
   var w = app.sim.world
   u.at = w.patch(u.at, 3).filter(func(i): return not w.waterway(i) and not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"] and w.tiles[i].owner < 0)[0]
   print("found: ", app.sim.found(app.sim.units[0]))
   hub = app.sim.cities[0].at
   app.update_map(true)
   look(hub, 2.0)
  70: grab("camp")
  72:
   var land = stage()
   var sim = app.sim
   var kinds = ["Hunter-gatherer", "Settler", "Spearmen", "Legion", "Archers", "Knights", "Chariot", "Catapult", "Musketeers", "Tank", "Air wing", "Helicopter", "War elephant", "Merchant", "Horse Archer", "Builder"]
   for j in mini(kinds.size(), land.size()): sim.spawn(0, kinds[j], land[j])
   app.update_map(true)
   look(land[0], 2.4)
  110: grab("units")
  112: look(app.sim.units[8].at if app.sim.units.size() > 8 else hub, 1.8)
  140: grab("units2")
  142:
   var sim = app.sim
   var c = sim.cities[0]
   c.pop = 14
   c.built = ["Granary", "Library", "Market", "Temple", "Workshop", "City walls"]
   sim.p.age = 5
   c.hp = 70
   c.armor = 40
   var far = sim.world.patch(hub, 5).filter(func(i): return not sim.world.tiles[i].water and sim.world.near(i, hub) > 4.0)
   if far:
    var u = sim.spawn(0, "Legion", far[0])
    u.supply = hub
    app.focus_unit(u)
   app.update_map(true)
   look(hub, 3.2)
  180: grab("city")
  182: look(hub, 6.0)
  210: grab("supply")
  212: quit()
 return false
