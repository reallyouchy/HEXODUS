# Next session

Two jobs, in this order: a theme for every leader (below), then the scenarios (`docs/SCENARIOS.md`).

## 1. Music: one theme for each of the 71 leaders

### What was asked for

- Every people has its own theme with its own instruments and style. It plays while you lead them, and on their screen when you meet them.
- It starts in the Old Stone Age as a solo melody. Each age adds one part, from the most basic up: melody, bass, harmony (bass,
  fifth, third, seventh, extensions), arpeggio, percussion parts, countermelody and ear candy. By the Information age it is a full
  orchestra; the space ages mix orchestra with synths, choir and instruments of the future.
- The style fits the people. Older ages imitate the real sound of real instruments.
- Having every part does not mean they all play at once. Treat each theme like a symphony: changing textures, combinations,
  atmospheres, moods and keys.
- One complete, full-length, seamless cycle of about three minutes, whose ending flows back into its start.

### The parts by age

| Age | Adds |
| --- | --- |
| Old Stone | solo melody |
| Middle Stone | bass or drone |
| New Stone | first percussion, by hand |
| Copper | harmony 1: the root |
| Bronze | harmony 2: the fifth |
| Iron | drums |
| Early Middle | harmony 3: the third |
| High Middle | arpeggio on a plucked instrument |
| Late Middle | harmony 4: the seventh |
| Early Modern | countermelody |
| Industrial | extensions, brass, timpani |
| Information | full orchestra, over a synth pad, deep bass, quiet pulse and light electronic beat |
| Planetary | arpeggios, growling bass, glass bells, risers and a full electronic kit beside the orchestra |
| Stellar | synth lead, walls of saws and a half-human voice lead; the orchestra follows |
| Galactic | choir, glass voices and electronics carry it; only the people's own solo and hand drums are still played by hand |

Every age lets its instruments rest and trade places: `TURNS` in `src/anthem.gd` says which bars each part plays, and all play together only in
the Triumph. `tools/texture.py` counts who is heard when. The electronic sounds are made in `tools/band.py` (`FUTURE` and `SPARKS`).

### Design

- `src/anthem.gd`, a sequencer that plays while the game runs: an `AudioStreamPlaybackPolyphonic` on a bus with reverb, its clock in a
  Thread. It costs far less space than 71 leaders times 15 ages of recordings.
- `audio/band/<instrument>.res`: a dictionary {midi note: AudioStreamOggVorbis}. Notes about every five semitones, mono, 32 kHz,
  trimmed, matched in loudness. About 60 instruments, about 10 MB. Made by a new tool, `tools/band.py`, from the MuseScore General
  soundfont (MIT; `apt install fluidsynth musescore-general-soundfont`; `/usr/share/sounds/sf3/MuseScore_General_Full.sf3`).
  Throat singing and gamelan are mixed from several of its sounds. Add the licence to `docs/NOTICES.txt`.
- One hand-written row for each leader: root, mode, tempo, metre, solo, second solo, plucked, bass, pad, drum style, ornament, and two
  motifs as scale degrees with lengths, such as `5e 6e 5 4 3h`. Use original melodies, not recordings or tunes under copyright.
- The composer makes eight sections: Dawn, Theme, Answer, Journey, Stillness, Dance, Triumph, Return. It moves the key between them, picks
  chords that fit the melody, leads the voices smoothly and gives each section its own choice of parts. Return hands over to Dawn.
- A new age recomposes the theme and keeps the place in the music.
- It plugs in at `score()` in `src/main.gd`, which now picks `age_*` or `leader_<key>`. The title keeps `orbits`. Volume follows `vol_music`.
- `tools/score.py`, `tools/songs.py` and `tools/music.py` made the present music.

### Where it stands

Steps 1 and 2 are built: `tools/band.py` and `tools/band.gd` make `audio/band/` (86 instruments and a drum kit, 13 MB), `src/anthem.gd` writes
and plays the themes, `src/anthem_book.gd` holds one row for each leader (Cleopatra so far), and `score()` in `src/main.gd` uses a theme where
the book has one and the older music where it has not. To hear a theme: `godot --headless --script tools/impulse.gd` once, then
`tools/listen.gd -- <leader>`, `tools/listen.py <leader>` and `tools/reel.py <leader> <folder>`. `tools/clashes.py` finds notes that grate.
The other leaders wait for the owner of the game to listen to the first. Write rows for them, and add the drum rhythms, keys and ornaments they need.

### Order of work

1. The instrument pack and the sequencer, with one leader heard in all 15 ages.
2. Render that one to a file and let the owner of the game listen before writing the other 70.
3. The other leaders, then city states and barbarians with a few shared themes.
4. Check: no missing instrument, no click where the cycle joins, no stutter on a Huge map.

## 2. Scenarios

Built, all 71 leaders with it. The plan and what became of it stand in `docs/SCENARIOS.md`.
