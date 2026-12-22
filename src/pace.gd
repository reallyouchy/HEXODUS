extends RefCounted
## Long work done in small bites. While `on`, builders stop between bites so the loading screen
## keeps moving; the rest of the time (tests, reloads, quality changes) they run straight through.
static var on = false
static var progress = 0.0
static var note = ""
static var mark = 0
static func begin():
 on = true
 progress = 0.0
 note = ""
 mark = Time.get_ticks_msec()
static func done():
 on = false
 progress = 1.0
static func rest(at, words = ""):
 progress = maxf(progress, at)
 if words: note = words
 if Time.get_ticks_msec() - mark < 24: return
 await Engine.get_main_loop().process_frame
 mark = Time.get_ticks_msec()
