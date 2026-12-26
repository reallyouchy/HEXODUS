extends RefCounted
## The command bar of the selected unit: status on the left, square icon actions on the right.


static func show(app):
 if app.actor.kind == "Merchant" and app.routing: route(app)
 var sim = app.sim
 var ui = app.ui
 var u = app.actor
 var t = sim.world.tiles[u.at]
 var actions = []
 var domain = sim.UNITS[u.kind][7]
 var heading = sim.unit_name(u)
 var hint = "Right-click a destination to move or attack."
 var at_home = t.owner == u.owner
 var civil = sim.self_fed(u.kind)
 var status = "Needs no supply" if civil else ("Supplied" if at_home else "Supply route") if sim.supplied(u) else ("Supply in %d turn%s" % [sim.supply_wait(u), "" if sim.supply_wait(u) == 1 else "s"] if sim.supply_wait(u) else "No supply  −%d HP" % sim.Life.loss(sim, u))
 if sim.world.waterway(u.at) and domain in ["Land", "Armor", "Siege"] and sim.sailing(sim.p) and not sim.city_at(u.at): status = "Embarked"
 if sim.in_deep(u): status = "Deep ocean  −%d HP" % (sim.DEEP_TOLL + (0 if sim.supplied(u) else sim.Life.loss(sim, u)))
 if u.kind == "Great person":
  var why = sim.person_ready(u)
  hint = sim.PEOPLE.get(u.person, ["", "", "", ""])[2] + "   ·   until then: " + sim.Patrons.passive(sim, u.person)
  actions.append(["Ability", "Use ability", app.person_act if not why else Callable(), 1, why if why else sim.PEOPLE[u.person][2]])
 elif u.kind == "Hunter-gatherer":
  var pool = sim.forage_pool(t)
  var ready = u.mp > 0
  var hale = u.hp >= 100
  hint = "Hunt and gather to recover. The band carries home what it finds."
  if at_home: hint = "On home ground everything goes straight into the nearest settlement" + (", and food feeds its growth." if hale else ".")
  if ready and pool.is_empty(): hint = "Nothing to find here. Look for a marked resource, a forest or hills."
  var odds = sim.forage_odds(t)
  actions.append(["Gather", "Hunt and gather", app.harvest if ready and pool else Callable(), 3 if pool else 0, "Finds %s. Restores %d HP." % [", ".join(pool.map(func(k): return "%s %d%%" % [k.to_lower(), roundi(100 * odds[k])])), sim.forage_heal(t)] if pool else "Nothing to find on this tile."])
  var herd = sim.Wildlife.tame_target(sim, u)
  if herd and sim.has("Domestication"): actions.append(["Food", "Tame " + herd.kind.to_lower(), app.tame if u.mp else Callable(), 1, "Turn this herd into a lasting %s resource" % sim.Wildlife.KINDS[herd.kind][9].to_lower()])
  if sim.has("Fire"): actions.append(["Camp", "Found camp", app.found if u.mp else Callable(), 1, "The band settles and becomes the camp's first residents. The camp lasts %d turns, then the band walks on." % sim.camp_life(sim.p)])
  if sim.has("Domestication") and not sim.has("Agriculture"):
   var crop = sim.crop_state(t)
   var caption = {"fertile": "Sow seeds", "growing": "Growing", "ripe": "Harvest plot", "no": "Sow seeds"}[crop]
   actions.append(["Sow", caption, app.sow_plot if crop in ["fertile", "ripe"] and u.mp else Callable(), 0, "Needs fertile soil, a river or a wild crop." if crop == "no" else "Harvest after the season changes."])
 elif u.kind == "Merchant":
  if u.has("trade"):
   var tr = u.trade
   status = "Outbound" if tr.out else "Returning"
   var load = ", ".join(tr.cargo.keys().map(func(k): return "%d %s" % [tr.cargo[k], k.to_lower()]))
   hint = "%s  →  %s   ·   %s%s%s" % [tr.a, tr.b, "road barred" if tr.held else "%d tiles to go" % (tr.leg.size() - 1 - tr.step), "   ·   carries " + load if load else "", "   ·   %d gold aboard" % tr.purse if tr.purse else ""]
   actions.append(["Close", "Cancel trade route", app.stop_route, 5, "The merchant stops here. Its cargo goes home."])
  else:
   hint = "Click a marked settlement." if app.routing else "Routes in use   %d of %d   ·   range %d tiles%s" % [sim.Trade.running(sim, sim.p).size(), sim.Trade.capacity(sim, sim.p), sim.Trade.reach(sim, sim.p), ", %d by sea" % (sim.Trade.reach(sim, sim.p) * 2) if sim.has("Sailing") else ""]
   actions.append(["Economy", "Establish trade route", app.choose_route, 3 if app.routing else 1, "Then choose a destination. The merchant trades there and pays when it returns."])
 elif u.kind in sim.Treasures.DIGGERS:
  var no = sim.Treasures.dig_check(sim, u)
  var old = u.kind == "Archeologist"
  var under = sim.Strata.top(sim, sim.players[u.owner], u.at) if old and not no else null
  hint = no if no else ("Under this ground: %s, %s.%s" % [sim.Strata.the(under.what), under.how, "   ·   %d more below" % (sim.Strata.deep(sim, u.at) - 1) if sim.Strata.deep(sim, u.at) > 1 else ""] if old else "Any ground may hold bones. It takes luck. Hills, deserts and plains worn bare are the best bet.")
  actions.append(["Pin", "Excavate" if old else "Search for fossils", app.excavate if not no and u.mp else Callable(), 1, no if no else ("Open the top layer. What is found goes to your museums. %d dig%s left." % [3 - u.get("finds", 0), "" if u.get("finds", 0) == 2 else "s"] if old else "Search this tile once. Most hold nothing.")])
 elif u.kind == "Settler":
  actions.append(["Camp", "Found village", app.found if u.mp else Callable(), 1, "Leave two empty tiles between settlements"])
 elif u.kind in sim.Faiths.PREACHERS:
  if sim.Faiths.UNITS.has(u.kind): hint = sim.Faiths.UNITS[u.kind][0]
 else:
  hint = "%s · Power %d · Armor %d · Range %d · Rank %d · XP %d/%d · Morale %d" % [sim.Warfare.arm(u.kind), sim.power(u), sim.Warfare.armor(u), sim.UNITS[u.kind][3], u.rank, u.xp, sim.Warfare.next_level(u), u.get("morale", 70.0)]
  var fort = u.get("fortified", false)
  if sim.Warfare.ready(sim, u):
   for k in sim.Warfare.offers(sim, u): actions.append(["Promote", k, app.promote.bind(k), 1, "Promotion   ·   " + sim.Gifts.say(sim.Gifts.Data.PROMOTIONS[k][1])])
  var flies = domain in ["Air", "Missile"]
  if flies:
   var pad = sim.Strike.platform(sim, u)
   var nuke = u.kind in sim.Strike.NUKES
   status = "Aboard submarine" if u.get("aboard", -1) >= 0 else ("Defending" if u.defend else ("On patrol" if u.get("patrol", -1) >= 0 else "Based here"))
   hint = pad.why if pad.has("why") else ("%s, range %d tiles%s" % ["Choose an action" if domain == "Air" else "One use", pad.range, "   ·   launched by " + pad.by if pad.by else ""])
   if app.aiming: hint = {"strike": "Move over the map to see the flight. Click a tile to strike it.", "patrol": "Click the tile to patrol.", "rebase": "Click a friendly city to fly there."}[app.aiming]
   actions.append(["Bomb", "Launch" if domain == "Missile" else "Attack a tile", app.aim_for.bind("strike") if not pad.has("why") else Callable(), 5 if app.aiming == "strike" else 1, pad.why if pad.has("why") else ("Destroys everyone on the tile and burns the land around it." if nuke else "Strike units, a city or enemy infrastructure" + (", then fly home." if domain == "Air" else ". The missile is used up."))])
   if domain == "Air":
    actions.append(["Intercept", "Stop defending" if u.defend else "Defend city", app.guard_air, 3 if u.defend else 0, "Meets enemy aircraft and cruise missiles within %d tiles of this city, once a turn." % sim.Strike.GUARD])
    actions.append(["Patrol", "Patrol a tile", app.aim_for.bind("patrol") if u.mp else Callable(), 3 if app.aiming == "patrol" or u.get("patrol", -1) >= 0 else 0, "Watches a tile in range and meets enemy aircraft within %d tiles of it. The aircraft stays based here." % sim.Strike.PATROL])
   if sim.Strike.berth(sim, u): actions.append(["Supply", "Load aboard submarine", app.load_missile, 1, "The missile sails with the submarine and launches from it, up to %d tiles." % sim.Strike.SUB_RANGE])
   actions.append(["Next", "Move to another city", app.aim_for.bind("rebase") if sim.bases(u) else Callable(), 3 if app.aiming == "rebase" else 0, "Fly to a friendly city within %d tiles." % (maxi(8, sim.UNITS[u.kind][3]) * 2)])
  if not flies: actions.append(["Fortify", "Fortified" if fort and not u.get("guard", false) else "Fortify", app.fortify_unit if (not fort or u.get("guard", false)) and u.mp else Callable(), 3 if fort and not u.get("guard", false) else 0, "+30% defense until movement"])
  if not flies: actions.append(["Guard", "On guard" if fort and u.get("guard", false) else "Guard", app.guard_unit if (u.mp or fort) and not (fort and u.get("guard", false)) else Callable(), 3 if fort and u.get("guard", false) else 0, "+30% defense until movement. Wakes when an enemy comes into sight."])
  if (sim.p.war or sim.Intrigue.hired(u) and sim.pillage_check(u) == "") and domain not in ["Air", "Missile", "Space"]:
   var no = sim.pillage_check(u)
   actions.append(["Pillage", "Pillage", app.pillage if not no else Callable(), 5 if not no else 0, no if no else "Destroy what stands here for materials, gold and 15 HP."])
  if sim.Intrigue.fighter(sim, u):
   var I = sim.Intrigue
   var peace = "" if sim.p.war else " It angers them, less so after sanctions, and may start a war."
   if u.has("blockade"): actions.append(["Patrol", "Lift blockade", app.blockade, 3, "Closing the trade of %s" % sim.label(u.blockade)])
   elif I.lanes_at(sim, u): actions.append(["Patrol", "Blockade route", app.blockade if u.mp else Callable(), 0, "No merchant of %s passes while this unit stays.%s" % [sim.label(I.lanes_at(sim, u)[0].who), peace]])
   if I.caravans(sim, u): actions.append(["Pillage", "Rob merchant", app.rob if u.mp else Callable(), 5, "Take the cargo and purse of a merchant of %s.%s" % [sim.label(I.caravans(sim, u)[0].owner), peace]])
  if sim.obsolete(u.kind) and sim.successor(u.kind)[1]:
   var why = sim.upgrade_check(u)
   actions.append(["Promote", "Retrain as " + sim.successor(u.kind)[1].to_lower(), app.retrain if not why else Callable(), 1, why if why else "Costs %d gold" % sim.upgrade_price(u)])
  if not flies and sim.has("Mechanization"): actions.append(["Combine", "Combine  ·  " + str(u.force), app.combine, 0, "Join an adjacent force"])
 var pal = sim.Siege.partner(sim, u)
 if pal or sim.Siege.companion(sim, u):
  var other = pal if pal else sim.Siege.companion(sim, u)
  actions.append(["Combine", "Unlink" if pal else "Link units", app.link_unit, 3 if pal else 1, ("Travelling with " if pal else "Travel together with ") + sim.unit_name(other)])
 # Every servant of the faith can spread it, until its work is done.
 if sim.Faiths.preacher(sim, u) and sim.p.faith and (not u.has("person") or sim.Faiths.complete(sim.p)):
  var town = sim.preach_target(u)
  var n = sim.Faiths.charges(sim, u)
  if u.has("person"): actions = actions.filter(func(e): return e[0] != "Ability")
  actions.push_front(["Religion", "Spread %s" % sim.p.faith, app.preach if u.mp and town else Callable(), 1, "%s   ·   %d use%s left, then the unit is spent" % ["Converts %d residents of %s" % [sim.Faiths.strength(sim, u, sim.p), town.name] if town else "Stand on or beside a settlement", n, "" if n == 1 else "s"]])
 if sim.Projects.spacefaring(sim.p):
  var no = sim.Realms.orbit_check(sim, sim.p, u)
  actions.append(["Space", "Send to orbit", app.orbit_unit if not no else Callable(), 1 if not no else 0, no if no else "Leaves the planet and circles it in the solar system view. From there it can travel to other worlds."])
 var c = sim.city_at(u.at)
 if c and c.owner == u.owner: actions.append(["Home", "Open " + c.name, app.focus_city.bind(c), 0, "Manage this settlement"])
 if not u.mp and not u.has("trade") and not app.aiming: hint = "Movement spent. End the turn to refresh."
 if u.get("travel_debt", 0) > 0: hint = "Difficult crossing    ·    %d movement still owed" % u.travel_debt
 if not civil and not u.has("trade") and domain not in ["Air", "Space", "Missile"] and not sim.towns(u.owner).is_empty():
  var fare = "1 gold" if sim.has("Currency") else "1 wood"
  if u.supply != -1: actions.append(["Supply", "Cancel supply route", app.supply, 3, "Stops the route from %s and its upkeep of %s each turn." % [sim.label_city(u.supply), fare]])
  else: actions.append(["Supply", "Establish supply route", app.supply if not at_home else Callable(), 0, "Territory already supplies this unit." if at_home else "Runs from a settlement up to %d tiles away for %s each turn. Takes one turn to open for each movement the way costs, then stays until out of range. Without it the unit loses HP outside your territory." % [sim.supply_range(sim.p), fare]])
 actions.append(["Skip", "Skip turn", app.skip_unit if u.mp > 0 and u.get("skip", -1) != sim.turn else Callable(), 0, "No orders for this unit this turn."])
 actions.append(["Delete", "Press again to disband" if app.confirming == u.uid else "Disband unit", app.delete_unit, 5, "Removes this unit for good. Nothing is refunded."])
 if domain not in ["Air", "Missile"] and not u.has("trade"):
  actions.push_front(["Move", "Choose where to go" if app.aiming == "move" else "Move", app.aim_for.bind("move") if u.mp > 0 else Callable(), 3 if app.aiming == "move" else 1, "Press, then click a tile. A far tile takes several turns. A right click moves at once."])
  if app.aiming == "move": hint = "Click the tile to go to."
 if u.kind == "Hunter-gatherer": preload("res://src/ui/band.gd").show(app, u)
 var d = ui.panel(app.hud, 289, 652, 862, 140, ui.INK, ui.LINE, 6)
 d.name = "UnitCommands"
 ui.block(d, 1, 1, 260, 138, Color("2f9a955c"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, sim.Emblems.of(sim.title(u.kind)), 15, 13, 31)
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

## Where a route starts, where it ends and what it should bring, before it is sworn.
static func route(app):
 var sim = app.sim
 var ui = app.ui
 var u = app.actor
 var from = sim.Trade.home_of(sim, u)
 if from == null: return
 var all = sim.Trade.targets(sim, u)
 var picked = all.filter(func(e): return e.at == app.route_pick)
 var d = ui.panel(app.hud, 18, 116, 370, 404, ui.INK, ui.LINE, 6)
 d.name = "RoutePreview"
 ui.block(d, 1, 1, 368, 3, ui.GOLD)
 ui.txt(d, "TRADE ROUTE", 16, 10, 240, 26, 15, ui.GOLD, true)
 var homes = sim.towns(u.owner)
 ui.txt(d, "From", 16, 44, 50, 28, 14, ui.MUTED)
 ui.choose(d, 70, 42, 284, 32, homes.map(func(c): return c.name), homes.find(from), func(i): app.base_route(homes[i].at), "The city that sends the merchant and is paid")
 ui.txt(d, "To", 16, 82, 50, 28, 14, ui.MUTED)
 var names = ["Choose a destination"] + all.map(func(e): return "%s   ·   %s" % [e.name, "%d gold" % e.value if sim.has("Currency") else "barter"])
 ui.choose(d, 70, 80, 284, 32, names, 1 + all.find(picked[0]) if picked else 0, func(i): app.weigh_route(all[i - 1].at if i else -1), "Every settlement in reach, the best paying first")
 ui.rule(d, 16, 124, 338)
 if not picked:
  ui.txt(d, "Click a marked settlement on the map or pick one above to see what the route should bring.", 16, 138, 338, 70, 15, ui.TEXT, false, 0, true)
 else:
  var e = sim.Trade.preview(sim, u, picked[0])
  var bag = func(g): return ", ".join(g.keys().map(func(k): return "%d %s" % [g[k], k.to_lower()])) if g else "nothing to spare"
  var rows = [["Round trip", "%d turns   ·   %d tiles each way" % [e.turns, e.tiles]]]
  if e.gold: rows.append(["Profit", "+%d gold a trip   ·   about %.1f a turn" % [e.gold, e.gold / float(e.turns)]])
  rows.append(["Carries out", bag.call(e.send)])
  rows.append(["Brings back", bag.call(e.fetch)])
  if e.ideas: rows.append(["Ideas", "Word of " + e.ideas])
  if e.theirs: rows.append(["They earn", "%d gold a trip" % e.theirs])
  var y = 134
  for r in rows:
   ui.txt(d, r[0], 16, y, 96, 24, 13, ui.MUTED)
   ui.fit(ui.txt(d, r[1], 112, y, 242, 24, 14, ui.GOLD if r[0] == "Profit" else ui.PALE), 240)
   y += 26
  for n in e.notes:
   ui.fit(ui.txt(d, n, 16, y, 338, 22, 12, ui.SEA), 336)
   y += 21
 ui.btn(d, "Send the merchant", 16, 354, 206, 38, app.start_route.bind(app.route_pick) if picked else Callable(), 1, "" if picked else "Choose a destination first", 16)
 ui.btn(d, "Cancel", 230, 354, 124, 38, app.choose_route, 0, "", 15)
