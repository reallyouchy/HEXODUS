extends RefCounted
## The sounds of a scene: the place under it all, and the work in time with the hands. Leaving stops both.
const Data = preload("res://src/cast_data.gd")
## what is heard: [recording, decibels, pitch, strokes in one round of the work]
const CUES = {
"drip": ["brook", -20, 1.25, 0], "rope": ["tentpeg", -20, 0.7, 2], "reed": ["tap", -24, 1.5, 6], "pen": ["tap", -26, 1.7, 6], "hammer": ["workyard", -18, 1.0, 0], "anvil": ["foundry", -17, 1.0, 0],
"chisel": ["tentpeg", -20, 1.5, 6], "wood": ["brushwood", -20, 1.0, 2], "coin": ["trade", -22, 1.2, 2], "cloth": ["whoosh", -26, 1.3, 1], "water": ["brook", -18, 1.0, 0], "fire": ["embers", -16, 1.0, 0],
"step": ["footfall", -20, 1.0, 2], "stone": ["tentpeg", -21, 0.8, 3], "earth": ["brushwood", -22, 0.8, 2], "signal": ["signal", -24, 1.0, 1], "tap": ["tap", -22, 1.0, 6], "page": ["brushwood", -26, 1.6, 1], "gavel": ["gavel", -20, 1.0, 1],
"still": ["", 0, 1.0, 0]}
const AIRS = {
"harbour": ["tideline", -19], "sea": ["gale", -15], "surf": ["surf", -18], "court": ["embers", -27], "market": ["camp", -20], "camp": ["camp", -19], "steppe": ["ridgewind", -18], "peaks": ["ridgewind", -17], "forest": ["canopy", -19],
"meadow": ["meadow", -20], "marsh": ["reedbed", -19], "desert": ["dunes", -18], "night": ["crickets", -20], "river": ["brook", -19], "rain": ["showers", -18], "forge": ["foundry", -20], "works": ["workyard", -20], "city": ["workyard", -25],
"jungle": ["rainforest", -19], "volcano": ["caldera", -18], "birds": ["seabirds", -20], "study": ["embers", -26], "void": ["", 0], "snow": ["boreal", -18]}
static var bed
static var hand
static var beat = 0.0
static var on = ""

static func player(app):
 var a = AudioStreamPlayer.new()
 app.add_child(a)
 return a

static func enter(app, k):
 leave()
 var c = Data.CARDS.get(k, {})
 if c.is_empty(): return
 on = k
 if not is_instance_valid(bed): bed = player(app)
 if not is_instance_valid(hand): hand = player(app)
 start(bed, AIRS.get(c.get("air", ""), ["", 0]) + [1.0], app.vol_amb)
 var cue = CUES.get(c.get("cue", ""), CUES.still)
 if cue[3] == 0: start(hand, cue, app.vol_fx)

static func start(a, row, share):
 var path = "res://audio/%s.ogg" % row[0]
 if row[0] == "" or share < 0.005 or not ResourceLoader.exists(path): return
 a.stream = load(path)
 a.volume_db = row[1] + linear_to_db(share)
 a.pitch_scale = row[2]
 a.play()

## Each stroke is struck as the hand comes down, and only while they work.
static func keep(app, delta):
 if on == "" or not is_instance_valid(hand): return
 if is_instance_valid(bed) and bed.stream and not bed.playing and app.vol_amb > 0.005: bed.play()
 var cue = CUES.get(Data.CARDS[on].get("cue", ""), CUES.still)
 var working = app.court_anim and app.court_anim.current_animation == "Work"
 if cue[3] == 0:
  if hand.playing and not working: hand.volume_db = maxf(-60.0, hand.volume_db - delta * 30.0)
  return
 if not working: return
 var n = floori(app.court_anim.current_animation_position / app.court_anim.current_animation_length * cue[3] + 0.5)
 if n != beat:
  beat = n
  start(hand, cue, app.vol_fx)

static func leave():
 on = ""
 for a in [bed, hand]: if is_instance_valid(a): a.stop()
