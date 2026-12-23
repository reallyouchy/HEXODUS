extends RefCounted
## The command bar of the selected unit: status on the left, square icon actions on the right.
const ICONS = {"Farm": "Farm", "Plantation": "Sow", "Pasture": "Food", "Hunting lodge": "Hunter", "Fishing boats": "Food", "Mine": "Mine", "Quarry": "Stone", "Lumber mill": "Wood", "Windmill": "Economy", "Fort": "Fortify", "Road": "Road", "Railway": "Road", "Power lines": "Power", "Oil well": "Power", "Gas well": "Power"}


static func show(app):
 var sim = app.sim
 var ui = app.ui
 var u = app.actor
 var t = sim.world.tiles[u.at]
 var actions = []
 var domain = sim.UNITS[u.kind][7]
 var heading = sim.unit_name(u)
 var hint = "Right-click a destination to move or attack."
 var at_home = t.owner == u.owner
 var status = ("Supplied" if at_home else "Supply route") if sim.supplied(u) else "No supply  −%d HP" % sim.Life.loss(sim, u)
 if sim.world.waterway(u.at) and domain in ["Land", "Armor", "Siege"] and sim.has("Sailing") and not sim.city_at(u.at): status = "Embarked"
 if u.kind == "Great person":
  var why = sim.person_ready(u)
  hint = sim.PEOPLE.get(u.person, ["", "", "", ""])[2]
  actions.append(["Ability", "Use ability", app.person_act if not why else Callable(), 1, why if why else hint])
 elif u.kind == "Hunter-gatherer":
  var known = sim.shown_res(t)
  var animal = known in sim.Planet.ANIMALS
  var resting = sim.Life.plan(t, sim.turn) == "Fallow"
  var offered = sim.Planet.sources(t)
  var ready = u.mp > 0
  var heal = "Restores %d HP." % (5 * sim.food_yield(t, "Rotation"))
  hint = "Hunt or gather to recover. Outside your territory a unit needs a supply route."
  if resting: hint = "This field is resting until turn %d." % t.plan_end
  elif ready and offered.is_empty() and not known: hint = "Move onto hills for stone or into a forest for wood."
  if known and not animal: actions.append(["Gather", "Gather " + known.to_lower(), app.harvest.bind(false) if ready and not resting else Callable(), 3, "Collect from this deposit. " + heal])
  actions.append(["Hunter", "Hunt " + known.to_lower() if animal else "Hunt", app.harvest.bind(true) if ready and animal else Callable(), 3 if animal else 0, "Hunt for food. " + heal if animal else "No game on this tile."])
  actions.append(["Wood", "Gather wood", app.harvest.bind(false, "Wood") if ready and "Wood" in offered else Callable(), 3 if "Wood" in offered else 0, "Collect 1 wood. " + heal if "Wood" in offered else "Wood comes from any forest, taiga or jungle."])
  actions.append(["Stone", "Gather stone", app.harvest.bind(false, "Stone") if ready and "Stone" in offered else Callable(), 3 if "Stone" in offered else 0, "Collect 1 stone. " + heal if "Stone" in offered else "Stone comes from any hills."])
  var herd = sim.Wildlife.tame_target(sim, u)
  if herd and sim.has("Domestication"): actions.append(["Food", "Tame " + herd.kind.to_lower(), app.tame if u.mp else Callable(), 1, "Turn this herd into a lasting %s resource" % sim.Wildlife.KINDS[herd.kind][9].to_lower()])
  actions.append(["Camp", "Found camp", app.found if u.mp and sim.has("Fire") else Callable(), 1 if sim.has("Fire") else 0, "The band settles here for good and becomes the camp's first residents." if sim.has("Fire") else "Discover Fire to build a camp."])
  if sim.has("Domestication") and not sim.has("Agriculture"):
   var crop = sim.crop_state(t)
   var caption = {"fertile": "Sow seeds", "growing": "Growing", "ripe": "Harvest plot", "no": "Sow seeds"}[crop]
   actions.append(["Sow", caption, app.sow_plot if crop in ["fertile", "ripe"] and u.mp else Callable(), 0, "Needs fertile soil, a river or a wild crop." if crop == "no" else "Harvest after the season changes."])
 elif u.kind == "Merchant":
  hint = "Lead this caravan to another settlement. Its path becomes a trail, and your cities will pave it."
  actions.append(["Economy", "Open trade route", app.blaze if u.mp else Callable(), 1, "Works beside or inside another settlement"])
 elif u.kind == "Settler":
  actions.append(["Camp", "Found village", app.found if u.mp else Callable(), 1, "Settle on free land"])
 elif u.kind in sim.Faiths.PREACHERS:
  if sim.Faiths.UNITS.has(u.kind): hint = sim.Faiths.UNITS[u.kind][0] + ("   ·   %d left" % u.get("charges", 3) if u.kind == "Bhikkhu" else "")
  actions.append(["Religion", "Spread faith", app.preach if u.mp else Callable(), 1, "Convert a nearby settlement to " + sim.p.faith])
 elif u.kind == "Builder":
  hint = "%s   ·   %s%s" % [t.bio, t.kind.to_lower(), "   ·   " + sim.shown_res(t) if sim.shown_res(t) else ""]
  if t.improvement: hint += "   ·   " + t.improvement
  var best = sim.Works.RES.get(sim.shown_res(t), ["", 0, 0, 0, 0, 0, ""])[6]
  var later = []
  for k in sim.RURAL:
   if not sim.has(sim.RURAL[k][0]): continue
   var why = "" if sim.Civics.adapts(sim, k, u.at) else sim.Works.improve_check(sim, u.at, k)
   if not why and t.owner != u.owner and not sim.Works.INFRA[k].get("link", false): why = "Outside your borders"
   var row = [ICONS.get(k, "Power" if "plant" in k or "farm" in k else "Mine"), k, app.improve.bind(k) if not why and u.mp else Callable(), 1 if k == best else 0, sim.RURAL[k][1] + ("\n" + why if why else "")]
   if why: later.append(row)
   elif k == best: actions.push_front(row)
   else: actions.append(row)
  # What suits this ground comes first. What nearly suits it follows, with the reason in its tip.
  for row in later:
   if actions.size() < 8: actions.append(row)
  actions = actions.slice(0, 12)
 else:
  hint = "%s · Power %d · Armor %d · Range %d · Rank %d · XP %d/%d · Morale %d" % [sim.Warfare.arm(u.kind), sim.power(u), sim.Warfare.armor(u), sim.UNITS[u.kind][3], u.rank, u.xp, sim.Warfare.next_level(u), u.get("morale", 70.0)]
  var fort = u.get("fortified", false)
  if sim.Warfare.ready(sim, u):
   for k in sim.Warfare.offers(u): actions.append(["Promote", k, app.promote.bind(k), 1, "Promotion   ·   " + sim.Warfare.TRAITS[k][1]])
  actions.append(["Fortify", "Fortified" if fort else "Fortify", app.fortify_unit if not fort and u.mp else Callable(), 3 if fort else 0, "+30% defense until movement"])
  if domain == "Air": actions.append(["Intercept", "Defend  ·  " + ("On" if u.defend else "Off"), func(): app.actor.defend = not app.actor.defend; app.rebuild(), 0, "Intercept aircraft"])
  elif sim.has("Mechanization"): actions.append(["Combine", "Combine  ·  " + str(u.force), app.combine, 0, "Join an adjacent force"])
 var c = sim.city_at(u.at)
 if c and c.owner == u.owner: actions.append(["Home", "Open " + c.name, app.focus_city.bind(c), 0, "Manage this settlement"])
 if not u.mp: hint = "Movement spent. End the turn to refresh."
 if u.get("travel_debt", 0) > 0: hint = "Difficult crossing    ·    %d movement still owed" % u.travel_debt
 if domain not in ["Air", "Space", "Missile"] and not sim.towns(u.owner).is_empty():
  var fare = "1 gold" if sim.has("Coinage") else "1 food"
  if u.supply != -1: actions.append(["Supply", "Cancel supply route", app.supply, 3, "Stops the route from %s and its upkeep of %s each turn." % [sim.label_city(u.supply), fare]])
  else: actions.append(["Supply", "Establish supply route", app.supply if not at_home else Callable(), 0, "Territory already supplies this unit." if at_home else "Runs from a settlement up to %d tiles away for %s each turn. Without it the unit loses HP outside your territory." % [sim.supply_range(sim.p), fare]])
 actions.append(["Skip", "Skip turn", app.skip_unit if u.mp > 0 and u.get("skip", -1) != sim.turn else Callable(), 0, "No orders for this unit this turn."])
 actions.append(["Delete", "Press again to disband" if app.confirming == u.uid else "Disband unit", app.delete_unit, 5, "Removes this unit for good. Nothing is refunded."])
 var d = ui.panel(app.hud, 289, 652, 862, 140, ui.INK, ui.LINE, 6)
 d.name = "UnitCommands"
 ui.block(d, 1, 1, 260, 138, Color("102938"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, "Hunter" if u.kind in sim.CIVIL else "Military", 15, 13, 31)
 if app.renaming == u.uid:
  var field = ui.put(d, LineEdit.new(), 52, 9, 200, 34, true)
  field.text = heading
  field.max_length = 20
  field.add_theme_font_override("font", ui.BODY)
  field.add_theme_font_size_override("font_size", 16)
  field.text_submitted.connect(app.name_unit.bind(u))
  (func():
   if is_instance_valid(field):
    field.grab_focus()
    field.select_all()).call_deferred()
 else:
  ui.txt(d, heading, 56, 8, 162, 36, 18 if heading.length() < 15 else 14, ui.PALE, true).tooltip_text = heading
  ui.glyph(d, "Rename", 222, 11, 32, 31, func(): app.renaming = u.uid; app.rebuild(), "Rename this unit", 2, 17)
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
 var info = ui.panel(app.hud, 289, 552, 330, 92, ui.INK, ui.GOLD, 4, false)
 info.visible = false
 var info_name = ui.txt(info, "", 14, 7, 302, 25, 17, ui.PALE, true)
 var info_text = ui.txt(info, "", 14, 33, 302, 54, 14, ui.TEXT, false, 0, true)
 info_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 var pitch = minf(74.0, 578.0 / actions.size())
 var side = pitch - 8.0
 for k in actions.size():
  var a = actions[k]
  var x = 276 + pitch * k
  var b = ui.glyph(d, a[0], x, 44 + (74.0 - side) * 0.5, side, side, a[2], "", a[3] if a[2].is_valid() or a[3] != 1 else 0, side * 0.52)
  if b.disabled: b.modulate.a = 0.48
  b.mouse_entered.connect(func():
   info_name.text = a[1]
   info_text.text = a[4]
   info.position.x = clampf(289 + x + side * 0.5 - 165.0, 289.0, 821.0)
   info.visible = true)
  b.mouse_exited.connect(func(): info.visible = false)
