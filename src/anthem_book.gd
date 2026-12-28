extends RefCounted
## One row for every people's theme; src/anthem.gd makes the music of all fifteen ages from it.
## root: the home note. mode: its scale. bpm and beats: pace and metre. solo and second: the voices of the people. low: the drone of the first ages.
## old: the harmony before the bow, bow: the harmony of the Middle ages, pluck and harp: what plays the broken chords. drums: a rhythm of Anthem.RHYTHMS. grace: a way of ornament.
## a and b: the two tunes, eight bars each. A note is a degree of the scale, ' an octave up, a comma an octave down, # or b a half step off, then its length:
## w whole, h half, nothing a beat, e half a beat, s a quarter, t a third, d two thirds, a dot half as long again; - is a rest and | only marks the bar.
## HEXODUS is the main theme, heard on the title screen: its sections (order, as numbered in src/anthem.gd) travel
## from the first age to the last, every two bars in an age of their own (ages); swell is how loud each section begins and ends.
const BOOK = {
 "HEXODUS": {
  "order": [0, 1, 2, 3, 6, 4, 7], "rise": true, "swell": [[-9, 0], [2.5, 1.5], [1.5, 2], [-2, 1], [0.5, 1.5], [-3, -2], [0.5, 1.5], [-2, -9]],
  "ages": [0, 3, 5, 8, 10, 10, 11, 11, 11, 11, 12, 12, 12, 13, 13, 13, 14, 14, 14, 14, 14, 14, 13, 13, 13, 10, 6, 2],
  "root": 57, "mode": "dorian", "bpm": 92, "beats": 4, "solo": "flute", "second": "horn", "low": "throat", "old": "lyre", "bow": "viola", "pluck": "guitar", "harp": "harp", "drums": "temple", "grace": "snap",
  "a": "1. 5,e 1 2 | 3h. 2e 3e | 5. 4e 3 2 | 4h. - | 5. 6e 7 5 | 1'h. 7e 6e | 5 4e 3e 2 3e 2e | 1h. -",
  "b": "5h 1' 7 | 6. 5e 3h | 4h 6 5 | 2h. - | 3'. 2'e 1' 7 | 6 7e 1'e 5h | 3. 4e 5 2 | 1w"},
 "Cleopatra": {
  "root": 57, "mode": "hijaz", "bpm": 84, "beats": 4, "solo": "ney", "second": "duduk", "low": "reedpipe", "old": "lyre", "bow": "fiddle", "pluck": "oud", "harp": "harp", "drums": "nile", "grace": "arabic",
  "a": "1 5h 6e 5e | 4 3e 2e 3h | 1 5h 6e 7e | 1' 7e 6e 5h | 1' 2'. 1'e 7 | 6e 5e 6 5h | 4 5e 4e 3e 2e 3 | 2e 3e 2 1h",
  "b": "5e 6e 5e 4e 5h | 4e 5e 4e 3e 4h | 3e 4e 5 6e 5e 4e 3e | 2h 3 - | 1' 7e 1'e 2'h | 1'e 7e 6 5h | 6e 5e 4e 3e 4e 3e 2e 3e | 2. 3e 1h"},
 "Alexander": {
  "root": 55, "mode": "dorian", "bpm": 104, "beats": 4, "solo": "shawm", "second": "flute", "low": "reedpipe", "old": "lyre", "bow": "viola", "pluck": "mandolin", "harp": "harp", "drums": "greek", "grace": "snap",
  "a": "1 5 5. 4e | 3 4e 3e 2h | 1 5 6. 7e | 5h. - | 1' 7e 6e 5 6 | 7. 6e 5 4 | 3 4 5e 4e 3e 2e | 1h. -",
  "b": "5e 5e 6 5 4 | 3e 3e 4 3h | 4e 4e 5 4 3 | 2h. - | 1'e 1'e 2' 1' 7 | 6e 7e 1' 5h | 4 3e 4e 5 2 | 1w"},
 "Mansa": {
  "root": 60, "mode": "major", "bpm": 96, "beats": 4, "solo": "flute", "second": "voice", "low": "reedpipe", "old": "marimba", "bow": "fiddle", "pluck": "lyre", "harp": "harp", "drums": "djembe", "grace": "snap",
  "a": "3e 5e 5 6e 5e 3 | 2e 3e 5 3h | 3e 5e 5 1' 6 | 5h. - | 6e 1'e 1' 2'e 1'e 6 | 5e 6e 5 3h | 2 3e 5e 3e 2e 1 | 1h. -",
  "b": "1' 6e 5e 6h | 5 3e 2e 3h | 1' 6e 5e 6 1' | 2'h. - | 3'e 2'e 1' 6 5 | 6e 5e 3 5h | 3e 2e 1 2 3 | 1w"},
 "Tomyris": {
  "root": 57, "mode": "minor", "bpm": 112, "beats": 4, "solo": "fiddle", "second": "shawm", "low": "throat", "old": "lyre", "bow": "morin", "pluck": "mandolin", "harp": "dulcimer", "drums": "gallop", "grace": "slide",
  "a": "1 1e 3e 4 5 | 7. 5e 4h | 1 1e 3e 4 7 | 5h. - | 1' 1'e 7e 5 7 | 1'. 7e 5h | 4 5e 4e 3 4e 3e | 1h. -",
  "b": "5e 4e 3 1 3 | 4h 5h | 5e 4e 3 4 5 | 7h. - | 1' 3'e 1'e 7h | 5e 7e 1' 7 5 | 4 3 4e 5e 3 | 1w"},
 "Pachacuti": {
  "root": 59, "mode": "minor", "bpm": 88, "beats": 4, "solo": "panflute", "second": "ocarina", "low": "conch", "old": "lyre", "bow": "recorder", "pluck": "mandolin", "harp": "harp", "drums": "andes", "grace": "snap",
  "a": "5,e 1e 3 4e 3e 1 | 3. 4e 5h | 5e 7e 5 4e 3e 4 | 3h. - | 5 7e 1'e 7 5 | 7. 5e 4h | 3e 4e 5 4e 3e 1 | 1h. -",
  "b": "1' 7e 5e 7h | 5 4e 3e 4h | 3 4e 5e 7 1' | 5h. - | 3'. 1'e 7 1' | 7e 5e 4 5h | 4 3e 1e 3 4e 3e | 1w"},
 "WuZetian": {
  "root": 57, "mode": "major", "bpm": 76, "beats": 4, "solo": "flute", "second": "erhu", "low": "reedpipe", "old": "guzheng", "bow": "violin", "pluck": "pipa", "harp": "guzheng", "drums": "china", "grace": "slide",
  "a": "3. 5e 6 5 | 3e 2e 1 2h | 3. 5e 6 1' | 5h. - | 6 1'e 2'e 1' 6 | 5e 6e 5 3h | 2e 3e 5 3e 2e 1 | 1h. -",
  "b": "5e 6e 1'h 6 | 5e 3e 5h 3 | 2e 3e 5 6 5 | 2h. - | 3' 2'e 1'e 2'h | 1'e 6e 5 6 1' | 5e 3e 2 3 2 | 1w"},
 "Kamehameha": {
  "root": 58, "mode": "major", "bpm": 80, "beats": 4, "solo": "ocarina", "second": "voice", "low": "conch", "old": "marimba", "bow": "oohs", "pluck": "hawaiian", "harp": "guitar", "drums": "island", "grace": "slide",
  "a": "1 3 5. 6e | 5h 3h | 1 3 6. 5e | 2h. - | 3 5 1'. 7e | 6h 5h | 4 3e 2e 3 2 | 1h. -",
  "b": "6 6e 5e 6 1' | 5h. 3 | 4 4e 3e 4 6 | 5h. - | 1' 1'e 7e 6 5 | 6 4 5h | 3 2e 3e 5 2 | 1w"},
 "Harald": {
  "root": 55, "mode": "minor", "bpm": 72, "beats": 4, "solo": "fiddle", "second": "voice", "low": "throat", "old": "lyre", "bow": "cello", "pluck": "dulcimer", "harp": "harp", "drums": "norse", "grace": "snap",
  "a": "1h 5h | 4e 5e 4 3 1 | 1h 6h | 5h. - | 5 7 1'h | 7e 6e 5 6 4 | 5 3 4e 3e 2 | 1h. -",
  "b": "1' 1' 7. 5e | 6. 5e 3h | 4 4 5. 6e | 7h. - | 1' 1' 3'. 2'e | 1' 7 5h | 6 5 3 2 | 1w"},
 "Cyrus": {
  "root": 57, "mode": "harmonic", "bpm": 74, "beats": 4, "swing": true, "solo": "ney", "second": "fiddle", "low": "reedpipe", "old": "lyre", "bow": "violin", "pluck": "oud", "harp": "dulcimer", "drums": "persia", "grace": "trill",
  "a": "5d 6t 5 3d 4t 5 | 4d 3t 2 3h | 5d 6t 1' 7d 6t 5 | 5h. - | 1'd 2't 3' 2'd 1't 7 | 1'd 7t 6 5h | 4d 5t 6 5d 4t 2 | 1h. -",
  "b": "3h 4d 5t 6 | 5h 4d 3t 2 | 3h 4d 5t 1' | 7h. - | 1' 1'd 7t 6 5 | 6 6d 5t 4h | 3d 4t 5 4d 3t 2 | 1w"},
 "Nobunaga": {
  "root": 57, "mode": "phrygian", "bpm": 80, "beats": 4, "solo": "shakuhachi", "second": "koto", "low": "harmonium", "old": "koto", "bow": "fiddle", "pluck": "shamisen", "harp": "koto", "drums": "taiko", "grace": "slide",
  "a": "5h 6. 5e | 4e 5e 4 2h | 1 2e 4e 5 6 | 5h. - | 1'h 2'. 1'e | 6e 1'e 6 5h | 4 5e 4e 2 4e 2e | 1h. -",
  "b": "1' 6e 5e 6h | 5 4e 2e 4h | 5 6e 1'e 2' 1' | 6h. - | 2'. 1'e 6 1' | 5e 6e 5 4h | 2e 4e 5 4 2 | 1w"},
 "Moctezuma": {
  "root": 59, "mode": "dorian", "bpm": 92, "beats": 4, "solo": "ocarina", "second": "whistle", "low": "conch", "old": "marimba", "bow": "recorder", "pluck": "guitar", "harp": "harp", "drums": "meso", "grace": "snap",
  "a": "1e 1e 3 1e 1e 4 | 3. 1e 3h | 1e 1e 3 4 5 | 7h. - | 1' 7e 1'e 5h | 7e 5e 4 5 3 | 4e 4e 3 1 3 | 1h. -",
  "b": "5 5e 7e 5h | 4 4e 5e 4h | 3 4 5e 7e 5 | 4h. - | 3'e 1'e 7 1'h | 7e 5e 4 7h | 5e 4e 3 4 3 | 1w"},
 "Amanirenas": {
  "root": 58, "mode": "minor", "bpm": 90, "beats": 4, "swing": true, "solo": "voice", "second": "flute", "low": "reedpipe", "old": "lyre", "bow": "fiddle", "pluck": "oud", "harp": "harp", "drums": "kebero", "grace": "slide",
  "a": "1d 3t 4 5d 4t 3 | 4d 3t 1 3h | 1d 3t 4 5d 7t 5 | 4h. - | 1'd 7t 5 7d 1't 7 | 5d 4t 3 5h | 4d 5t 4 3d 1t 3 | 1h. -",
  "b": "7 7d 5t 7h | 5 5d 4t 5h | 4d 5t 7 5d 7t 1' | 7h. - | 3' 1'd 7t 1'h | 7d 5t 4 5h | 3d 4t 5 4d 3t 3 | 1w"},
 "Pakal": {
  "root": 60, "mode": "dorian", "bpm": 76, "beats": 4, "solo": "flute", "second": "voice", "low": "conch", "old": "marimba", "bow": "oohs", "pluck": "kalimba", "harp": "harp", "drums": "meso", "grace": "trill",
  "a": "1. 2e 3 5 | 6e 5e 3 5h | 1. 2e 3 6 | 5h. - | 1' 6e 5e 6 1' | 2'. 1'e 6h | 5e 6e 5 3e 2e 3 | 1h. -",
  "b": "3e 2e 1 3 5 | 4h 2h | 3e 4e 5 6 1' | 2'h. - | 1'e 2'e 3' 2' 1' | 6 5e 3e 5h | 4 3e 2e 3 2 | 1w"},
 "Augustus": {
  "root": 58, "mode": "mixolydian", "bpm": 88, "beats": 4, "solo": "horn", "second": "oboe", "low": "reedpipe", "old": "lyre", "bow": "viola", "pluck": "guitar", "harp": "harp", "drums": "march", "grace": "trill",
  "a": "1. 1e 1 3 | 5h. 5 | 6. 5e 4 3 | 5h. - | 1'. 1'e 1' 7 | 6 5 6h | 5. 4e 3 2 | 1h. -",
  "b": "3 4 5. 3e | 4 5 6h | 5 6 7. 6e | 5h. - | 1' 7e 6e 5 1' | 6 5e 4e 5h | 3. 4e 5 2 | 1w"},
 "Ashoka": {
  "root": 59, "mode": "lydian", "bpm": 72, "beats": 4, "solo": "flute", "second": "voice", "low": "harmonium", "old": "sitar", "bow": "fiddle", "pluck": "sitar", "harp": "dulcimer", "drums": "tabla", "grace": "gamaka",
  "a": "3h 4e 5e 3 | 2 3e 1e 2h | 3h 4e 5e 7 | 6h. - | 1'. 7e 6 5 | 6e 7e 6 5h | 4e 5e 4 3 2 | 1h. -",
  "b": "5 6e 7e 1'h | 7 6e 5e 6h | 4 5e 6e 7 2' | 7h. - | 3'. 2'e 1' 7 | 6 7e 6e 5h | 3e 4e 5 4e 3e 2 | 1w"},
 "Genghis": {
  "root": 55, "mode": "mixolydian", "bpm": 118, "beats": 4, "solo": "morin", "second": "shawm", "low": "throat", "old": "lyre", "bow": "cello", "pluck": "shamisen", "harp": "dulcimer", "drums": "gallop", "grace": "slide",
  "a": "1h 5. 6e | 5e 4e 2 4h | 1h 5. 1'e | 6h. - | 2'. 1'e 6 1' | 5e 6e 5 4h | 2 4e 5e 4e 2e 1 | 1h. -",
  "b": "5e 5e 6 5e 5e 1' | 6e 5e 4 5h | 4e 4e 5 4e 2e 4 | 5h. - | 1'e 1'e 2' 1' 6 | 5e 6e 1' 6h | 5e 4e 2 4 2 | 1w"},
 "Elizabeth": {
  "root": 57, "mode": "dorian", "bpm": 106, "beats": 3, "solo": "recorder", "second": "oboe", "low": "bagpipe", "old": "lyre", "bow": "viola", "pluck": "guitar", "harp": "harpsichord", "drums": "tabor3", "grace": "trill",
  "a": "1 2 3 | 5. 4e 3 | 4 3 2 | 2h - | 3 4 5 | 1'. 7e 6 | 5 4e 3e 2 | 1h -",
  "b": "5 5 6 | 7. 6e 5 | 6 5e 4e 3 | 4h - | 1' 1' 2' | 3'. 2'e 1' | 7 5e 6e 2 | 1h."},
 "Shaka": {
  "root": 57, "mode": "major", "bpm": 108, "beats": 4, "solo": "voice", "second": "whistle", "low": "throat", "old": "kalimba", "bow": "oohs", "pluck": "marimba", "harp": "guitar", "drums": "shields", "grace": "slide",
  "a": "5 5 3. 5e | 6 5 3h | 5 5 3. 2e | 2h. - | 6 6 1'. 6e | 5 6 5h | 3 3 2. 3e | 1h. -",
  "b": "1' 6e 1'e 6 5 | 3h 5h | 1' 6e 1'e 2' 1' | 6h. - | 3'e 2'e 1' 2' 6 | 1'. 6e 5h | 3 5e 3e 2 3 | 1w"},
 "Napoleon": {
  "root": 60, "mode": "major", "bpm": 110, "beats": 4, "solo": "oboe", "second": "clarinet", "low": "bagpipe", "old": "lyre", "bow": "violin", "pluck": "harpsichord", "harp": "harp", "drums": "fife", "grace": "trill",
  "a": "1 3e 4e 5 5 | 6. 5e 4h | 2 4e 5e 6 6 | 5h. - | 1'. 1'e 7 6 | 5e 6e 5 3h | 4 3e 2e 5 2 | 1h. -",
  "b": "3. 2e 1 5, | 1 3 5h | 4. 3e 2 5, | 3h. - | 6. 5e 4 6 | 1' 6 5h | 4e 3e 2 3 2 | 1w"},
 "Washington": {
  "root": 58, "mode": "major", "bpm": 92, "beats": 4, "solo": "whistle", "second": "horn", "low": "bagpipe", "old": "lyre", "bow": "violin", "pluck": "guitar", "harp": "piano", "drums": "fife", "grace": "snap",
  "a": "1 5 1'h | 6. 5e 3h | 1 5 6. 5e | 2h. - | 3 5 2'h | 1'. 6e 5h | 4 3e 2e 3 5 | 1h. -",
  "b": "5. 6e 5 3 | 4. 5e 6h | 5. 6e 1' 6 | 5h. - | 2'. 1'e 6 1' | 5. 3e 5h | 6 5e 3e 2 3 | 1w"},
 "Charlemagne": {
  "root": 57, "mode": "dorian", "bpm": 72, "beats": 4, "solo": "voice", "second": "recorder", "low": "bagpipe", "old": "lyre", "bow": "viola", "pluck": "guitar", "harp": "harp", "drums": "tabor", "grace": "plain",
  "a": "1 1e 2e 3 4 | 3e 2e 1 2h | 4 4e 5e 4 3 | 2h. - | 5 6e 7e 1' 7 | 5e 6e 5 4h | 3 4e 3e 2 3e 2e | 1h. -",
  "b": "5h 4e 3e 4 | 5h 6h | 7 6e 5e 4 5 | 4h. - | 1'h 7e 6e 7 | 5 6 4h | 3 2e 3e 4 2 | 1w"},
 "Saladin": {
  "root": 59, "mode": "phrygian", "bpm": 88, "beats": 4, "solo": "duduk", "second": "ney", "low": "reedpipe", "old": "oud", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "nile", "grace": "arabic",
  "a": "1 4h 3e 2e | 3 4e 3e 2h | 1 4h 5e 6e | 5h. - | 7 1'e 7e 6 5 | 6e 5e 4 5h | 4 3e 2e 3 2 | 1h. -",
  "b": "5. 4e 5 6 | 7h 5h | 6. 5e 4 5 | 4h. - | 1'e 2'e 1' 7 6 | 5e 6e 7 5h | 4e 5e 4e 3e 4 2 | 1w"},
 "Suleyman": {
  "root": 57, "mode": "ukrainian", "bpm": 104, "beats": 4, "solo": "shawm", "second": "ney", "low": "reedpipe", "old": "mandolin", "bow": "fiddle", "pluck": "oud", "harp": "dulcimer", "drums": "mehter", "grace": "arabic",
  "a": "5 5e 4e 3 4 | 5. 3e 2h | 5 5e 6e 7 6 | 5h. - | 1' 1'e 7e 6 7 | 1'. 6e 5h | 4e 5e 4e 3e 2 3 | 1h. -",
  "b": "1e 2e 3 4 5 | 4e 3e 2 3h | 1e 2e 3 4 6 | 5h. - | 2' 1'e 7e 1'h | 7 6e 5e 6h | 5e 4e 3 2 3 | 1w"},
 "Akbar": {
  "root": 60, "mode": "harmonic", "bpm": 80, "beats": 4, "solo": "fiddle", "second": "flute", "low": "harmonium", "old": "sitar", "bow": "violin", "pluck": "sitar", "harp": "harp", "drums": "tabla", "grace": "gamaka",
  "a": "5, 1 3. 2e | 4 3e 2e 3h | 5. 4e 6 5 | 4h. - | 6 7e 1'e 2'h | 1'e 7e 6 5h | 4e 5e 4e 3e 2 7, | 1h. -",
  "b": "1'h 7e 6e 5 | 6h 4h | 5h 6e 7e 1' | 2'h. - | 3'. 2'e 1' 7 | 1' 6 5h | 3e 4e 5 4 2 | 1w"},
 "Bolivar": {
  "root": 57, "mode": "harmonic", "bpm": 112, "beats": 3, "solo": "flute", "second": "trumpet", "low": "conch", "old": "guitar", "bow": "violin", "pluck": "mandolin", "harp": "harp", "drums": "joropo", "grace": "snap",
  "a": "5 4e 3e 4e 5e | 3. 2e 1 | 4 3e 2e 3e 4e | 2h - | 5 1'e 7e 1'e 2'e | 3'. 2'e 1' | 7 6e 5e 4e 2e | 1h -",
  "b": "1'. 7e 6 | 5h. | 6. 5e 4 | 5h - | 6e 7e 1' 2' | 1'e 7e 6h | 5e 4e 3 2 | 1h."},
 "Catherine": {
  "root": 60, "mode": "harmonic", "bpm": 88, "beats": 3, "solo": "voice", "second": "clarinet", "low": "bagpipe", "old": "mandolin", "bow": "cello", "pluck": "guitar", "harp": "piano", "drums": "waltz", "grace": "trill",
  "a": "5, 1 2 | 3h 2e 3e | 4 3 2 | 5h - | 5 6 1' | 7. 6e 5 | 4 3e 2e 7, | 1h -",
  "b": "3'h 2'e 1'e | 7h 6 | 1'h 7e 6e | 5h - | 6 5 4 | 5. 4e 3 | 2 3e 4e 2 | 1h."},
 "Boudicca": {
  "root": 57, "mode": "mixolydian", "bpm": 96, "beats": 4, "swing": true, "solo": "whistle", "second": "fiddle", "low": "bagpipe", "old": "lyre", "bow": "viola", "pluck": "steel_guitar", "harp": "harp", "drums": "bodhran", "grace": "snap",
  "a": "1d 2t 3 5d 6t 5 | 3d 2t 1 2h | 1d 2t 3 5d 6t 1' | 5h. - | 1'd 7t 6 5d 6t 7 | 1'd 6t 5 6h | 5d 3t 2 3d 2t 1 | 1h. -",
  "b": "5t 5t 5t 6 5 3 | 4t 4t 4t 5 4h | 5t 5t 5t 6 1' 2' | 6h. - | 3'd 2't 1' 2'd 1't 6 | 5d 6t 1' 5h | 3d 5t 3 2 2 | 1w"},
 "Sejong": {
  "root": 58, "mode": "mixolydian", "bpm": 72, "beats": 4, "swing": true, "solo": "shakuhachi", "second": "duduk", "low": "reedpipe", "old": "koto", "bow": "erhu", "pluck": "guzheng", "harp": "harp", "drums": "janggu", "grace": "slide",
  "a": "5h 6d 5t 4 | 2d 4t 5 4h | 5h 6d 1't 2' | 6h. - | 2'h 1'd 6t 5 | 6d 5t 4 5h | 4d 5t 4 2 4 | 1h. -",
  "b": "1 2d 4t 5h | 4 5d 6t 5h | 6 1'd 2't 1' 6 | 5h. - | 1'd 2't 1' 6d 5t 6 | 5 4d 2t 4h | 5d 4t 2 4 2 | 1w"},
 "Gajah": {
  "root": 59, "mode": "phrygian", "bpm": 84, "beats": 4, "solo": "recorder", "second": "fiddle", "low": "reedpipe", "old": "marimba", "bow": "viola", "pluck": "gamelan", "harp": "gamelan", "drums": "gamelan", "grace": "trill",
  "a": "5e 6e 5 3 5 | 6. 5e 3h | 2e 3e 5 6 1' | 5h. - | 1'e 2'e 1' 6 1' | 2'. 1'e 6h | 5e 3e 2 3 2 | 1h. -",
  "b": "1 2e 3e 5h | 3 5e 6e 5h | 6 1'e 2'e 3' 2' | 6h. - | 3'e 2'e 1' 2' 1' | 6e 5e 6 5h | 3e 5e 3 2h | 1w"},
 "Hiawatha": {
  "root": 57, "mode": "minor", "bpm": 78, "beats": 4, "solo": "flute", "second": "voice", "low": "throat", "old": "kalimba", "bow": "oohs", "pluck": "guitar", "harp": "harp", "drums": "heartbeat", "grace": "slide",
  "a": "1' 7e 5e 7h | 5 4e 3e 4h | 1' 7e 5e 7 5 | 4h. - | 3' 1'e 7e 1'h | 7. 5e 7h | 5 4e 3e 4 3 | 1h. -",
  "b": "1 3e 4e 5. 4e | 3h 1h | 3 4e 5e 7. 5e | 4h. - | 5 7e 1'e 7 5 | 7. 1'e 5h | 4 5e 4e 3 4e 3e | 1w"},
 "Nzinga": {
  "root": 58, "mode": "mixolydian", "bpm": 104, "beats": 4, "swing": true, "solo": "whistle", "second": "voice", "low": "throat", "old": "kalimba", "bow": "fiddle", "pluck": "marimba", "harp": "guitar", "drums": "bell", "grace": "snap",
  "a": "3t 5t 5t 6 5 3 | 4d 3t 2 3h | 3t 5t 5t 6 1' 6 | 5h. - | 1't 2't 1't 7 6 5 | 6d 7t 6 5h | 3t 4t 3t 2 3 2 | 1h. -",
  "b": "1'd 6t 5 6d 5t 3 | 5h 2h | 4d 5t 6 5d 4t 3 | 2h. - | 3'd 1't 2' 1'd 6t 1' | 5d 6t 7 6h | 5d 3t 4 2 3 | 1w"},
 "Justinian": {
  "root": 57, "mode": "bhairav", "bpm": 69, "beats": 4, "solo": "voice", "second": "oboe", "low": "choir", "old": "lyre", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "temple", "grace": "arabic",
  "a": "1h 2e 3e 2 | 1 3 4h | 5h 6e 5e 4 | 3h. - | 5 6e 7e 1'h | 2'e 1'e 7 1' 6 | 5 4e 3e 2 3e 2e | 1h. -",
  "b": "5 5 6e 5e 4e 5e | 3h 4h | 5 5 6e 7e 1' | 7h. - | 1'. 2'e 3' 2' | 1' 7e 6e 5h | 4 5e 4e 3 2 | 1w"},
 "Frederick": {
  "root": 59, "mode": "harmonic", "bpm": 100, "beats": 4, "solo": "flute", "second": "oboe", "low": "bagpipe", "old": "lyre", "bow": "violin", "pluck": "harpsichord", "harp": "piano", "drums": "fife", "grace": "trill",
  "a": "1 5e 5e 6 5 | 4e 3e 4 3h | 2 4e 4e 5 4 | 3e 2e 3h - | 1' 7e 1'e 2' 1' | 7e 6e 5 6h | 5e 4e 3 4e 3e 2 | 1h. -",
  "b": "3. 4e 5 3 | 6 5e 4e 5h | 4. 5e 6 4 | 7h. - | 2'. 1'e 7 1' | 6e 5e 4 5h | 3e 4e 5 5, 7, | 1w"},
 "Isabella": {
  "root": 57, "mode": "phrygian", "bpm": 100, "beats": 3, "solo": "english_horn", "second": "violin", "low": "bagpipe", "old": "guitar", "bow": "viola", "pluck": "guitar", "harp": "harp", "drums": "tabor3", "grace": "trill",
  "a": "1 2e 3e 4 | 3. 2e 1 | 5 4e 3e 4 | 2h - | 5 6e 7e 1' | 7. 6e 5 | 4e 3e 4 2 | 1h -",
  "b": "5. 5e 6 | 5e 4e 3h | 4. 4e 5 | 4e 3e 2h | 1'. 2'e 1' | 7e 6e 5h | 3 4e 3e 2 | 1h."},
 "Harun": {
  "root": 57, "mode": "hungarian", "bpm": 92, "beats": 4, "solo": "ney", "second": "fiddle", "low": "reedpipe", "old": "dulcimer", "bow": "violin", "pluck": "oud", "harp": "harp", "drums": "nile", "grace": "arabic",
  "a": "5 1' 7e 6e 5 | 4e 5e 4 3h | 5 1' 2'e 1'e 7 | 5h. - | 3' 2'e 1'e 7 1' | 6. 5e 4h | 5e 4e 3 4e 3e 2 | 1h. -",
  "b": "1 2e 3e 2 1 | 3 4e 5e 4h | 5 6e 5e 4 3 | 2h. - | 5 6e 7e 1' 7 | 6e 7e 6 5h | 4 3e 2e 3 7, | 1w"},
 "Sargon": {
  "root": 55, "mode": "phrygian", "bpm": 67, "beats": 4, "solo": "duduk", "second": "voice", "low": "throat", "old": "lyre", "bow": "cello", "pluck": "harp", "harp": "dulcimer", "drums": "temple", "grace": "snap",
  "a": "1. 2e 3h | 4 3e 2e 2h | 1. 2e 3 5 | 4h. - | 5. 6e 7 5 | 6 5e 4e 5h | 3 4e 3e 2 4e 2e | 1h. -",
  "b": "5h 6e 5e 3 | 4h 2h | 3h 4e 5e 7 | 6h. - | 1'h 7e 6e 7 | 5h 6e 5e 4 | 3. 4e 3 2 | 1w"}
}
