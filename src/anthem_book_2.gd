extends RefCounted
## The second half of the book of themes, from Ashurbanipal of Assyria to Ahmad al-Mansur of Morocco, in the order of the leaders in src/rules.gd.
## Rows are written as in src/anthem_book.gd, and src/anthem.gd reads both.
const BOOK = {
 # Assyria: double pipes, war trumpets and kettledrums of an army with its siege towers.
 "Ashurbanipal": {
  "root": 55, "mode": "phrygian", "bpm": 88, "beats": 4, "solo": "reedpipe", "second": "trumpet", "low": "horn", "old": "harp", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "siege", "grace": "snap",
  "a": "1 1e 1s 2s 3 1 | 5 4e 3e 2h | 1 1e 1s 2s 3 5 | 6 5e 4e 5h | 1' 1'e 7e 6 5 | 6 5e 4e 3h | 4 3e 2e 3e 2e 1e 7,e | 2 1e 2e 1h",
  "b": "5h 6e 5e 4 | 3. 4e 5h | 6h 7e 6e 5 | 4. 5e 6h | 1'. 7e 6 5 | 7. 6e 5 4 | 3e 4e 5e 3e 4 2 | 1. 2e 1h"},
 # Sumer: the bull lyre of Ur, silver pipes and a singer of the epic.
 "Gilgamesh": {
  "root": 53, "mode": "dorian", "bpm": 72, "beats": 4, "solo": "duduk", "second": "voice", "low": "reedpipe", "old": "lyre", "bow": "reedpipe", "pluck": "lyre", "harp": "harp", "drums": "ur", "grace": "slide",
  "a": "1h 5. 4e | 3e 4e 5 2h | 1h 5. 6e | 7e 6e 5 4h | 5h 1'. 7e | 6e 5e 4 5h | 3. 4e 5e 4e 3e 2e | 3e 2e 7, 1h",
  "b": "1'h 7e 6e 5 | 6. 5e 4h | 5h 4e 3e 2 | 3. 4e 5h | 1' 2'e 1'e 7 6 | 5. 6e 7h | 6 5e 4e 3 5e 4e | 2. 1e 1h"},
 # Babylon: flutes, harps and a temple choir on the terraces of the gardens.
 "Nebuchadnezzar": {
  "root": 60, "mode": "lydian", "bpm": 80, "beats": 4, "solo": "flute", "second": "ney", "low": "reedpipe", "old": "harp", "bow": "oohs", "pluck": "lyre", "harp": "harp", "drums": "procession", "grace": "trill",
  "a": "5e 3e 5 6 5 | 7e 6e 5e 4e 5h | 3e 5e 1' 7 6 | 5e 4e 3e 2e 3h | 2e 3e 4 5 6e 7e | 1' 7e 6e 7h | 6e 5e 3 4e 3e 2 | 3e 2e 7, 1h",
  "b": "3. 4e 5h | 6e 7e 1' 7h | 6. 5e 4 3 | 2e 3e 4 5h | 1'h 2'e 1'e 7 | 6h 7e 6e 5 | 4 5e 4e 3 2 | 1e 2e 3e 2e 1h"},
 # Khmer: the pinpeat of Angkor, with its quadruple reed, bamboo xylophone and circle of gongs.
 "Jayavarman": {
  "root": 57, "mode": "major", "bpm": 84, "beats": 4, "solo": "oboe", "second": "erhu", "low": "conch", "old": "marimba", "bow": "fiddle", "pluck": "gamelan", "harp": "harp", "drums": "angkor", "grace": "tremolo",
  "a": "5e 6e 1' 6e 5e 3 | 5e 3e 2e 3e 1h | 2e 3e 5 6e 5e 3 | 5e 6e 1' 6h | 1'e 2'e 3' 2'e 1'e 6 | 1'e 6e 5e 3e 5h | 6e 5e 3e 2e 3 5 | 3e 2e 6,e 2e 1h",
  "b": "3h 5e 6e 5 | 3e 2e 1 2h | 3h 6e 5e 3 | 5. 6e 5h | 1'h 6e 1'e 2' | 3'e 2'e 1' 6h | 5e 6e 1'e 6e 5e 3e 2 | 3. 2e 1h"},
 # Maori: nose flute, conch, struck wood and the stamping of the haka, on a voyage over the ocean.
 "Kupe": {
  "root": 58, "mode": "minor", "bpm": 80, "beats": 4, "solo": "ocarina", "second": "voice", "low": "conch", "old": "marimba", "bow": "oohs", "pluck": "guitar", "harp": "harp", "drums": "haka", "grace": "slide",
  "a": "1 2e 3e 2h | 1e 2e 3 2e 1e 7, | 1 2e 3e 4h | 3e 4e 3e 2e 3h | 5. 4e 3 4 | 5e 4e 3e 2e 3h | 4e 3e 2 3e 2e 1 | 2. 7,e 1h",
  "b": "5 5e 5e 6 5 | 5 5e 4e 3h | 4 4e 4e 5 4 | 3e 4e 3 2h | 5 5e 5e 7 6 | 5 4e 5e 6h | 5e 4e 3 2 3e 4e | 3e 2e 7, 1h"},
 # Babylon: the lute, which was new in the days of Hammurabi, and a measured tread like the lines of the law.
 "Hammurabi": {
  "root": 56, "mode": "mixolydian", "bpm": 76, "beats": 4, "solo": "reedpipe", "second": "oboe", "low": "reedpipe", "old": "oud", "bow": "viola", "pluck": "oud", "harp": "harp", "drums": "court", "grace": "mordent",
  "a": "1h 3e 2e 1 | 5h 4e 3e 2 | 3h 5e 4e 3 | 4e 3e 2e 1e 2h | 5h 7e 6e 5 | 1'h 7e 6e 5 | 6e 5e 4e 3e 4 2 | 3e 2e 7, 1h",
  "b": "5. 5e 6 7 | 1'. 7e 5h | 6. 6e 5 4 | 3. 4e 5h | 7. 7e 1' 2' | 1'. 7e 6h | 5e 4e 3e 4e 5 3 | 2. 7,e 1h"},
 # Egypt at war: chariots at the gallop, reeds and the silver trumpets of the army.
 "Ramses": {
  "root": 59, "mode": "harmonic", "bpm": 104, "beats": 4, "solo": "oboe", "second": "trumpet", "low": "horn", "old": "harp", "bow": "fiddle", "pluck": "lyre", "harp": "harp", "drums": "chariot", "grace": "arabic",
  "a": "1e 1e 5 5e 6e 5 | 4e 3e 4e 5e 3h | 1e 1e 5 6e 7e 1' | 7e 6e 7e 1'e 5h | 2'. 1'e 7e 1'e 6 | 5. 6e 5e 4e 3 | 4e 5e 6e 5e 4e 3e 2 | 5,e 7,e 2 1h",
  "b": "1'h 1'e 7e 1' | 2'e 1'e 7e 6e 5h | 6h 6e 5e 6 | 7e 6e 5e 4e 5h | 3'h 2'e 1'e 7 | 1'e 2'e 1'e 6e 5h | 4e 3e 4e 6e 5 3 | 2e 3e 7, 1h"},
 # Athens: pan pipes, aulos and kithara in a round dance.
 "Pericles": {
  "root": 55, "mode": "major", "bpm": 98, "beats": 4, "solo": "panflute", "second": "reedpipe", "low": "reedpipe", "old": "lyre", "bow": "fiddle", "pluck": "guitar", "harp": "harp", "drums": "syrtos", "grace": "mordent",
  "a": "1 3e 4e 5. 3e | 6 5e 4e 3h | 4 2e 3e 4. 2e | 3 1e 2e 5,h | 3 5e 6e 1'. 7e | 6e 1'e 7e 6e 5h | 5 4e 3e 4 2 | 3e 2e 7, 1h",
  "b": "5e 6e 5e 3e 5h | 1'. 7e 6 5 | 4e 5e 4e 2e 4h | 3 2e 3e 2h | 5e 6e 7e 1'e 2' 1' | 3'. 2'e 1'h | 6e 5e 4e 3e 4 2 | 2e 3e 2 1h"},
 # Sparta: a marching song of men in step, plain and without ornament.
 "Leonidas": {
  "root": 53, "mode": "phrygian", "bpm": 94, "beats": 4, "solo": "shawm", "second": "horn", "low": "reedpipe", "old": "lyre", "bow": "oohs", "pluck": "lyre", "harp": "harp", "drums": "phalanx", "grace": "plain",
  "a": "1 1e 1e 2 1 | 3 2e 1e 7,h | 1 1e 1e 2 3 | 4 3e 2e 3h | 5 5e 5e 6 5 | 4 5e 4e 3h | 2 3e 4e 3 2 | 1e 7,e 2 1h",
  "b": "5h 1'h | 7e 6e 5 4h | 3h 6h | 5e 4e 3 2h | 5h 1'. 2'e | 3'e 2'e 1' 7h | 6 5e 4e 5 3 | 2. 2e 1h"},
 # Qin: bamboo flute, zither and lute over the drums of an army of clay.
 "QinShiHuang": {
  "root": 57, "mode": "minor", "bpm": 82, "beats": 4, "solo": "flute", "second": "erhu", "low": "morin", "old": "guzheng", "bow": "fiddle", "pluck": "pipa", "harp": "harp", "drums": "terracotta", "grace": "glide",
  "a": "1' 7e 5e 7h | 5 4e 3e 4h | 3e 4e 5 7 5 | 4e 5e 3e 1e 3h | 5 7e 1'e 3' 1' | 7e 1'e 7e 5e 4h | 3 4e 5e 4 3e 1e | 7, 3e 1e 1h",
  "b": "1h 3e 4e 5 | 7e 5e 4e 3e 4h | 5h 7e 1'e 7 | 5. 4e 5h | 3'h 1'e 7e 1' | 5e 7e 1'e 7e 5h | 4 5e 4e 3 1 | 7,e 1e 3 1h"},
 # Rome on the march: the legion's trumpets, pipes and the water organ of the games.
 "Julius": {
  "root": 58, "mode": "dorian", "bpm": 100, "beats": 4, "solo": "trumpet", "second": "clarinet", "low": "trombone", "old": "lyre", "bow": "organ", "pluck": "guitar", "harp": "harp", "drums": "legion", "grace": "plain",
  "a": "1 5. 5e 5 | 6e 5e 4e 3e 4h | 2 5. 4e 3 | 2e 3e 4e 3e 2h | 1 5. 6e 7 | 1'. 7e 5h | 6 4e 5e 3 2e 3e | 4e 3e 2 1h",
  "b": "1'. 7e 6 5 | 6e 7e 1' 5h | 4. 3e 2 3 | 4e 5e 6 5h | 1'. 2'e 3' 2' | 1'e 7e 6 7h | 5. 6e 5e 4e 3 | 2. 3e 1h"},
 # Aksum: washint flute, the great lyre begena, a one-stringed fiddle and church drums that limp in six.
 "Ezana": {
  "root": 60, "mode": "phrygian", "bpm": 86, "beats": 3, "solo": "whistle", "second": "fiddle", "low": "reedpipe", "old": "harp", "bow": "oohs", "pluck": "lyre", "harp": "harp", "drums": "aksum", "grace": "trill",
  "a": "1 2 4 | 5e 4e 5h | 6 5 4e 5e | 4e 1e 2h | 5 6 1' | 2'e 1'e 6h | 5e 6e 5e 4e 2 | 4e 2e 1h",
  "b": "1'. 6e 5 | 6e 5e 4h | 5. 4e 2 | 1e 2e 4h | 1'. 6e 2' | 2'e 1'e 6h | 5e 4e 5e 6e 5 | 4e 2e 1h"},
 # Carthage: a queen's lament, falling by half steps, over the harps of Tyre.
 "Dido": {
  "root": 54, "mode": "harmonic", "bpm": 70, "beats": 4, "solo": "english_horn", "second": "voice", "low": "reedpipe", "old": "harp", "bow": "viola", "pluck": "oud", "harp": "harp", "drums": "tyre", "grace": "arabic",
  "a": "5. 6e 5h | 4e 3e 2e 3e 1h | 3. 4e 5 1' | 7. 6e 5h | 1'. 7e 6h | 6. 5e 4h | 4e 3e 2e 1e 5 2 | 3e 2e 7, 1h",
  "b": "1'h 7 7b | 6h 5h | 4h 3e 4e 2 | 5. 4e 5h | 3'. 2'e 1' 7 | 1'e 7e 6 5h | 6 5e 4e 3 4 | 2. 3e 1h"},
 # Brazil: the choro of Rio, with flute, clarinet, mandolin and tambourine.
 "PedroII": {
  "root": 55, "mode": "major", "bpm": 108, "beats": 4, "solo": "flute", "second": "clarinet", "low": "cello", "old": "guitar", "bow": "accordion", "pluck": "mandolin", "harp": "piano", "drums": "maxixe", "grace": "mordent",
  "a": "3s 5e 1's 7e 6e 5 3 | 4s 6e 2's 1'e 7e 6h | 5s 7e 2's 1'e 7e 6 5 | 6s 5e 4s 3e 2e 3h | 3s 5e 1's 3'e 2'e 1' 6 | 2's 1'e 6s 5e 4e 6h | 5s 6e 5s 3e 1e 4 2 | 7,s 2e 3s 2e 7,e 1h",
  "b": "3'. 2'e 1' 7 | 6s 7e 1's 6 5h | 4. 5e 6 2' | 1's 7e 6s 5 5h | 3'. 2'e 1' 2' | 1's 7e 6s 5 6h | 4s 5e 6s 5e 3e 2 3 | 2s 3e 2s 7, 1h"},
 # Huns: horsehead fiddle and throat singing at full gallop.
 "Attila": {
  "root": 53, "mode": "minor", "bpm": 112, "beats": 4, "solo": "morin", "second": "shawm", "low": "throat", "old": "oud", "bow": "fiddle", "pluck": "shamisen", "harp": "harp", "drums": "huns", "grace": "snap",
  "a": "1e 1s 5,s 1e 3e 4 3 | 1e 1s 5,s 1e 3e 5h | 7e 7s 5s 7e 5e 4 5 | 4e 4s 3s 1e 3e 4h | 5e 5s 5s 7e 1'e 7 5 | 1'e 1's 7s 5e 4e 5h | 4e 4s 5s 4e 3e 1 3 | 7,e 7,s 1s 3e 7,e 1h",
  "b": "1'h 7e 5e 7 | 5h 4h | 3h 4e 5e 4 | 3e 4e 3 5h | 1'h 3'e 1'e 7 | 5e 7e 1' 5h | 4. 3e 4e 5e 3 | 1. 7,e 1h"},
 # Portugal: a song of longing for the sea, on the guitars of Lisbon, rocking like a caravel.
 "JohnII": {
  "root": 57, "mode": "harmonic", "bpm": 84, "beats": 3, "solo": "voice", "second": "flute", "low": "harmonium", "old": "guitar", "bow": "viola", "pluck": "mandolin", "harp": "harp", "drums": "caravel", "grace": "mordent",
  "a": "5 5e 4e 3e 4e | 5. 3e 1 | 4 4e 3e 2e 3e | 2h 5, | 1 2e 3e 5 | 1'. 7e 6 | 5e 4e 3 2 | 1h.",
  "b": "1' 1'e 7e 6e 7e | 5h. | 6 6e 5e 4e 5e | 3h. | 3' 2'e 1'e 7 | 1'. 6e 5 | 4e 5e 6e 5e 4e 2e | 3e 2e 1h"},
 # Netherlands: recorder, lute, organ and the drum of the town watch, in the manner of a psalm.
 "William": {
  "root": 56, "mode": "major", "bpm": 80, "beats": 4, "solo": "recorder", "second": "viola", "low": "organ", "old": "guitar", "bow": "organ", "pluck": "harpsichord", "harp": "harp", "drums": "watch", "grace": "mordent",
  "a": "1 3. 4e 5 | 6 5. 4e 3 | 4 2. 3e 4 | 3 2e 1e 2h | 5 1'. 7e 6 | 5 6e 7e 1'h | 6 5e 4e 3. 4e | 2 2e 3e 1h",
  "b": "3h 4 5 | 6. 5e 5h | 4h 3 2 | 3. 4e 2h | 5h 6 7 | 1'. 2'e 7h | 6e 7e 1' 5 4e 3e | 4 2 1h"},
 # Israel: the king's harp answers the pipe, with the ram's horn beneath and hand drums of the women.
 "David": {
  "root": 55, "mode": "ukrainian", "bpm": 80, "beats": 4, "solo": "clarinet", "second": "harp", "low": "conch", "old": "harp", "bow": "fiddle", "pluck": "lyre", "harp": "harp", "drums": "psalm", "grace": "cry",
  "a": "1 5h 4e 3e | 2e 3e 4e 3e 2h | 3 5h 6e 5e | 4e 3e 2e 3e 5h | 5 1'h 2'e 1'e | 7e 6e 5e 6e 5h | 4 3e 4e 5e 4e 3e 2e | 3e 1e 2 1h",
  "b": "5. 6e 7 1' | 6e 5e 4e 5e 3h | 4. 5e 6 7 | 5e 4e 3e 4e 2h | 1'. 2'e 3' 2' | 1'e 7e 6e 7e 5h | 4e 3e 5e 4e 3 2 | 2e 3e 2 1h"},
 # Comanche: cedar flute and song falling from on high, the big drum, and later the guitars of the plains.
 "Quanah": {
  "root": 57, "mode": "minor", "bpm": 86, "beats": 4, "solo": "shakuhachi", "second": "voice", "low": "oohs", "old": "guitar", "bow": "fiddle", "pluck": "steel_guitar", "harp": "harp", "drums": "powwow", "grace": "cry",
  "a": "1'h 7e 5e 7 | 5. 4e 3h | 4h 5e 4e 3 | 1. 3e 4h | 5 7e 1'e 3' 1' | 7. 5e 7h | 5e 4e 3 4e 3e 1 | 3e 1e 7, 1h",
  "b": "5 5e 7e 5 4 | 3 4e 3e 1h | 3 3e 4e 5 7 | 1' 7e 5e 4h | 1' 1'e 3'e 1' 7 | 5 7e 5e 4h | 3 4e 5e 4 3 | 1. 3e 1h"},
 # America of the Civil War: fiddle, banjo, pump organ and a hymn that hopes.
 "Lincoln": {
  "root": 55, "mode": "major", "bpm": 76, "beats": 4, "solo": "fiddle", "second": "flute", "low": "harmonium", "old": "guitar", "bow": "harmonium", "pluck": "banjo", "harp": "piano", "drums": "union", "grace": "slide",
  "a": "5, 1e 2e 3. 2e | 3 5 6h | 5 3e 2e 1. 2e | 3e 2e 1 2h | 5, 1e 2e 3. 5e | 6 1' 6h | 5 3e 5e 6e 5e 3 | 2e 3e 2e 6,e 1h",
  "b": "1'. 6e 5 3 | 5. 6e 5h | 6. 5e 3 1 | 2. 3e 2h | 1'. 2'e 3' 1' | 6. 1'e 5h | 3e 5e 6e 5e 3 2 | 1. 2e 1h"},
 # Persia of the Royal Road: spike fiddle, santur, long horns and the frame drums of the Immortals.
 "Darius": {
  "root": 54, "mode": "bhairav", "bpm": 90, "beats": 4, "solo": "erhu", "second": "ney", "low": "trombone", "old": "oud", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "immortals", "grace": "tahrir",
  "a": "5h 4e 3e 4 | 3. 2e 1h | 3h 4e 5e 6 | 5. 4e 5h | 1'h 7e 6e 7 | 6. 5e 4h | 5e 4e 3e 4e 3 2 | 3e 2e 7, 1h",
  "b": "1e 3e 4e 5e 5h | 6e 5e 4e 5e 3h | 4e 5e 6e 7e 1'h | 7e 6e 5e 4e 5h | 1'e 2'e 3'e 2'e 1'h | 7e 1'e 6e 7e 5h | 4 5e 4e 3e 4e 2 | 3 2e 7,e 1h"},
 # Timurids: surnay and long karnay of Samarkand, two-stringed lute and the rings of the doira.
 "Timur": {
  "root": 54, "mode": "dorian_flat", "bpm": 106, "beats": 4, "solo": "shawm", "second": "erhu", "low": "trombone", "old": "shamisen", "bow": "fiddle", "pluck": "oud", "harp": "harp", "drums": "doira", "grace": "snap",
  "a": "1e 2e 3 3e 4e 3 | 2e 3e 2e 1e 7,h | 1e 2e 3 5e 4e 3 | 4e 3e 2e 3e 2h | 5e 6e 7 7e 6e 5 | 6e 5e 4e 5e 3h | 4e 3e 4e 5e 4 3 | 2e 1e 7,e 2e 1h",
  "b": "5. 5s 6s 7 1' | 7e 6e 5e 6e 5h | 4. 4s 5s 6 7 | 6e 5e 4e 3e 4h | 1'. 1's 2's 3' 2' | 1'e 7e 6e 7e 5h | 3e 4e 5e 4e 3e 4e 3e 2e | 3 2 1h"},
 # Austria: a court ball in Vienna, violin and harpsichord in waltz time.
 "MariaTheresa": {
  "root": 58, "mode": "major", "bpm": 90, "beats": 3, "solo": "violin", "second": "clarinet", "low": "cello", "old": "harpsichord", "bow": "viola", "pluck": "harpsichord", "harp": "piano", "drums": "ball", "grace": "trill",
  "a": "5. 6e 5e 3e | 4. 2. | 4. 5e 4e 2e | 3. 5. | 5. 1'e 7e 6e | 6. 5. | 4e 6e 5e 4e 3e 2e | 2e 7,e 1h",
  "b": "3'e 2'e 1'e 1'. | 2'e 1'e 7e 7. | 1'e 7e 6e 6. | 5e 4#e 5e 5. | 3'e 2'e 1'e 6. | 2'e 1'e 7e 5. | 6e 5e 4e 3e 4e 2e | 3e 2e 1h"},
 # Gupta: bansuri, and the veena the king plays on his own coins, over barrel drums.
 "Samudragupta": {
  "root": 54, "mode": "lydian", "bpm": 78, "beats": 4, "solo": "flute", "second": "sitar", "low": "harmonium", "old": "sitar", "bow": "fiddle", "pluck": "sitar", "harp": "harp", "drums": "pakhavaj", "grace": "gamaka",
  "a": "7, 2e 3e 4 3 | 5. 4e 3h | 3 4e 5e 7 6 | 5e 4e 3 2h | 3 5e 7e 1'h | 2'e 1'e 7e 6e 5h | 4 6e 5e 4e 3e 2e 3e | 7,e 2e 3e 2e 1h",
  "b": "1'h 7e 1'e 2' | 7. 6e 5h | 6h 5e 6e 7 | 5. 4e 3h | 3'h 2'e 1'e 2' | 1'e 7e 6e 7e 5h | 4e 5e 6e 5e 4e 3e 2 | 3e 2e 7, 1h"},
 # Chola: the temple band of Thanjavur, nagaswaram and thavil, with violin and veena.
 "Rajaraja": {
  "root": 53, "mode": "charukesi", "bpm": 96, "beats": 4, "solo": "shawm", "second": "violin", "low": "harmonium", "old": "sitar", "bow": "viola", "pluck": "sitar", "harp": "harp", "drums": "thavil", "grace": "gamaka",
  "a": "1e 2e 3 3e 2e 3 | 4e 3e 2e 3e 1h | 3e 4e 5 5e 4e 5 | 6e 5e 4e 5e 3h | 5e 6e 7 1' 7e 6e | 5e 6e 5e 4e 5h | 4e 5e 4e 3e 2 3e 4e | 3e 2e 7,e 2e 1h",
  "b": "5s 5s 5e 6 5 4 | 3e 4e 5e 4e 3h | 4s 4s 4e 5 4 3 | 2e 3e 4e 3e 2h | 1's 1's 1'e 2' 3' 2' | 1'e 7e 6e 7e 5h | 6e 5e 4e 3e 4e 3e 2e 1e | 2. 7,e 1h"},
 # Georgia: duduki and the many-voiced song of the mountains, in six.
 "Tamar": {
  "root": 54, "mode": "mixolydian", "bpm": 84, "beats": 3, "solo": "duduk", "second": "voice", "low": "reedpipe", "old": "harp", "bow": "oohs", "pluck": "guitar", "harp": "harp", "drums": "doli", "grace": "trill",
  "a": "1 2e 3e 4e 3e | 5h 4 | 3 4e 5e 6e 5e | 4h 5 | 7 1'e 7e 6e 5e | 6. 5e 4 | 5e 4e 3e 4e 2 | 2e 7,e 1h",
  "b": "5 5e 6e 7 | 1'h 7 | 6 6e 5e 4 | 5h. | 1' 1'e 2'e 3' | 2'e 1'e 7h | 6e 5e 4e 3e 4 | 2. 7,e 1"},
 # Poland: a mazurka with the raised fourth of the hills, on clarinet, fiddle and hammered dulcimer.
 "Casimir": {
  "root": 55, "mode": "lydian", "bpm": 86, "beats": 3, "solo": "clarinet", "second": "fiddle", "low": "harmonium", "old": "dulcimer", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "mazurka", "grace": "mordent",
  "a": "1s 2s 3e 5e 5s 4s 3e 1e | 2s 3s 4e 6e 5. | 1s 2s 3e 5e 1's 7s 6e 5e | 4s 3s 2e 5e 3. | 5s 6s 7e 1'e 2's 1's 7e 6e | 7s 6s 5e 4e 5. | 6s 5s 4e 3e 5s 4s 3e 2e | 3s 2s 7,e 1h",
  "b": "1'. 7s 6s 5e 3e | 6s 5s 4e 3e 2. | 7. 6s 5s 4e 2e | 5s 4s 3e 2e 3. | 1'. 2's 3's 2'e 1'e | 7s 1's 2'e 7e 6. | 5s 6s 5e 3e 4s 5s 4e 2e | 3s 2s 7,e 1h"},
 # Songhai: the spike fiddle and lutes of the Niger bend, on the swaying calabash beat of the desert.
 "Askia": {
  "root": 54, "mode": "dorian", "bpm": 104, "beats": 4, "solo": "fiddle", "second": "voice", "low": "morin", "old": "banjo", "bow": "fiddle", "pluck": "guitar", "harp": "harp", "drums": "takamba", "grace": "slide",
  "a": "1e 3e 4 5e 4e 3 | 4e 3e 1e 7,e 1h | 1e 3e 4 5e 7e 5 | 4e 5e 4e 3e 4h | 7e 1'e 7 5e 7e 5 | 4e 5e 4e 3e 1h | 3e 4e 3e 1e 7, 1e 3e | 4e 3e 1e 7,e 1h",
  "b": "1' 7e 5e 7 5 | 4e 3e 4e 5e 4h | 5 4e 3e 4 3 | 1e 3e 4e 3e 5h | 1' 1'e 3'e 1' 7 | 5e 7e 5e 4e 5h | 3 4e 5e 4e 3e 1 | 7,e 1e 3 1h"},
 # Sweden: a keyed fiddle's dark tune before the drums and trumpets of the king's brigades.
 "Gustavus": {
  "root": 55, "mode": "dorian", "bpm": 90, "beats": 4, "solo": "viola", "second": "trumpet", "low": "bassoon", "old": "guitar", "bow": "fiddle", "pluck": "harpsichord", "harp": "harp", "drums": "brigade", "grace": "trill",
  "a": "1. 2e 3e 2e 1 | 5. 4e 3h | 4. 5e 6e 5e 4 | 5e 4e 3e 1e 2h | 5. 6e 7e 6e 5 | 1'. 7e 5h | 6e 5e 4e 3e 4 2 | 3e 2e 1e 7,e 1h",
  "b": "1' 1' 7e 1'e 2' | 1'e 7e 6e 5e 6h | 4 4 3e 4e 5 | 4e 3e 2e 1e 2h | 3' 3' 2'e 1'e 7 | 1'e 2'e 1'e 7e 5h | 4e 5e 6e 4e 5e 4e 3 | 2. 7,e 1h"},
 # Denmark: bone flute, bronze lurs and lyre, to the pull of oars on the North Sea.
 "Cnut": {
  "root": 57, "mode": "minor", "bpm": 84, "beats": 3, "solo": "recorder", "second": "horn", "low": "horn", "old": "lyre", "bow": "fiddle", "pluck": "lyre", "harp": "harp", "drums": "longship", "grace": "snap",
  "a": "1. 2e 3 | 5. 4e 3 | 4. 3e 1 | 2. 7,e 5, | 1. 2e 3 | 5. 7e 1' | 7e 5e 4. 3e | 2e 7,e 1h",
  "b": "1'h 7e 5e | 7. 5e 4 | 5h 4e 3e | 4. 1e 2 | 3'h 2'e 1'e | 7. 1'e 5 | 4e 5e 4e 3e 2e 3e | 1. 7,e 1"},
 # Siam: two-stringed fiddle, rolled xylophone, mouth organ and small cymbals.
 "Ram": {
  "root": 56, "mode": "major", "bpm": 92, "beats": 4, "solo": "erhu", "second": "marimba", "low": "harmonium", "old": "marimba", "bow": "harmonium", "pluck": "dulcimer", "harp": "harp", "drums": "sukhothai", "grace": "tremolo",
  "a": "1'e 6e 5 4 5 | 6e 5e 4e 2e 4h | 5e 4e 2 1 2 | 4e 5e 6e 4e 5h | 1'e 2'e 1' 6 5 | 4e 5e 6e 1'e 6h | 5e 6e 5e 4e 2 4 | 2e 1e 6,e 2e 1h",
  "b": "4h 5e 6e 5 | 4e 2e 1e 2e 4h | 5h 6e 1'e 6 | 5e 4e 5e 6e 5h | 2'h 1'e 6e 1' | 6e 5e 4e 5e 6h | 4e 5e 4e 2e 1 2 | 4e 2e 6, 1h"},
 # Holy Roman Empire: a hunting horn, then plainchant and organ under the vaults of Magdeburg.
 "Otto": {
  "root": 53, "mode": "mixolydian", "bpm": 72, "beats": 4, "solo": "horn", "second": "voice", "low": "organ", "old": "lyre", "bow": "organ", "pluck": "harp", "harp": "harp", "drums": "cathedral", "grace": "plain",
  "a": "1h 2 3 | 4h 3 2 | 3 5 6 5 | 4e 3e 2 3h | 5h 6 7 | 1'h 7 5 | 6 5e 4e 3 4 | 2e 3e 2 1h",
  "b": "1'h 1' 7 | 6 7e 6e 5h | 4h 5 6 | 5 4e 3e 2h | 1'h 2' 3' | 2' 1'e 7e 1'h | 6 5 4 3e 4e | 2h 1h"},
 # Hungary: violin, tarogato and cimbalom, proud and slow, then stamping.
 "Stephen": {
  "root": 57, "mode": "hungarian", "bpm": 82, "beats": 4, "solo": "violin", "second": "clarinet", "low": "harmonium", "old": "dulcimer", "bow": "fiddle", "pluck": "dulcimer", "harp": "harp", "drums": "verbunk", "grace": "mordent",
  "a": "1. 2s 3s 5 5 | 4e 3e 2e 3e 1h | 3. 4s 5s 1' 7 | 6e 5e 4e 5e 5h | 1'. 7s 6s 5 4 | 5e 4e 3e 2e 3h | 4s 3s 2e 3s 2s 1e 5 5, | 7,e 2e 1 1h",
  "b": "5h 6e 5e 4 | 3. 2e 1h | 5h 1'e 7e 6 | 5. 4e 5h | 3'h 2'e 1'e 7 | 1'. 7e 6h | 5e 6e 5e 4e 3e 4e 3e 2e | 3e 1e 7, 1h"},
 # Normans: bagpipe and vielle in a stamped dance, hunting horns and tabors.
 "Conqueror": {
  "root": 53, "mode": "dorian", "bpm": 92, "beats": 3, "solo": "bagpipe", "second": "fiddle", "low": "horn", "old": "harp", "bow": "fiddle", "pluck": "guitar", "harp": "harp", "drums": "estampie", "grace": "snap",
  "a": "1 1e 5 5e | 4e 3e 2e 3. | 1 1e 5 6e | 7e 6e 5e 4. | 5 5e 1' 1'e | 7e 6e 5e 6. | 5e 4e 3e 4e 3e 2e | 2e 7,e 1h",
  "b": "1'. 7e 6e 5e | 6 4e 5. | 4. 3e 4e 5e | 3 1e 2. | 1'. 2'e 3'e 2'e | 1' 6e 7. | 6e 5e 4e 5e 4e 3e | 2 7,e 1."},
 # Morocco: ghaita, rebab and oud of Marrakesh over iron castanets, two against three.
 "Mansur": {
  "root": 57, "mode": "hijaz", "bpm": 90, "beats": 3, "solo": "shawm", "second": "fiddle", "low": "reedpipe", "old": "oud", "bow": "viola", "pluck": "oud", "harp": "harp", "drums": "chaabi", "grace": "arabic",
  "a": "1e 2e 3. 4e | 5e 4e 3h | 3e 4e 5. 6e | 5e 4e 3e 2e 3 | 5e 6e 7. 1'e | 7e 6e 5h | 4e 5e 4e 3e 2e 3e | 2e 3e 1h",
  "b": "1'. 7e 6e 7e | 5h. | 6. 5e 4e 5e | 3h 2 | 1'. 2'e 3'e 2'e | 1'e 7e 6h | 5e 4e 5e 6e 5e 4e | 3e 2e 1h"}
}
