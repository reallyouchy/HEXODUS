extends RefCounted
## Shared themes for those who are no great people: city states by the shore or land they live on, and the barbarian clans by their way of life.
## The rows are of the same kind as in anthem_book.gd. They are heard in the age you live in yourself.
const BOOK = {
 # Old harbours of the inner sea: strings of the quay, a clarinet at the lamp.
 "StatesSea": {
  "root": 57, "mode": "dorian", "bpm": 90, "beats": 4, "solo": "clarinet", "second": "violin", "low": "reedpipe", "old": "lyre", "bow": "viola", "pluck": "mandolin", "harp": "guitar", "drums": "greek", "grace": "snap",
  "a": "3e 4e 5 3e 2e 1 | 2. 3e 4h | 3e 4e 5 6e 5e 7 | 5h. - | 1'e 7e 6 7 1' | 2'. 1'e 6h | 5 4e 3e 4 2 | 1h. -",
  "b": "1'h 7e 6e 5 | 6h 4h | 5. 6e 5 3 | 4h. - | 3' 1' 2'e 1'e 7 | 6 7e 1'e 5h | 3e 4e 5 4 2 | 1w"},
 # Caravan and desert cities: reed, plucked strings and the walking camel.
 "StatesSands": {
  "root": 58, "mode": "hijaz", "bpm": 76, "beats": 4, "solo": "duduk", "second": "fiddle", "low": "reedpipe", "old": "oud", "bow": "violin", "pluck": "dulcimer", "harp": "harp", "drums": "nile", "grace": "arabic",
  "a": "5h 4e 3e 4 | 5 6e 5e 3h | 5h 6e 7e 1' | 6h. - | 7 1'e 2'e 1' 7 | 6. 7e 5h | 4 3e 4e 5e 4e 2 | 1h. -",
  "b": "1 3 4e 5e 4 | 3h 5h | 4 6 5e 4e 3 | 4h. - | 1'. 7e 1' 2' | 7e 6e 7 5h | 6e 5e 4e 3e 4 2 | 1w"},
 # Cities near the sky, in two ranges of the world: pipes, bells and thin air.
 "StatesHeights": {
  "root": 59, "mode": "major", "bpm": 74, "beats": 4, "solo": "panflute", "second": "shawm", "low": "throat", "old": "dulcimer", "bow": "recorder", "pluck": "mandolin", "harp": "harp", "drums": "andes", "grace": "slide",
  "a": "6, 1e 2e 3h | 5. 3e 2h | 6, 1e 2e 3 5 | 6h. - | 1' 6e 5e 6 1' | 2'. 1'e 6h | 5 3e 2e 3 6, | 1h. -",
  "b": "6h 5e 3e 5 | 6 1' 5h | 3. 5e 6 5 | 3h. - | 2'e 3'e 2' 1' 6 | 1'. 6e 5h | 3 5e 3e 2 6, | 1w"},
 # Towns of cold rivers, amber and monasteries.
 "StatesNorth": {
  "root": 55, "mode": "dorian", "bpm": 82, "beats": 4, "solo": "recorder", "second": "voice", "low": "bagpipe", "old": "harp", "bow": "fiddle", "pluck": "dulcimer", "harp": "piano", "drums": "tabor", "grace": "trill",
  "a": "5 3e 4e 5 1' | 7 6e 5e 6h | 5 3e 4e 5 4 | 2h. - | 3 4e 5e 6 7 | 1'. 7e 5h | 6e 5e 4 3e 4e 2 | 1h. -",
  "b": "1' 1'e 2'e 7h | 5 6e 7e 5h | 4 4e 5e 6 4 | 5h. - | 3'. 2'e 1' 2' | 7 6e 5e 6h | 5e 4e 3 4 2 | 1w"},
 # Cities of stone, bronze and cattle: thumb pianos and talking drums.
 "StatesSavannah": {
  "root": 60, "mode": "mixolydian", "bpm": 100, "beats": 4, "solo": "whistle", "second": "voice", "low": "conch", "old": "kalimba", "bow": "oohs", "pluck": "marimba", "harp": "guitar", "drums": "djembe", "grace": "snap",
  "a": "1'e 6e 5 3 5e 6e | 5 3e 2e 3h | 1'e 6e 5 6 1' | 2'h. - | 3'e 2'e 1' 2' 6 | 5 6e 1'e 5h | 3e 5e 3 2 5, | 1h. -",
  "b": "3 3e 5e 3 2 | 1 2 3h | 5 5e 6e 5 3 | 2h. - | 6 6e 1'e 6 5 | 1' 2'e 1'e 6h | 5 3e 2e 3 2 | 1w"},
 # Islands and warm ports: slack strings, shakers and the surf.
 "StatesIsles": {
  "root": 57, "mode": "major", "bpm": 96, "beats": 4, "solo": "ocarina", "second": "clarinet", "low": "conch", "old": "marimba", "bow": "oohs", "pluck": "guitar", "harp": "hawaiian", "drums": "samba", "grace": "slide",
  "a": "5 6e 5e 3h | 4e 5e 4 2h | 3 4e 3e 1 3 | 5h. - | 6 1'e 7e 6 5 | 4 6e 5e 3h | 2 3e 4e 3 2 | 1h. -",
  "b": "1'. 6e 1' 2' | 1'e 6e 5h 3 | 4. 6e 5 4 | 3h. - | 2'e 3'e 2' 1' 6 | 5 1' 6h | 5e 4e 3 5 2 | 1w"},
 # The straits where every ship passes: bronze keys, a bowed string and lanterns.
 "StatesStraits": {
  "root": 58, "mode": "major", "bpm": 84, "beats": 4, "solo": "flute", "second": "erhu", "low": "harmonium", "old": "gamelan", "bow": "viola", "pluck": "guzheng", "harp": "marimba", "drums": "ching", "grace": "slide",
  "a": "5 3e 5e 6h | 5e 3e 2 1 3 | 5 3e 5e 6 1' | 2'h. - | 1' 2'e 3'e 2' 1' | 6 1'e 6e 5h | 3 2e 3e 5 2 | 1h. -",
  "b": "2h 3e 5e 3 | 2 1 6,h | 3h 5e 6e 5 | 3h. - | 6 5e 6e 1' 2' | 3'. 2'e 1'h | 6e 5e 3 5 2 | 1w"},
 # Free harbours at the stars.
 "StatesStars": {
  "root": 56, "mode": "lydian", "bpm": 88, "beats": 4, "solo": "flute", "second": "voice", "low": "choir", "old": "harp", "bow": "viola", "pluck": "celesta", "harp": "harp", "drums": "tabla", "grace": "plain",
  "a": "1 3e 5e 7h | 6. 5e 4h | 1 3e 5e 7 2' | 5h. - | 3'. 2'e 7 1' | 6 7e 5e 6h | 4e 5e 3 4 2 | 1h. -",
  "b": "5h 2' 1' | 7. 5e 6h | 4h 1' 7 | 6h. - | 2'e 3'e 1' 7 5 | 6e 7e 1' 5h | 4. 3e 5 2 | 1w"},
 # Hunters and smiths of the woods and hills: war drums, a horn between the trees.
 "ClansWood": {
  "root": 55, "mode": "minor", "bpm": 92, "beats": 4, "solo": "horn", "second": "fiddle", "low": "throat", "old": "lyre", "bow": "cello", "pluck": "dulcimer", "harp": "harp", "drums": "norse", "grace": "snap",
  "a": "1 1 7,e 1e 3 | 2e 1e 7, 1h | 1 1 3e 4e 5 | 4h. - | 7 7 6e 5e 7 | 5. 4e 3h | 4e 3e 2 3 7, | 1h. -",
  "b": "5h 7. 6e | 5 3 4h | 3h 6. 5e | 4h. - | 1' 1' 7e 1'e 3' | 2'e 1'e 7 5h | 4 3e 4e 5 7, | 1w"},
 # Riders of the plains and dunes.
 "ClansRiders": {
  "root": 57, "mode": "phrygian", "bpm": 116, "beats": 4, "solo": "shawm", "second": "morin", "low": "throat", "old": "mandolin", "bow": "fiddle", "pluck": "shamisen", "harp": "dulcimer", "drums": "gallop", "grace": "slide",
  "a": "1 5e 5e 5 4e 5e | 6. 5e 4h | 1 5e 5e 7 6e 5e | 4h. - | 1' 1'e 7e 1' 2' | 7. 6e 5h | 4e 5e 4e 3e 2 3e 2e | 1h. -",
  "b": "4e 4e 5 4e 3e 2 | 3h 1h | 4e 4e 5 6 7 | 5h. - | 2'e 1'e 7 1'h | 7e 6e 5 6 4 | 5e 4e 3 2 2 | 1w"},
 # Reavers of cold seas and fog: a chant at the oars.
 "ClansSea": {
  "root": 54, "mode": "minor", "bpm": 90, "beats": 4, "swing": true, "solo": "voice", "second": "bagpipe", "low": "conch", "old": "lyre", "bow": "fiddle", "pluck": "mandolin", "harp": "harp", "drums": "bodhran", "grace": "snap",
  "a": "5, 1 1d 2t 3 | 4 3d 2t 1h | 5, 1 3d 4t 5 | 4h. - | 5 7 7d 6t 5 | 1' 7d 5t 5h | 4 3d 4t 5 7, | 1h. -",
  "b": "1'h 7d 5t 7 | 6 5d 4t 5h | 6h 5d 4t 3 | 2h. - | 3'd 2't 1' 7 1' | 7d 6t 5 4h | 3d 4t 5 4 2 | 1w"},
 # Ambushers of leaf, mire and reef: wood, breath and poison.
 "ClansGreen": {
  "root": 58, "mode": "phrygian", "bpm": 98, "beats": 4, "solo": "ocarina", "second": "whistle", "low": "didgeridoo", "old": "marimba", "bow": "oohs", "pluck": "kalimba", "harp": "marimba", "drums": "island", "grace": "slide",
  "a": "1e 2e 1 5e 4e 5 | 3e 2e 1 2h | 1e 2e 1 5e 6e 7 | 5h. - | 6e 7e 6 1'e 7e 6 | 5 6e 5e 4h | 3e 4e 3e 2e 3 7, | 1h. -",
  "b": "5 1' 6e 5e 6 | 4h 3h | 5 1' 7e 6e 5 | 6h. - | 2' 1'e 2'e 3' 1' | 7e 6e 5 7h | 5 3e 4e 2 3e 2e | 1w"},
 # Those who burn and those who hunt by day: great drums and a cry over the ash.
 "ClansFire": {
  "root": 56, "mode": "hungarian", "bpm": 104, "beats": 4, "solo": "shawm", "second": "voice", "low": "throat", "old": "guitar", "bow": "cello", "pluck": "marimba", "harp": "harp", "drums": "shields", "grace": "trill",
  "a": "1' 7e 6e 5h | 3e 2e 1 2 5, | 1' 7e 6e 5 7 | 1'h. - | 2' 3'e 2'e 1' 7 | 6. 7e 5h | 3 5e 3e 2 7, | 1h. -",
  "b": "1e 1e 1 3 2 | 1e 1e 1 5h | 6e 6e 6 7 6 | 5h. - | 3'. 2'e 3' 1' | 7 1'e 7e 6h | 5e 3e 5 2 7, | 1w"},
 # Pirates between the stars.
 "ClansStars": {
  "root": 55, "mode": "phrygian", "bpm": 108, "beats": 4, "solo": "bagpipe", "second": "horn", "low": "throat", "old": "guitar", "bow": "viola", "pluck": "banjo", "harp": "harp", "drums": "march", "grace": "slide",
  "a": "1. 1e 2 1 | 5h 4e 3e 2 | 1. 1e 2 3 | 6h. - | 5 7e 1'e 2' 1' | 7e 6e 7 5h | 6 5e 3e 4 2 | 1h. -",
  "b": "7e 7e 1' 7 5 | 6h 3h | 5e 5e 6 5 3 | 4h. - | 1' 2'e 3'e 2'h | 1'e 7e 6 7 5 | 4e 3e 2 5 2 | 1w"}
}
const WHOSE = {
 "StatesSea": ["Tyre", "Byblos", "Argos", "Dodona", "Ragusa", "Beirut", "Algiers", "Valletta", "Venice", "Monaco"],
 "StatesSands": ["Palmyra", "Bukhara", "Kish", "Hattusa", "Doha", "Maragheh", "Muscat", "Petra", "Timbuktu", "Mogadishu", "Zanzibar"],
 "StatesHeights": ["Kathmandu", "Lhasa", "Caral", "La Paz", "Tiwanaku", "Santiago", "Cahokia"],
 "StatesNorth": ["Armagh", "Geneva", "Reykjavik", "Novgorod", "Riga", "Vilnius", "Yerevan"],
 "StatesSavannah": ["Great Zimbabwe", "Benin City", "Durban"],
 "StatesIsles": ["Rapa Nui", "Nan Madol", "Apia", "Havana", "Nassau", "Panama"],
 "StatesStraits": ["Singapore", "Malacca", "Kuala Lumpur", "Hong Kong"],
 "ClansWood": ["Wolf clan", "Iron clan", "Stone kin"], "ClansRiders": ["Horse lords", "Dune riders"], "ClansSea": ["Sea wolves", "Frost kin", "Fog islanders"],
 "ClansGreen": ["Vine people", "Mire folk", "River rats", "Reef pirates"], "ClansFire": ["Ash people", "Lion clan"]
}
## The theme of a small power, by its name in src/clans.gd. A free city that broke away has none.
static func of(post, name):
 if post.has("star"): return "StatesStars" if post.type == "Envoy" else "ClansStars"
 for k in WHOSE: if name in WHOSE[k]: return k
 return ""
