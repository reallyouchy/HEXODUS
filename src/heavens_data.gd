extends RefCounted
## Who and what a people can become once it lives beyond one world: its great people, their works, its orders and laws,
## creeds, ways of life and great questions. Each belongs to one of the three ages in space.
##
## A rule is a set of bonuses. For every place where your people live: food, prod, sch, gold, cult. For the whole realm:
## energy (at home, each turn), mood and loyal (points in every place), and growth, might, preach, sway, study (percent).

## name: [kind, scale, the body they were born in, three deeds, words]
const PEOPLE = {
"Ines Okafor": ["Scientist", "planetary", "", ["probed:6", "built:2", "places:1"], "Read the age of the moons in a cup of dust"],
"Tomas Reyk": ["Artist", "planetary", "", ["places:2", "folk:4", "built:3"], "Painted the first dawn on a world without air"],
"Suri Vale": ["Artist", "planetary", "", ["places:3", "order:1", "works:1"], "Wrote songs to be hummed inside a helmet"],
"Bao Lindqvist": ["Engineer", "planetary", "", ["built:5", "kind:Orbital shipyard", "energy:40"], "Built a shipyard out of the ships that brought it"],
"Mara Adeyemi": ["Merchant", "planetary", "", ["routes:1", "gold:300", "places:2"], "Sold ice to people who lived on it"],
"Brother Anselm Oyelaran": ["Prophet", "planetary", "", ["places:1", "souls:1", "built:3"], "Preached that every world was made to be loved"],
"The Listener of the Belt": ["Prophet", "planetary", "", ["probed:10", "kind:Orbital sanctum", "folk:8"], "Sat nine years alone among the stones and came back smiling"],
"Leila Haddad": ["Statesman", "planetary", "", ["order:1", "laws:1", "places:3"], "Asked the colonies what they wanted, and wrote it down"],
"Commodore Wren Castellan": ["Admiral", "planetary", "", ["fleet:3", "kind:Orbital battery", "kind:Orbital shipyard"], "Never lost a convoy, or an argument"],
"Yuki Marsh": ["Navigator", "planetary", "", ["probed:12", "fleet:2", "energy:30"], "Flew by the shadows of moons"],
"Oru-of-the-Ninth-Tide": ["Scientist", "stellar", "Cephalid", ["stars:12", "inquiries:2", "contacts:1"], "Eight arms, eight notebooks, one question"],
"Hask Tel Vennor": ["Artist", "stellar", "Strider", ["contacts:1", "works:2", "claims:2"], "Carves with starlight and a very long lens"],
"Quill": ["Artist", "stellar", "Winged", ["claims:3", "folk:20", "ways:1"], "Composes for wind, on worlds that have none"],
"Architect Dorn Uluru": ["Engineer", "stellar", "Colossus", ["built:12", "kind:Relay", "claims:3"], "Calls a bridge between stars a small job"],
"Zhi Marrow": ["Merchant", "stellar", "Mantid", ["routes:3", "gold:800", "contacts:1"], "Counts in base six and always comes out ahead"],
"Seer Amaranth": ["Prophet", "stellar", "Crystalline", ["souls:4", "creeds:1", "claims:2"], "Has thought about one star for four thousand years"],
"The Pilgrim Ndiaye": ["Prophet", "stellar", "", ["flock:1", "stars:20", "souls:3"], "Walked the length of every ship to every star"],
"Chancellor Ivo Strand": ["Statesman", "stellar", "", ["laws:3", "contacts:2", "claims:4"], "Held eleven systems together with patient letters"],
"Fleetmother Krax": ["Admiral", "stellar", "Saurian", ["fleet:6", "claims:4", "kind:Stellar shipyard"], "Retired twice. The raiders remember both times"],
"Pathfinder Senna Moreau": ["Navigator", "stellar", "", ["stars:25", "kind:Relay", "fleet:4"], "Drew the lanes that everyone else calls natural"],
"The Archivist": ["Scientist", "galactic", "Fungal", ["inquiries:6", "charted:2", "kind:Filament gate"], "A forest that reads"],
"Sorrel of Two Suns": ["Artist", "galactic", "Strider", ["works:6", "charted:2", "places:12"], "Makes pictures that take a century to look at"],
"Echo Nine": ["Artist", "galactic", "Crystalline", ["ways:2", "charted:3", "sway:60"], "Sings on frequencies that only galaxies hear"],
"Vast Tamsin": ["Engineer", "galactic", "Colossus", ["built:25", "kind:Filament gate", "claims:6"], "Measures with light years and rounds up"],
"The House of Osei": ["Merchant", "galactic", "", ["routes:5", "gold:2000", "charted:2"], "One family, four hundred ports, no debts"],
"Last Prophet Ilhan": ["Prophet", "galactic", "", ["creeds:2", "souls:8", "charted:1"], "Says that the web is a hand, and is still open"],
"The Quiet One": ["Prophet", "galactic", "Fungal", ["flock:2", "charted:2", "souls:6"], "Answers before the question, and is always kind"],
"Speaker Amina Rho": ["Statesman", "galactic", "", ["laws:4", "sway:80", "places:12"], "Gave every species a chair that fits"],
"Lord Admiral Thessaly": ["Admiral", "galactic", "Mantid", ["fleet:10", "kind:Galactic shipyard", "charted:2"], "Turned back the dark once, with nine ships"],
"Wayfarer Juno Bright": ["Navigator", "galactic", "", ["charted:3", "stars:40", "fleet:6"], "Has been farther than the maps, and brought the maps"]}

## The humans among them borrow the faces of the company's governors, each in the dress of the age.
const FACES = {"Ines Okafor": "amara12", "Tomas Reyk": "baldric12", "Suri Vale": "kamala12", "Bao Lindqvist": "dario12", "Mara Adeyemi": "esi12", "Brother Anselm Oyelaran": "farouk12", "The Listener of the Belt": "lucan12", "Leila Haddad": "ingrid12", "Commodore Wren Castellan": "joaquin12", "Yuki Marsh": "chiyo12",
 "The Pilgrim Ndiaye": "esi13", "Chancellor Ivo Strand": "lucan13", "Pathfinder Senna Moreau": "ingrid13", "The House of Osei": "amara14", "Last Prophet Ilhan": "farouk14", "Speaker Amina Rho": "kamala14", "Wayfarer Juno Bright": "chiyo14"}

## kind: [what it means to have them live in a place, that bonus, what they do when they act, icon]
const KINDS = {
"Scientist": ["sch", 4, "Answers half of the question in hand", "Knowledge"],
"Artist": ["cult", 4, "Makes a great work. Each has two to give", "../production/masks"],
"Engineer": ["prod", 4, "Finishes the order under way where they stand", "Workshop"],
"Merchant": ["gold", 6, "Strikes a deal worth a fortune", "../production/tithe"],
"Prophet": ["preach", 5, "Adds a creed to your faith, or founds one", "Religion"],
"Statesman": ["loyal", 3, "Wins the ear of every people you know", "Government"],
"Admiral": ["guard", 1, "Repairs every fleet and raises its rank", "Military"],
"Navigator": ["food", 4, "Surveys everything near the place where they stand", "../production/compass"]}

## Works of the artists above: [who, kind, words]
const WORKS = {
"Dawn Without Air": ["Tomas Reyk", "Painting", "Black sky, white ground, and one red line where the light begins"],
"Forty Footprints": ["Tomas Reyk", "Painting", "The first settlers, seen only by where they stepped"],
"Helmet Songs": ["Suri Vale", "Music", "Made to be sung to nobody, a hand's breadth from your own face"],
"Letters to the Blue": ["Suri Vale", "Writing", "What the children of the domes asked their grandparents"],
"The Long Lens": ["Hask Tel Vennor", "Sculpture", "A mirror of ice that burns one shape into a moon each year"],
"Eclipse in Seven Parts": ["Hask Tel Vennor", "Sculpture", "Seven stones, lined up only once in a lifetime"],
"Concerto for No Wind": ["Quill", "Music", "Felt through the floor by an audience in silence"],
"Migration": ["Quill", "Writing", "One sentence, as long as a flight between two stars"],
"The Slow Mural": ["Sorrel of Two Suns", "Painting", "It changes by one color every eleven years"],
"Portrait of a Galaxy Asleep": ["Sorrel of Two Suns", "Painting", "Painted from outside, in the last light to leave it"],
"Hymn on the Hydrogen Line": ["Echo Nine", "Music", "Every radio telescope heard it, and nobody turned it off"],
"What the Void Said Back": ["Echo Nine", "Writing", "A transcript. Most of it is pauses"]}

## Things left by whoever came before. Explorers bring them home: [where it lay, words]
const FINDS = {
"The Patient Machine": ["in a crater", "It counts something, once every nine days"],
"Seeds of Glass": ["under old ice", "They warm when held"],
"A Door With No Wall": ["adrift in a belt", "It opens. There is only the other side"],
"The Ninefold Knot": ["round a dead star", "No two species see the same shape"],
"Star Chart of Another Sky": ["in a sealed ship", "The constellations are eighty million years old"],
"The Small Crown": ["in a tomb without a planet", "Made for a head the size of a thumb"],
"Song Wire": ["strung between two moons", "The tide still plays it"],
"Tablets of the Drowned World": ["beneath a methane sea", "Mostly recipes, and one apology"],
"The Unfinished Child": ["in a silent workshop", "A robot, complete except for its face"],
"Lantern of the Hush": ["at the edge of the web", "It has never gone out, and nobody lit it"]}
## What each kind of work adds where it is kept.
const GIFTS = {"Painting": {"cult": 3, "gold": 2}, "Music": {"cult": 4}, "Writing": {"cult": 2, "sch": 3}, "Sculpture": {"cult": 3, "prod": 2}, "Find": {"cult": 2, "sch": 2, "gold": 2}}

## Works a place can keep, by what stands there.
const SLOTS = {"Gallery of worlds": 3, "Star theater": 3, "Galactic memory": 5, "World academy": 1, "Stellar university": 2, "Orbital sanctum": 1, "Star cathedral": 2, "Void temple": 2, "Orbital habitat": 1, "Moon ring": 2, "Ringworld": 3}
## What buildings do for culture, faith and loyalty where they stand.
const HOUSES = {
"Orbital sanctum": {"preach": 4, "cult": 1}, "Star cathedral": {"preach": 6, "cult": 3}, "Void temple": {"preach": 10, "cult": 6},
"Gallery of worlds": {"cult": 3}, "Star theater": {"cult": 6}, "Galactic memory": {"cult": 12},
"Colonial court": {"loyal": 2}, "Regional capital": {"loyal": 4}, "Moon ring": {"cult": 4}, "Ringworld": {"cult": 6}, "Space elevator": {"cult": 4}, "Stellar engine": {"cult": 6}, "Dyson sphere": {"cult": 6}}

## Orders of the realm: [scale, discovery, laws it can hold, rule, icon]
const ORDERS = {
"Orbital directorate": ["planetary", "Reusable Heavy-Lift Spacecraft", 1, {"prod": 1}, "../production/station"],
"Colonial compact": ["planetary", "Artificial Gravity", 2, {"mood": 8, "growth": 15}, "../production/council"],
"Free traders' charter": ["planetary", "Cryptocurrency", 2, {"gold": 2}, "../production/market"],
"Keepers of the creed": ["planetary", "Stellar Constitution", 2, {"preach": 40, "cult": 1}, "../production/temple"],
"Interstellar commonwealth": ["stellar", "Interstellar Propulsion", 3, {"loyal": 1, "food": 1, "prod": 1}, "../production/forum"],
"Stellar hegemony": ["stellar", "Stellar Engineering Science", 3, {"might": 20, "prod": 2}, "../production/crown"],
"Concord of minds": ["stellar", "Superintelligent Systems", 3, {"sch": 2, "study": 20}, "../production/wisdom"],
"Galactic federation": ["galactic", "Galactic Charter", 4, {"loyal": 2, "gold": 2, "sway": 30}, "../production/rostra"],
"Eternal throne": ["galactic", "Black Hole Singularity", 4, {"might": 30, "prod": 3, "loyal": 1}, "../production/court"],
"The Unity": ["galactic", "Universal Consciousness", 5, {"mood": 15, "cult": 3, "sch": 3}, "../production/halo"]}

const LAWS = {
"Homestead grants": ["planetary", "Reusable Heavy-Lift Spacecraft", {"growth": 25}, "../production/settler"],
"Work rotations": ["planetary", "Reusable Heavy-Lift Spacecraft", {"prod": 1}, "Workshop"],
"Oxygen rights": ["planetary", "Artificial Gravity", {"mood": 10}, "../production/heal"],
"Free ports": ["planetary", "Cryptocurrency", {"gold": 1}, "../production/harbor"],
"Schools under glass": ["planetary", "Astrobiology", {"sch": 1}, "../production/school"],
"Orbital drill": ["planetary", "Lasers", {"might": 10}, "../production/shield"],
"The long letters": ["stellar", "Interstellar Propulsion", {"loyal": 2}, "../production/quill"],
"Pilgrim lanes": ["stellar", "Space Navigation", {"preach": 30, "gold": 1}, "../production/palmer"],
"Patron stars": ["stellar", "Interstellar Propulsion", {"cult": 2}, "../production/masks"],
"Alien embassies": ["stellar", "Universal Translator", {"sway": 30}, "Diplomacy"],
"Open archives": ["stellar", "Superintelligent Systems", {"study": 25}, "../production/library"],
"Filament tithe": ["galactic", "Dark Energy", {"gold": 4}, "../production/tithe"],
"Shared memory": ["galactic", "Technological Singularity", {"sch": 3}, "../production/scrolls"],
"The common dream": ["galactic", "Universal Consciousness", {"mood": 12, "loyal": 1}, "../production/moons"],
"War against silence": ["galactic", "Dark Energy", {"might": 25}, "../production/sword"]}

## Creeds: [tier, rule, icon]. Their yields count only in places that keep your faith.
const CREEDS = {
"Light of the first star": [1, {"food": 1}, "../production/sunwheel"],
"Every world a temple": [1, {"cult": 2}, "../production/temple"],
"Breath is holy": [1, {"mood": 10}, "../production/wings"],
"The long walk": [1, {"growth": 25}, "../production/palmer"],
"Work of many hands": [1, {"prod": 1}, "../production/pray"],
"Stars are ancestors": [2, {"sch": 2}, "Star"],
"Many shapes, one soul": [2, {"preach": 50, "sway": 20}, "../production/masks"],
"Pilgrim fleets": [2, {"gold": 3}, "../production/ark"],
"Guardians of the dark": [2, {"might": 15}, "../production/shield"],
"Vigil of the colonies": [2, {"loyal": 3}, "../production/candles"],
"The web is one mind": [3, {"sch": 4, "study": 15}, "../production/eye"],
"Song against the Hush": [3, {"cult": 5}, "../production/horn"],
"Garden of galaxies": [3, {"food": 3, "growth": 30}, "../production/tree"],
"The last harbor": [3, {"mood": 15, "loyal": 3}, "../production/lighthouse"],
"Crown of creation": [3, {"prod": 3, "gold": 3}, "../production/crown"]}

## Ways of life: what earns them, a name for each age, the bonus (worth one, two and three times as much), icon.
const WAYS = {
"Settling": ["places where your people live", ["Dome gardeners", "Children of the long ships", "Seeders of the web"], {"growth": 10, "food": 1}, "../production/wheat"],
"Learning": ["great questions answered", ["Watchers of skies", "Readers of starlight", "Keepers of first causes"], {"sch": 1}, "Knowledge"],
"Trading": ["trade routes in space", ["Belt hawkers", "Lane families", "Princes of the filament"], {"gold": 1}, "Gold"],
"Guarding": ["warships in your fleets", ["Orbit wardens", "Star marshals", "The last watch"], {"might": 8}, "../production/shield"],
"Making": ["great works you keep", ["Vacuum painters", "Nebula weavers", "Dreamers in the dark"], {"cult": 1}, "../production/masks"],
"Believing": ["places that keep your faith", ["Moon hermits", "Pilgrims of the spiral", "Choir of the void"], {"preach": 15, "mood": 3}, "../production/candles"]}

## Great questions: [scale, discovery, kinds of place that must be surveyed, work, rule, what is asked, icon]
const QUESTIONS = {
"How worlds are made": ["planetary", "Reusable Heavy-Lift Spacecraft", ["Belt", "Dwarf"], 70, {"prod": 1}, "Weigh the stones that never became a planet", "../production/peak"],
"Living without weight": ["planetary", "Artificial Gravity", ["Moon"], 90, {"growth": 20, "mood": 5}, "Learn what a body needs when nothing pulls on it", "../production/heal"],
"Storms of the giants": ["planetary", "Fusion Power", ["Gas giant"], 110, {"energy": 4}, "Follow one storm all the way down", "Environment"],
"Are we alone?": ["planetary", "Astrobiology", ["Comet", "Ice giant"], 130, {"sway": 20, "cult": 1}, "Look for life in the oldest ice", "../production/microscope"],
"Cradles of light": ["stellar", "Interstellar Propulsion", ["Nebula"], 260, {"food": 1, "growth": 15}, "Watch a star begin", "../production/lamp"],
"Hearts of dead stars": ["stellar", "Stellar Engineering Science", ["Neutron star"], 320, {"might": 15}, "Time the pulse of a star that has gone out", "Hour"],
"Minds unlike ours": ["stellar", "Universal Translator", ["contact"], 340, {"sway": 40}, "Learn one alien word that has no translation", "Diplomacy"],
"Edge of the abyss": ["stellar", "Black Hole Singularity", ["Black hole"], 400, {"sch": 2}, "Send a clock where time stops, and read it", "../production/halo"],
"The shape of everything": ["galactic", "Space Navigation", ["1"], 700, {"study": 30}, "Map the web from the inside", "Atlas"],
"What the dark is made of": ["galactic", "Dark Energy", ["2"], 850, {"energy": 20, "prod": 2}, "Catch a piece of what is not there", "../production/yinyang"],
"The voice of the Hush": ["galactic", "Dark Energy", ["3"], 950, {"might": 20, "loyal": 1}, "Listen to it. Somebody has to", "../production/horn"],
"First light": ["galactic", "Big Bang Singularity", ["3"], 1200, {"cult": 4, "sch": 3}, "See the moment before there was anything to see", "../production/sky"]}
