# HEXODUS 0.43.0 • A world built into the land

What changed, what was measured, and what was not. The comparison is with 0.42.0 at `a9d3cc8`.

## Coverage

| Part of the catalog | What was done | Checked by |
|---|---|---|
| Settlements, camp to great city | Laid along their roads, floors chosen to ask least of the hill, stairs and footings, ground under the town worn up to 48% smoother | `contact`, `easing`, `cracks` |
| Homes and civic buildings | Civic models rebuilt, each fitted to the slope, a greatest height for each kind | `contact`, `sizes` |
| City walls, aqueducts, fences, sea walls, cables | One chain of pieces that share their ends, over any slope | `contact` (seams within 0.3 thousandths of a tile, cables 0.7) |
| Roads and bridges | Meet at one point on every border, bend round buildings, decks level over the water | `contact`, `seams` |
| Farms, terraces, mines, quarries, mills, forts, power | Seated by the land, kept off rivers | `contact`, `earthworks`, `fieldwork` |
| Works that live by the river | Hoover Dam in a deep canyon with its lake, hydro dam, watermill with a weir and white water, tin dredge pond, canal gardens, ghats. The river itself is led to them | `rivers` |
| 67 built wonders | Each has its own land, biome and shore rule. Sizes evened out. No square or round pads. Potala and Sigiriya built into rock. Colossus, lighthouse and mausoleum in the shallows | `lands`, `wonder_sizes`, `rivers`, `usual_wonders` |
| Great Wall | Rings the six tiles round its city, with towers and gates. It stops at water and rivers. Land troops in the ring defend 25% better, though not in the city, on water or on mountains | `longwall` |
| Thirty new companies | Rules, models, icons, stories, computer play, counters, retraining, saves | `companies`, `companies_replay` |
| Trees, shrubs and grasses | Drawn 15% smaller, so towns and armies read clearly | pictures |
| Natural wonders | Not rebuilt in this version | |
| Older unit models | Not rebuilt in this version. They keep their size and formations | `scale` |

## Contact with the ground

The hardest legal town sites on world 78, in thousandths of a tile width. A house is about 40 high.

| Measure | Half of all below | 95% below | Worst |
|---|---:|---:|---:|
| Air under a building | 0 | 0 | 8.6 |
| Ground above a floor | 0 | 14 | 42.9 |
| Buildings overlapping, where they do | 2 | 9 | 21.4 |
| Road off the ground (bridge approaches included) | 0.5 | 5.4 | 23.4 |
| Road ends at a border | 0 | 0 | 0 |
| Air under a wall | 0 | 0 | 2.6 |
| Gap between wall pieces | 0.2 | 0.2 | 0.3 |

Steepest road: 120%, on a short spur at tile 2008 of the test world. The next is 43%. Worst burials: huts at tiles 208 and 795. Worst overlap: a barn against a house at tile 81. The report prints every worst case with its tile:

```
LIST=1 PART=0 PARTS=3 godot --headless --path . --script tests/contact.gd
```

Ground under towns: the usual slope between two doorsteps falls from 26% to 20%, the steepest twentieth from 117% to 82%. No point moves more than 4% of a tile width, and nothing moves on shores, river banks or mountains.

## The thirty companies

| Age | Company | Needs | Work | Strength | Reach | Moves | Materials | Train it when | What beats it | Beside its neighbour |
|---|---|---|---:|---:|---:|---:|---|---|---|---|
| Old Stone | **Stone throwers** | Hunting & Gathering | 4 | 5 | 2 | 2 | 1 Stone | You need cheap cover in the first turns, before anyone can shape a spear. | Anything that reaches them: spearmen, warriors, wolves. | Wood spearmen throw harder but need Stone Tools. |
| Old Stone | **Fire raiders** | Fire | 8 | 10 | 1 | 3 | 1 Wood | A camp or village must fall quickly, above all at midnight. | Spearmen, and archers who see them coming. | Spearmen hold ground better. Raiders are for settlements. |
| Middle Stone | **Slingers** | Pottery | 8 | 10 | 2 | 3 | 1 Stone | The land is open and wood is scarce. | Horsemen, and anyone who catches them in close. | Archers reach three tiles, and cost more. |
| Middle Stone | **Ambushers** | Animism | 10 | 13 | 1 | 3 | 1 Wood | The fighting is among trees, or a neighbour's road runs through them. | Shield bearers and archers on open ground. | Spearmen are steadier in the open and stop riders. |
| New Stone | **Shield bearers** | Construction | 11 | 14 | 1 | 2 | 1 Wood | Archers and slingers are thinning your line. | Axemen, chariots and siege engines. | Spearmen are cheaper and better against riders. |
| New Stone | **War canoe** | Construction | 9 | 10 | 1 | 4 | 2 Wood | You want the coast before anyone can sail. | Archers on shore, and galleys. | Galleys come later, hit harder and shoot. |
| Copper | **Axemen** | Metallurgy | 12 | 18 | 1 | 2 | 1 Copper, 1 Wood | The enemy hides behind shields. | Dagger-axemen by reach, archers at a distance, horsemen on open ground. | Ambushers are cheaper, need no copper and win in woods. |
| Copper | **Javelin throwers** | Hierarchy | 12 | 15 | 2 | 3 | 1 Wood | Chariots, riders or elephants are coming. | Shield bearers and archers. | Slingers do better against foot on open ground. |
| Bronze | **Dagger-axemen** | Bronze | 15 | 22 | 1 | 2 | 1 Bronze, 1 Wood | Chariots and horsemen rule the plain. | Bronze Guard and archers. | Bronze Guard are stronger against foot. Spearmen cost no bronze. |
| Bronze | **Boarding galley** | Sailing | 15 | 19 | 1 | 4 | 2 Wood | Enemy ships must be taken, not only harassed. | Archers and catapults ashore, and ships that keep their distance. | Galleys shoot two tiles and cost less. |
| Iron | **Heavy slingers** | Iron | 17 | 26 | 2 | 3 | 1 Stone | Armored foot or heavy riders lead the enemy line. | Horsemen, and any foot that closes. | Archers reach farther and do better against the unarmored. |
| Iron | **Battering ram** | Engineering | 20 | 24 | 1 | 2 | 2 Stone, 2 Wood | Walls stand in the way and you can bring foot along to guard it. | Anyone who sallies out on foot. | Catapults strike from three tiles but move one. |
| Early Middle | **Outriders** | Stirrup | 18 | 22 | 1 | 6 | 1 Horses, 1 Wood | You need eyes, and something fast enough to finish the wounded. | Pikemen, dagger-axemen, mounted crossbowmen. | Knights hit far harder and cost iron. |
| Early Middle | **Shieldmen** | Machines | 20 | 29 | 1 | 2 | 2 Iron, 1 Wood | A pass, a bridge or a city must be held. | Heavy slingers, crossbows and siege engines. | Pikemen stop riders. Shieldmen stop arrows and swords. |
| High Middle | **Mounted crossbowmen** | Architecture | 27 | 30 | 2 | 4 | 1 Horses, 2 Iron, 1 Wood | You must wear down knights or slow foot without being caught. | Pikemen, archers in woods, musketeers. | Outriders are cheaper and faster but must close in. |
| High Middle | **Arbalest crew** | Architecture | 28 | 35 | 3 | 1 | 2 Wood | A city or a crossing needs a steady guard with reach. | Cavalry, and trebuchets. | Trebuchets break walls. Arbalests break men. |
| High Middle | **Handgunners** | Gunpowder | 26 | 38 | 2 | 2 | 1 Bronze, 1 Wood | You have no iron to spare for muskets, and armor to stop. | Hussars, and cannon. | Musketeers are stronger and quicker but cost iron and more work. |
| High Middle | **Bombard** | Gunpowder | 42 | 51 | 3 | 1 | 3 Iron, 2 Stone, 1 Wood | Great walls must come down and you can afford it. | Cavalry, and any foot that reaches it. | Cannon cost less and serve better in the field. |
| Early Modern | **Dragoons** | Classical Physics | 34 | 44 | 2 | 5 | 1 Horses, 2 Iron, 1 Wood | A gap must be filled fast, on any ground. | Pikemen up close, massed riflemen. | Hussars are cheaper and better at riding men down. |
| Early Modern | **Mortar crew** | Classical Physics | 40 | 52 | 3 | 1 | 3 Iron, 2 Stone, 1 Wood | The enemy has dug in, or sits in a fort. | Dragoons, hussars and ironclads. | Bombards are better against bare walls, cannon cost less. |
| Industrial | **Machine gun crew** | Steel | 46 | 56 | 2 | 2 | 2 Steel | Foot and cavalry come at you across open ground. | Artillery, tanks and bombers. | Riflemen march faster and hold hills better. |
| Industrial | **Torpedo boat** | Internal Combustion | 48 | 57 | 2 | 7 | 1 Oil, 3 Steel | Ironclads or battleships hold the sea. | Destroyers, aircraft, and guns ashore. | Ironclads take a beating. Torpedo boats give one. |
| Information | **Mobile air defense** | Computers | 64 | 64 | 3 | 3 | 2 Steel | The enemy flies. It meets aircraft and cruise missiles within three tiles. | Tanks, and any strong foot. | Jet fighters guard six tiles but must stay in a city. |
| Industrial | **Marines** | Internal Combustion | 56 | 66 | 1 | 4 | 2 Steel | A coast or river line must be forced. | Tanks, and machine guns inland. | Infantry shoot two tiles and hold home ground better. |
| Planetary | **Powered infantry** | Nueral Chip | 92 | 104 | 1 | 4 | 3 Components | Defended cities must be taken late in the game. | Missile teams massed, cruise missiles, craft in orbit. | Mech infantry cost steel instead of components and shoot two tiles. |
| Planetary | **Orbital interceptor** | Reusable Heavy-Lift Spacecraft | 112 | 84 | 5 | 8 | 3 Components | Enemy craft circle over your land. | Star cruisers and battle stations. | Orbital fleets are older, a little weaker, and strike from farther. |
| Stellar | **Escort corvette** | Space Navigation | 122 | 92 | 6 | 11 | 3 Components | Heavy ships travel and need a screen. | Star cruisers, siege monitors. | Warp frigates strike harder alone. |
| Stellar | **Siege monitor** | Stellar Engineering Science | 178 | 126 | 9 | 4 | 4 Components | A world or a fortress must be reduced from orbit. | Phase skirmishers, escort corvettes in number. | Battle stations are stronger all round and cost far more. |
| Galactic | **Phase skirmisher** | Big Bang Singularity | 184 | 122 | 7 | 12 | 5 Components | Slow heavy ships must be picked apart. | Battle stations, and fleets that keep together. | Heavy line ships win a straight fight. |
| Galactic | **Heavy line ship** | Technological Singularity | 238 | 160 | 7 | 5 | 6 Components | One blow must decide a war between worlds. | Several phase skirmishers, siege monitors at range. | Battle stations reach farther and cost less, but hardly move. |

Every one is open to all peoples. The test trains each, checks that it beats what it is meant to beat better than its neighbour does, and that its own counter beats it.

### Whole games by the computer

| World | Version | Turns | Kinds raised | Most common |
|---|---|---:|---:|---|
| 1847 | 0.42.0 | 160 | 8 | Spearmen 49% |
| 1847 | 0.43.0 | 157 | 16 | Hunter-gatherer 34%, Spearmen 13%, Slingers 10% |
| 78 | 0.42.0 | 150 | 9 | Spearmen 40% |
| 78 | 0.43.0 | 154 | 21 | Spearmen 12% |

Turn time, middle and worst, in ms: 146 and 814 before, 120 and 524 now (world 1847); 152 and 595 before, 169 and 620 now (world 78). These games were played before the Great Wall bonus was added. All four ended in economic hegemony by turn 160, so companies of the Modern ages and later have been tested one by one but have not been seen in a whole computer game.

## Performance

The same town, land and camera, 640 by 360, drawn in software on four processor cores. **Not measured on a graphics card.** Frame times only serve to compare the two.

| | 0.42.0 | 0.43.0 |
|---|---:|---:|
| Open a world, ms | 6462 | 6186 |
| Build a town and its works, ms | 4839 | 5797 |
| Near: draw calls / triangles / frame ms | 271 / 2.42 M / 1151 | 281 / 2.43 M / 1102 |
| Middle: draw calls / triangles / frame ms | 260 / 3.08 M / 1787 | 263 / 3.07 M / 1621 |
| Far, settled: draw calls / triangles | 210 / 0.65 M | 214 / 0.65 M |
| Video memory, MB | 195 | 202 |
| Program memory, MB | 122 | 124 |
| Models on disk, MB | 101 | 105 |

## Pictures

`docs/world-0.43/` holds pictures before and after from the same camera, and a short clip that walks round a town. The clip and the pictures of dry, cold, night, harbor, crossing, Great Wall and single wonders were taken before the vegetation was made smaller. To take them again:

```
SERIES=now SCENES=town,harbor,wonder,crossing,mill,greatwall VIEWS=above,near,side godot --path . --script tests/ground_shots.gd
SERIES=now ONLY="Hoover Dam,Potala Palace" VIEWS=high,low,far godot --path . --script tests/wonder_shots.gd
```

## Known limits

- `tests/test.sh` stops at `reforms`, which already failed in 0.42.0. `systems`, `seams` and `intrigue` also failed there at the same lines. `smoke` fails now and then at line 84, in 0.42.0 (two runs of four) as in this version. The rest pass.
- Natural wonders and older unit models were not rebuilt. Some country buildings still share a look.
- There is no single scale sheet and no debug overlay in the game. The contact report takes its place.
- Barns can touch the nearest town house, and a hut on a very steep plot can show a tall footing.
- The web version was not exported or tested.
