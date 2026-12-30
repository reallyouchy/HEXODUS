extends Control
## Whose turn it is while the others move: one square at the top of the middle, with the crest of the people on the move or
## the sign of the barbarians or the city states, and the name under it. It also shows what each of them does in sight of the player, their marches and
## their attacks, unless turns are quick. A click goes on to the next thing, Escape, Space or Enter passes over the rest.
const SIDE = 46.0
var app
var viewer
var now = null
var hurry = false
## Where everyone of the side on the move stood before it moved, by uid.
var stood = {}
var since = 0
var dwell = 0
## How long the last picture took to draw, in milliseconds, and how many slow ones came in a row. A computer that needs longer than
## SLOW for each cannot show a march, so it goes through the turns as if they were quick, however many peoples there are.
const SLOW = 150
var cost = 0
var slow = 0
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
 # Long enough to be read, and no longer when many peoples share the world.
 me.dwell = mini(250, int(1800.0 / (2 + sim.players.filter(func(f): return not f.has("dormant") and f.id != me.viewer.id and sim.met(me.viewer, f)).size())))
 app_.raid_skip = false
 app_.raid_go = false
 app_.layer.add_child(me)
 app_.get_viewport().gui_release_focus()
 if is_instance_valid(app_.notice): app_.notice.queue_free()
 sim.turn_watch = me.turn_to
 sim.breath = me.breathe
 return me

func fast(): return hurry or slow >= 3 or app.quick_turns

## Waits for the next picture.
func frame():
 var began = Time.get_ticks_msec()
 await get_tree().process_frame
 cost = Time.get_ticks_msec() - began
 slow = slow + (2 if cost > 1000 else 1) if cost > SLOW else (slow if slow >= 3 else 0)

func skip():
 hurry = true
 app.skip_raids()

## Called by the game before each side moves. The player's own eyes are lent back for as long as anything is drawn.
func turn_to(who): await through_own_eyes(hand_on.bind(who))

func hand_on(who):
 await act()
 paint(who)
 # Quick turns draw only now and then, so that the square costs next to nothing.
 if not fast() or Time.get_ticks_msec() - since > maxi(90, 5 * cost):
  await frame()
  since = Time.get_ticks_msec()
 stood = {}
 if who is int: for u in app.sim.troops(who): stood[u.uid] = u.at

## One picture in the middle of a side's turn. What the game was in the middle of working out is put back just as it was.
func breathe():
 if fast() and Time.get_ticks_msec() - since < maxi(60, 5 * cost): return
 var sim = app.sim
 var keep = [sim.p, sim.active, sim.brisk, sim.shifts]
 sim.brisk = false
 sim.shifts = {}
 sim.p = viewer
 sim.active = viewer.id
 await frame()
 since = Time.get_ticks_msec() if fast() else since
 sim.p = keep[0]
 sim.active = keep[1]
 sim.brisk = keep[2]
 sim.shifts = keep[3]

func finish():
 await through_own_eyes(act)
 app.sim.turn_watch = Callable()
 app.sim.breath = Callable()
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
 # Peoples nobody has met yet share one question mark, so there is nothing to wait for.
 if not fast() and since and (now is String or now != viewer.id and app.sim.met(viewer, app.sim.players[now])): await rest((dwell - (Time.get_ticks_msec() - since)) / 1000.0)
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
 var until = Time.get_ticks_msec() + int(time * 1000.0)
 while Time.get_ticks_msec() < until and not fast() and not app.raid_go: await frame()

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
 var words = title(who) + ("" if who is int and who == viewer.id else "’ turn" if title(who).ends_with("s") else "’s turn")
 # Only the square and the name, with nothing behind them, written like the ruler's name at the top left, a little larger.
 bar = ui.put(self, Control.new(), 520, 116, 400, 84)
 bar.name = "Turnbar"
 square(bar, who, 200 - SIDE / 2.0, 0, SIDE)
 ui.txt(bar, words, 0, SIDE + 4, 400, 28, 20, ui.PALE, true, 1)
