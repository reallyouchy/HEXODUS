extends Control
## Whose turn it is while the others move: a row of squares at the top of the middle, one for each people, one for the
## barbarians and one for the city states. It also shows what each of them does in sight of the player, their marches and
## their attacks, unless turns are quick. A click goes on to the next thing, Escape, Space or Enter passes over the rest.
const MOST = 11
const SIDE = 42.0
var app
var viewer
var sides = []
var now = null
var hurry = false
## Where everyone of the side on the move stood before it moved, by uid.
var stood = {}
var since = 0
var dwell = 0
## Where the camera was before it went to look at a fight.
var far = -1.0
var bar

static func start(app_):
 var me = new()
 me.app = app_
 me.viewer = app_.sim.p
 me.size = Vector2(1440, 810)
 me.mouse_filter = Control.MOUSE_FILTER_STOP
 me.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: app_.raid_go = true)
 var sim = app_.sim
 # In the order in which they move: the peoples after this one, then the barbarians, then the city states.
 me.sides = [me.viewer.id]
 for f in sim.players: if f.id >= maxi(1, sim.humans) and not f.has("dormant") and (sim.towns(f.id) or sim.troops(f.id)): me.sides.append(f.id)
 me.sides.append("hordes")
 if sim.posts.any(func(q): return q.type == "Envoy" and not q.get("fallen", false)): me.sides.append("states")
 # Long enough to be read, and no longer when many peoples share the world.
 me.dwell = mini(140, int(1400.0 / me.sides.size()))
 app_.raid_skip = false
 app_.raid_go = false
 app_.layer.add_child(me)
 app_.get_viewport().gui_release_focus()
 if is_instance_valid(app_.notice): app_.notice.queue_free()
 sim.turn_watch = me.turn_to
 return me

func fast(): return hurry or app.quick_turns

func skip():
 hurry = true
 app.skip_raids()

## Called by the game before each side moves. The player's own eyes are lent back for as long as anything is drawn.
func turn_to(who): await through_own_eyes(hand_on.bind(who))

func hand_on(who):
 await act()
 paint(who)
 # Quick turns draw only now and then, so that the row costs next to nothing.
 if not fast() or Time.get_ticks_msec() - since > 90:
  await get_tree().process_frame
  since = Time.get_ticks_msec()
 stood = {}
 if who is int: for u in app.sim.troops(who): stood[u.uid] = u.at

func finish():
 await through_own_eyes(act)
 app.sim.turn_watch = Callable()
 if fast():
  app.sim.clashes.clear()
  app.g.quick = true
  app.g.scape.stock()
 if far > 0.0:
  app.g.distance = far
  if app.chosen >= 0: app.g.focus(app.chosen)
 app.raid_skip = false
 queue_free()

func through_own_eyes(run):
 var sim = app.sim
 var keep = [sim.p, sim.active, sim.brisk]
 sim.brisk = false
 sim.shifts.clear()
 sim.p = viewer
 sim.active = viewer.id
 await run.call()
 sim.shifts.clear()
 sim.p = keep[0]
 sim.active = keep[1]
 sim.brisk = keep[2]

## What the side whose turn ends has done in sight.
func act():
 if now == null: return
 if not fast() and since: await rest((dwell - (Time.get_ticks_msec() - since)) / 1000.0)
 if fast() or app.mode != "play" or not app.g.motion or app.sim.humans != 1: return
 if not app.quick: await marches()
 if fast() or app.quick_fight: return
 var fights = app.sim.clashes.filter(func(e): return e.victim == viewer.id)
 if fights.is_empty(): return
 for e in fights: app.sim.clashes.erase(e)
 if far < 0.0:
  far = app.g.distance
  app.g.distance = clampf(far, 3.6, 7.5)
 app.g.troops.refresh()
 await app.show_raids(fights)

func marches():
 var g = app.g
 if now is String:
  if now == "hordes": g.scape.stock()
  return
 var moved = app.sim.troops(now).filter(func(u): return stood.get(u.uid, u.at) != u.at and u.at in viewer.vision and g.height() < 16.0 and Rect2(0, 54, 1440, 756).has_point(g.screen(u.at)))
 if moved.is_empty(): return
 g.troops.refresh()
 for u in moved: g.walk(u, stood[u.uid])
 await rest(1.2)

func rest(time):
 app.raid_go = false
 while time > 0.0 and not hurry and not app.raid_go:
  await get_tree().process_frame
  time -= get_process_delta_time()

func title(who):
 var sim = app.sim
 if who is String: return "Barbarians" if who == "hordes" else "City states"
 if who == viewer.id: return "Your turn ends"
 return sim.CIVS[sim.players[who].civ][0] if sim.met(viewer, sim.players[who]) else "Unmet people"

func square(parent, who, x, y, px):
 var ui = app.ui
 var sim = app.sim
 if who is String: return ui.badge(parent, sim.Heraldry.HORDES if who == "hordes" else sim.Heraldry.STATE, sim.Heraldry.RED if who == "hordes" else ui.PALE, sim.Heraldry.BLACK, x, y, px)
 if who != viewer.id and not sim.met(viewer, sim.players[who]):
  var b = ui.badge(parent, "Lock", ui.MUTED, Color("2b2e36"), x, y, px)
  b.get_child(0).queue_free()
  ui.txt(b, "?", 0, 0, px, px, int(px * 0.58), ui.MUTED, true, 1)
  return b
 return ui.badge(parent, sim.Heraldry.crest(sim, who), sim.Heraldry.main(sim, who), sim.Heraldry.second(sim, who), x, y, px)

func paint(who):
 now = who
 var ui = app.ui
 if bar: bar.free()
 var at = sides.find(who)
 if at < 0:
  # Someone who entered history this very turn.
  sides.insert(1, who)
  at = 1
 var n = mini(MOST, sides.size())
 var first = clampi(at - n / 2, 0, sides.size() - n)
 var step = SIDE + 5.0
 var wide = maxf(n * step + 19.0, 230.0)
 bar = ui.panel(self, 720 - wide / 2.0, 112, wide, 84, ui.INK, ui.GOLD, 4, false)
 bar.name = "Turnbar"
 var x = (wide - n * step + 5.0) / 2.0
 for k in range(first, first + n):
  var on = k == at
  var px = SIDE + 4.0 if on else SIDE - 6.0
  var b = square(bar, sides[k], x + (SIDE - px) / 2.0, 7 + (46 - px) / 2.0, px)
  # Whoever has moved already fades further than whoever still waits.
  if not on: b.modulate.a = 0.4 if k < at else 0.75
  else: ui.block(bar, x + 4, 55, SIDE - 8, 2, ui.GOLD)
  x += step
 ui.txt(bar, title(who) + ("" if who is int and who == viewer.id else "’ turn" if title(who).ends_with("s") else "’s turn"), 8, 57, wide - 16, 24, 15, ui.PALE, true, 1)
