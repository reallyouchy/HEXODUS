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
| Information | full orchestra with electric guitars, bass, piano, organ and rock drums, over a synth pad, deep bass, quiet pulse and light electronic beat |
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
- It plugs in at `score()` in `src/main.gd`, which now picks `age_*` or `leader_<key>`. The title screen has the main theme, the row `HEXODUS`, whose sections travel from the first age to the last (`order` and `ages`). Volume follows `vol_music`.
- `tools/score.py`, `tools/songs.py` and `tools/music.py` made the present music.

### Where it stands

Steps 1 and 2 are built: `tools/band.py` and `tools/band.gd` make `audio/band/` (93 instruments and a drum kit, 14 MB), `src/anthem.gd` writes
and plays the themes, `src/anthem_book.gd` and `src/anthem_book_2.gd` hold one row for each leader (the second half, Ashurbanipal to Mansur, is written), and `score()` in `src/main.gd` uses a theme where
the book has one and the older music where it has not. To hear a theme: `godot --headless --script tools/impulse.gd` once, then
`tools/listen.gd -- <leader>`, `tools/listen.py <leader>` and `tools/reel.py <leader> <folder>`. `tools/clashes.py` finds notes that grate.
All 71 leaders have a row, and `src/anthem_book_3.gd` holds the shared themes of the city states (by shore and land) and the barbarian clans (by way of life).
`tools/compare.py` holds all of them against each other.

### Matching notes: what every row keeps to

All 71 themes are one set; Cleopatra's row is the model. `src/anthem_book.gd` holds the first 36 leaders in the order of `RULERS` in `src/rules.gd`
(to Sargon), `src/anthem_book_2.gd` the other 35 (Ashurbanipal to Mansur), as `const BOOK = {"<key>": {...}}` with the last name in the leader's
list as the key, the same as `audio/leader_<key>.ogg`. The game reads both. Loudness, form, keys, chords, orchestration, electric guitars, bass,
piano, organ and rock kit in the Information age and the electronics after it are all done by `src/anthem.gd` for every row alike: a row never sets them.

- **Fields, all of them:** `root, mode, bpm, beats, solo, second, low, old, bow, pluck, harp, drums, grace, a, b`; `swing: true` for a beat in threes (write those beats as `5d 6t`, two thirds and a third, or three `t`).
- **Tunes:** `a` and `b` are eight bars each, with `|` between bars. `a` is the theme people should be able to hum: a clear opening figure, brought back
  or answered in bar 3, half open at bar 4, highest around bars 5 and 6, home on `1` held for two beats or more in bar 8. `b` contrasts (other rhythm,
  other register), rests on a degree other than 1 in bar 4, and ends on `1`. Three to six notes a bar, mostly steps with one or two leaps that
  are the tune's own, a long note in every second bar. Original tunes only: no folk song, anthem or known melody.
- **Range:** degrees from `5,` to `3'`, most of them between `1` and `1'`. `root` from 53 to 62.
- **Pace:** 66 to 120 beats a minute in four, 84 to 114 in three. Quick tunes repeat sections by themselves, so every cycle lasts 2:30 to 3:55.
- **Scale:** choose the `mode` of the people; for five-note scales take a mode that contains them and leave out the other degrees in both tunes.
- **Voices:** `solo` is the people's own instrument and carries the first age alone, so it must be able to sing (wind, bowed or voice; a plucked solo needs `grace: "tremolo"`).
  `second` answers it and differs in colour. `low` is a drone. `old` is plucked or struck. `bow` is bowed or blown and held. `pluck` and `harp` ring. All from `BAND` in `tools/band.py`.
- **Drums:** one of `RHYTHMS`; lines of 12 for three beats or swing, of 16 for four. **Grace:** arabic, slide, snap, trill, gamaka, tremolo, glide (Chinese), cry (a catch and a fall), mordent, tahrir (Persian) or plain.
- **Neighbours differ:** two leaders of one people or region share instruments but not mode, pace and opening figure.
- **Check:** `godot --headless --script tests/anthem.gd` must print no ERROR but "resources still in use".

### Order of work

1. The instrument pack and the sequencer, with one leader heard in all 15 ages.
2. Render that one to a file and let the owner of the game listen before writing the other 70.
3. The other leaders, then city states and barbarians with a few shared themes.
4. Check: no missing instrument, no click where the cycle joins, no stutter on a Huge map.

## 2. Scenarios

Built, all 71 leaders with it, each in a whole world of its date, and a sandbox can be led by anyone in it or still to come. The plan and what became of it stand in `docs/SCENARIOS.md`.
