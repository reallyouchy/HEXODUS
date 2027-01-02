extends RefCounted
## The command bar of the selected unit: status on the left, square icon actions on the right.


static func show(app):
 var sim = app.sim
 var ui = app.ui
 var u = app.actor
 var t = sim.world.tiles[u.at]
 var actions = []
 var domain = sim.UNITS[u.kind][7]
 var heading = sim.unit_name(u)
 var hint = app.Controls.word() + " a destination to move or attack."
 var at_home = t.owner == u.owner
 var civil = sim.self_fed(u.kind)
 var status = "Needs no supply" if civil else ("Supplied" if at_home else "Supply route") if sim.supplied(u) else ("Stores for %d turn%s" % [sim.larder(u), "" if sim.larder(u) == 1 else "s"] if sim.larder(u) else ("Supply in %d turn%s" % [sim.supply_wait(u), "" if sim.supply_wait(u) == 1 else "s"] if sim.supply_wait(u) else "Out of supply  −%d%%" % roundi(100 - 100 * sim.UNSUPPLIED)))
 if sim.world.waterway(u.at) and domain in ["Land", "Armor", "Siege"] and sim.sailing(sim.p) and not sim.city_at(u.at): status = "Embarked"
 if sim.in_deep(u): status = "Deep ocean  −%d HP" % sim.DEEP_TOLL
 if u.kind == "Great person":
  var why = sim.person_ready(u)
  hint = str(sim.PEOPLE.get(u.person, ["", "", 0])[1]) + "   ·   until then: " + sim.Patrons.passive(sim, u.person)
  actions.append(["Ability", ("Found a religion" if not sim.p.faith else "Add a belief") if sim.Faiths.prophetic(sim, u) and not sim.Faiths.closed(sim, sim.p) else "Use ability", app.person_act if not why else Callable(), 1, why if why else sim.Greats.gives(sim, u.person)])
 elif u.kind == "Hunter-gatherer":
  var day = sim.Bands.plan(sim, u)
  hint = day[0] if sim.gathered(u.at) else "Hunt and gather heals the band by the food of its tile." if u.hp < app.sim.full_hp(u) else app.Controls.word() + " a destination to move or hunt."
  actions.append(["Gather", day[0], app.harvest if u.mp > 0 and day[1] else Callable(), 3 if day[1] else 0, day[2]])
  var herd = sim.Wildlife.tame_target(sim, u)
  if herd and sim.has("Domestication"): actions.append(["Food", "Tame " + herd.kind.to_lower(), app.tame if u.mp else Callable(), 1, "Turn this herd into a lasting %s resource" % sim.Wildlife.KINDS[herd.kind][9].to_lower()])
  if sim.has("Fire"): actions.append(["Camp", "Found camp", app.found if u.mp else Callable(), 1, "The band settles and becomes the camp's first residents. The camp lasts %d turns, unless it has its own farm or a trade route to a village by then: either makes it a village for good. When it breaks up a band of hunter-gatherers sets out from it." % sim.camp_life(sim.p)])
 elif u.kind == "Merchant":
  if u.has("trade"):
   var tr = u.trade
   status = "Outbound" if tr.out else "Returning"
   var load = ", ".join(tr.cargo.keys().map(func(k): return "%d %s" % [tr.cargo[k], k.to_lower()]))
   hint = "%s  →  %s   ·   %s%s%s" % [tr.a, tr.b, "road barred" if tr.held else "%d tiles to go" % (tr.leg.size() - 1 - tr.step), "   ·   carries " + load if load else "", "   ·   %d gold aboard" % tr.purse if tr.purse else ""]
   actions.append(["Close", "Cancel trade route", app.stop_route, 5, "The merchant stops here. Its cargo goes home."])
  else:
   var full = sim.Trade.running(sim, sim.p).size() >= sim.Trade.capacity(sim, sim.p)
   var use = "%d of %d routes in use" % [sim.Trade.running(sim, sim.p).size(), sim.Trade.capacity(sim, sim.p)]
   if full: hint = "Every route is taken   ·   %s. More cities, banks and roads allow more." % use
   elif sim.Trade.home_of(sim, u) == null: hint = "Bring it into one of your settlements to start a trade route   ·   %s" % use
   elif app.atlas.route_marks.is_empty(): hint = "No settlement you know lies within %d tiles by road%s." % [sim.Trade.reach(sim, sim.p), " or %d by sea" % (sim.Trade.reach(sim, sim.p) * 2) if sim.has("Sailing") else ""]
   else: hint = "Point at a marked city to see the trade, and click it to start   ·   %s" % use
 elif u.kind in sim.Treasures.DIGGERS:
  var no = sim.Treasures.dig_check(sim, u)
  var old = u.kind == "Archeologist"
  var under = sim.Strata.top(sim, u.at) if old and not no else null
  hint = no if no else ("Under this ground: %s, %s.%s" % [sim.Strata.the(under.what), under.how, "   ·   %d%% chance of a great piece" % roundi(100.0 * maxf(sim.Strata.ODDS[under.size], sim.Strata.chance(sim, sim.world.tiles[u.at].get("strata", []))))] if old else "Any ground may hold bones. It takes luck. Hills, deserts and plains worn bare are the best bet.")
  actions.append(["Pin", "Excavate" if old else "Search for fossils", app.excavate if not no and u.mp else Callable(), 1, no if no else ("Open the top layer. What is found goes to your museums. %d dig%s left." % [3 - u.get("finds", 0), "" if u.get("finds", 0) == 2 else "s"] if old else "Search this tile once. Most hold nothing.")])
 elif u.kind == "Colonist":
  var no = sim.site_why(u.at, "Colonist")
  hint = no if no else "Good for a colony. Distance costs it only a quarter of the usual loyalty. It has %d turns to open a trade route home and reach %d loyalty." % [sim.Colonies.LIFE, sim.Colonies.TRUST]
  actions.append(["Camp", "Found colony", app.found if u.mp and not no else Callable(), 1, no if no else "A colony that is no town after %d turns is abandoned" % sim.Colonies.LIFE])
 elif u.kind == "Settler":
  if sim.Colonies.beyond(sim, sim.p, u.at) > 0.0: hint = "Too far from the capital. A village here would not be loyal%s." % (" and may break away. Colonists can hold such ground" if sim.has("Compass") else " and may break away")
  actions.append(["Camp", "Found village", app.found if u.mp else Callable(), 1, "A village stays for good. Leave two empty tiles between settlements"])
 elif u.kind in sim.Faiths.PREACHERS:
  if sim.Faiths.UNITS.has(u.kind): hint = sim.Faiths.UNITS[u.kind][0]
 else:
  hint = "%s · Power %d · Armor %d · Range %d · Rank %d · XP %d/%d" % [sim.Warfare.arm(u.kind), sim.power(u), sim.Warfare.armor(u), sim.UNITS[u.kind][3], u.rank, u.xp, sim.Warfare.next_level(u)]
  var fort = u.get("fortified", false)
  if sim.Warfare.ready(sim, u):
   for k in sim.Warfare.offers(sim, u): actions.append(["Promote", k, app.promote.bind(k) if u.mp else Callable(), 1, sim.Gifts.say(sim.Gifts.Data.PROMOTIONS[k][1])])
  var flies = domain in ["Air", "Missile"]
  if flies:
   var pad = sim.Strike.platform(sim, u)
   var nuke = u.kind in sim.Strike.NUKES
   status = ("Aboard " + sim.Strike.vessel(sim, u).kind.to_lower() if sim.Strike.vessel(sim, u) else "Aboard") if u.get("aboard", -1) >= 0 else ("Defending" if u.defend else ("On patrol" if u.get("patrol", -1) >= 0 else "Based here"))
   hint = pad.why if pad.has("why") else ("%s, range %d tiles%s" % ["Choose an action" if domain == "Air" else "One use", pad.range, "   ·   launched by " + pad.by if pad.by else ""])
   if app.aiming: hint = {"strike": "Move over the map to see the flight. Click a tile to strike it.", "patrol": "Click the tile to patrol.", "rebase": "Click a friendly city or a carrier with room to fly there."}[app.aiming]
   actions.append(["Bomb", "Launch" if domain == "Missile" else "Attack a tile", app.aim_for.bind("strike") if not pad.has("why") else Callable(), 5 if app.aiming == "strike" else 1, pad.why if pad.has("why") else ("Destroys everyone on the tile and burns the land around it." if nuke else "Strike units, a city or enemy infrastructure" + (", then fly home." if domain == "Air" else ". The missile is used up."))])
   if domain == "Air":
    actions.append(["Intercept", "Stop defending" if u.defend else "Defend city", app.guard_air, 3 if u.defend else 0, "Meets enemy aircraft and cruise missiles within %d tiles of this city, once a turn." % sim.Strike.GUARD])
    actions.append(["Patrol", "Patrol a tile", app.aim_for.bind("patrol") if u.mp else Callable(), 3 if app.aiming == "patrol" or u.get("patrol", -1) >= 0 else 0, "Watches a tile in range and meets enemy aircraft within %d tiles of it. The aircraft stays based here." % sim.Strike.PATROL])
   if sim.Strike.berth(sim, u): actions.append(["Supply", "Load aboard submarine", app.load_missile, 1, "The missile sails with the submarine and launches from it, up to %d tiles." % sim.Strike.SUB_RANGE])
   actions.append(["Next", "Move to another base", app.aim_for.bind("rebase") if sim.bases(u) else Callable(), 3 if app.aiming == "rebase" else 0, "Fly to a friendly city, or to a carrier with room on its deck, within %d tiles." % (maxi(8, sim.UNITS[u.kind][3]) * 2)])
  for a in sim.Strike.cargo(sim, u): actions.append(["Bomb" if sim.UNITS[a.kind][7] == "Missile" else "Intercept", a.kind, app.focus_unit.bind(a), 0 if a.mp else 3, "Gives orders to the %s aboard.%s" % [a.kind.to_lower(), "" if a.mp else " It rests until next turn."]])
  if sim.Strike.deck(sim, u.kind): hint += "   ·   %d of %d aircraft aboard" % [sim.Strike.cargo(sim, u).size(), sim.Strike.deck(sim, u.kind)]
  if sim.Warfare.mends(u.kind): hint = "Mends %d HP a turn for every land unit beside it, and lends each 10%% strength. Never attacks   ·   Power %d · Range 1" % [sim.Warfare.care(u.kind), sim.power(u)]
  elif sim.Warfare.arm(u.kind) == "Submarine" and not flies: hint += "   ·   " + ("Seen: it has just struck" if sim.turn - u.get("struck_at", -9) <= 1 else "Unseen until an enemy is beside it")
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
  if sim.heir(u.kind):
   var why = sim.upgrade_check(u)
   actions.append(["Promote", "Retrain as " + sim.heir(u.kind).to_lower(), app.retrain if not why else Callable(), 1, why if why else "Costs %d gold" % sim.upgrade_price(u)])
  var twin = sim.Siege.twin(sim, u)
  if twin: actions.append(["Combine", "Combine into " + sim.Siege.grown(u), app.combine, 1, "Joins the %s beside it. Moving one onto the other does the same. Strength %d%% of one unit" % [sim.unit_name(twin).to_lower(), roundi(sim.Siege.WEIGHT[int(u.force)] * 100)]])
 var pal = sim.Siege.partner(sim, u)
 if pal or sim.Siege.companion(sim, u):
  var other = pal if pal else sim.Siege.companion(sim, u)
  actions.append(["Combine", "Unlink" if pal else "Link units", app.link_unit, 3 if pal else 1, ("Travelling with " if pal else "Travel together with ") + sim.unit_name(other)])
 var ward = sim.Trade.ward(sim, u)
 if ward or sim.Trade.unguarded(sim, u):
  var cart = ward if ward else sim.Trade.unguarded(sim, u)
  actions.append(["Guard", "End escort" if ward else "Escort merchant", app.escort_unit, 3 if ward else 1, ("Guarding the merchant from %s to %s" if ward else "Travels with the merchant from %s to %s and fights off whoever attacks it. It waits at foreign borders and joins it on the way back") % [cart.trade.a, cart.trade.b]])
 # Every servant of the faith can spread it, until its work is done.
 if sim.Faiths.preacher(sim, u) and sim.p.faith and (not u.has("person") or sim.Faiths.closed(sim, sim.p)):
  var town = sim.preach_target(u)
  var n = sim.Faiths.charges(sim, u)
  if u.has("person"): actions = actions.filter(func(e): return e[0] != "Ability")
  actions.push_front(["Religion", "Spread %s" % sim.p.faith, app.preach if u.mp and town else Callable(), 1, "%s   ·   %d use%s left, then the unit is spent" % ["Converts %d residents of %s" % [sim.Faiths.strength(sim, u, sim.p), town.name] if town else "Stand on or beside a settlement", n, "" if n == 1 else "s"]])
 if sim.Projects.spacefaring(sim.p):
  var no = sim.Realms.orbit_check(sim, sim.p, u)
  actions.append(["Space", "Send to orbit", app.orbit_unit if not no else Callable(), 1 if not no else 0, no if no else (sim.Descent.warning(sim, sim.p, u, u.at) + ". " if sim.Descent.warning(sim, sim.p, u, u.at) else "") + "Leaves the planet and circles it in the solar system view. From there it can travel to other worlds."])
 var c = sim.city_at(u.at)
 if c and c.owner == u.owner: actions.append(["Home", "Open " + c.name, app.focus_city.bind(c), 0, "Manage this settlement"])
 if not u.mp and not u.has("trade") and not app.aiming and not app.can_route(): hint = "Movement spent. End the turn to refresh."
 if not civil and not u.has("trade") and domain not in ["Air", "Space", "Missile"] and not sim.towns(u.owner).is_empty():
  var fare = "1 gold" if sim.has("Currency") else "1 wood"
  if u.supply != -1: actions.append(["Supply", "Cancel supply route", app.supply, 3, "Stops the route from %s and its upkeep of %s each turn." % [sim.label_city(u.supply), fare]])
  else: actions.append(["Supply", "Establish supply route", app.supply if not at_home else Callable(), 0, "Territory already supplies this unit." if at_home else "Runs from a settlement up to %d tiles away for %s each turn. Takes one turn to open for each movement the way costs, then stays until out of range. Without it the unit lives on its stores outside your territory, and loses HP once they are gone." % [sim.supply_range(sim.p), fare]])
 var S = sim.Stewards
 if S.serves(u) and sim.city_at(u.steward):
  status = "Serves " + sim.city_at(u.steward).name
  hint = "%s leads this unit. Any order you give takes it back." % S.title(sim, sim.city_at(u.steward))
  actions.append(["Government", "Take command", func(): S.touch(u); app.rebuild(), 1, "You lead this unit yourself again."])
 elif S.can_enlist(sim, u):
  var lord = S.lord(sim, u)
  actions.append(["Government", "Leave to " + (S.title(sim, lord) if S.run(lord) != "Colony" else lord.name), func(): S.enlist(sim, u, lord); app.rebuild(), 0, "Guards and patrols %s without asking you. It stays yours." % lord.name])
 if u.has("beat"):
  status = "On patrol"
  hint = "Roams this land and fights whoever enters it. Any order you give ends the patrol."
  actions.append(["Patrol", "End patrol", app.on_duty.bind(""), 3, "The unit waits for your orders again."])
 elif S.can_patrol(sim, u): actions.append(["Patrol", "Patrol", app.on_duty.bind("beat"), 0, "Roams the land you hold here, without a break, and fights intruders on its own until you give it another order."])
 if u.has("roam"):
  status = "Exploring"
  hint = "Finds its own way through the unknown. Any order you give calls it back."
  actions.append(["Atlas", "Stop exploring", app.on_duty.bind(""), 3, "The unit waits for your orders again."])
 elif S.scout(sim, u): actions.append(["Atlas", "Explore", app.on_duty.bind("roam"), 0, "Explores the world on its own, turn after turn, until nothing it can reach is unknown."])
 actions.append(["Skip", "Skip turn", app.skip_unit if u.mp > 0 and u.get("skip", -1) != sim.turn else Callable(), 0, "No orders for this unit this turn."])
 actions.append(["Delete", "Press again to disband" if app.confirming == u.uid else "Disband unit", app.delete_unit, 5, "Removes this unit for good. Nothing is refunded."])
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
 if u.kind == "Archeologist": layers(app, sim.Strata.pile(sim, u.at))
 ui.txt(d, "HP  %d" % u.hp, 16, 48, 85, 23, 15, ui.TEXT)
 var supply_label = ui.txt(d, status, 85, 48, 157, 23, 14, ui.SEA if sim.supplied(u) else Color("ecac78"), false, 2)
 supply_label.mouse_filter = Control.MOUSE_FILTER_STOP
 supply_label.tooltip_text = ("" if civil else "Away from supply it lives on its stores, %d turn%s when full. Knowing Pottery, the Wheel, Steam Engine and Automation adds one each. After that it is out of supply: it fights %d%% weaker, every blow hurts it %d%% more and it does not heal.\n" % [sim.larder_room(u), "" if sim.larder_room(u) == 1 else "s", roundi(100 - 100 * sim.UNSUPPLIED), roundi(100 * sim.EXPOSED - 100)]) + "War weariness %.0f%%" % sim.p.get("weariness", 0.0)
 ui.meter(d, 16, 76, 226, float(u.hp) / app.sim.full_hp(u), Color("93c487"))
 ui.txt(d, "Moves  %d / %d" % [u.mp, sim.pace(u)], 16, 88, 136, 25, 15)
 ui.txt(d, "Sight  %d" % sim.sight(u), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 ui.meter(d, 16, 120, 226, float(u.mp) / sim.pace(u), ui.GOLD)
 ui.glyph(d, "Close", 821, 7, 33, 31, app.select.bind(-1), "Deselect", 2, 16)
 ui.fit(ui.txt(d, hint, 276, 7, 544, 30, 14, ui.MUTED), 540)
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

## All that lies under an archeologist, the newest on top. What is too fresh to dig is pale.
static func layers(app, pile):
 if pile.is_empty(): return
 var ui = app.ui
 var tall = minf(300.0, 38.0 + pile.size() * 40.0)
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 d.name = "Layers"
 # They stand where the research box does.
 var study = app.hud.get_node_or_null("Research")
 if study: study.hide()
 ui.txt(d, "%d LAYER%s UNDER THIS GROUND" % [pile.size(), "" if pile.size() == 1 else "S"], 12, 7, 310, 24, 13, ui.GOLD)
 var a = ui.scroll(d, 4, 34, 332, tall - 38, pile.size() * 40)
 for j in pile.size():
  ui.block(a, 6, j * 40 + 2, 5, 36, Color("d8b080").darkened(minf(0.7, j * 0.12)))
  ui.fit(ui.txt(a, pile[j][0], 20, j * 40, 290, 21, 15, ui.PALE if pile[j][2] else ui.MUTED), 290)
  ui.fit(ui.txt(a, pile[j][1], 20, j * 40 + 19, 290, 18, 12, ui.TEXT if pile[j][2] else ui.MUTED), 290)
