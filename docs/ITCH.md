# HEXODUS on itch.io

## Store copy

**One hunter. One world. Fifteen ages.**

Look past the clouds. A coastline offers a new home. A distant fleet offers a choice between trade and war. Begin with stone tools and steer your people toward the stars in HEXODUS, a turn-based strategy game played on a living globe.

Choose from 71 leaders and explore a new world shaped by your civilization’s preferred terrain. Build a river settlement, pick traditions and policies, bargain with neighbors and protect the routes that supply your forces. Win through tourism, alliances, conquest, legacy or a final galactic launch. Then leave: send crews to the planets, claim star systems and light the cosmic web.

Play solo against as few as one AI power or as many as 70, or share a computer with friends. 67 great wonders can be built, each with land, water and life of its own, and 59 natural wonders, from Iguazu Falls to Lysefjord, stand on the real Earth map where they stand in ours. This early alpha supports mouse and keyboard. For a repeatable opening, choose Egypt and set the map seed to 78.

## Upload settings

1. Create a game project named **HEXODUS**. Set its type to **HTML** and its release status to **In development**.
2. Upload `HEXODUS-v0.48.0-web.zip` intact. Mark it **This file will be played in the browser**. The archive has `index.html` at the root.
3. Set a 16:9 frame, ideally 1280 × 720, enable fullscreen and use click to launch. The single-threaded build needs WebGL 2 and works without shared array buffers.
4. Upload `HEXODUS-windows.zip` and `HEXODUS-linux.zip` as separate downloadable files for Windows and Linux x86-64.
5. Use [the cover](images/cover.png) and [gameplay captures](images/) for the listing. Suggested tags include turn-based strategy, 4X, low-poly, singleplayer and local multiplayer.
6. Test a draft by gathering wood, collecting stone, founding a camp and reloading the autosave. Keep the listing in draft until its owner selects visibility and pricing.

## Subsequent updates

An authenticated itch.io Butler client and an existing project can upload the same packages using the following commands. Set ITCH_PROJECT to the account and project slug joined by a slash.

```sh
butler push build/HEXODUS-v0.42.1-web.zip "$ITCH_PROJECT:html5" --userversion 0.42.1
butler push build/HEXODUS-v0.42.1-windows.zip "$ITCH_PROJECT:windows" --userversion 0.42.1
butler push build/packages/HEXODUS-linux.zip "$ITCH_PROJECT:linux" --userversion 0.42.1
```

Keep account credentials outside this repository.

## Keeping under the itch.io limits

itch.io takes at most 1,000 files, 500 MB unpacked and 200 MB in any one file for a browser game. The rulers' halls are most of the weight, so the web build leaves them out of `index.pck` and puts one small pack for each ruler in `halls/`. The game fetches a hall the first time that ruler appears (`src/depot.gd`, packed by `tools/halls.gd`). Upload the zip as it is: the `halls` folder must stay beside `index.html`. The desktop builds keep everything in one file.

**From 0.42.0 the whole web build is too large for itch.io.** With a hall for all 333 scenes it unpacks to more than 1 GB, and itch.io stops at 500 MB. Three ways round it:

- Serve the extracted zip from a host without that limit. Nothing else changes: a hall is only downloaded when someone meets the person in it.
- Ask itch.io support for a higher limit for the page.
- Leave out packs from `halls/`. Whoever is missing appears as a portrait instead of a live scene. By size: governors 520 MB, rulers 380 MB, great people 275 MB, city states and clans 100 MB. The rest of the game takes about 235 MB, so only one of the smaller groups fits.

`python3 tools/web.py` does the third: it packs the game with Cleopatra and the smallest rulers up to a fixed size, which stays inside every limit above. The rest appear as portraits. The game's own pack has outgrown 200 MB, so it is cut into pieces (`index.pck.1` and on) that the page joins again while loading. Keep them all beside `index.html`.

The Windows and Linux builds are not affected.
