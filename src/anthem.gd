extends Node
## The theme of a people, written and played while the game runs. A row of anthem_book.gd gives the two tunes and the voices;
## each age adds a part, and eight sections (Dawn, Theme, Answer, Journey, Stillness, Dance, Triumph, Return) each choose who plays.
## The cycle has no seam: notes that ring past its end ring on into its beginning.
static var BOOK = books()
static func books():
 var all = {}
 for f in ["res://src/anthem_book.gd", "res://src/anthem_book_2.gd", "res://src/anthem_book_3.gd"]: if ResourceLoader.exists(f): all.merge(load(f).BOOK)
 return all
const MODES = {
 "major": [0, 2, 4, 5, 7, 9, 11], "minor": [0, 2, 3, 5, 7, 8, 10], "harmonic": [0, 2, 3, 5, 7, 8, 11], "dorian": [0, 2, 3, 5, 7, 9, 10], "phrygian": [0, 1, 3, 5, 7, 8, 10],
 "mixolydian": [0, 2, 4, 5, 7, 9, 10], "lydian": [0, 2, 4, 6, 7, 9, 11], "hijaz": [0, 1, 4, 5, 7, 8, 10], "bhairav": [0, 1, 4, 5, 7, 8, 11], "ukrainian": [0, 2, 3, 6, 7, 9, 10], "hungarian": [0, 2, 3, 6, 7, 8, 11], "melodic": [0, 2, 3, 5, 7, 9, 11], "dorian_flat": [0, 1, 3, 5, 7, 9, 10], "charukesi": [0, 2, 4, 5, 7, 8, 10]
}
enum {DAWN, THEME, ANSWER, JOURNEY, STILL, DANCE, TRIUMPH, RETURN}
enum {STONE, MESO, NEO, COPPER, BRONZE, IRON, EARLY, HIGH, LATE, MODERN, INDUSTRY, INFO, PLANET, STAR, GALAXY}
## Which bars of which tune each section plays: tune, first and last bar, bar of the section it starts on, stretch, who.
const LINES = [
 [["a", 0, 2, 0, 1, "solo"], ["a", 0, 2, 2, 1, "echo"], ["a", 2, 4, 4, 1, "solo"], ["a", 2, 4, 6, 1, "echo"]],
 [["a", 0, 8, 0, 1, "solo"]], [["b", 0, 8, 0, 1, "second"]], [["a", 0, 4, 0, 1, "march"], ["b", 0, 4, 4, 1, "march"]], [["a", 0, 4, 0, 2, "still"]],
 [["a", 0, 2, 0, 1, "dance"], ["b", 0, 2, 2, 1, "dance"], ["a", 4, 8, 4, 1, "dance"]], [["a", 0, 8, 0, 1, "all"]], [["b", 4, 8, 0, 1, "solo"], ["a", 4, 8, 4, 1, "echo"]]
]
## The keys of the cycle for dark, minor and major modes: section: [[bar, half steps from home, mode or "" for its own]].
const KEYS = {
 "dark": {JOURNEY: [[0, 5, ""], [4, 3, "mixolydian"]], STILL: [[0, 5, "harmonic"]], DANCE: [[0, -2, ""]]},
 "phrygian": {JOURNEY: [[0, 5, ""], [4, 3, "major"]], STILL: [[0, -4, "major"]], DANCE: [[0, -2, ""]]},
 "minor": {JOURNEY: [[0, 3, "major"], [4, 5, ""]], STILL: [[0, -4, "lydian"]], DANCE: [[0, -2, ""]]},
 "major": {JOURNEY: [[0, -3, "minor"], [4, 5, ""]], STILL: [[0, -4, "lydian"]], DANCE: [[0, -2, ""]]}
}
## A theme breathes: which bars of a section each part plays in, from the second age on. Full forces are kept for the triumph.
const TURNS = {
 "bass": {THEME: "00111111", STILL: "11001111", DANCE: "00111111", RETURN: "11111100"}, "drums": {ANSWER: "00111111", RETURN: "11110000", DAWN: "00001111"},
 "pads": {DAWN: "00111111", THEME: "00001111", ANSWER: "11110011", JOURNEY: "00111111", STILL: "11110011", DANCE: "00001111", RETURN: "11111100"},
 "broken": {DAWN: "11001111", THEME: "00111100", ANSWER: "11001100", JOURNEY: "11110000", STILL: "00111100", DANCE: "00110011", TRIUMPH: "00001111", RETURN: "00001111"},
 "counter": {THEME: "00001111", ANSWER: "00110011", JOURNEY: "00110011", STILL: "00001111", RETURN: "11110000"},
 "pad": {THEME: "11110000", ANSWER: "00001100", JOURNEY: "11000011", RETURN: "00111111"}, "wall": {JOURNEY: "00001111", DANCE: "00001111"}, "deep": {THEME: "00001111", ANSWER: "00111111", DANCE: "00111111"},
 "growl": {JOURNEY: "11110011", DANCE: "00111101"}, "arp": {DAWN: "00001111", THEME: "00110011", ANSWER: "00110011", JOURNEY: "00001111", STILL: "00001100", DANCE: "11001100", TRIUMPH: "11110011", RETURN: "11001100"},
 "glass": {DAWN: "11110000", THEME: "11000011", STILL: "00110011", RETURN: "00110011"}, "vowel": {DAWN: "00111100", THEME: "00001111", ANSWER: "11000000", STILL: "00110011", RETURN: "00001111"}, "choir": {DAWN: "00000011", RETURN: "11110000"},
 "keys": {THEME: "00001111", DAWN: "00111100", STILL: "11001111"}, "power": {JOURNEY: "00001111", DANCE: "00000011"}, "chug": {JOURNEY: "11110000", TRIUMPH: "00110011"}, "organ": {TRIUMPH: "00001111"},
 "kit": {THEME: "00001111", ANSWER: "00001111", DANCE: "11111101"}
}
## How loud each section begins and ends.
const SWELL = [[-5, -3], [-3, -1], [-1, 0.5], [-3, 0.5], [-4, -3], [-2, 0], [0.5, 1.5], [-1, -4]]
## The drums of the peoples: soft, middling, full, and the big drums of the Iron age and after. A line of sixteen is a bar of four in quarters of a beat;
## a line of twelve is a bar of three, or a bar of four beats in threes (a row with "swing").
const RHYTHMS = {
 "nile": {
  "soft": {"dum": "x.......x.......", "tek": "......o.....o..."}, "mid": {"dum": "x.......x.......", "tek": "..x...x.....x...", "ka": "....,....,,...,,", "riq": "o.,.o.,.o.,.o.,."},
  "full": {"dum": "x.....x.x.......", "tek": "..x.........x...", "ka": "....,,...,,...,,", "riq": "x.,,o.,,x.,,o.,,", "zill": "....x.......x..."},
  "big": {"taiko": "x.......x.....,.", "tom": "......o.....o..."}},
 "greek": {
  "soft": {"dum": "x.....o.x.......", "riq": "....o.......o..."}, "mid": {"dum": "x.....x.x...o...", "riq": "o...o...o...o.o.", "clap": "....,.......,..."},
  "full": {"dum": "x.....x.x...x...", "riq": "x.o.x.o.x.o.x.oo", "castanet": "....o.......o.oo", "clap": "....o.......o..."},
  "big": {"taiko": "x.......x...o...", "side": "......oo......oo"}},
 "march": {
  "soft": {"dum": "x.......o.......", "side": "....,.......,..."}, "mid": {"dum": "x.......x.......", "side": "o..,o..,o.,,o..,"},
  "full": {"dum": "x...x...x...x...", "side": "x.,,x.,,x,o,xooo", "clap": "....,.......,..."},
  "big": {"taiko": "x.......x.......", "tom": "....o.......o.o."}},
 "gallop": {
  "soft": {"dum": "x.......x.......", "stick": "..,,..,,..,,..,,"}, "mid": {"dum": "x...x...x...x...", "stick": "..oo..oo..oo..oo"},
  "full": {"dum": "x.oox.oox.oox.oo", "stick": "..oo..oo..oo..oo", "rattle": "x...x...x...x..."},
  "big": {"taiko": "x...o...x...o...", "tom": "......oo......oo"}},
 "bell": {
  "soft": {"conga_low": "x.....x.....", "agogo": "o.o.oo.o.o.o"}, "mid": {"conga_low": "x.....x..o..", "conga": "..o.x...o.x.", "agogo": "o.o.oo.o.o.o", "shaker": "o.oo.oo.oo.o"},
  "full": {"conga_low": "x..x..x..x..", "conga": ".oo.xx.oo.xx", "agogo": "x.x.xx.x.x.x", "shaker": "ooooooxooooo", "clap": "...o.....o.."},
  "big": {"taiko": "x.....x..o..", "tom": "....o.....oo"}},
 "djembe": {
  "soft": {"conga_low": "x.......x.......", "shaker": "..o...o...o...o."}, "mid": {"conga_low": "x.....x...x.....", "conga": "..oo..x...oo..x.", "shaker": "o.o.o.o.o.o.o.o."},
  "full": {"conga_low": "x.....x...x...o.", "conga": "..oo..x...oo..x.", "bongo": "....x..,....x.,,", "shaker": "ooooooooxooooooo", "clap": "....o.......o..."},
  "big": {"taiko": "x.....x...x.....", "tom": "..........o...oo"}},
 "andes": {
  "soft": {"dum": "x.......x.......", "rattle": "....o.......o..."}, "mid": {"dum": "x..,x...x..,x...", "rattle": "o.o.o.o.o.o.o.o."},
  "full": {"dum": "x..ox...x..ox.o.", "rattle": "x.oox.oox.oox.oo", "stick": "....o.......o..."},
  "big": {"taiko": "x...o...x...o...", "tom": "......o.......oo"}},
 "china": {
  "soft": {"dum": "x.......x.......", "wood": "....o.......o..."}, "mid": {"dum": "x.......x.....o.", "wood": "o...o...o...o.o.", "triangle": "x..............."},
  "full": {"dum": "x.....x.x...x.x.", "wood": "x.o.x.o.x.oox.oo", "zill": "....x.......x..."},
  "big": {"taiko": "x.......x...x.x.", "taiko_high": "....o.oo....oooo"}},
 "taiko": {
  "soft": {"taiko": "x...............", "stick": "........o......."}, "mid": {"taiko": "x.......x..o....", "stick": "....o.......o.oo"},
  "full": {"taiko": "x..x..x.x..x..x.", "taiko_high": "..o..o..o.oo..oo", "stick": "x...x...x...x..."},
  "big": {"tom_low": "x.......x.......", "bass_drum": "x..............."}},
 "island": {
  "soft": {"conga_low": "x.......x...o...", "wood": "....,.......,..."}, "mid": {"conga_low": "x.....x.x...x...", "wood": "o.oo..o.o.oo..o."},
  "full": {"conga_low": "x...x.x.x...x.x.", "wood": "x.oxxoo.x.oxxoo.", "shaker": "o.o.o.o.o.o.o.o.", "clap": "....o.......o..."},
  "big": {"taiko": "x.......x...x...", "tom": "..o...o...o..ooo"}},
 "norse": {
  "soft": {"dum": "x.......x.......", "stick": "............,..."}, "mid": {"dum": "x.......x.o.....", "stick": "....o.......o..."},
  "full": {"dum": "x...x.o.x...x.oo", "stick": "....x.......x...", "rattle": "o.o.o.o.o.o.o.o."},
  "big": {"taiko": "x.......x.o.....", "tom": "....o.......o..."}},
 "persia": {
  "soft": {"dum": "x.....x.....", "tek": "....,.....,."}, "mid": {"dum": "x.....x.....", "tek": "..o.x...o.x.", "riq": "o..o..o..o.."},
  "full": {"dum": "x..o..x.....", "tek": "..o.xx..o.xx", "riq": "x.ox.ox.ox.o", "zill": "...o.....o.."},
  "big": {"taiko": "x.....x..o..", "tom": "....o.....oo"}},
 "meso": {
  "soft": {"tom_low": "x.......x.......", "rattle": "....,.......,..."}, "mid": {"tom_low": "x.....x.x.......", "wood": "o.oo..o.o.oo..o.", "rattle": "....o.......o..."},
  "full": {"tom_low": "x.....x.x.....x.", "wood": "x.oo..o.x.oo..oo", "rattle": "o.o.o.o.o.o.o.o.", "clap": "....o.......o..."},
  "big": {"taiko": "x.......x.....x.", "tom": "......o.....o..."}},
 "tabla": {
  "soft": {"dum": "x.......x.......", "tek": "....,.....,....."}, "mid": {"dum": "x...o.....x.x...", "tek": "..o.o.,.o...o.o.", "zill": "x..............."},
  "full": {"dum": "x..oo.....x.x..o", "tek": "..xox.o.x.o.oxoo", "ka": ",,.,.,,,.,.,,.,,", "zill": "x.......x......."},
  "big": {"taiko": "x.........x.....", "tom": "....o.......o.o."}},
 "mehter": {
  "soft": {"dum": "x.......x.......", "zill": "....,.......,..."}, "mid": {"dum": "x...o.o.x...o...", "tek": "..o...o...o...o.", "zill": "o.......o......."},
  "full": {"dum": "x...x.x.x...x...", "tek": "..oo..o...oo..oo", "zill": "x...x...x...x...", "side": "..,,..,,..,,..,,"},
  "big": {"taiko": "x...o.o.x...o...", "bass_drum": "x.......x......."}},
 "joropo": {
  "soft": {"conga_low": "x.......o...", "shaker": "..o...o...o."}, "mid": {"conga_low": "x.....x.....", "conga": "....o...o.o.", "shaker": "o.ooo.ooo.oo"},
  "full": {"conga_low": "x.....x...o.", "conga": "..o.x...x.o.", "shaker": "x.oox.oox.oo", "castanet": "....o...o.oo"},
  "big": {"taiko": "x.....x.....", "tom": "........o.oo"}},
 "samba": {
  "soft": {"conga_low": "........x.......", "shaker": "o.,.o.,.o.,.o.,."}, "mid": {"conga_low": "o.......x.......", "riq": "o..o..o.o..o..o.", "shaker": "o,o,o,o,o,o,o,o,"},
  "full": {"conga_low": "o.......x.....o.", "riq": "x..x..x.x..x..x.", "agogo": "x..x..o...x.x...", "shaker": "xoooxoooxoooxooo", "snare": "..,..,.,..,..,.."},
  "big": {"taiko": "o.......x.......", "tom": "..............oo"}},
 "bodhran": {
  "soft": {"dum": "x.....o.....", "ka": "...,.....,.."}, "mid": {"dum": "x..o..x..o..", "ka": "..,.,,..,.,,"},
  "full": {"dum": "x..o.ox..o.o", "ka": ".,,.,,.,,.,,", "stick": "...o.....o..", "riq": "x..x..x..x.."},
  "big": {"taiko": "x.....x..o..", "tom": "...o.....ooo"}},
 "janggu": {
  "soft": {"dum": "x...........", "tek": "....o...o..."}, "mid": {"dum": "x.....x..o..", "tek": "..o.x...o.x.", "zill": "x..........."},
  "full": {"dum": "x..x..x..o..", "tek": "..oox..oo.xx", "zill": "x.....o.....", "stick": "...o.....o.."},
  "big": {"taiko": "x.....x.....", "tom": "...o.....ooo"}},
 "gamelan": {
  "soft": {"gong": "x...............", "wood": "....,.......,..."}, "mid": {"dum": "x.....o...x.....", "tek": "..o.o...o...o.o.", "wood": "o...o...o...o..."},
  "full": {"dum": "x..o..o...x..o..", "tek": "..o.oo.oo.o.oo.o", "wood": "o.o.o.o.o.o.o.o.", "zill": "....x.......x..."},
  "big": {"taiko": "x.........x.....", "gong": "x..............."}},
 "ching": {
  "soft": {"dum": "x.......o.......", "zill": "....,.......o..."}, "mid": {"dum": "x.....o.x.......", "tek": "....o.....o.o...", "zill": "....o.......x..."},
  "full": {"dum": "x..o..x.x...o...", "tek": "..o.o...o.o.o.oo", "zill": "..o...x...o...x.", "wood": "o...o...o...o..."},
  "big": {"taiko": "x.......x.......", "tom": "......o.....o.oo"}},
 "heartbeat": {
  "soft": {"dum": "x.......x.......", "rattle": "....,.......,..."}, "mid": {"dum": "x...o...x...o...", "rattle": "o.o.o.o.o.o.o.o."},
  "full": {"dum": "x...x...x...x...", "rattle": "x.o.x.o.x.o.x.o.", "stick": "..,...,...,...,."},
  "big": {"taiko": "x...o...x...o...", "tom": "..............oo"}},
 "tabor": {
  "soft": {"dum": "x.......o.......", "riq": "....,.......,..."}, "mid": {"dum": "x.....o.x...o...", "riq": "..o...o...o...o."},
  "full": {"dum": "x..o..x.x..o..x.", "riq": "x.o.x.o.x.o.x.oo", "castanet": "....o.......o..."},
  "big": {"taiko": "x.......x.......", "tom": "......o.....o.o."}},
 "tabor3": {
  "soft": {"dum": "x...........", "riq": "....,...,..."}, "mid": {"dum": "x.....o.o...", "riq": "....o...o..."},
  "full": {"dum": "x...o...o.o.", "riq": "x.o.o.o.o.oo", "castanet": "....o...o..."},
  "big": {"taiko": "x...........", "tom": "....o...o.oo"}},
 "fife": {
  "soft": {"side": "o..,o.,.o..,o.,.", "dum": "x..............."}, "mid": {"dum": "x.......x.......", "side": "o..oo.o.o..oo.oo"},
  "full": {"dum": "x...x...x...x...", "side": "x.,ox.,ox,oox,oo", "triangle": "....o.......o..."},
  "big": {"bass_drum": "x.......x.......", "tom": "..............oo"}},
 "slavic": {
  "soft": {"dum": "x.......x.......", "castanet": "....,.......,..."}, "mid": {"dum": "x...o...x...o...", "castanet": "..o...o...o..oo."},
  "full": {"dum": "x...x...x...x...", "castanet": "..oo..oo..oo.ooo", "riq": "x.o.x.o.x.o.x.o."},
  "big": {"taiko": "x.......x...o...", "tom": "......o.......oo"}},
 "waltz": {
  "soft": {"dum": "x...........", "triangle": "....,...,..."}, "mid": {"bass_drum": "x...........", "side": "....o...o...", "triangle": "x..........."},
  "full": {"bass_drum": "x...........", "side": "....x...x.oo", "riq": "x...o...o..."},
  "big": {"taiko": "x...........", "tom": "........o.oo"}},
 "temple": {
  "soft": {"dum": "x.......x.......", "zill": "............,..."}, "mid": {"dum": "x.......x...x...", "riq": "....o.......o...", "zill": "x..............."},
  "full": {"dum": "x..x..x.x..x..x.", "riq": "x.o.x.o.x.o.x.oo", "zill": "x.......x.......", "clap": "....o.......o..."},
  "big": {"taiko": "x.......x...x...", "tom": "......o.......oo"}},
 "kebero": {
  "soft": {"dum": "x.....x.....", "clap": "...,.....,.."}, "mid": {"dum": "x..o..x.o.o.", "clap": "...o.....o..", "rattle": "o..o..o..o.."},
  "full": {"dum": "x.ox..x.x.x.", "clap": "...x.....x..", "rattle": "x..x..x..x..", "zill": "x.....x....."},
  "big": {"taiko": "x.....x.....", "tom": "........o.o."}},
 "shields": {
  "soft": {"taiko": "x.......o.......", "rattle": "....,.......,..."}, "mid": {"taiko": "x...o...x...o...", "rattle": "o..oo..oo..oo..o"},
  "full": {"taiko": "x...x..xx...x..x", "rattle": "x.oox.oox.oox.oo", "clap": "....x.......x..."},
  "big": {"tom_low": "x...x...x...x...", "tom": "......oo......oo"}},
 "siege": {
  "soft": {"tom_low": "x.......x.o.....", "tek": "....o.......o..."}, "mid": {"tom_low": "x.....o.x.......", "tek": "....x.......x...", "ka": "..,,....,.,,..,,", "riq": "o...o...o...o..."},
  "full": {"tom_low": "x..x..x.x..x....", "tek": "....x.......x.o.", "ka": ".,,...,,.,,...,,", "side": "....o.......o,o,", "zill": "x.......x......."}, "big": {"taiko": "x.......x..o....", "tom": "....o..o....o..."}},
 "ur": {
  "soft": {"dum": "x...........o...", "tek": "......o........."}, "mid": {"dum": "x.....o.....x...", "tek": "...o....x.....o.", "rattle": "o...o...o...o..."},
  "full": {"dum": "x.....x...x.....", "tek": "...x....x....o..", "rattle": "o.,.o.,.o.,.o.,.", "zill": "....o.......o...", "clap": "............x..."}, "big": {"taiko": "x.........o.....", "tom_low": "......o.....o..."}},
 "procession": {
  "soft": {"dum": "x.......o.......", "riq": "....o.......o..."}, "mid": {"dum": "x.......x.o.....", "tek": "....x..o....x...", "riq": "o.,,o.,,o.,,o.,,"},
  "full": {"dum": "x..o....x.x.....", "tek": "....x..o....x..o", "riq": "x.,,o.,,x.,,o.,,", "zill": "x...o...x...o...", "ka": "..,,..,,..,,..,,"}, "big": {"taiko": "x.......x.......", "tom": "....o.......o.o."}},
 "angkor": {
  "soft": {"tom_low": "x.......o.......", "zill": "....o.......o..."}, "mid": {"tom_low": "x.....o.x.......", "conga": "..o.x.....o.x...", "zill": "....x.......x...", "wood": ",.,.,.,.,.,.,.,."},
  "full": {"tom_low": "x..o..x.x..o....", "conga": "..o.x.o...o.x.oo", "zill": "..,.x..,..,.x..,", "wood": "o.,,o.,,o.,,o.,,"}, "big": {"taiko": "x.......x.....o.", "gong": "x..............."}},
 "haka": {
  "soft": {"tom_low": "x...............", "stick": "....o.......o..."}, "mid": {"tom_low": "x.......x.......", "clap": "....x.......x...", "stick": "o..o..o.o..o..o."},
  "full": {"tom_low": "x...x...x..xx...", "clap": "....x..o....x...", "stick": "x..o..o.x..o..o.", "wood": "..o...o...o...o."}, "big": {"taiko": "x...x...x..xx...", "bass_drum": "x.......x......."}},
 "court": {
  "soft": {"dum": "x.......x.......", "ka": "....o.....o....."}, "mid": {"dum": "x.......x...o...", "tek": "....x.....x.....", "ka": "..,,..,,..,,..,,"},
  "full": {"dum": "x...o...x..o....", "tek": "....x.....x...o.", "ka": "..,,..,,..,,..,,", "riq": "o.o.o.o.o.o.o.o.", "zill": "........x......."}, "big": {"taiko": "x.......x.......", "tom": "............o.o."}},
 "chariot": {
  "soft": {"dum": "x.......x.......", "ka": "..,,o.....,,o..."}, "mid": {"dum": "x..x....x..x....", "tek": "....x.......x...", "ka": "..,,..,,..,,..,,", "riq": "o...o...o...o..."},
  "full": {"dum": "x.xx..x.x.xx....", "tek": "....x.......x..o", "ka": ",,..,,o,,,..,,o,", "side": "....o.......o...", "riq": "x.o.x.o.x.o.x.o."}, "big": {"taiko": "x.......x...o...", "snare": "o.oo..o.o.oo..o."}},
 "syrtos": {
  "soft": {"dum": "x.....x.........", "tek": "............o..."}, "mid": {"dum": "x.....x.....o...", "tek": "....o.....o.x...", "riq": "o.,.,.o.,.,.o.,."},
  "full": {"dum": "x.....x.....x...", "tek": "...oo.x..oo.x.oo", "riq": "x.,,o,x,,,o,x.,,", "zill": "....o.....o.x..."}, "big": {"taiko": "x.....x.....x...", "tom": "....o.....o...o."}},
 "phalanx": {
  "soft": {"tom_low": "x.......x.......", "side": "............o..."}, "mid": {"tom_low": "x...o...x...o...", "side": "....o..,....o.oo", "stick": "x.......x......."},
  "full": {"tom_low": "x...x...x...x...", "side": "..o.x..,..o.x.oo", "stick": "x...x...x...x...", "clap": "....x.......x..."}, "big": {"taiko": "x.......x...x...", "bass_drum": "x...x...x...x..."}},
 "terracotta": {
  "soft": {"taiko": "o...........,...", "wood": "....o.......o..."}, "mid": {"tom_low": "x.....o.x.......", "taiko_high": "....o.......o.o.", "wood": "o...o...o...o..."},
  "full": {"tom_low": "x..x..x.x..x..x.", "taiko_high": "....x..o....x.oo", "wood": "o.,.o.,.o.,.o.,.", "zill": "....x.......x..."}, "big": {"taiko": "x..x....x..x....", "gong": "x..............."}},
 "legion": {
  "soft": {"dum": "x.......x.......", "side": "....,.......,..."}, "mid": {"dum": "x.......x.o.....", "side": "o..,o...o..,o.oo", "riq": "....x.......x..."},
  "full": {"bass_drum": "x.......x.x.....", "side": "x.,,x.,,x.,,x.oo", "riq": "x...x...x...x...", "tek": "....x.......x..."}, "big": {"taiko": "x.......x.x.....", "tom": "....o..o....o.oo"}},
 "aksum": {
  "soft": {"dum": "x.....o.....", "rattle": "....o.....o."}, "mid": {"dum": "x.....x.....", "tek": "....x...o.x.", "rattle": "o...o.o...o."},
  "full": {"dum": "x...o.x.....", "tek": "....x...o.x.", "rattle": "x.,.o.x.,.o.", "clap": "......x....."}, "big": {"taiko": "x.....x...o.", "tom": "....o.....o."}},
 "tyre": {
  "soft": {"dum": "x.........o.....", "tek": "......o.....,..."}, "mid": {"dum": "x.........x.....", "tek": "......x.....o...", "riq": "o.,.o.,.o.,.o.,.", "ka": "..,.....,.,...,,"},
  "full": {"dum": "x..x......x.....", "tek": "......x.....x...", "riq": "x.,,o.,,x.,,o.,,", "ka": "..,.,,....,,..,,", "zill": "....o.......o..."}, "big": {"taiko": "x.........x.....", "tom": "......o.....o..."}},
 "maxixe": {
  "soft": {"conga_low": "x.......x.......", "shaker": "o.,.o.,.o.,.o.,."}, "mid": {"conga_low": "x..o....x..o....", "conga": "....o.o.....o.o.", "shaker": "o,,oo,,oo,,oo,,o", "riq": "....x.......x..."},
  "full": {"conga_low": "x..x....x..x..o.", "conga": "..o...o...o.o.o.", "shaker": "x,,ox,,ox,,ox,,o", "riq": "..,.x..,..,.x.,,", "agogo": "o..o..o...o.o..."}, "big": {"bass_drum": "o.......x.......", "tom": "............o.oo"}},
 "huns": {
  "soft": {"tom_low": "x.......x.......", "ka": "o.oo....o.oo...."}, "mid": {"tom_low": "x.......x.......", "ka": "o.oo..oo.ooo..oo", "rattle": "x...x...x...x..."},
  "full": {"tom_low": "x.xx....x.xx....", "ka": "....o.oo....o.oo", "rattle": "x...x...x...x...", "side": "....o.......o...", "zill": "x.......x......."}, "big": {"taiko": "x.oo..o.x.oo..o.", "bass_drum": "x.......x......."}},
 "caravel": {
  "soft": {"dum": "x...........", "shaker": "..,.o...,.o."}, "mid": {"dum": "x.....o.....", "conga": "....o.....o.", "shaker": "o.,.o.o.,.o."},
  "full": {"dum": "x.....x...o.", "conga": "..o.x...o.x.", "shaker": "o,,,o,o,,,o,", "castanet": "x.oox.x...x."}, "big": {"taiko": "x.....o.....", "tom": "........o.o."}},
 "watch": {
  "soft": {"tom_low": "x.......o.......", "side": "............,..."}, "mid": {"tom_low": "x.......x.......", "side": "o...o.,,o...o.,,", "triangle": "....o.......o..."},
  "full": {"bass_drum": "x.......x...o...", "side": "x..,o.,,x..,o.oo", "triangle": "..o...o...o...o.", "riq": "....x.......x..."}, "big": {"taiko": "x.......x.......", "tom": "......o.....o..."}},
 "psalm": {
  "soft": {"dum": "x.....o.........", "riq": "....o.......o..."}, "mid": {"dum": "x.....x.....o...", "riq": "o.,.x.,.o.,.x.,.", "clap": "............o..."},
  "full": {"dum": "x.....x.....x...", "riq": "x.,,x.,,x.,,x.,,", "clap": "....x.......x...", "tek": "...o....o.....o.", "zill": "..o...o...o...o."}, "big": {"taiko": "x.....x.....o...", "tom": "........o.....o."}},
 "powwow": {
  "soft": {"tom_low": "x...o...x...o...", "rattle": "o.......o......."}, "mid": {"tom_low": "x...x...x...x...", "rattle": "o.,.o.,.o.,.o.,.", "stick": "....,.......,..."},
  "full": {"tom_low": "x.o.x.o.x.o.x.o.", "rattle": "x.o.x.o.x.o.x.o.", "stick": "x...x...x...x...", "shaker": ",,,,,,,,,,,,,,,,"}, "big": {"taiko": "x...o...x...o...", "bass_drum": "x.......x......."}},
 "union": {
  "soft": {"bass_drum": "o.......,.......", "side": "............,.,,"}, "mid": {"bass_drum": "x.......o.......", "side": "..,,o..,..,,o.,,", "stick": "....o.......o..."},
  "full": {"bass_drum": "x.......x.o.....", "side": "o.,,x.,,o.,,x.oo", "stick": "..o...o...o...o.", "clap": "....x.......x...", "riq": "o...o...o...o..."}, "big": {"taiko": "x.......o.......", "snare": "....o..,....o.oo"}},
 "immortals": {
  "soft": {"dum": "x.......o.......", "riq": "......o.....o..."}, "mid": {"dum": "x..o....x.......", "tek": "......x.....x...", "riq": "o.,.o.,.o.,.o.,."},
  "full": {"dum": "x..x....x.x.....", "tek": "......x.....x..o", "riq": "x.,,x.,,x.,,x.,,", "ka": ".,..,,...,..,,..", "tom_low": "x.......x......."}, "big": {"taiko": "x..o....x.......", "tom": "......o.....o.oo"}},
 "doira": {
  "soft": {"dum": "x.....o.........", "riq": "....o.......o..."}, "mid": {"dum": "x.....x...x.....", "tek": "....x.......x...", "riq": "o,,.o,,.o,,.o,,."},
  "full": {"dum": "x..x..x...x.....", "tek": "....x...o...x.oo", "riq": "x,,,x,,,x,,,x,,,", "clap": "....x.......x...", "ka": "..,...,,..,...,,"}, "big": {"taiko": "x.....x...x.....", "tom_low": "x.......x......."}},
 "ball": {
  "soft": {"bass_drum": ",...........", "triangle": "..,.,...,.,."}, "mid": {"bass_drum": "o.....,.....", "side": "..,.,...,.,.", "triangle": "o.....o....."},
  "full": {"bass_drum": "x.....x.....", "side": "..o.o...o.o.", "triangle": "o.o.o.o.o.o.", "riq": "x.....x....."}, "big": {"taiko": "o.....,.....", "snare": "..,.,...,.,,"}},
 "pakhavaj": {
  "soft": {"conga_low": "x.......x.......", "conga": "......o.....o..."}, "mid": {"conga_low": "x.....o.x.......", "conga": "..o.x.....o.x.o.", "bongo": ",.,,..,,,.,,..,,", "zill": "x.......o......."},
  "full": {"conga_low": "x..o..x.x..o....", "conga": "..o.x..o..o.x.oo", "bongo": "o,,,o,,,o,,,o,,,", "zill": "x...o...x...o..."}, "big": {"taiko": "x.......x.......", "tom": "......o...o...o."}},
 "thavil": {
  "soft": {"tom_low": "x.......x.......", "conga": "....o..o....o..."}, "mid": {"tom_low": "x..o....x..o....", "conga": "....x.o.....x.oo", "bongo": ",,.,,,.,,,.,,,.,", "zill": "x...x...x...x..."},
  "full": {"tom_low": "x..x..x.x..x....", "conga": "..o.x.o...o.x.oo", "bongo": "o,,oo,,oo,,oo,,o", "zill": "x...x...x...x...", "tek": "....x.......x..."}, "big": {"taiko": "x.....o.x.......", "tom": "....o.....o.o.oo"}},
 "doli": {
  "soft": {"dum": "x.....o.....", "tek": "....o.....o."}, "mid": {"dum": "x.....x.....", "tek": "..o.x...o.x.", "ka": ".,.,...,.,.."},
  "full": {"dum": "x...o.x...o.", "tek": "..x.x...x.x.", "ka": ",,,,,,,,,,,,", "clap": "....x.....x."}, "big": {"taiko": "x.....x.....", "tom": "..o.o...o.o."}},
 "mazurka": {
  "soft": {"bass_drum": "o.....,.....", "tek": "..,.o...,.o."}, "mid": {"bass_drum": "x.....o.....", "tek": "..o.x...o.x.", "riq": "o.....o....."},
  "full": {"bass_drum": "x.....x.....", "tek": "..x.o...o.x.", "riq": "x.,.o.x.,.o.", "clap": "..x.......x.", "side": ",,..o.,,..o."}, "big": {"taiko": "x.....o.....", "tom": "....o.....oo"}},
 "takamba": {
  "soft": {"conga_low": "x.....x.........", "shaker": "o...o...o...o..."}, "mid": {"conga_low": "x.....x...x.....", "conga": "...o........o..o", "clap": "....o.......o...", "shaker": "o..,o..,o..,o..,"},
  "full": {"conga_low": "x..o..x...x...o.", "conga": "...o..o.o...o..o", "clap": "....x..x....x...", "shaker": "x.,ox.,ox.,ox.,o", "agogo": "..o...o...o...o."}, "big": {"taiko": "x.....x.........", "tom": "..........o.o..."}},
 "brigade": {
  "soft": {"tom_low": "x.......o.......", "side": "....,..,....,..."}, "mid": {"tom_low": "x.....o.x.......", "side": "o..,o..,o..,o.,,", "stick": "....o.......o..."},
  "full": {"bass_drum": "x.....x.x.......", "side": "x.,,x.o,x.,,x,oo", "stick": "....x.......x...", "tom_low": "x.......x...o..."}, "big": {"taiko": "x.....o.x.......", "tom": "....o.......o.oo"}},
 "longship": {
  "soft": {"tom_low": "x...........", "stick": "......o....."}, "mid": {"tom_low": "x.....o.....", "stick": "....o.....o.", "rattle": "o.....o....."},
  "full": {"tom_low": "x...o.x...o.", "stick": "..o.x...o.x.", "rattle": "x...o.x...o.", "clap": "......x....."}, "big": {"taiko": "x.....x...o.", "bass_drum": "x.....x....."}},
 "sukhothai": {
  "soft": {"tom_low": "x...........o...", "zill": "....,.......o..."}, "mid": {"tom_low": "x.......x...o...", "conga": "..o...o...o.x...", "zill": "....,.......x...", "clap": "............o..."},
  "full": {"tom_low": "x..o....x..oo...", "conga": "..o.x.o...o.x.oo", "zill": "..,.o.,...,.x.,.", "wood": "o...o...o...o...", "bongo": ".,,...,,.,,...,,"}, "big": {"taiko": "x.......x.......", "gong": "............o..."}},
 "cathedral": {
  "soft": {"tom_low": "x...............", "triangle": "........,......."}, "mid": {"tom_low": "x.......o.......", "tom": "............o...", "riq": "....o.......o..."},
  "full": {"tom_low": "x.......x...o...", "tom": "....o..o....o.o.", "riq": "o...x...o...x...", "side": "..,,o.,,..,,o.,,"}, "big": {"taiko": "x.......x.......", "bass_drum": "x.......o......."}},
 "verbunk": {
  "soft": {"bass_drum": "o.......o.......", "tek": "....o.......o..."}, "mid": {"bass_drum": "x.......x.......", "tek": "..o...o...o...o.", "stick": "....o.......o..."},
  "full": {"bass_drum": "x...x...x...x...", "tek": "..x...x...x...xo", "clap": "............x.x.", "riq": "..o...o...o...o.", "stick": "x...x...x..,x..."}, "big": {"taiko": "x.......x...x...", "tom": "....o.....o.o.o."}},
 "estampie": {
  "soft": {"tom_low": "x.....o.....", "tek": "....o.....o."}, "mid": {"tom_low": "x.....x.....", "tek": "....x...o.x.", "riq": "o...o.o...o."},
  "full": {"tom_low": "x...o.x...o.", "tek": "..o.x...o.x.", "riq": "x.,.x.x.,.x.", "side": "o.,,o.o.,,o.", "clap": "......x....."}, "big": {"taiko": "x.....x.....", "tom": "....o...o.o."}},
 # Two beats in the low drum against three in the castanets.
 "chaabi": {
  "soft": {"dum": "x.....o.....", "castanet": "....o...o..."}, "mid": {"dum": "x.....x.....", "tek": "....x.....x.", "castanet": "o.,.o.,.o.,."},
  "full": {"dum": "x.....x..x..", "tek": "..o.x...o.x.", "castanet": "x.,ox.,ox.,o", "riq": "o...o...o...", "clap": "....x.....x."}, "big": {"taiko": "x.....x.....", "tom": "....o...o.oo"}}
}
## The rock kit of the Information age.
const ROCK = {JOURNEY: {"r_kick": "x.....x.x.......", "r_snare": "....x.......x...", "r_hat": "o.o.o.o.o.o.o.o."}, DANCE: {"r_kick": "x..x..x...x.....", "r_snare": "....x.......x..,", "r_hat": "o,o,o,o,o,o,o,o,"}, TRIUMPH: {"r_kick": "x.....x.x.x.....", "r_snare": "....x.......x...", "r_hat": "x.o.x.o.x.o.x.o."}}
## Electronic drums, by age: a pulse under the orchestra, a full kit beside it, then one that takes its place.
const ELECTRIC = {
 JOURNEY: [{"f_kick": "o.......o.......", "f_hat": "..,...,...,...,."}, {"f_kick": "x.....x...x.....", "f_snare": "....x.......x...", "f_hat": "o.,.o.,.o.,.o.,,"}, {"f_kick": "x.....x...x..o..", "f_snare": "....x.......x..,", "f_hat": "o,,,o,,,o,,,o,,,", "f_open": "......o.......o.", "glitch": "...........,...."}],
 DANCE: [{"f_kick": "o...o...o...o...", "f_hat": "..o...o...o...o."}, {"f_kick": "x...x...x...x...", "e_clap": "....x.......x...", "f_hat": "..o...o...o...o."}, {"f_kick": "x...x...x...x..o", "e_clap": "....x.......x...", "f_snare": "....o.......o...", "f_hat": ",,o,,,o,,,o,,,o,", "f_open": "..x...x...x...x.", "glitch": ".......,......,."}],
 TRIUMPH: [{"f_kick": "o.......o.......", "f_hat": "o...o...o...o..."}, {"f_kick": "x.....x.x.....x.", "f_snare": "....x.......x...", "f_hat": "o.o.o.o.o.o.o.o."}, {"f_kick": "x.....x...x...o.", "f_snare": "........x.......", "f_hat": "o,o,o,o,o,o,o,o,", "f_open": "....o.......o...", "f_tom": "............,.oo"}],
 ANSWER: [{}, {"f_kick": "o.......o.......", "f_hat": "..,...,...,...,."}, {"f_kick": "x.....o.x.......", "f_snare": "............o...", "f_hat": "o.,.o.,.o.,.o.,."}],
 THEME: [{}, {}, {"f_kick": "o.......o.......", "f_hat": "..,...,...,...,."}]}
## What is played by electricity. From the Planetary age the older instruments give way to it, except where they carry the tune.
const WIRED = ["supersaw", "neon", "sub", "reese", "acid", "pulse", "fm_bell", "shimmer", "vowel", "synth_pad", "synth_glass", "synth_bass", "synth_pluck", "synth_lead", "synth_voice", "choir", "f_kick", "f_snare", "f_hat", "f_open", "f_tom", "glitch", "zap", "impact", "riser", "e_clap"]
const YIELD = [0.0, -1.0, -5.0, -8.0]
## Where each instrument sits, from the far left to the far right.
const SEATS = {
 "violins": 0, "violins2": 1, "violas": 3, "celli": 3, "basses": 4, "violin": 1, "viola": 3, "cello": 3, "contrabass": 3, "fiddle": 1, "erhu": 1, "morin": 3, "harp": 0, "lyre": 1, "oud": 3, "guitar": 3, "flute": 1, "piccolo": 1, "oboe": 3, "duduk": 3, "english_horn": 3, "clarinet": 1, "bassoon": 3,
 "horn": 1, "trumpet": 3, "trombone": 4, "tuba": 4, "brass": 3, "celesta": 0, "glockenspiel": 0, "xylophone": 4, "marimba": 4, "synth_glass": 4, "synth_pluck": 0, "pizzicato": 3, "spiccato": 1, "tremolo": 1, "harpsichord": 1,
 "clean_guitar": 1, "muted_guitar": 1, "lead_guitar": 3, "power_guitar": 4, "e_piano": 0, "rock_organ": 3, "r_hat": 3, "r_crash": 1, "pulse": 0, "acid": 3, "fm_bell": 4, "shimmer": 1, "vowel": 3, "f_hat": 3, "f_open": 1, "glitch": 4, "zap": 0, "tek": 3, "ka": 1, "riq": 4, "zill": 0, "tom": 1, "e_hat": 3, "e_open": 1, "crash": 1, "triangle": 4, "snare": 1
}
## The lowest and highest notes recorded of each instrument (tools/band.py).
const REACH = {"clean_guitar": [40, 86], "muted_guitar": [38, 74], "lead_guitar": [50, 90], "power_guitar": [36, 60], "e_bass": [26, 57], "e_piano": [40, 88], "rock_organ": [40, 84], "ney": [57, 88], "flute": [60, 94], "recorder": [60, 91], "shakuhachi": [55, 88], "panflute": [57, 88], "ocarina": [60, 88], "whistle": [67, 96], "piccolo": [74, 103], "oboe": [58, 88], "english_horn": [52, 80], "duduk": [50, 81], "shawm": [55, 86], "clarinet": [50, 88], "bassoon": [34, 70], "bagpipe": [50, 81], "reedpipe": [43, 79], "didgeridoo": [26, 45], "conch": [41, 67], "trumpet": [54, 86], "horn": [38, 77], "trombone": [36, 70], "tuba": [26, 55], "brass": [40, 82], "violin": [55, 96], "viola": [48, 81], "cello": [36, 72], "contrabass": [28, 55], "fiddle": [48, 88], "erhu": [55, 88], "morin": [40, 76], "violins": [55, 96], "violins2": [55, 91], "violas": [48, 81], "celli": [36, 70], "basses": [24, 55], "spiccato": [36, 91], "tremolo": [40, 91], "pizzicato": [31, 91], "harp": [28, 98], "lyre": [40, 86], "oud": [38, 79], "guitar": [40, 84], "mandolin": [50, 90], "sitar": [43, 82], "koto": [43, 88], "guzheng": [40, 91], "shamisen": [45, 84], "pipa": [45, 88], "dulcimer": [45, 93], "harpsichord": [36, 88], "piano": [28, 100], "kalimba": [50, 91], "marimba": [38, 88], "xylophone": [60, 98], "celesta": [60, 103], "glockenspiel": [72, 105], "gamelan": [45, 91], "bell": [53, 79], "gongs": [36, 60], "steel_guitar": [40, 84], "hawaiian": [45, 84], "banjo": [48, 86], "upright": [26, 55], "timpani": [36, 57], "organ": [31, 91], "harmonium": [40, 84], "accordion": [48, 88], "choir": [41, 84], "oohs": [45, 84], "voice": [52, 84], "throat": [31, 50], "synth_pad": [36, 84], "synth_glass": [48, 90], "synth_bass": [24, 55], "synth_pluck": [48, 96], "synth_lead": [52, 91], "synth_voice": [48, 84], "supersaw": [43, 91], "neon": [48, 96], "sub": [24, 48], "reese": [26, 56], "acid": [30, 72], "pulse": [48, 102], "fm_bell": [55, 103], "shimmer": [43, 85], "vowel": [43, 79]}
## How far each seat is to the side. The panner folds the far side into the near one, so the outer seats play a little softer to stay as loud.
const PANS = [-0.43, -0.18, 0.0, 0.18, 0.43]
const EASE = [-3.1, -1.4, 0.0, -1.4, -3.1]
## Seconds a note takes to fall silent once it is let go.
const TAILS = {"violins": 0.5, "violins2": 0.5, "violas": 0.5, "celli": 0.5, "basses": 0.4, "choir": 0.8, "oohs": 0.8, "synth_pad": 1.4, "synth_glass": 1.4, "harp": 0.6, "lyre": 0.6, "bell": 2.0, "gongs": 2.0, "tremolo": 0.5, "reedpipe": 0.4, "synth_lead": 0.35, "synth_voice": 0.7, "lead_guitar": 0.25, "power_guitar": 0.2, "e_bass": 0.12, "clean_guitar": 0.5, "e_piano": 0.5, "shimmer": 1.6, "supersaw": 0.3, "vowel": 0.7, "neon": 0.25, "sub": 0.12, "reese": 0.15}


## The hall the band plays in: a bus with reverberation, and one for each seat that leads into it.
static func hall():
 if AudioServer.get_bus_index("Anthem") >= 0: return
 AudioServer.add_bus()
 var id = AudioServer.bus_count - 1
 AudioServer.set_bus_name(id, "Anthem")
 var room = AudioEffectReverb.new()
 room.room_size = 0.82
 room.damping = 0.45
 room.spread = 1.0
 room.hipass = 0.12
 room.predelay_msec = 28.0
 room.predelay_feedback = 0.0
 room.dry = 0.9
 room.wet = 0.24
 AudioServer.add_bus_effect(id, room)
 var guard = AudioEffectHardLimiter.new()
 guard.ceiling_db = -1.0
 AudioServer.add_bus_effect(id, guard)
 for i in PANS.size():
  AudioServer.add_bus()
  id = AudioServer.bus_count - 1
  AudioServer.set_bus_name(id, "Seat%d" % i)
  AudioServer.set_bus_send(id, "Anthem")
  var pan = AudioEffectPanner.new()
  pan.pan = PANS[i]
  AudioServer.add_bus_effect(id, pan)

## The book has a row for this people.
static func has(key): return BOOK.has(key)

## What is asked of the band: whose theme, in which age, and how loud (0 to 1). Nobody's is silence.
var asked = ["", 0]
var loud = 1.0
var level = 0.0
## What the clock is playing. Only the clock's thread touches these.
var playing = ["", 0]
var notes = []
var length = 1.0
var place = 0.0
var cursor = 0
var clock = 0.0
var ringing = []
var places = {}
var packs = {}
var benches = []
var order = null
var gate = Mutex.new()
var worker
var done = false
## Below the older tunes, so that the loudest bars of the triumph have room.
const TRIM = -5.0

func _ready():
 hall()
 AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Anthem"), -60.0)
 for i in PANS.size():
  var p = AudioStreamPlayer.new()
  p.stream = AudioStreamPolyphonic.new()
  p.stream.polyphony = 64
  p.bus = "Seat%d" % i
  p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
  add_child(p)
  p.play()
  benches.append(p.get_stream_playback())
 if not OS.has_feature("web") or OS.has_feature("threads"):
  worker = Thread.new()
  worker.start(keep_time)

func _exit_tree():
 done = true
 if worker: worker.wait_to_finish()
 worker = null
 benches.clear()

## Ask for a theme; asking again for the same one costs nothing. A new age is written anew and goes on from the same place.
func cue(key, in_age): asked = [key, in_age]

func _process(delta):
 var same = asked[0] == playing[0]
 level = move_toward(level, loud if same and asked[0] else 0.0, delta * (0.5 if same else 1.2))
 AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Anthem"), linear_to_db(maxf(level, 0.0005)))
 if asked != playing and (same or level < 0.01):
  gate.lock()
  order = asked.duplicate()
  gate.unlock()
 if not worker: step(minf(delta, 0.2))

func keep_time():
 var then = Time.get_ticks_usec()
 while not done:
  var now = Time.get_ticks_usec()
  step(minf((now - then) / 1000000.0, 0.2))
  then = now
  OS.delay_usec(4000 if notes else 40000)

func step(delta):
 gate.lock()
 var fresh = order
 order = null
 gate.unlock()
 if fresh and fresh != playing: turn_to(fresh)
 clock += delta
 if notes:
  place += delta
  while notes[cursor][0] <= place:
   strike(notes[cursor])
   cursor += 1
   if cursor == notes.size():
    cursor = 0
    place -= length
 for i in range(ringing.size() - 1, -1, -1): if not ring(ringing[i]): ringing.remove_at(i)

## Take up another theme or another age. A people's theme goes on where it was left; a first meeting opens with the tune itself.
func turn_to(fresh):
 if fresh[0] != playing[0]:
  places[playing[0]] = place
  for v in ringing: v[3] = minf(v[3], clock - v[2])
 else:
  # A new age: what sounds now melts away while the long notes of the new writing come in under it.
  for v in ringing:
   if v[3] > clock - v[2] + 0.4:
    v[3] = clock - v[2]
    v[4] = 2.0
 var song = compose(fresh[0], fresh[1]) if fresh[0] else {"notes": [], "length": 1.0, "section": 0.0}
 for n in song.notes: if not packs.has(n[2]) and not (packs.has("kit") and packs.kit.has(n[2])):
  var who = n[2] if ResourceLoader.exists("res://audio/band/%s.res" % n[2]) else "kit"
  packs[who] = load("res://audio/band/%s.res" % who).get_meta("notes")
 if fresh[0] != playing[0]: place = places.get(fresh[0], 0.0 if fresh[0] == "HEXODUS" else song.section * 0.97)
 notes = song.notes
 length = song.length
 cursor = 0
 while cursor < notes.size() and notes[cursor][0] < place: cursor += 1
 if cursor == notes.size():
  cursor = 0
  place -= length
 if fresh[0] == playing[0]:
  for n in notes:
   var left = n[0] + n[1] - place
   if n[0] < place and left > 0.7:
    var late = n.duplicate()
    late[1] = left
    late[6] = minf(1.5, left)
    strike(late)
 playing = fresh

func strike(n):
 var seat = SEATS.get(n[2], 2)
 var bench = benches[seat]
 if packs.get("kit", {}).has(n[2]):
  var k = packs.kit[n[2]]
  bench.play_stream(k[0], 0.0, n[4] + k[1] + TRIM + EASE[seat], 1.0, AudioServer.PLAYBACK_TYPE_STREAM)
  return
 var pack = packs[n[2]]
 var near = -99
 for m in pack: if absf(m - n[3]) < absf(near - n[3]): near = m
 var rate = pow(2.0, (n[3] - near) / 12.0)
 var db = n[4] + TRIM + EASE[seat]
 var id = bench.play_stream(pack[near], 0.0, db + (-20.0 if n[6] else 0.0), rate * pow(2.0, n[5] / 12.0), AudioServer.PLAYBACK_TYPE_STREAM)
 if id != AudioStreamPlaybackPolyphonic.INVALID_ID: ringing.append([bench, id, clock, n[1], n[7], db, n[6], n[5], rate])

## Shape a sounding note: let it swell in, slide into tune and die away. False once it is silent.
func ring(v):
 var t = clock - v[2]
 if not v[0].is_stream_playing(v[1]): return false
 if t > v[3] + v[4]:
  v[0].stop_stream(v[1])
  return false
 if t > v[3]: v[0].set_stream_volume(v[1], v[5] + 40.0 * log(maxf(1.0 - (t - v[3]) / v[4], 0.01)) / log(10.0))
 elif v[6] > 0.0:
  v[0].set_stream_volume(v[1], v[5] + linear_to_db(lerpf(0.1, 1.0, minf(t / v[6], 1.0))))
  if t > v[6]: v[6] = 0.0
 if v[7] != 0.0:
  if t > 0.1: v[7] = 0.0
  v[0].set_stream_pitch_scale(v[1], v[8] * pow(2.0, v[7] * (1.0 - minf(t / 0.09, 1.0)) / 12.0))
 return true

var row = {}
var age = 0
var leading = false
## Beats in threes: the second half of a beat comes late, and quick notes go three to a beat instead of four.
var swung = false
var fine = 4
func half(q): return q * 0.5 + (1.0 / 6.0 if swung and q % 2 else 0.0)

var part = ""
## Where the section now being written begins, in beats, what follows it, and whether it has been heard before in this cycle.
var spot = 0.0
var after = 0
var again = false
var beat = 0.7
var bar = 4.0
var out = []
var tunes = {}
var chords = []
var dice = RandomNumberGenerator.new()

## The whole cycle for one people in one age: {length, notes: [[second, seconds, instrument, note, dB, slide, swell in, tail]]}, in order of time.
func compose(key, in_age):
 row = BOOK[key]
 age = in_age
 bar = float(row.beats)
 swung = row.get("swing", false)
 fine = 3 if swung else 4
 beat = 60.0 / row.bpm
 out = []
 chords = []
 tunes = {"a": read(row.a), "b": read(row.b)}
 var melodies = []
 for s in 8: melodies.append(melody(s))
 for s in 8: chords.append(harmony(s, melodies[s]))
 # Quick tunes pass through the theme and the answer a second time, with the voices exchanged, so that every cycle lasts about three minutes.
 var order_of = [DAWN, THEME, ANSWER, JOURNEY, STILL, DANCE, TRIUMPH, RETURN]
 if 64.0 * bar * beat < 150.0: order_of = [DAWN, THEME, ANSWER, JOURNEY, STILL, THEME, DANCE, ANSWER, TRIUMPH, RETURN]
 if 80.0 * bar * beat < 150.0: order_of = [DAWN, THEME, ANSWER, JOURNEY, THEME, STILL, ANSWER, JOURNEY, DANCE, THEME, TRIUMPH, RETURN]
 # The main theme goes its own way, through the ages from section to section.
 if row.has("order"): order_of = row.order
 var met = []
 for i in order_of.size():
  var s = order_of[i]
  spot = i * 8.0 * bar
  after = order_of[(i + 1) % order_of.size()]
  again = s in met
  met.append(s)
  if not row.has("ages"):
   write(s, melodies[s], hash(key) + i * 977)
   continue
  # Every two bars may have an age of their own: notes stop where their age does, and long ones of the next age come in there.
  var q = 0
  while q < 4:
   var upto = q + 1
   while upto < 4 and row.ages[i * 4 + upto] == row.ages[i * 4 + q]: upto += 1
   age = int(row.ages[i * 4 + q])
   var kept = out
   out = []
   write(s, melodies[s], hash(key) + i * 977)
   var from = (spot + q * 2.0 * bar) * beat
   var to = (spot + upto * 2.0 * bar) * beat
   for n in out:
    if n[0] < from - 0.03:
     var left = n[0] + n[1] - from
     if left < 0.5: continue
     n[0] = from
     n[1] = left
     n[6] = maxf(n[6], 0.2)
    if n[0] >= to - 0.03: continue
    n[1] = minf(n[1], to - n[0])
    kept.append(n)
   out = kept
   q = upto
  if row.has("rise"): rise(s)
 var whole = order_of.size() * 8.0 * bar * beat
 for n in out: n[0] = fposmod(n[0], whole)
 out.sort_custom(func(x, y): return x[0] < y[0])
 return {"length": whole, "notes": out, "section": 8.0 * bar * beat, "order": order_of}

## The opening of the main theme, as a film opens: out of near silence the whole orchestra gathers under the lone voice, and breaks as the tune arrives.
func rise(s):
 part = ""
 leading = true
 var list = chords[s]
 var home = within(row.root, 28, 39)
 if s == DAWN:
  for b in range(1, 8):
   var c = list[b * slots()]
   var grow = (b - 1) / 6.0
   put(s, b * bar, bar, "basses", home, lerpf(-20.0, -7.0, grow), 0.0, 1.2)
   put(s, b * bar, bar, "celli", home + (12 if b < 4 else 19), lerpf(-20.0, -9.0, grow), 0.0, 1.0)
   if b > 2: for t in 3: put(s, b * bar, bar, "tremolo", within(c[1][t], 57, 68) + (12 if b > 5 else 0), lerpf(-22.0, -8.0, (b - 3) / 4.0), 0.0, 1.0)
   if b > 4: for t in 3: put(s, b * bar, bar, "choir", within(c[1][t], 55, 66), lerpf(-14.0, -7.0, (b - 5) / 2.0), 0.0, 0.8)
   if b > 5: for t in [0, 2]: put(s, b * bar, bar, "horn", within(c[1][t], 50, 61), lerpf(-10.0, -5.0, b - 6.0), 0.0, 1.0)
   # The great drums come closer, twice as often in every bar.
   if b > 3: for i in int(pow(2, b - 4)): hit(s, b * bar + i * bar / pow(2, b - 4), "taiko", lerpf(-14.0, -3.0, (b - 4 + i / pow(2, b - 4)) / 4.0))
  for i in 32: put(s, 6.0 * bar + i * bar / 16.0, 0.3, "timpani", within(row.root, 38, 49), lerpf(-22.0, -5.0, i / 31.0))
  for i in 16: hit(s, 7.0 * bar + i * bar / 16.0, "snare", lerpf(-20.0, -6.0, i / 15.0))
  hit(s, 8.0 * bar - 4.2 / beat, "riser", -6)
  hit(s, 8.0 * bar - 3.0 / beat, "swell", -5)
  for i in 14: put(s, 8.0 * bar - 1.4 + i * 0.1, 0.5, "harp", within(row.root, 45, 56) + [0, 7, 12][i % 3] + 12 * floori(i / 3.0), -13 + i * 0.6)
 if s == THEME:
  for w in [["impact", -3], ["crash", -4], ["gong", -7], ["taiko", 0], ["bass_drum", -2]]: hit(s, 0, w[0], w[1])
  put(s, 0, 2.0, "timpani", within(row.root, 38, 49), -1)
  put(s, 0, 4.0, "bell", within(row.root, 57, 68), -8)
 leading = false

## One section in the age at hand: every part this age has writes its notes.
func write(s, tune, luck):
 dice.seed = luck
 leading = true
 sing(s, tune)
 leading = false
 for p in [["bass", MESO, bass], ["drums", NEO, drums], ["pads", COPPER, pads], ["broken", HIGH, broken], ["brass", INDUSTRY, brass], ["amps", INFO, amps], ["colour", INFO, colour], ["", INFO, machines]]:
  part = p[0]
  if age >= p[1]: p[2].call(s)
 part = "counter"
 if age >= MODERN: counter(s, tune)

## A tune as [[beat, beats, degree counted from 0, half steps off]].
func read(text):
 var line = []
 var at = 0.0
 for word in text.split(" ", false):
  if word == "|": continue
  var long = 1.0
  var deg = -99 if word[0] == "-" else int(word[0]) - 1
  var off = 0
  for c in word.substr(1):
   match c:
    "'": deg += 7
    ",": deg -= 7
    "#": off += 1
    "b": off -= 1
    "w": long = 4.0
    "h": long = 2.0
    "e": long = 0.5
    "s": long = 0.25
    "t": long = 1.0 / 3.0
    "d": long = 2.0 / 3.0
    ".": long *= 1.5
  if deg > -50: line.append([at, long, deg, off])
  at += long
 return line

func regions(s):
 var m = MODES[row.mode]
 var kind = "major" if m[2] == 4 and m[1] == 2 else ("minor" if m[1] == 2 else ("phrygian" if m[2] == 3 else "dark"))
 return row.get("keys", KEYS[kind]).get(s, [[0, 0, ""]])

## The key at a bar: [home note, scale].
func key_at(s, b):
 var k = [0, 0, ""]
 for r in regions(s): if b >= r[0]: k = r
 return [row.root + k[1], MODES[k[2] if k[2] else row.mode]]

func pitch(k, deg, off = 0): return k[0] + 12 * floori(deg / 7.0) + k[1][posmod(deg, 7)] + off

## The melody of a section as [[beat, beats, note, who, degree]], sounding notes with the home note as its lowest register.
func melody(s):
 var line = []
 for l in LINES[s]:
  for n in tunes[l[0]]:
   if n[0] < l[1] * bar - 0.01 or n[0] > l[2] * bar - 0.01: continue
   var at = l[3] * bar + (n[0] - l[1] * bar) * l[4]
   line.append([at, n[1] * l[4], pitch(key_at(s, at / bar), n[2], n[3]), l[5], n[2]])
 return line

func slots(): return 2 if row.beats == 4 else 1

## Chords for a section, one for each half bar (each bar where the bar has not four beats), chosen to fit the tune and to move well: [[degree, triad notes, key]].
func harmony(s, tune):
 var count = 8 * slots()
 var span = bar / slots()
 var table = []
 var paths = []
 for i in count:
  var k = key_at(s, i * span / bar)
  var fresh = {}
  var trail = {}
  for d in 7:
   var tri = [pitch(k, d), pitch(k, d + 2), pitch(k, d + 4)]
   if tri[2] - tri[0] != 7: continue
   var score = 0.35 if d == 0 else 0.0
   for n in tune:
    var over = minf(n[0] + n[1], (i + 1) * span) - maxf(n[0], i * span)
    if over <= 0.01: continue
    if n[0] <= i * span + 0.01: over *= 1.5
    var fit = -0.35
    for t in tri:
     var gap = posmod(n[2] - t, 12)
     if gap == 0:
      fit = 1.0
      break
     if gap == 1: fit = -1.2
     elif gap == 11 and fit > -1.0: fit = -0.8
    score += over * fit
   if i == 0 and d == 0: score += 1.0
   if i == count - 1 and d == 0: score += 1.2
   if i == count - 2 and d in [4, 1, 6]: score += 0.5
   var best = 0.0
   var from = -1
   if i > 0:
    best = -999.0
    for e in paths[i - 1]:
     var w = paths[i - 1][e]
     if e == d: w += 0.5 if i % slots() else -0.6
     elif posmod(d - e, 7) in [3, 4]: w += 0.25
     elif posmod(d - e, 7) in [1, 6]: w += 0.15
     if w > best:
      best = w
      from = e
   fresh[d] = best + score
   trail[d] = from
  paths.append(fresh)
  table.append(trail)
 var d = paths[-1].keys().reduce(func(x, y): return x if paths[-1][x] >= paths[-1][y] else y)
 var found = []
 for i in range(count - 1, -1, -1):
  var k = key_at(s, i * span / bar)
  found.push_front([d, [pitch(k, d), pitch(k, d + 2), pitch(k, d + 4)], k])
  d = table[i][d]
 return found

## The seventh and ninth of a chord, where they sound well; -1 where they do not. The sharp seventh is kept for the still section.
func seventh(c, s):
 var up = pitch(c[2], c[0] + 6) - c[1][0]
 return c[1][0] + up if up == 10 or (s == STILL and up == 11 and c[1][1] - c[1][0] == 4) else -1
func ninth(c): return c[1][0] + 14 if pitch(c[2], c[0] + 8) - c[1][0] == 14 and c[1][1] - c[1][0] == 4 else -1

## Whether the part now being written rests in this bar. In every other age the harp and the arpeggio change places.
func resting(s, b):
 if age < MESO or (s == THEME and row.has("rise")): return false
 var who = part
 if age >= INFO and age % 2 == 0: who = {"broken": "arp", "arp": "broken"}.get(part, part)
 var turn = TURNS.get(who, {}).get(s, "")
 return turn != "" and turn[clampi(int(b + 0.001), 0, 7)] == "0"

## Put a note down. at and long in beats from the start of the section.
func put(s, at, long, who, note, db, slide = 0.0, rise = 0.0):
 if not leading and resting(s, at / bar): return
 var t = clampf(at / (8.0 * bar), 0.0, 1.0)
 if REACH.has(who) and not leading: note = within(note, REACH[who][0] - 4, REACH[who][1] + 4)
 var shape = row.get("swell", SWELL)[s]
 db += lerpf(shape[0], shape[1], t)
 if age > INFO and not leading and not (who in WIRED): db += YIELD[age - INFO]
 var sway = dice.randfn(0.0, 0.006) if at > 0.01 else 0.0
 out.append([(spot + at) * beat + clampf(sway, -0.012, 0.012), long * beat, who, float(note), db, slide, rise, TAILS.get(who, 0.16)])

func hit(s, at, who, db): put(s, at, 0.0, who, 0.0, db)

## Bring a note within an instrument's comfortable reach.
func within(note, low, high):
 while note < low: note += 12
 while note > high: note -= 12
 return note

## Who carries the tune: [instrument, half steps, dB, first bar, last bar].
func voices(who, s):
 var solo = row.solo
 var two = row.second
 match who:
  "solo":
   if s == RETURN: return [[solo, 12, 0, 0, 8]] + ([["celli", -12, -6, 0, 8]] if age >= INDUSTRY else [])
   if s == DAWN: return [[solo, 12, 0, 0, 8]] + ([["fm_bell", 24, -13, 0 if age > INFO else 4, 8]] if age >= INFO else [])
   if age >= GALAXY: return [[solo, 12, 1, 0, 4], ["neon", 12, 0, 4, 8], [solo, 12, -5, 4, 8], ["fm_bell", 24, -13, 0, 8]]
   if age >= STAR: return [[solo, 12, 1, 0, 8], ["neon", 0, -5, 4, 8], ["fm_bell", 24, -14, 4, 8]]
   if age >= INFO: return [[solo, 12, 1, 0, 8], ["oboe", 12, -9, 4, 8], ["violins", 12, -6, 4, 8]]
   if age >= MODERN: return [[solo, 12, 0, 0, 8], ["violin", 12, -7, 4, 8]]
   return [[solo, 12, 0, 0, 8]]
  "echo":
   if age >= GALAXY: return [["vowel", 0, -2, 0, 8], ["neon", 0, -10, 0, 8]]
   if age >= STAR: return [["neon", 0, -5, 0, 4], [two, 0, -4, 4, 8]]
   if age >= INFO: return [["horn", 0, -5, 0, 4], [two, 0, -4, 4, 8]]
   return [[two if age >= COPPER else solo, 0, -4, 0, 8]]
  "second":
   if age < COPPER: return [[solo, 12 if age % 2 == 0 else 0, 0, 0, 8]]
   if age >= GALAXY: return [["vowel", 0, 0, 0, 4], [two, 0, -4, 0, 4], ["supersaw", 0, -1, 4, 8], ["neon", 12, -3, 4, 8]]
   if age >= STAR: return [[two, 0, 1, 0, 4], ["fm_bell", 24, -11, 0, 4], ["neon", 0, 0, 4, 8], ["violins", 12, -3, 4, 8]]
   if age >= INFO: return [[two, 0, 1, 0, 4], ["clarinet", 12, -8, 0, 4], ["violins", 12, -2, 4, 8], [two, 0, -4, 4, 8], ["flute", 24, -12, 4, 8]]
   if age >= INDUSTRY: return [[two, 0, 0, 0, 8], ["violins", 12, -4, 4, 8]]
   return [[two, 0, 0, 0, 8], [solo, 12, -4, 4, 8]]
  "march":
   if age >= GALAXY: return [["neon", 0, 1, 0, 8], ["supersaw", 12, -3, 4, 8], [solo, 12, -4, 4, 8]]
   if age >= STAR: return [["neon", 0, 1, 0, 8], ["celli", -12, -1, 0, 4], ["violins", 12, -2, 4, 8], [solo, 12, -3, 4, 8]]
   if age >= INFO: return [["celli", -12, 1, 0, 4], ["horn", 0, -1, 0, 4], ["violins", 12, 0, 4, 8], ["lead_guitar", 0, 0, 4, 8], [solo, 12, -4, 4, 8]] + ([["neon", 0, -5, 0, 8]] if age >= PLANET else [])
   if age >= INDUSTRY: return [["celli", -12, 1, 0, 4], ["horn", 0, -3, 0, 4], ["violins", 12, 0, 4, 8], [solo, 12, -4, 4, 8]]
   if age >= EARLY: return [[row.bow, 0, 0, 0, 8], [solo, 12, -3, 4, 8]]
   if age >= COPPER: return [[solo, 12, 0, 0, 8], [two, 0, -5, 4, 8]]
   return [[solo, 0, 1, 0, 4], [solo, 12, 0, 4, 8]]
  "still":
   if age >= GALAXY: return [["vowel", 0, 5, 0, 8], ["fm_bell", 24, -6, 0, 8], [solo, 12, -3, 4, 8]]
   if age >= PLANET: return [[solo, 0, 1, 0, 8], ["fm_bell", 24, -10, 0, 8]] + ([["vowel", 0, -5, 4, 8]] if age >= STAR else [])
   if age >= INDUSTRY: return [["english_horn", 0, 1, 0, 4], ["cello", 0, 0, 4, 8], ["fm_bell" if age >= INFO else "celesta", 24, -13, 4, 8]]
   if age >= EARLY: return [[two, 0, 1, 0, 8]]
   return [[solo, 0, 1, 0, 8]]
  "dance":
   if age >= STAR: return [["neon", 0, 0, 0, 8], [row.pluck, 0, -1, 0, 8], ["pulse", 24, -7, 0, 8], [solo, 12, -2, 2, 8]] + ([["supersaw", 12, -5, 4, 8]] if age >= GALAXY else [])
   if age >= PLANET: return [[row.pluck, 0, 0, 0, 8], ["pulse", 12, -3, 0, 8], [solo, 12, -2, 2, 8], ["violins", 12, -4, 4, 8]]
   if age >= INFO: return [[row.pluck, 0, 0, 0, 8], ["pizzicato", 12, -6, 0, 8], [solo, 12, -3, 2, 8], ["xylophone", 24, -14, 4, 8], ["violins", 12, -4, 4, 8]]
   if age >= HIGH: return [[row.pluck, 0, 0, 0, 8], [solo, 12, -2, 2, 8]] + ([["violin", 12, -5, 4, 8]] if age >= MODERN else [])
   if age >= COPPER: return [[row.old, 12, -2, 0, 8], [solo, 12, 0, 0, 8]]
   return [[solo, 12, 0, 0, 8]]
  "all":
   if age >= GALAXY: return [["supersaw", 12, 1, 0, 8], ["neon", 0, -1, 0, 8], ["choir", 0, 0, 0, 8], ["violins", 12, -2, 4, 8], [solo, 12, -3, 0, 8]]
   if age >= STAR: return [["supersaw", 12, 2, 0, 8], ["violins", 12, 1, 0, 8], ["neon", 0, 0, 0, 8], ["trumpet", 0, -5, 4, 8], [solo, 12, -4, 0, 8]]
   if age >= INFO: return [["violins", 12, 3, 0, 8], ["violins2", 0, 1, 0, 8], ["trumpet", 0, -4, 0, 8], ["lead_guitar", 0, 1, 0, 8], [solo, 12, -4, 0, 4], ["flute", 24, -9, 4, 8], ["violins", 24, -6, 4, 8], ["horn", 0, -5, 4, 8]] + ([["neon", 0, -4, 0, 8]] if age >= PLANET else [])
   if age >= INDUSTRY: return [["violins", 12, 3, 0, 8], ["trumpet", 0, -3, 4, 8], [solo, 12, -2, 0, 8], ["violins2", 0, -3, 0, 8]]
   if age >= EARLY: return [[solo, 12, 1, 0, 8], [two, 0, -1, 0, 8], [row.bow, 0, -4, 4, 8]] + ([["violins", 12, -3, 0, 8]] if age >= MODERN else [])
   if age >= COPPER: return [[solo, 12, 1, 0, 8], [two, 0, -3, 0, 8]]
   return [[solo, 12, 2, 0, 8]]
 return []

## The tune, sung. Every people's own voices ornament it in their way; the orchestra plays it plain.
func sing(s, tune):
 for role in tune.map(func(n): return n[3]).reduce(func(l, w): return l if w in l else l + [w], []):
  if s == THEME and row.has("rise"): role = "all"
  for v in (voices({"solo": "second", "second": "solo"}.get(role, role), {THEME: ANSWER, ANSWER: THEME}.get(s, s)) if again else voices(role, s)):
   var own = v[0] in [row.solo, row.second, row.pluck, row.old, row.bow, "voice", "violin", "cello"]
   var mine = tune.filter(func(n): return (n[3] == role or role == "all") and n[0] >= v[3] * bar - 0.01 and n[0] < v[4] * bar - 0.01)
   # A tune too high or too low for its player moves whole octaves.
   var top = mine.map(func(n): return n[2]).max() if mine else 0
   var under = mine.map(func(n): return n[2]).min() if mine else 0
   while top + v[1] > REACH[v[0]][1] + 3: v[1] -= 12
   while under + v[1] < REACH[v[0]][0] - 3: v[1] += 12
   var luck = RandomNumberGenerator.new()
   luck.seed = hash(row.a) + s * 31
   var last = -1
   for i in mine.size():
    var n = mine[i]
    var note = n[2] + v[1]
    var next = mine[i + 1] if i + 1 < mine.size() else null
    # Louder on the beat and toward the top of the phrase, a breath before a leap or a new phrase.
    var db = v[2] + (0.8 if fmod(n[0], bar) < 0.01 else (0.0 if fmod(n[0], 1.0) < 0.01 else -1.2)) + clampf((n[2] - key_at(s, n[0] / bar)[0] - 7) * 0.12, -1.0, 1.2)
    var long = n[1] * (0.99 if n[1] < 1.9 else 0.94)
    if role == "dance" and n[1] >= 0.99:
     # The dance breaks long notes into quick ones around the same step.
     var k = key_at(s, n[0] / bar)
     var steps = int(round(n[1] * 2.0))
     var figure = [0, 0, 1, 0] if steps <= 2 else [0, 1, 0, -1, 0, 0, 1, 0]
     for j in steps:
      var q = pitch(k, n[4] + figure[j % figure.size()]) + v[1]
      put(s, n[0] + half(j), 0.48 if not swung or j % 2 == 0 else 0.31, v[0], q, db - (1.5 if j % 2 else 0.0))
     last = note
     continue
    if own and luck.randf() < 1.0: long = adorn(s, n, note, long, v[0], db, last, luck)
    else: put(s, n[0], long, v[0], note, db, 0.0, 0.05 if v[0] in ["violins", "violins2", "celli", "choir"] else 0.0)
    last = note

## One note with the ornaments of its people.
func adorn(s, n, note, long, who, db, last, luck):
 var k = key_at(s, n[0] / bar)
 var shift = note - n[2]
 var up = pitch(k, n[4] + 1) + shift
 var down = pitch(k, n[4] - 1) + shift
 var quick = 0.085 / beat
 var at = n[0]
 var slide = 0.0
 match row.grace:
  "arabic":
   if n[1] >= 1.99:
    # A turn once the note has settled, then it holds on.
    var first = 0.5 if luck.randf() < 0.6 else 1.0
    put(s, at, first, who, note, db, -0.6 if last >= 0 and note - last > 3 else 0.0)
    put(s, at + first, quick, who, up, db - 2.0)
    put(s, at + first + quick, quick, who, note, db - 1.5)
    put(s, at + first + quick * 2.0, quick, who, down, db - 2.5)
    put(s, at + first + quick * 3.0, long - first - quick * 3.0, who, note, db - 0.5)
    return long
   if n[1] >= 0.99 and luck.randf() < 0.5:
    put(s, at, quick, who, up, db - 2.0)
    at += quick
    long -= quick
   elif last >= 0 and absf(note - last) > 4: slide = -0.6 * signf(note - last)
  "slide":
   if n[1] >= 0.99 and luck.randf() < 0.6: slide = -2.0 if luck.randf() < 0.5 else -1.0
  "snap":
   if n[1] >= 0.99 and luck.randf() < 0.6:
    put(s, at, quick, who, up if luck.randf() < 0.7 else down, db - 1.5)
    at += quick
    long -= quick
  "gamaka":
   # The note is swung to from its neighbour and leans back to it on the way.
   if n[1] >= 0.99:
    var parts = 3 if n[1] < 1.9 else 5
    var each = minf(n[1] * 0.45, 1.0) / parts
    for i in parts: put(s, at + i * each, each, who, note if i % 2 == 0 else up, db - 0.8, (up - note) * (0.8 if i % 2 == 0 else -0.8) if i else 0.0)
    at += parts * each
    long -= parts * each
  "glide":
   if n[1] >= 0.99 and luck.randf() < 0.65:
    put(s, at, quick, who, down, db - 2.0)
    slide = float(down - note)
    at += quick
    long -= quick
  "cry":
   # A catch in the throat, then a fall at the end of a long note.
   if n[1] >= 0.99:
    slide = -1.0
    if luck.randf() < 0.6:
     long -= quick * 2.0
     put(s, at + long, quick * 1.6, who, down, db - 4.0, float(note - down))
  "mordent":
   if n[1] >= 0.99 and luck.randf() < 0.6:
    put(s, at, quick, who, note, db - 0.5)
    put(s, at + quick, quick, who, up if luck.randf() < 0.6 else down, db - 2.0)
    at += quick * 2.0
    long -= quick * 2.0
  "tahrir":
   # The voice breaks upward two or three times in the middle of a note.
   if n[1] >= 0.99 and luck.randf() < 0.7:
    var turns = 3 if n[1] >= 1.49 else 2
    put(s, at, long * 0.35, who, note, db)
    at += long * 0.35
    long *= 0.65
    for j in turns:
     put(s, at, quick * 0.7, who, up, db - 3.5)
     put(s, at + quick * 0.7, quick, who, note, db - 1.5)
     at += quick * 1.7
     long -= quick * 1.7
  "tremolo":
   if n[1] >= 1.49:
    var count = int(n[1] * fine)
    for i in count: put(s, at + i * 1.0 / fine, 1.0 / fine, who, note, db - (0.0 if i == 0 else 2.5 - 1.5 * i / count))
    return long
  "trill":
   if n[1] >= 1.49:
    var t = at
    while t < at + minf(long * 0.5, 1.0):
     put(s, t, quick, who, up if int(round((t - at) / quick)) % 2 == 0 else note, db - 2.0)
     t += quick
    long -= t - at
    at = t
 put(s, at, long, who, note, db, slide)
 return long

## The foundation: a drone at first, then the roots of the chords, long or walking or dancing.
func bass(s):
 var span = bar / slots()
 var list = chords[s]
 if age < COPPER:
  for r in regions(s).size():
   var from = regions(s)[r][0]
   var to = regions(s)[r + 1][0] if r + 1 < regions(s).size() else 8
   for b in range(from, to, 2): put(s, b * bar, 2.0 * bar - 0.3, row.low, within(key_at(s, b)[0], 43, 54), -7, 0.0, 0.5)
  return
 var who = row.low if age < EARLY else ("contrabass" if age < INDUSTRY else "basses")
 var low = 40 if age < EARLY else 31
 var last = -1
 for i in list.size():
  var root = within(list[i][1][0], low, low + 11)
  var fifth = root + 7
  var at = i * span
  var db = -5.0 if age < EARLY else -8.0
  if s in [DAWN, THEME, STILL, RETURN] or age < IRON:
   if root == last and i % slots(): continue
   var held = i + 1 < list.size() and i % slots() == 0 and within(list[i + 1][1][0], low, low + 11) == root
   put(s, at, span * (2.0 if held else 1.0) - 0.1, who, root, db - (2.0 if s in [DAWN, STILL] else 0.0), 0.0, 0.08)
   if age >= INDUSTRY and s != DAWN: put(s, at, span * (2.0 if held else 1.0) - 0.1, "celli", root + 12, db - 5.0, 0.0, 0.1)
  elif s == ANSWER:
   put(s, at, span * 0.75, who, root, db)
   put(s, at + span * 0.75, span * 0.23, who, fifth, db - 2.0)
  else:
   var plucked = age >= MODERN and s == DANCE or age in [INFO, PLANET]
   var mine = ("e_bass" if age in [INFO, PLANET] else "pizzicato") if plucked else who
   for q in int(span * 2.0):
    var note = root + ([0, 0, 7, 12] if s == DANCE else [0, 0, 0, 7])[q % 4]
    put(s, at + half(q), 0.4 if not swung or q % 2 == 0 else 0.3, mine, note, db - (0.0 if q % 2 == 0 else 2.5) + (1.0 if plucked else 0.0))
   if age >= INDUSTRY and s in [TRIUMPH, JOURNEY]: put(s, at, span - 0.1, "celli", root + 12, db - 4.0, 0.0, 0.1)
  last = root

## Lines of x, o and commas: strong, middling and ghost strokes. A line shares out its bar evenly; one of sixteen met by another metre is bent to fit.
func strokes(s, b, lanes, db):
 for who in lanes:
  var line = lanes[who]
  var bent = line.length() == 16 and (swung or bar != 4.0)
  for i in line.length():
   var c = line[i]
   if c == ".": continue
   var at = i * bar / line.length()
   if bent:
    at = i * 0.25
    if at >= bar: break
    if swung:
     if i % 4 == 3: continue
     at = i / 4 + (i % 4) / 3.0
   hit(s, b * bar + at, who, db + {"x": 0.0, "o": -4.0, ",": -9.0}[c] + dice.randf_range(-0.8, 0.8))

func drums(s):
 var beatings = RHYTHMS[row.drums]
 var level = {DAWN: "", THEME: "soft", ANSWER: "mid", JOURNEY: "mid", STILL: "", DANCE: "full", TRIUMPH: "full", RETURN: "soft"}[s]
 if age < COPPER and level in ["mid", "full"]: level = "soft" if s != DANCE else "mid"
 for b in 8:
  if level == "":
   if b % 2 == 0: hit(s, b * bar, beatings.soft.keys()[0], -8)
   continue
  if s == THEME and b < 2 and not again and not row.has("rise"): continue
  strokes(s, b, beatings[level], -8.0)
  if age >= IRON and age < GALAXY and s in [JOURNEY, DANCE, TRIUMPH]: strokes(s, b, beatings.big, -8.0 if s != DANCE else -10.0)
  if b % 4 == 3 and s in [ANSWER, JOURNEY, DANCE, TRIUMPH]:
   var fill = beatings.mid.keys()[1]
   for i in fine: hit(s, b * bar + bar - 1.0 + i * 1.0 / fine, fill, -10.0 + i * 1.6)
 if age >= IRON and s in [JOURNEY, DANCE]:
  # A roll into what follows.
  for i in 8: hit(s, 7.0 * bar + bar - 2.0 + i * 0.25, "taiko", -16.0 + i * 1.5)
 if age >= INDUSTRY:
  var list = chords[s]
  if s in [JOURNEY, TRIUMPH]:
   for i in list.size():
    if i % slots() == 0 or s == TRIUMPH: put(s, i * bar / slots(), 1.5, "timpani", within(list[i][1][0], 36, 55), -5 if i % slots() == 0 else -8)
  if s in [DANCE, STILL]:
   var root = within(row.root, 36, 47)
   for i in 12: put(s, 8.0 * bar - 3.0 + i * 0.25, 0.3, "timpani", root, -17.0 + i * 1.0)
  if s == TRIUMPH: for b in [0, 4]: hit(s, b * bar, "crash", -6 if b == 0 else -9)
  if s in [DANCE, ANSWER]: hit(s, 8.0 * bar - 2.9, "swell", -11)
  if s == JOURNEY: hit(s, 0, "gong", -13)
 if age == INFO and ROCK.has(s):
  for b in 8:
   strokes(s, b, ROCK[s], -8.0)
   if b % 4 == 0: hit(s, b * bar, "r_crash", -8)
   if b % 4 == 3: for i in fine: hit(s, b * bar + bar - 1.0 + i * 1.0 / fine, "r_tom", -10.0 + i)

## The harmony, a voice an age: root, fifth, third, seventh and ninth. Each voice goes to the nearest note of the next chord and holds on where it can.
func pads(s):
 var many = 1 if age < BRONZE else (2 if age < EARLY else (3 if age < LATE else (4 if age < INDUSTRY else 5)))
 var span = bar / slots()
 var spots = [57.0, 62.0, 66.0, 60.0, 69.0]
 if age >= INFO: spots = [55.0, 62.0, 67.0, 59.0, 71.0]
 var open = [[], [], [], [], []]
 var list = chords[s]
 if age < EARLY:
  # Before the bow the harmony is plucked, and struck again as it fades.
  for i in list.size():
   var tones = [within(list[i][1][0], 52, 63)] + ([within(list[i][1][2], 55, 66)] if many > 1 else [])
   for t in tones.size():
    put(s, i * span + t * 0.06, span, row.old, tones[t], -9)
    if s in [ANSWER, JOURNEY, DANCE, TRIUMPH]:
     put(s, i * span + 0.75 + t * 0.04, 0.6, row.old, tones[t], -14)
     put(s, i * span + 1.5 + t * 0.04, 0.5, row.old, tones[t], -12)
  return
 var hush = -13.0 - (1.0 if age >= INFO else 0.0)
 var steady = {DAWN: 0.0, THEME: 0.0, ANSWER: 0.0, JOURNEY: -1.0, STILL: 1.0, DANCE: -3.0, TRIUMPH: 2.0, RETURN: 0.0}[s]
 if s == DAWN and age < MODERN: return
 for i in list.size():
  var c = list[i]
  if resting(s, i * span / bar):
   open = [[], [], [], [], []]
   continue
  var tones = [c[1][0], c[1][2], c[1][1], seventh(c, s), ninth(c)]
  for v in many:
   if tones[v] < 0:
    open[v] = []
    continue
   var aim = lerpf(spots[v], open[v][0][3], 0.7) if open[v].size() else spots[v]
   var note = tones[v] + 12 * int(round((aim - tones[v]) / 12.0))
   if note < spots[v] - 8: note += 12
   if note > spots[v] + 8: note -= 12
   # Two voices never land on the same note or a half step apart.
   for w in v:
    if open[w].size() and open[w][0][8] == i and absf(open[w][0][3] - note) < 2.0: note += 12 if note < spots[v] else -12
   if open[v].size() and open[v][0][3] == note and open[v][0][8] == i - 1:
    for n in open[v]:
     n[1] += span * beat
     n[8] = i
    continue
   open[v] = []
   for who in bench(s, note, v):
    put(s, i * span, span + 0.05, who[0], note + who[1], hush + steady + who[2] - (1.5 if v >= 3 else 0.0), 0.0, 0.25 if s in [DAWN, THEME, STILL, RETURN] else 0.08)
    out[-1].append(i)
    open[v].append(out[-1])
 # In the march and the triumph the strings beat the chord in eighths beneath the held notes.
 if age >= INDUSTRY and age < STAR and s in [JOURNEY, TRIUMPH, DANCE]:
  for i in list.size():
   for q in int(span * 2.0):
    if s == DANCE and q % 2 == 0: continue
    for t in 3: put(s, i * span + half(q), 0.35, "spiccato", within(list[i][1][t], 55, 69), -17.0 + (2.0 if q == 0 else 0.0))

## Who plays a voice of the harmony, by age and height: [instrument, half steps, dB].
func bench(s, note, v):
 if age < MODERN: return [[row.bow, 0, 0]]
 if age < INDUSTRY: return [["cello" if note < 57 else ("viola" if note < 66 else "violin"), 0, 0]]
 var desk = "celli" if note < 56 else ("violas" if note < 65 else "violins2")
 if s == STILL and age >= PLANET: return [["oohs" if age < GALAXY else "choir", 0, 0]]
 if s == DAWN and age >= INFO: return [["tremolo", 12, -4], [desk, 0, -1]]
 if s == TRIUMPH and v < 3: return [[desk, 0, 0], ["horn", 0, -3]]
 return [[desk, 0, 0]]

## Broken chords on a plucked instrument: rolled, rippling or driving.
func broken(s):
 if age >= GALAXY and s in [THEME, JOURNEY, TRIUMPH]: return
 var span = bar / slots()
 var list = chords[s]
 var who = row.pluck if age < INDUSTRY or s in [ANSWER, JOURNEY] else row.harp
 if s == DANCE and age < INDUSTRY: who = row.old
 if age in [INFO, PLANET] and s in [ANSWER, JOURNEY, DANCE, RETURN]: who = "muted_guitar" if s == DANCE else "clean_guitar"
 for i in list.size():
  var c = list[i]
  var ladder = []
  for o in [0, 12, 24]:
   for t in c[1]: ladder.append(within(c[1][0], 45, 56) + t - c[1][0] + o)
  if s in [DAWN, RETURN]:
   if i % slots() and list[i][0] == list[i - 1][0]: continue
   var held = bar if i + 1 < list.size() and i % slots() == 0 and list[i + 1][0] == c[0] else span
   for j in 5: put(s, i * span + j * 0.09, held - j * 0.09, who, ladder[j + 1], -11 + j * 0.4)
   continue
  if s == THEME and i < slots() * 2: continue
  if s == TRIUMPH and age < INFO and i % 2: continue
  var shape = [0, 2, 3, 4, 5, 4, 3, 2] if s in [THEME, STILL] else ([0, 3, 2, 4, 3, 5, 4, 2] if s == ANSWER else [0, 2, 1, 3, 2, 4, 3, 5])
  var step = 0.5 if s in [THEME, ANSWER, STILL] and not swung else 1.0 / fine
  var j = 0
  while j * step < span - 0.01:
   var beats = i * span + j * step
   var spot = shape[(j + (4 if i % 2 and step == 0.5 else 0)) % 8]
   put(s, beats, minf(1.2 if who == row.harp else 0.8, (i + 1) * span - beats), who, ladder[spot], -12 + (1.5 if j == 0 else 0.0) - (1.0 if step < 0.5 else 0.0))
   j += 1

## A second tune beneath the first: it moves where the first holds, holds where it moves, and goes the other way.
func counter(s, tune):
 if s in [DAWN, DANCE]: return
 var span = bar / slots()
 var list = chords[s]
 var who = "cello" if age < INDUSTRY else {THEME: "clarinet", ANSWER: "celli", JOURNEY: "violas", STILL: "viola", TRIUMPH: "horn", RETURN: "clarinet"}[s]
 var lift = 0
 var last = 60 + lift
 var before = 0
 for i in list.size():
  if s == THEME and i < slots() * 4: continue
  var at = i * span
  var above = tune.filter(func(n): return n[0] <= at + 0.01 and n[0] + n[1] > at + 0.01)
  var top = above[0][2] if above.size() else before
  var way = signi(top - before)
  var best = 999.0
  var pick = last
  for t in list[i][1]:
   for o in [-12, 0, 12]:
    var note = within(t, 55, 66) + o
    if note < 52 or note > 72: continue
    var cost = absf(note - last) * 0.5 + (2.5 if note == last else 0.0) + (3.0 if way != 0 and signi(note - last) == way else 0.0) + (2.0 if posmod(note - top, 12) == 0 else 0.0) + absf(note - 62) * 0.12
    if cost < best:
     best = cost
     pick = note
  before = top
  # Where the tune rests on a long note the second one walks to its next place.
  var still = above.size() and above[0][1] >= 1.49 and above[0][0] >= at - 0.01
  var db = -6.0 if age < INDUSTRY else -7.0
  if still and i + 1 < list.size():
   var scale = range(-14, 15).map(func(d): return pitch(list[i][2], d))
   var home = scale.find_custom(func(p): return p >= pick)
   var dir = 1 if pick <= 62 else -1
   put(s, at, 0.98, who, pick, db)
   if home > 2 and home < scale.size() - 3:
    put(s, at + 1.0, 0.49, who, scale[home + dir], db - 1.0)
    put(s, at + 1.5, 0.49, who, scale[home + dir * 2], db - 0.5)
    pick = scale[home + dir * 2]
  else: put(s, at, span * 0.98, who, pick, db, 0.0, 0.06)
  last = pick

func brass(s):
 var span = bar / slots()
 var list = chords[s]
 if s == TRIUMPH:
  for i in list.size():
   for t in 3: put(s, i * span, span * 0.9, "trombone", within(list[i][1][t], 45, 58), -13 + (1.5 if i % slots() == 0 else 0.0), 0.0, 0.04)
   put(s, i * span, span * 0.9, "tuba", within(list[i][1][0], 29, 40), -10)
 elif s == JOURNEY:
  # Horn calls at the end of each pair of bars.
  for b in [1, 3, 5, 7]:
   var c = list[(b + 1) * slots() - 1]
   for j in 3: put(s, b * bar + bar - 2.0 + [0.0, 0.75, 1.0][j], [0.7, 0.22, 0.95][j], "horn", within(c[1][[0, 0, 2][j]], 53, 64), -7 + j)
 elif s == DANCE:
  for b in [3, 7]:
   var c = list[(b + 1) * slots() - 1]
   for t in 3: put(s, b * bar + bar - 1.0, 0.35, "brass", within(c[1][t], 52, 64), -11)

## Amplifiers, from the Information age: electric piano in the quiet sections, guitars that drive the march and carry the triumph, an organ at the top.
func amps(s):
 if age >= STAR: return
 var span = bar / slots()
 var list = chords[s]
 for i in list.size():
  var c = list[i]
  part = "keys"
  if s in [THEME, STILL, DAWN]:
   for t in 3:
    put(s, i * span, span * 0.9, "e_piano", within(c[1][t], 55, 66), -10 - (2 if s == DAWN else 0))
    if s == THEME and span > 1.9: put(s, i * span + half(3), 0.45, "e_piano", within(c[1][t], 55, 66), -14)
  part = "power"
  if s in [JOURNEY, DANCE, TRIUMPH]:
   put(s, i * span, span * 0.92, "power_guitar", within(c[1][0], 36, 47), -12 + (2 if s == TRIUMPH else 0))
  part = "chug"
  if s == JOURNEY or (s == TRIUMPH and age == INFO): for q in int(span * 2.0): put(s, i * span + half(q), 0.3, "muted_guitar", within(c[1][0], 40, 51) + (7 if q % 4 == 3 else 0), -9 - (2 if q % 2 else 0))
  part = "organ"
  if s == TRIUMPH and age == INFO: for t in 3: put(s, i * span, span * 0.95, "rock_organ", within(c[1][t], 57, 68), -15)

## The touches of a full orchestra: runs, bells, glissandi.
func colour(s):
 if s in [DANCE, STILL]:
  # The harp sweeps up into the next section.
  var tri = chords[after][0][1]
  for i in 12: put(s, 8.0 * bar - 1.2 + i * 0.1, 0.5, row.harp, within(tri[0], 45, 56) + tri[i % 3] - tri[0] + 12 * floori(i / 3.0), -14 + i * 0.5)
 if s in [ANSWER, TRIUMPH] and age < STAR:
  for b in [3, 7]:
   var k = key_at(s, b)
   for i in 8: put(s, b * bar + bar - 2.0 + i * 0.25, 0.24, "piccolo" if s == TRIUMPH else "flute", pitch(k, 7 + i) + (12 if s == TRIUMPH else 0), -14 + i * 0.4)
 if s == TRIUMPH: for b in [0, 4]: put(s, b * bar, 4.0, "bell", within(chords[s][b * slots()][1][0], 57, 68), -10)
 if s == DAWN and age < PLANET: for b in [0, 4]: put(s, b * bar, 3.0, "glockenspiel", within(chords[s][b * slots()][1][2], 76, 87), -17)
 if s == RETURN: put(s, 4.0 * bar, 4.0, "bell", within(row.root, 57, 68), -16)

## Electricity. Information: a pad, a deep bass and a quiet pulse beneath the orchestra. Planetary: arpeggios and a kit beside it.
## Stellar: they lead and the orchestra follows. Galactic: voices of glass, walls of sound, and little left that is played by hand.
func machines(s):
 var span = bar / slots()
 var list = chords[s]
 var power = age - INFO
 var fierce = s in [JOURNEY, DANCE, TRIUMPH]
 for i in list.size():
  var c = list[i]
  var root = c[1][0]
  var on = i % slots() == 0
  var fresh = on or list[i - 1][0] != c[0]
  var held = bar if on and i + 1 < list.size() and list[i + 1][0] == c[0] else span
  part = "pad"
  # A pad that breathes under everything slow.
  if fresh and s != DANCE and (power > 0 or s != ANSWER):
   for t in 3: put(s, i * span, held, "shimmer", within(c[1][t], 55, 66) + (12 if t == 2 else 0), [-14, -12, -11, -10][power] - (2.0 if s == TRIUMPH else 0.0), 0.0, 0.4)
  part = "wall"
  # A wall of saws, which ducks under each beat of the drum as a club record does.
  if (s == TRIUMPH and power > 0) or (s in [JOURNEY, DANCE] and power > 1):
   for q in int(span):
    for t in 3: put(s, i * span + q, 0.93, "supersaw", within(c[1][t], 54, 65), [0, -15, -12, -10][power] - (2.0 if s == JOURNEY else 0.0), 0.0, 0.45)
  part = "deep"
  # The bass: long and deep, growling in the march, bouncing in the dance.
  if fierce or (power > 1 and s in [THEME, ANSWER]):
   if fresh: put(s, i * span, held - 0.08, "sub", within(root, 28, 39), [-20, -17, -15, -14][power], 0.0, 0.02)
   part = "growl"
   if power > 0 and s == DANCE:
    for q in int(span * fine): if q % fine: put(s, i * span + q * 1.0 / fine, 0.22, "acid", within(root, 36, 47) + (12 if q % fine == fine - 1 else 0), [0, -13, -10, -9][power])
   elif power > 0 and fierce:
    for q in int(span * 2.0): put(s, i * span + half(q), 0.44 if not swung or q % 2 == 0 else 0.3, "reese", within(root, 33, 44) + (7 if q == int(span * 2.0) - 1 and not on else 0), [0, -13, -10, -9][power] - (2.0 if q % 2 else 0.0))
  part = "arp"
  # Arpeggios: sixteenths that climb and fall, their accents three, three and two.
  if (power == 0 and s in [ANSWER, DANCE]) or (power == 1 and s in [DAWN, ANSWER, JOURNEY, DANCE, TRIUMPH]) or power > 1:
   var ladder = []
   for o in [0, 12, 24]: for t in c[1]: ladder.append(within(root, 57, 68) + t - root + o)
   var slow = s in [STILL, THEME, RETURN]
   var shape = [0, 3, 1, 4, 2, 5, 3, 6] if i % 4 < 2 else [6, 4, 5, 3, 4, 2, 3, 1]
   var step = 0.5 if slow and not swung else 1.0 / fine
   var count = int(round(span / step))
   for q in count:
    var j = q + (0 if on else count)
    put(s, i * span + q * step, step * 0.9, "pulse", ladder[shape[j % 8]], [-16, -13, -11, -9][power] - (3.0 if s in [DAWN, STILL, RETURN] else 0.0) + (2.0 if j % 8 in [0, 3, 6] else 0.0))
  part = "glass"
  # Glass bells off the beat.
  if power > 0 and on and s in [DAWN, STILL, THEME, RETURN]: put(s, i * span + 1.5, 1.4, "fm_bell", within(c[1][(i / slots()) % 3], 74, 85), -15 + power)
  part = "vowel"
  # The voice that is not quite human.
  if power > 1 and fresh and s in [DAWN, THEME, STILL, RETURN, ANSWER]:
   for t in 3: put(s, i * span, held, "vowel", within(c[1][t], 50, 61), -14 + (2 if power > 2 else 0) - (3 if s in [STILL, ANSWER] else 0), 0.0, 0.5)
  part = "choir"
  if power > 2 and s in [DAWN, TRIUMPH, RETURN]:
   for t in 3: put(s, i * span, span + 0.1, "choir", within(c[1][t], 57, 68), -12 + (3 if s == TRIUMPH else 0), 0.0, 0.3)
 part = "kit"
 if ELECTRIC.has(s):
  for b in 8: strokes(s, b, ELECTRIC[s][mini(power, 2)], [-14.0, -11.0, -9.0, -8.5][power])
 part = ""
 if power > 0:
  # Noise climbs into the great sections, and the ground gives way as they open.
  if s in [ANSWER, STILL, DANCE]: hit(s, 8.0 * bar - 4.2 / beat, "riser", [0, -15, -12, -10][power])
  if s in [JOURNEY, TRIUMPH, STILL]: hit(s, 0, "impact", [0, -14, -12, -10][power] - (4 if s == STILL else 0))
  if power > 1 and fierce: for b in [3, 7]: hit(s, b * bar + bar - 0.5, "zap", -8)
