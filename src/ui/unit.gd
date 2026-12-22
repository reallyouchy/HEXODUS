extends RefCounted


static func show(app):
 var sim = app.sim
 var ui = app.ui
 var u = app.actor
 var t = sim.world.tiles[u.at]
 var actions = []
 var domain = sim.UNITS[u.kind][7]
 var heading = u.get("person", u.kind)
 var hint = "Right-click a destination to move or attack."
 var status = "Supplied" if sim.supplied(u) else "No supply  −%d HP" % sim.Life.loss(sim, u)
 if sim.world.waterway(u.at) and domain in ["Land", "Armor", "Siege"] and sim.has("Sailing") and not sim.city_at(u.at): status = "Embarked"
 if u.kind == "Great person":
  var why = sim.person_ready(u)
  hint = sim.PEOPLE.get(heading, ["", "", "", ""])[2]
  actions.append(["Use ability" if not why else why, app.person_act if not why else Callable(), 1, why if why else hint])
 elif u.kind == "Hunter-gatherer":
  var known = sim.shown_res(t)
  var animal = known in sim.Planet.ANIMALS
  var resting = sim.Life.plan(t, sim.turn) == "Fallow"
  var ready = u.mp > 0 and known != "" and not resting
  hint = "This field is resting until turn %d." % t.plan_end if resting else "Hunt or gather here for +%d HP. Roads and rivers extend supply." % (5 * sim.food_yield(t, "Rotation"))
  actions.append(["Gather" + ("  ·  " + known if known and not animal else ""), app.harvest.bind(false) if ready and not animal else Callable(), 3, hint])
  actions.append(["Hunt" + ("  ·  " + known if animal else ""), app.harvest.bind(true) if ready and animal else Callable(), 3, hint])
  var herd = sim.Wildlife.tame_target(sim, u)
  if herd and sim.has("Domestication"): actions.append(["Tame  ·  " + herd.kind, app.tame if u.mp else Callable(), 1, "Turn this herd into a lasting %s resource" % sim.Wildlife.KINDS[herd.kind][9].to_lower()])
  actions.append(["Found camp" if sim.has("Fire") else "Camp  ·  Needs Fire", app.found if u.mp and sim.has("Fire") else Callable(), 1, "The band settles here for good and becomes the camp's first residents"])
  if sim.has("Domestication") and not sim.has("Agriculture"):
   var crop = sim.crop_state(t)
   var caption = {"fertile": "Sow seeds", "growing": "Growing", "ripe": "Harvest plot", "no": "Needs fertile soil"}[crop]
   actions.append([caption, app.sow_plot if crop in ["fertile", "ripe"] and u.mp else Callable(), 0, "Harvest after the season changes"])
 elif u.kind == "Merchant":
  hint = "Lead this caravan to another settlement. Its path becomes a trail, and your cities will pave it."
  actions.append(["Open trade route", app.blaze if u.mp else Callable(), 1, "Works beside or inside another settlement"])
 elif u.kind == "Settler":
  actions.append(["Found village", app.found if u.mp else Callable(), 1, "Settle on free land"])
 elif u.kind == "Missionary":
  actions.append(["Spread faith", app.preach if u.mp else Callable(), 1, "Convert a nearby settlement to " + sim.p.faith])
 elif u.kind == "Builder":
  hint = "%s   ·   %s%s" % [t.bio, t.kind.to_lower(), "   ·   " + sim.shown_res(t) if sim.shown_res(t) else ""]
  if t.improvement: hint += "   ·   " + t.improvement
  var best = sim.Works.RES.get(sim.shown_res(t), ["", 0, 0, 0, 0, 0, ""])[6]
  var later = []
  for k in sim.RURAL:
   if not sim.has(sim.RURAL[k][0]): continue
   var why = "" if sim.Civics.adapts(sim, k, u.at) else sim.Works.improve_check(sim, u.at, k)
   if not why and t.owner != u.owner and not sim.Works.INFRA[k].get("link", false): why = "Outside your borders"
   var row = [k, app.improve.bind(k) if not why and u.mp else Callable(), 1 if k == best else 0, sim.RURAL[k][1] + ("\n" + why if why else "")]
   if why: later.append(row)
   elif k == best: actions.push_front(row)
   else: actions.append(row)
  # What suits this ground comes first. What nearly suits it follows, with the reason in its tip.
  for row in later:
   if actions.size() < 8: actions.append(row)
  actions = actions.slice(0, 12)
 else:
  hint = "%s   ·   Power %d   ·   Armor %d   ·   Range %d   ·   Rank %d   ·   XP %d of %d   ·   Morale %d" % [sim.Warfare.arm(u.kind), sim.power(u), sim.Warfare.armor(u), sim.UNITS[u.kind][3], u.rank, u.xp, sim.Warfare.next_level(u), u.get("morale", 70.0)]
  var fort = u.get("fortified", false)
  if sim.Warfare.ready(sim, u):
   for k in sim.Warfare.offers(u): actions.append([k, app.promote.bind(k), 1, "Promotion   ·   " + sim.Warfare.TRAITS[k][1]])
  actions.append(["Fortified" if fort else "Fortify", app.fortify_unit if not fort and u.mp else Callable(), 3 if fort else 0, "+30% defense until movement"])
  if domain == "Air": actions.append(["Defend  ·  " + ("On" if u.defend else "Off"), func(): app.actor.defend = not app.actor.defend; app.rebuild(), 0, "Intercept aircraft"])
  elif sim.has("Mechanization"): actions.append(["Combine  ·  " + str(u.force), app.combine, 0, "Join an adjacent force"])
  if sim.has("Coinage"): actions.append(["Cancel supply" if u.supply != -1 else "Supply  ·  1 gold", app.supply if sim.towns(sim.active) else Callable(), 3 if sim.supplied(u) else 5, "Pay 1 gold per turn to extend supply"])
 var c = sim.city_at(u.at)
 if c and c.owner == u.owner: actions.append(["Open " + c.name, app.focus_city.bind(c), 3, "Manage this settlement"])
 if not u.mp: hint = "Movement spent. End the turn to refresh."
 if u.get("travel_debt", 0) > 0: hint = "Difficult crossing    ·    %d movement still owed" % u.travel_debt
 var cols = clampi(actions.size(), 1, 3 if actions.size() <= 6 else 4)
 var rows = maxi(2, ceili(actions.size() / float(cols)))
 var grown = 45 * (rows - 2)
 var d = ui.panel(app.hud, 289, 652 - grown, 862, 140 + grown, ui.INK, ui.LINE, 6)
 d.name = "UnitCommands"
 ui.block(d, 1, 1, 260, 138 + grown, Color("102938"))
 ui.block(d, 260, 12, 1, 116 + grown, ui.LINE)
 ui.icon(d, "Hunter" if u.kind in sim.CIVIL else "Military", 15, 13, 31)
 ui.txt(d, heading, 56, 8, 197, 36, 18, ui.PALE, true)
 ui.txt(d, "HP  %d" % u.hp, 16, 48, 85, 23, 15, ui.TEXT)
 var supply_label = ui.txt(d, status, 85, 48, 157, 23, 14, ui.SEA if sim.supplied(u) else Color("ecac78"), false, 2)
 supply_label.mouse_filter = Control.MOUSE_FILTER_STOP
 supply_label.tooltip_text = "Winter and spring mud increase losses. War weariness %.0f%%" % sim.p.get("weariness", 0.0)
 ui.meter(d, 16, 76, 226, u.hp * 0.01, Color("93c487"))
 ui.txt(d, "Moves  %d / %d" % [u.mp, sim.pace(u)], 16, 88, 136, 25, 15)
 ui.txt(d, "Sight  %d" % sim.sight(u), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 ui.meter(d, 16, 120, 226, float(u.mp) / sim.pace(u), ui.GOLD)
 ui.glyph(d, "Close", 821, 7, 33, 31, app.select.bind(-1), "Deselect", 2, 16)
 ui.txt(d, hint, 276, 7, 544, 30, 14, ui.MUTED)
 var width = 569.0 / cols
 for i in actions.size():
  var a = actions[i]
  var tall = actions.size() <= 3
  ui.btn(d, a[0], 276 + width * (i % cols), 43 + 45 * int(i / cols), width - 7, 80 if tall else 39, a[1], a[2], a[3], 16 if cols < 4 else 14)
