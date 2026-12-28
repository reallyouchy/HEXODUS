extends RefCounted
## One row for every people's theme; src/anthem.gd makes the music of all fifteen ages from it.
## root: the home note. mode: its scale. bpm and beats: pace and metre. solo and second: the voices of the people. low: the drone of the first ages.
## old: the harmony before the bow, bow: the harmony of the Middle ages, pluck and harp: what plays the broken chords. drums: a rhythm of Anthem.RHYTHMS. grace: a way of ornament.
## a and b: the two tunes, eight bars each. A note is a degree of the scale, ' an octave up, a comma an octave down, # or b a half step off, then its length:
## w whole, h half, nothing a beat, e half a beat, s a quarter, t a third, a dot half as long again; - is a rest and | only marks the bar.
const BOOK = {
 "Cleopatra": {
  "root": 57, "mode": "hijaz", "bpm": 84, "beats": 4, "solo": "ney", "second": "duduk", "low": "reedpipe", "old": "lyre", "bow": "fiddle", "pluck": "oud", "harp": "harp", "drums": "nile", "grace": "arabic",
  "a": "1 5h 6e 5e | 4 3e 2e 3h | 1 5h 6e 7e | 1' 7e 6e 5h | 1' 2'. 1'e 7 | 6e 5e 6 5h | 4 5e 4e 3e 2e 3 | 2e 3e 2 1h",
  "b": "5e 6e 5e 4e 5h | 4e 5e 4e 3e 4h | 3e 4e 5 6e 5e 4e 3e | 2h 3 - | 1' 7e 1'e 2'h | 1'e 7e 6 5h | 6e 5e 4e 3e 4e 3e 2e 3e | 2. 3e 1h"}
}
