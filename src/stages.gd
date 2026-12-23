extends "res://src/courts.gd"
## The second roster of rulers. Each has a hand-built set (tools/stages.py), a painted sky, their own light,
## weather, entrance, camera move and lines. Nothing below is shared between two of them.
##
## Azimuths are degrees round the ruler: 0 is behind the camera, 90 to the right, 180 straight up the view.
## sky: zenith, middle, horizon, lit cloud, shaded cloud, cover, stars, streak
## sun: azimuth, height, colour, strength, disc radius (negative is a crescent moon)
## rim, key: azimuth, height, colour, strength
## cam: settled [height angle, frame height, side offset, lens], arriving [azimuth, height angle, frame height, side], seconds, manner, amount
## enter: [x, z, first yaw, seconds, gait], then yaw is where they settle
const SCENES = {
 "Washington": {"sky": ["26395c", "8a8fa6", "f2b98a", "ffd9b4", "5d6680", 0.56, 0.25, 1.6], "sun": [-168, 5, "ffc08a", 1.0, 0.0], "rim": [-150, 22, "ffc89a", 2.2], "key": [38, 34, "e6ecff", 1.5], "amb": ["8ea4c8", 0.34], "fog": ["b9a9a8", 0.011], "exp": 0.95, "water": ["1a2c3c", -0.62, 1.4, 0.03], "fx": ["snow", 260], "mist": [[-16, 0.8, 0.5, "d8c4be"], [-38, 2.0, 0.6, "e8c8b0"]],
  "cam": [[-1.0, 3.35, 0.19, 27.0], [-34, 3.0, 5.2, 0.05], 5.2, "sea", 1.2], "enter": [0.0, 0.0, 74, 3.4, "turn"], "yaw": 14, "top": 2.02,
  "lines": ["The river is full of ice, and still we cross. State your business before we reach the bank.", "That is honourably offered. You have my word, and I do not spend it lightly.", "I have watched men march barefoot in the snow. You will not frighten me with paper."]},
 "Charlemagne": {"sky": ["2a2620", "4a4030", "6a5a40", "8a7a5a", "3a3024", 0.2, 0.0, 1.0], "sun": [-128, 48, "ffe6b4", 1.25, 0.0], "rim": [150, 40, "ffd890", 1.6], "key": [-42, 40, "ffe9c8", 1.7], "amb": ["9a8468", 0.26], "fog": ["7a6446", 0.014], "exp": 0.95, "night": 0.45, "floor": [2, "d8cfc0", "5a2a2a", 40, 0.7], "fx": ["dust", 90], "shafts": [[-5.4, 6.4, -7.0, 13, 2.2, 28, "ffe2a8", 0.3], [-1.6, 6.8, -8.0, 13, 1.8, 24, "ffe2a8", 0.24], [2.8, 6.4, -7.4, 12, 1.6, 20, "ffe2a8", 0.18]],
  "fires": [[-2.7, 1.95, -2.8, 0.3, 3.0, 0.9], [2.6, 1.95, -3.2, 0.3, 3.0, 0.9]],
  "cam": [[-7.0, 3.3, 0.2, 38.0], [10, 26, 7.0, 0.0], 6.0, "crane", 1.6], "enter": [-1.5, -2.6, -20, 4.6, "walk"], "yaw": 10, "top": 2.16,
  "lines": ["These columns came over the Alps from Ravenna. What have you carried so far?", "Good. Let it be written down, in letters a child could read.", "I have baptised harder men than you in colder rivers."]},
 "Saladin": {"sky": ["2f4d7c", "c98a5c", "ffb35c", "ffcf8a", "8a5a58", 0.52, 0.0, 2.4], "sun": [138, 9, "ffb45a", 1.3, 0.022], "rim": [160, 18, "ffb060", 2.6], "key": [-36, 30, "ffdcb0", 1.35], "amb": ["a8889a", 0.32], "fog": ["e8b484", 0.006], "exp": 0.95, "land": ["shore", "a08a5a", "c9ac78", 4.0], "floor": [0, "cbb48a", "a88e64", 5.2, 0.0], "scatter": [["Cypress", 20, 0.42, -16, -30]], "fx": ["dust", 110], "mist": [[-28, 1.4, 0.42, "ffc080"]],
    "cam": [[1.0, 3.1, 0.2, 31.0], [38, 2.0, 3.3, 0.1], 5.0, "orbit", 5.0], "enter": [-0.7, -1.2, 60, 3.0, "walk"], "yaw": 16, "top": 1.99,
  "lines": ["You will have water before you have questions. That is the custom, even between enemies.", "May it bring peace to both our houses. I would rather win a friend than a field.", "I sent my own physician to a king who fought me. Do not mistake that for fear."]},
 "Suleyman": {"sky": ["10183a", "4a3f78", "f08a5a", "e88a7a", "322c56", 0.45, 0.7, 3.2], "sun": [-172, 9, "ffe9d0", 0.35, -0.03], "rim": [-140, 20, "ff9a6a", 1.9], "key": [44, 32, "ffd8a4", 1.7], "amb": ["5f5a98", 0.4], "fog": ["8a5a78", 0.0075], "exp": 0.95, "night": 0.7, "land": ["shore", "4a5a4a", "6a6a58", 4.0], "water": ["141c40", -1.6, -4, 0.0], "floor": [5, "e9e4d6", "1f5f8a", 4.2, 0.6], "fires": [[-4.4, 2.85, -3.0, 0.0, 4.5, 1.0], [0.6, 3.15, -3.1, 0.0, 4.5, 0.9]], "fx": ["fireflies", 40],
  "cam": [[2.0, 3.2, 0.21, 24.0], [-16, 1.0, 4.4, 0.3], 5.6, "truck", 0.035], "enter": [0.0, 0.0, -58, 3.2, "turn"], "yaw": 24, "top": 2.36,
  "lines": ["A tulip opens for one week, and an empire for a little longer. How shall we use the hour?", "Your words are cut like good marble. My architect would approve.", "I am sultan of sultans, and you bring me this? Reconsider, while the light lasts."]},
 "Akbar": {"sky": ["3f78b8", "a8c0cc", "ffe0b0", "fff0d8", "b8a8a8", 0.38, 0.0, 1.4], "sun": [58, 34, "ffe2b0", 1.55, 0.0], "rim": [-150, 30, "ffd8a0", 1.2], "key": [-30, 30, "fff0dc", 0.8], "amb": ["b8b4c8", 0.36], "fog": ["f0cfa8", 0.007], "exp": 0.86, "land": ["flat", "b0805a", "c09468", 3.0], "floor": [0, "b8684a", "9a5238", 26, 0.15], "fx": ["petals", 60, "ff9a3a"],
  "props": [["~Elephantry", -13.5, -15.5, 90, 0.9], ["~Elephant", 7.4, -13, 85, -0.7]],
  "cam": [[-2.0, 3.0, 0.18, 34.0], [-46, 8, 4.2, 0.12], 5.4, "orbit", -4.5], "enter": [1.1, -0.9, -30, 2.6, "walk"], "yaw": -12, "top": 1.93,
  "lines": ["Tonight a Jesuit, a Jain and a mullah will argue in my hall. Stay, and make a fourth.", "Excellent! Even my falcon likes you, and he likes nobody.", "I once rode a mad elephant over a bridge of boats. Choose your next word with care."]},
 "Nobunaga": {"sky": ["1a0f1c", "6a1f1c", "ff5a24", "ff8a4a", "2a1418", 0.7, 0.0, 2.0], "sun": [-158, 6, "ff6a30", 0.9, 0.0], "rim": [-135, 24, "ff5a28", 3.2], "key": [48, 26, "ffc8a0", 1.35], "amb": ["6a4058", 0.34], "fog": ["6c3a2c", 0.011], "exp": 0.95, "night": 0.75, "fire": ["ff5a18", 0.55], "land": ["hills", "3a2f28", "4a3a34", 5.0], "floor": [6, "4a3a30", "6a5444", 26, 0.0], "fires": [[-3.0, 0.0, -2.4, 0.9, 5.0, 1.7], [3.4, 0.0, -3.0, 0.8, 4.5, 1.4]], "fx": ["embers", 170], "smoke": [[-12, -30, 16, "1a1214", 0.8], [6, -36, 14, "1a1214", 0.7]],
  "cam": [[-6.0, 2.85, 0.21, 40.0], [24, -9.0, 2.2, 0.28], 3.8, "hand", 0.016], "enter": [0.0, 0.0, 150, 1.9, "turn"], "yaw": 20, "top": 1.80,
  "lines": ["Fifty years is a dream. I have no time for a dull one. Speak.", "Ha! At last, someone with a new idea.", "Three thousand guns say otherwise."]},
 "Bolivar": {"sky": ["3a4658", "7a8494", "cfd4d8", "e8eaec", "4a525e", 0.8, 0.0, 1.3], "sun": [72, 30, "ffeed0", 1.3, 0.0], "rim": [-160, 34, "dfe9ff", 1.8], "key": [30, 26, "fff0dc", 0.9], "amb": ["9aacc4", 0.38], "fog": ["b4bec8", 0.013], "exp": 0.9, "land": ["flat", "6f7450", "8a8668", 8.0, 14.0], "floor": [6, "6a6452", "8a8878", 26, 0.0], "fx": ["snow", 150], "mist": [[-22, 2.6, 0.75, "e4e9ee"], [-40, 5.0, 0.8, "eef2f6"]],
    "cam": [[-8.0, 2.95, 0.2, 36.0], [-22, -14, 5.8, 0.02], 4.6, "wind", 0.9], "enter": [-0.8, -1.8, 20, 3.0, "walk"], "yaw": -18, "top": 1.76,
  "lines": ["We have crossed the roof of the world to be free. What is your excuse for standing still?", "Then swear it with me, here, where the air is thin and the words must be few!", "I have ploughed the sea before. I can do it again, through you."]},
 "Catherine": {"sky": ["0a1230", "24406a", "5a7aa0", "a8bcd8", "24344e", 0.6, 0.5, 1.5], "sun": [-172, 30, "9cc0ff", 0.55, 0.0], "rim": [170, 30, "8fb8ff", 1.8], "key": [-34, 32, "ffe0b0", 1.75], "amb": ["b09a88", 0.36], "fog": ["2f3f5c", 0.004], "exp": 0.92, "night": 0.7, "land": ["shore", "c8d6e6", "e6eef8", 2.0, -9.0], "water": ["2a4060", -0.7, -14, 0.0], "floor": [3, "b07a44", "7a4a26", 16, 0.85], "fires": [[-3.6, 3.9, -4.2, 0.0, 7.5, 2.0], [2.7, 1.8, -2.7, 0.0, 3.5, 1.0], [-2.6, 1.8, -2.6, 0.0, 3.5, 1.0]], "fx": ["snow", 170, "far"],
  "cam": [[0.0, 3.2, 0.2, 29.0], [-9, 13, 6.2, 0.02], 6.4, "push", 0.09], "enter": [0.9, -2.4, -16, 5.2, "glide"], "yaw": -12, "top": 1.96,
  "lines": ["Monsieur Voltaire says I am the brightest star of the north. You may be more original.", "Charming. I shall have it hung in the Hermitage, or at least mentioned there.", "I took a throne in one night, my dear, in a borrowed uniform. Do sit down."]},
 "Boudicca": {"sky": ["07080f", "1c141c", "8a3416", "a8482a", "0f0c12", 0.8, 0.0, 1.6], "sun": [168, 12, "ff8a4c", 0.45, 0.0], "rim": [155, 20, "ff6a24", 3.4], "key": [-46, 28, "bcd0ff", 1.5], "amb": ["4a5270", 0.4], "fog": ["3c2824", 0.011], "exp": 1.0, "night": 0.95, "fire": ["ff5a14", 0.85], "land": ["flat", "2a2a20", "3a3428", 3.0], "floor": [6, "3a3028", "524438", 26, 0.35], "fires": [[-2.6, 0.0, -2.6, 1.1, 6.0, 2.2], [3.2, 0.3, -4.4, 1.3, 6.0, 2.0], [-7.4, 0.8, -12, 3.0, 11.0, 2.6], [1.4, 0.6, -15, 2.6, 10.0, 2.2]], "fx": ["rain", 420], "smoke": [[-9, -26, 20, "120d10", 0.85], [5, -28, 17, "120d10", 0.8], [-20, -32, 20, "150e10", 0.8]],
  "cam": [[-5.0, 3.05, 0.19, 33.0], [58, -4.0, 2.6, 0.2], 3.4, "hand", 0.022], "enter": [0.0, -2.2, 0, 2.4, "walk"], "yaw": -10, "top": 1.92,
  "lines": ["They wrote my daughters out of the will. I am writing Rome out of Britain. Which side are you on?", "Then ride with us, and let the ravens find somebody else.", "Look behind me. That was a city this morning."]},
 "Sejong": {"sky": ["0a1024", "162444", "2a3f66", "3a4a70", "101830", 0.25, 1.0, 1.0], "sun": [-150, 40, "9ab4ff", 0.25, 0.0], "rim": [-140, 30, "ffcf90", 1.3], "key": [30, 36, "ffe6c0", 1.75], "amb": ["9a7a5c", 0.4], "fog": ["2a1c16", 0.006], "exp": 0.95, "night": 0.85, "floor": [1, "6a3a22", "4a2616", 40, 0.75], "fires": [[-5.6, 1.6, -3.4, 0.0, 5.0, 1.3], [2.3, 1.6, -3.0, 0.0, 4.5, 1.2], [-2.2, 2.4, -4.2, 0.0, 6.0, 0.9]], "fx": ["dust", 40],
  "cam": [[1.5, 3.05, 0.22, 21.0], [0, 2.5, 6.6, 0.0], 7.0, "push", 0.07], "enter": [0.0, 0.0, 0, 1.0, "still"], "yaw": 8, "top": 1.90,
  "lines": ["Forgive me, I was finishing a letter. Not a message. A letter. The people have needed one for so long.", "This is wise, and wisdom should be easy to read. I shall see that it is.", "A ruler who cannot listen should at least learn to be quiet."]},
 "Gajah": {"sky": ["3f5f8a", "e0a88a", "ffd49a", "ffe6c4", "9a7f90", 0.42, 0.0, 2.2], "sun": [-162, 11, "ffd090", 1.2, 0.0], "rim": [-140, 26, "ffc880", 2.4], "key": [40, 30, "ffe4c0", 1.3], "amb": ["a094a8", 0.36], "fog": ["f0c09a", 0.011], "exp": 0.9, "land": ["flat", "5f7a3a", "7a8a4a", 3.0], "floor": [9, "a85a3a", "7a3f2a", 26, 0.0], "fx": ["leaves", 40, "e8c04a"], "mist": [[-14, 1.0, 0.6, "ffe2c0"], [-24, 2.0, 0.8, "ffe6c8"], [-34, 4.0, 0.8, "ffdcb8"]], "smoke": [[-14, -76, 26, "e8c8b8", 0.5]],
  "cam": [[-4.0, 3.1, 0.19, 30.0], [30, 14, 4.6, 0.1], 5.0, "crane", -1.8], "enter": [-1.4, -2.0, 30, 3.6, "stomp"], "yaw": 12, "top": 1.93,
  "lines": ["I swore to eat no spice until the islands were one. I am still hungry. Be useful.", "Ha! That has a flavour to it. I can almost taste nutmeg.", "Every harbour I have named, I have taken. Tell me the name of yours."]},
 "Hiawatha": {"sky": ["4a7ab0", "b8d0dc", "ffe8c0", "ffffff", "a8b0bc", 0.44, 0.0, 1.2], "sun": [66, 24, "ffdca0", 1.55, 0.0], "rim": [-155, 28, "ffd890", 1.8], "key": [-32, 28, "fff2e0", 0.8], "amb": ["a4b4c4", 0.34], "fog": ["e0cdb0", 0.0085], "exp": 0.86, "land": ["river", "7a7a3a", "a07a3a", 4.0], "water": ["24465a", -0.5, -9, 0.0], "floor": [11, "6a6a30", "8a6a34", 5.0, 0.0], "fires": [[-1.95, 0.12, -3.3, 0.7, 3.0, 1.0]], "fx": ["leaves", 90, "e0701c"], "mist": [[-20, 0.6, 0.55, "fff0dc"]], "smoke": [[-1.9, -3.4, 5, "d8dce0", 0.3], [-6.6, -13, 8, "e0e4e8", 0.35]],
  "cam": [[0.0, 3.25, 0.2, 32.0], [-28, 4.0, 3.6, -0.05], 6.0, "truck", -0.04], "enter": [1.6, -1.6, -36, 4.0, "walk"], "yaw": -8, "top": 2.14,
  "lines": ["Five nations buried their weapons under this pine. There is room among the roots for yours.", "I will knot your words into the belt, so that our grandchildren may read them.", "One arrow breaks easily. We are bound five together. Try."]},
 "Nzinga": {"sky": ["33486a", "c9784a", "ffa04a", "ffbe7a", "7a4a4a", 0.4, 0.0, 2.8], "sun": [174, 9, "ff9a44", 1.3, 0.03], "rim": [160, 22, "ff9a4a", 2.8], "key": [-40, 30, "ffe0bc", 1.5], "amb": ["9a7888", 0.36], "fog": ["e08a50", 0.0085], "exp": 0.95, "land": ["flat", "a07a3a", "b8903f", 3.5], "floor": [6, "9a5a34", "b87848", 26, 0.0], "scatter": [["Acacia_court", 12, 0.7, -14, -34]], "fx": ["dust", 130], "fires": [[2.0, 0.0, -4.4, 0.8, 4.0, 1.2]],
  "cam": [[-3.0, 2.9, 0.2, 35.0], [-40, -2.0, 3.0, 0.24], 4.4, "orbit", 5.5], "enter": [0.0, 0.0, -110, 2.4, "turn"], "yaw": 18, "top": 2.03,
  "lines": ["The last governor offered me the floor to sit on. I sat on my servant, and we talked as equals. Shall I call one?", "You bargain like someone who intends to live. I approve.", "I have fought Portugal for thirty years, and I was in a good mood for most of it."]},
 "Justinian": {"sky": ["2a2010", "4a3818", "6a5020", "8a6a30", "2a2010", 0.1, 0.0, 1.0], "sun": [-118, 52, "ffeac0", 1.35, 0.0], "rim": [165, 34, "ffd070", 1.7], "key": [26, 34, "ffeccc", 1.55], "amb": ["a88a58", 0.36], "fog": ["8a6a34", 0.009], "exp": 0.9, "night": 0.55, "floor": [8, "d8ccb4", "6a2f3a", 40, 0.85], "fires": [[-4.2, 3.6, -5.2, 0.0, 5.5, 1.2], [2.9, 3.8, -6.0, 0.0, 5.5, 1.1]], "fx": ["dust", 110], "shafts": [[-4.6, 5.8, -6.6, 13, 1.5, 30, "ffe6a8", 0.34], [-2.4, 6.0, -7.2, 13, 1.3, 27, "ffe6a8", 0.28], [0.4, 6.0, -7.4, 13, 1.3, 24, "ffe6a8", 0.24], [3.0, 5.8, -6.6, 12, 1.2, 21, "ffe6a8", 0.18]],
  "cam": [[1.0, 3.2, 0.13, 26.0], [0, 16, 7.4, 0.0], 6.6, "vertigo", 8.0], "enter": [0.35, -1.6, 0, 4.8, "glide"], "yaw": 6, "top": 1.95,
  "lines": ["We are rebuilding the law, the walls and the dome. My wife will tell you which of them you have offended.", "Theodora smiles. You have no idea how rare that is.", "I nearly fled once. She told me purple makes a fine shroud. We stayed."]},
 "Frederick": {"sky": ["0c1a40", "2f4f86", "c89a8a", "8a90b0", "1c2a52", 0.4, 0.55, 2.0], "sun": [-176, 7, "ffd0a0", 0.4, 0.0], "rim": [150, 26, "8fb0ff", 1.7], "key": [-48, 20, "ffc880", 1.9], "amb": ["5a70a8", 0.42], "fog": ["5a6a94", 0.0065], "exp": 0.98, "night": 0.85, "land": ["flat", "3f5a3a", "4a6440", 2.0], "floor": [10, "a89a80", "8a7c64", 26, 0.0], "fires": [[-2.35, 1.6, -1.6, 0.0, 3.2, 1.3], [2.2, 1.6, -2.2, 0.0, 3.2, 1.1], [-3.6, 1.6, -3.2, 0.0, 3.0, 0.9], [3.6, 1.6, -3.6, 0.0, 3.0, 0.9]], "fx": ["fireflies", 60],
  "cam": [[-1.0, 2.8, 0.21, 22.0], [30, 6.0, 3.8, 0.16], 5.6, "truck", 0.03], "enter": [1.2, 0.3, -60, 4.2, "walk"], "yaw": -20, "top": 1.79,
  "lines": ["Mind the dogs. They are better judges of character than my generals, and they have better manners.", "Tolerable. I may even play for you. In a minor key, naturally.", "I am the first servant of the state, sir. You are not even on the list."]},
 "Isabella": {"sky": ["2f66b0", "90b4d8", "fbe4cc", "ffffff", "9aa8c0", 0.36, 0.0, 1.5], "sun": [52, 26, "fff0d4", 1.5, 0.0], "rim": [-150, 30, "cfe0ff", 1.3], "key": [-26, 30, "fff4e6", 0.75], "amb": ["a8bcd8", 0.38], "fog": ["cfd8e6", 0.0055], "exp": 0.86, "land": ["peaks", "7a7a4a", "8a8a78", 24.0, 7.0], "floor": [6, "8a7a58", "a08e68", 26, 0.0], "scatter": [["Oak", 8, 0.45, -13, -20]], "fx": ["dust", 50], "mist": [[-26, 1.0, 0.45, "eef2fa"]],
  "cam": [[0.0, 3.1, 0.18, 28.0], [16, 9.0, 4.4, 0.05], 5.2, "crane", 1.3], "enter": [0.0, -1.8, 0, 3.8, "glide"], "yaw": -14, "top": 1.74,
  "lines": ["The keys of this city are cold in the hand. Tell me quickly what warms you to our cause.", "We shall sell a jewel or two if we must. It is settled.", "I have worn the same shirt through a siege. My patience is of the same cloth."]},
 "Harun": {"sky": ["050a24", "0f1f4a", "2f4a72", "4a5a86", "0c1430", 0.24, 1.0, 1.6], "sun": [-165, 20, "f4f0dc", 0.4, 0.035], "rim": [-145, 34, "9ab8ff", 2.0], "key": [40, 26, "ffc070", 1.95], "amb": ["4a5a98", 0.42], "fog": ["1c2c58", 0.0055], "exp": 1.0, "night": 1.0, "land": ["shore", "3a4038", "4a4a3c", 2.0], "water": ["0a1430", -1.1, -4, 0.0], "floor": [5, "d8c8a4", "2a5a72", 5.2, 0.6], "fires": [[-2.9, 2.95, -2.6, 0.0, 5.0, 1.5], [2.3, 3.1, -2.8, 0.0, 4.5, 1.2], [-6.4, 2.9, -3.2, 0.0, 4.5, 1.1]], "fx": ["fireflies", 50],
  "cam": [[-2.0, 3.0, 0.2, 27.0], [-24, -6.0, 3.6, 0.3], 5.8, "orbit", 4.0], "enter": [0.0, 0.0, 64, 3.0, "turn"], "yaw": 14, "top": 2.06,
  "lines": ["I walk my city at night in a merchant's coat, and hear the truth. You could save me the trouble.", "A thousand and one nights, and few of them brought anything so welcome.", "Clouds, rain where you like. The tax still comes to me. So will you."]},
 "Sargon": {"sky": ["3a5a8a", "e8a070", "ffd080", "ffdca8", "a87a70", 0.34, 0.0, 2.6], "sun": [170, 8, "ffc060", 1.45, 0.03], "rim": [155, 20, "ffc070", 2.6], "key": [-34, 28, "ffe6c0", 1.35], "amb": ["a8909a", 0.34], "fog": ["f8c080", 0.0095], "exp": 0.9, "land": ["river", "a08a50", "b89a68", 2.0], "water": ["3a4a50", -0.7, -7, 0.0], "floor": [6, "a8845a", "c09a6a", 4.6, 0.0], "fx": ["dust", 100], "mist": [[-18, 0.4, 0.6, "ffd8a0"], [-30, 1.4, 0.5, "ffd8a8"]],
  "cam": [[-6.5, 3.1, 0.2, 34.0], [-12, 1.0, 2.4, 0.26], 5.0, "crane", 1.5], "enter": [-1.2, -1.0, 40, 3.2, "stomp"], "yaw": 10, "top": 1.96,
  "lines": ["My mother set me on the river in a basket of rushes. I came back with an empire. How did you arrive?", "Your boats may tie up at my quay, beside those of Dilmun and Magan.", "I washed my weapons in both seas. There is room to rinse them again."]},
 "Ashurbanipal": {"sky": ["120c08", "1c120c", "2a1a10", "3a2414", "0c0806", 0.1, 0.0, 1.0], "sun": [-160, 40, "ffb870", 0.35, 0.0], "rim": [172, 24, "ffcf80", 2.2], "key": [-52, 22, "ffb060", 2.0], "amb": ["6a4a38", 0.42], "fog": ["2a1608", 0.012], "exp": 1.0, "night": 0.95, "floor": [0, "8a6a4c", "6a4e38", 40, 0.35], "fires": [[-5.4, 1.5, -5.6, 0.9, 6.0, 2.2], [1.0, 1.5, -6.0, 0.9, 6.0, 2.2], [2.5, 1.5, -2.6, 0.8, 4.5, 1.5], [-7.0, 1.5, -2.0, 0.8, 5.0, 1.6]], "fx": ["embers", 50],
  "cam": [[-3.0, 3.0, 0.21, 30.0], [44, 2.0, 2.8, 0.3], 5.0, "truck", 0.045], "enter": [0.0, 0.0, -84, 2.8, "turn"], "yaw": 16, "top": 2.02,
  "lines": ["I can read the stone tablets from before the Flood. I should manage your face.", "Write it in clay and bake it. I want this one to last.", "I fed a king's head to my garden for decoration. Try to be better company."]},
 "Gilgamesh": {"sky": ["5a7a68", "a8c4a0", "e8f0c8", "f0f8d8", "7a9a80", 0.5, 0.0, 1.0], "sun": [-138, 50, "e8f4b0", 1.4, 0.0], "rim": [-150, 40, "e4f8b0", 2.4], "key": [36, 26, "fff0d0", 1.25], "amb": ["6a8a78", 0.42], "fog": ["7f9f84", 0.026], "exp": 0.95, "land": ["hills", "3a4a2a", "4a5a34", 5.0], "floor": [11, "3f4f28", "5a4a30", 26, 0.0], "fx": ["fireflies", 70], "mist": [[-9, 0.7, 0.5, "cfe4c0"], [-16, 1.6, 0.7, "d4e8c4"], [-26, 3.0, 0.8, "dcecc8"]], "shafts": [[-6.0, 7.0, -7.0, 16, 2.0, 24, "e8f8b8", 0.3], [-2.6, 7.4, -9.0, 16, 2.6, 20, "e8f8b8", 0.26], [2.6, 7.0, -8.0, 15, 1.6, 26, "e8f8b8", 0.22]],
  "cam": [[-9.0, 3.4, 0.19, 37.0], [-20, -16, 4.6, 0.1], 4.8, "push", 0.1], "enter": [-1.8, -3.0, 24, 4.0, "stomp"], "yaw": 12, "top": 2.12,
  "lines": ["Two thirds of me is god, and the rest is tired of walking. Have you seen a plant that cures death?", "You remind me of a friend. Stay by the fire.", "I killed the Bull of Heaven and threw its leg at a goddess. Go on. Continue."]},
 "Nebuchadnezzar": {"sky": ["1c58b4", "6aa4dc", "e4ecec", "ffffff", "b0bccc", 0.26, 0.0, 1.2], "sun": [42, 50, "fff4dc", 1.6, 0.0], "rim": [-150, 40, "ffe8c0", 1.0], "key": [-34, 26, "fff4e4", 0.7], "amb": ["a8c0e0", 0.36], "fog": ["dcdccc", 0.0045], "exp": 0.84, "land": ["flat", "b08c5c", "c8a878", 2.0], "floor": [0, "d8bc8c", "a8604a", 40, 0.3], "fx": ["petals", 40, "f8e8d0"],
  "cam": [[-7.0, 3.15, 0.2, 39.0], [6, -20, 7.6, 0.02], 5.8, "vertigo", 9.0], "enter": [-1.6, -3.4, 24, 5.2, "glide"], "yaw": -12, "top": 2.16,
  "lines": ["Every brick here carries my name. It took some time. You may spend yours looking up.", "I will plant you a garden for that. I have done it before, for a homesick queen.", "I moved a whole people across a desert once. I can move you to the door."]},
 "Jayavarman": {"sky": ["5a6f74", "a8b8b0", "e8dcc0", "f0ece0", "6f7f84", 0.68, 0.0, 1.2], "sun": [-160, 20, "ffe8c0", 1.0, 0.0], "rim": [-140, 34, "fff0d0", 2.0], "key": [34, 34, "fff0dc", 1.4], "amb": ["90a49c", 0.4], "fog": ["b0bcac", 0.0095], "exp": 0.9, "land": ["shore", "3f5a30", "5a6f40", 3.0], "water": ["2a4038", -0.45, -5.4, 0.0], "floor": [0, "8a887a", "6f7264", 5.0, 0.4], "fx": ["rain", 150], "mist": [[-12, 0.6, 0.6, "dfe6d8"], [-22, 2.0, 0.7, "e2e8da"], [-30, 4.0, 0.7, "e8ecdc"]],
  "cam": [[-1.0, 3.2, 0.2, 25.0], [0, 1.0, 5.8, -0.06], 7.4, "breathe", 0.035], "enter": [0.0, 0.0, 0, 1.0, "still"], "yaw": -6, "top": 1.88,
  "lines": ["The sickness of the people grieves a king more than his own. Tell me first who suffers in your land.", "Then build a hospital with it. I have one hundred and two. One more is always welcome.", "These faces look in every direction. They saw you coming, and they are still smiling. I need not."]},
 "Kupe": {"sky": ["1a5aa0", "5aa8dc", "d8f0f4", "ffffff", "a8bccc", 0.42, 0.0, 5.0], "sun": [48, 38, "fff4dc", 1.6, 0.0], "rim": [-140, 30, "d0f0ff", 1.4], "key": [-34, 24, "fff4e6", 0.75], "amb": ["9cc4dc", 0.4], "fog": ["c4e0ea", 0.0042], "exp": 0.86, "water": ["0c4a66", -0.75, 3, 0.11], "fx": ["spray", 90], "mist": [[-78, 9.5, 0.95, "ffffff"]],
  "cam": [[-2.0, 3.35, 0.2, 35.0], [-50, 10, 6.4, 0.06], 5.2, "sea", 2.4], "enter": [0.0, 0.0, 120, 2.6, "turn"], "yaw": 20, "top": 2.12,
  "lines": ["I followed an octopus across the whole ocean, and found that cloud. What have you ever followed so far?", "Ka pai! There is a place for you at the paddle.", "The sea has tried to stop me with more teeth than you have."]},
 "Hammurabi": {"sky": ["2468b8", "78b0dc", "f0e4c8", "fffaf0", "c0c0c0", 0.16, 0.0, 1.0], "sun": [-56, 62, "fff2d4", 1.75, 0.0], "rim": [140, 40, "ffe4b0", 1.1], "key": [24, 24, "ffe8cc", 0.6], "amb": ["b4b0b0", 0.36], "fog": ["ecd8b4", 0.0045], "exp": 0.84, "land": ["flat", "b8925e", "c8a878", 2.0], "floor": [9, "c8a070", "a87e54", 26, 0.0], "fx": ["dust", 70],
  "cam": [[2.5, 3.1, 0.2, 26.0], [-14, 24, 4.8, 0.05], 5.4, "truck", 0.03], "enter": [0.8, -1.6, -20, 4.2, "walk"], "yaw": -16, "top": 1.90,
  "lines": ["Two hundred and eighty-two laws. Whichever one you have come about, I have probably heard it.", "It is just, and it is written. That is the whole art.", "If a guest insults the king's house. Let me see. Ah. You would not like that one."]},
 "Ramses": {"sky": ["1f4a90", "9ab4cc", "ffc47a", "ffe0b0", "a89098", 0.2, 0.0, 2.2], "sun": [64, 14, "ffc070", 1.7, 0.0], "rim": [-146, 26, "ffd8a0", 1.4], "key": [-24, 26, "ffe6c4", 0.7], "amb": ["8f9cc0", 0.36], "fog": ["f0c090", 0.0055], "exp": 0.88, "land": ["dunes", "c8925a", "dca86e", 4.0], "floor": [10, "d0a06c", "b8844e", 26, 0.0], "fx": ["dust", 120], "fires": [[-1.9, 1.05, -2.4, 0.5, 2.6, 0.8], [1.9, 1.05, -2.4, 0.5, 2.6, 0.8]],
  "cam": [[-9.5, 3.25, 0.2, 41.0], [2, -22, 9.0, 0.0], 6.8, "crane", 1.0], "enter": [0.0, 0.0, 0, 1.0, "still"], "yaw": 0, "top": 1.93,
  "lines": ["You will notice I am seated behind me, four times. I dislike repeating myself, except in stone.", "I once signed the first peace in the world. Yours may be the second.", "At Kadesh I stood alone against two thousand five hundred chariots. I had it carved everywhere."]},
 "Pericles": {"sky": ["2a68b8", "8ab8e0", "fce8c8", "fffaf0", "a0aabc", 0.46, 0.0, 1.1], "sun": [-62, 32, "ffeac0", 1.6, 0.0], "rim": [150, 30, "ffe8c0", 1.4], "key": [30, 26, "fff2e0", 0.65], "amb": ["a0b8d8", 0.36], "fog": ["e4dccc", 0.0048], "exp": 0.85, "land": ["flat", "a09a5e", "b8ac78", 2.0], "floor": [0, "cfc4ae", "b0a48c", 5.0, 0.0], "fx": ["petals", 24, "f8f4e8"],
  "cam": [[-6.0, 3.1, 0.19, 32.0], [-54, 1.0, 3.4, -0.08], 5.0, "orbit", -5.0], "enter": [0.0, 0.0, -70, 2.6, "turn"], "yaw": 14, "top": 1.99,
  "lines": ["We do not say a man with no interest in politics minds his own business. We say he has no business here.", "The assembly will argue until dusk, and then agree with me. Consider it done.", "Wait for the wisest of all counsellors. He is called Time, and he is not on your side."]},
 "Leonidas": {"sky": ["141a26", "3a4454", "b89a78", "a89c94", "1c222e", 0.84, 0.0, 1.8], "sun": [146, 16, "ffd8a0", 1.2, 0.0], "rim": [150, 22, "ffd0a0", 2.6], "key": [-44, 32, "e8eeff", 1.55], "amb": ["6a7a94", 0.36], "fog": ["8a8078", 0.011], "exp": 0.96, "land": ["shore", "6a6248", "7f7458", 3.0], "water": ["1c3440", -2.0, -16, 0.02], "floor": [6, "6f6248", "8a7a5c", 9.0, 0.0], "fx": ["dust", 110], "mist": [[-7.6, 0.5, 0.5, "e4e0d4"], [-20, 1.0, 0.5, "cfc8bc"]], "shafts": [[3.0, 13, -30, 30, 5.0, -18, "ffe4b8", 0.3], [7.0, 14, -36, 32, 4.0, -14, "ffe4b8", 0.24]], "smoke": [[-4.4, -7, 6, "e8e4d8", 0.4]],
  "cam": [[-5.0, 2.75, 0.2, 38.0], [-30, -10, 1.7, 0.3], 2.8, "hand", 0.02], "enter": [0.0, -1.4, 0, 1.8, "stomp"], "yaw": -6, "top": 2.10,
  "lines": ["You asked for my weapons. They are over here.", "Good. Eat well tonight.", "Then we shall talk in the shade."]},
 "QinShiHuang": {"sky": ["0a0705", "140c08", "20120a", "2a180c", "080504", 0.1, 0.0, 1.0], "sun": [178, 30, "ff9a50", 0.3, 0.0], "rim": [178, 26, "ffb060", 2.2], "key": [0, 44, "ffd49a", 1.9], "amb": ["4a4a58", 0.4], "fog": ["1c1008", 0.026], "exp": 1.0, "night": 0.95, "floor": [9, "6a5442", "4e3c30", 40, 0.2], "fires": [[2.05, 1.3, -2.2, 0.9, 5.5, 2.2], [-2.15, 1.3, -2.2, 0.9, 5.5, 2.2], [-6.6, 2.4, -9, 0.7, 7.0, 1.7], [3.6, 2.4, -10, 0.7, 7.0, 1.7], [-3.0, 2.2, -19, 0.9, 9.0, 2.0]], "fx": ["dust", 90],
  "cam": [[3.0, 3.4, 0.2, 29.0], [0, 7.0, 9.6, 0.0], 7.6, "push", 0.12], "enter": [0.0, 0.0, 0, 1.0, "still"], "yaw": 0, "top": 1.98,
  "lines": ["Six kingdoms used to argue. Now there is one script, one measure and one voice. You are hearing it.", "Acceptable. Have it cut in stone at the summit of Mount Tai.", "Eight thousand guards will follow me into the dark. How many will follow you?"]},
 "Julius": {"sky": ["28406c", "8a94b0", "f8c0a0", "ffd8c0", "5a6484", 0.55, 0.12, 3.0], "sun": [156, 6, "ffb890", 1.15, 0.025], "rim": [152, 18, "ffc0a0", 2.5], "key": [-38, 30, "e8eeff", 1.45], "amb": ["8c9cc4", 0.36], "fog": ["c0aab4", 0.0125], "exp": 0.92, "land": ["river", "6f7048", "85805a", 2.0], "water": ["2a3a50", -0.55, -8, 0.0], "floor": [11, "5f6238", "7f7650", 5.6, 0.0], "fx": ["dust", 30], "mist": [[-9, 0.5, 0.75, "dcd0d8"], [-17, 1.0, 0.8, "e4d4d8"], [-27, 2.4, 0.7, "f0d8d0"]],
  "cam": [[-1.0, 2.9, 0.21, 28.0], [-20, 0.0, 2.4, 0.34], 5.0, "truck", 0.05], "enter": [1.5, -0.4, -84, 3.2, "walk"], "yaw": 26, "top": 1.88,
  "lines": ["It is only a small river. Everyone will want to know what I said when I crossed it. Quick, suggest something.", "Agreed. I shall describe it later, in the third person.", "The die is in the air. I should take one step back."]},
 "Ezana": {"sky": ["3a5f94", "d0b8b0", "ffdcb0", "fff0dc", "a89ca8", 0.4, 0.0, 1.9], "sun": [-58, 20, "ffdca4", 1.5, 0.0], "rim": [152, 26, "ffe0b0", 1.7], "key": [28, 30, "fff0dc", 0.85], "amb": ["a8b0cc", 0.36], "fog": ["e8d2bc", 0.008], "exp": 0.88, "land": ["flat", "7f8a4a", "9a9058", 4.0], "floor": [11, "7a7c42", "9a8452", 26, 0.0], "fx": ["petals", 40, "ffe060"], "mist": [[-13, 0.8, 0.55, "fff0e0"], [-26, 2.0, 0.75, "fff0e0"], [-50, 5.0, 0.8, "f8e6d8"]],
  "cam": [[-8.0, 3.2, 0.2, 33.0], [12, -18, 6.4, 0.06], 6.0, "crane", 1.2], "enter": [-1.0, -2.8, 18, 4.6, "glide"], "yaw": -10, "top": 2.02,
  "lines": ["I raised a stone taller than any house, then learned that heaven does not need the hint. Peace be with you.", "I will strike it on our coins. In gold, so that Rome will read it too.", "I had my victories carved in three languages. I can add a fourth for you."]},
 "Dido": {"sky": ["2a1848", "8a3a78", "ff8a60", "ff9a88", "4a2458", 0.44, 0.2, 2.6], "sun": [-170, 7, "ff9a5a", 1.05, 0.028], "rim": [-150, 20, "ff8a70", 2.5], "key": [42, 28, "ffdcc0", 1.5], "amb": ["7a5a90", 0.42], "fog": ["b87a80", 0.0055], "exp": 0.96, "night": 0.4, "land": ["shore", "7a6048", "9a7a58", 3.0], "water": ["2a1c48", -1.35, -4, 0.0], "floor": [2, "e8dcc8", "7a3a66", 4.6, 0.6], "fires": [[-1.9, 0.0, -2.7, 0.0, 3.0, 0.7]], "fx": ["petals", 50, "c85a98"],
  "cam": [[1.0, 3.0, 0.2, 27.0], [36, 5.0, 4.0, 0.24], 5.6, "breathe", 0.05], "enter": [-1.7, -0.8, 60, 4.0, "glide"], "yaw": 18, "top": 1.76,
  "lines": ["They offered me as much land as an ox hide could cover. So I cut the hide very, very thin.", "You keep your promises. I had a guest once who did not.", "I have already built one city out of grief. Do not make me start another."]},
 "PedroII": {"sky": ["2f78bc", "a0cce0", "ffe8c4", "fffaf0", "a8b4c0", 0.42, 0.0, 1.4], "sun": [54, 26, "ffeac0", 1.5, 0.0], "rim": [-150, 30, "e0f0ff", 1.3], "key": [-28, 28, "fff2e4", 0.8], "amb": ["a8c4d4", 0.38], "fog": ["d8e0d8", 0.0058], "exp": 0.86, "land": ["shore", "4a6f3a", "5f8248", 5.0], "water": ["1f5a72", -1.8, -10, 0.0], "floor": [2, "e8e2d4", "5a4a44", 4.8, 0.55], "fx": ["petals", 24, "e868a8"], "mist": [[-46, 2.0, 0.55, "f4f4ec"]],
  "cam": [[2.0, 3.2, 0.21, 23.0], [22, 3.0, 5.0, 0.12], 6.4, "truck", -0.03], "enter": [1.3, -0.9, -24, 5.0, "walk"], "yaw": -14, "top": 1.95,
  "lines": ["You catch me between a comet and a Sanskrit verb. Pull up a chair, both will wait.", "How good of you. Mr. Bell showed me something that talks, but it was not half so agreeable.", "I would sooner lose the crown than an argument. Be so kind as to find a better one."]},
 "Attila": {"sky": ["0c0e14", "2a2628", "a8481c", "a85a34", "131318", 0.82, 0.0, 2.2], "sun": [-168, 8, "ff8a50", 0.5, 0.0], "rim": [-150, 18, "ff7034", 3.2], "key": [46, 28, "c4d0f0", 1.45], "amb": ["505a74", 0.4], "fog": ["40302c", 0.0085], "exp": 1.0, "night": 0.9, "fire": ["ff5414", 0.8], "land": ["steppe", "4a4426", "5a5030", 3.0], "floor": [11, "3f3a22", "544a2e", 26, 0.0], "fires": [[-2.9, 0.3, -4.2, 1.5, 7.0, 2.6], [4.4, 0.0, -5.4, 0.9, 5.0, 1.5]], "fx": ["embers", 120], "smoke": [[-16, -56, 34, "120e10", 0.9], [-4, -58, 30, "120e10", 0.85], [6, -56, 24, "140f10", 0.8]], "bolt": 1,
  "cam": [[-8.0, 2.8, 0.2, 42.0], [18, -14, 2.0, 0.3], 3.6, "wind", 1.1], "enter": [-1.2, -2.2, 30, 2.6, "stomp"], "yaw": 8, "top": 1.79,
  "lines": ["Where my horse has trodden, no grass grows. You are standing in what is left of the grass.", "I drink from a wooden cup. My guests get the gold. Drink.", "Rome paid me to leave. You could at least match the price."]},
 "JohnII": {"sky": ["3f6a9c", "d8b080", "ffd890", "fff0c8", "b09080", 0.4, 0.0, 2.2], "sun": [-166, 14, "ffdc94", 1.35, 0.026], "rim": [-146, 26, "ffd890", 2.4], "key": [40, 28, "ffe4c0", 1.35], "amb": ["a09488", 0.38], "fog": ["ecc894", 0.0062], "exp": 0.9, "night": 0.2, "land": ["shore", "7a7448", "948a5c", 4.0], "water": ["2a4a58", -2.4, -5, 0.02], "floor": [2, "d8c8a4", "7a4a38", 14, 0.6], "fires": [[-2.1, 1.25, -2.45, 0.0, 2.8, 0.8]], "fx": ["dust", 90], "shafts": [[-6.6, 4.6, -3.6, 8, 1.8, 26, "ffe0a0", 0.22], [-3.0, 4.6, -3.6, 8, 1.8, 24, "ffe0a0", 0.2]],
  "cam": [[3.0, 2.95, 0.2, 30.0], [-26, 14, 2.6, -0.1], 5.0, "orbit", 3.5], "enter": [0.0, 0.0, 96, 2.8, "turn"], "yaw": -22, "top": 1.83,
  "lines": ["Close the door. There are Venetians in the harbour, and this chart does not exist.", "Splendid. We shall rename the Cape of Storms something more hopeful in your honour.", "I see half a dozen of my cousins' lands from here. I used to have more cousins."]},
 "William": {"sky": ["4a5868", "8a98a4", "dcdcd0", "f4f0e4", "56626e", 0.76, 0.0, 1.2], "sun": [150, 30, "fff0d0", 1.05, 0.0], "rim": [150, 32, "fff0d8", 1.9], "key": [-32, 30, "fff2e4", 1.35], "amb": ["94a4b0", 0.42], "fog": ["b8c0c0", 0.0082], "exp": 0.92, "land": ["shore", "5f7040", "7a8250", 1.0], "water": ["2f4248", -0.75, -5.2, 0.012], "floor": [11, "55643a", "6f6a48", 6.4, 0.0], "fx": ["rain", 90], "mist": [[-26, 0.8, 0.5, "dfe2de"], [-42, 1.6, 0.6, "e4e6e0"]], "shafts": [[-5.0, 16, -38, 34, 5.0, 14, "fff4d8", 0.36], [2.0, 17, -40, 34, 4.0, 10, "fff4d8", 0.3], [8.0, 16, -42, 34, 5.0, 6, "fff4d8", 0.26]],
    "cam": [[0.5, 3.1, 0.2, 29.0], [8, 5.0, 5.4, 0.32], 6.2, "breathe", 0.03], "enter": [1.4, -1.6, -34, 4.4, "walk"], "yaw": -10, "top": 1.83,
  "lines": ["We would sooner give the land to the sea than to a tyrant. As you see, we have.", "One need not hope in order to begin, but I confess that this helps.", "They call me the Silent. It is not because I have nothing to say. Good day."]}
}

static func has(k): return SCENES.has(k)
static func line(k, which): return SCENES[k].lines[{"greet": 0, "Pleased": 1, "Angry": 2}[which]] if SCENES.has(k) else ""
static func tone(k, i): return SCENES[k].sky[[0, 2][i]] if SCENES.has(k) else LIGHTS[k][i]
static func files(k): return ["res://art/court/%s.glb" % k, "res://art/stages/%s.glb" % k] + (["res://art/court/Theodora.glb"] if k == "Justinian" else [])
static func gather(k):
 for path in files(k):
  if fetching.has(path) or not ResourceLoader.exists(path): continue
  fetching[path] = null
  ResourceLoader.load_threaded_request(path)
static func gathering(k):
 var busy = false
 for path in files(k):
  if not fetching.has(path) or fetching[path] != null: continue
  match ResourceLoader.load_threaded_get_status(path):
   ResourceLoader.THREAD_LOAD_IN_PROGRESS: busy = true
   ResourceLoader.THREAD_LOAD_LOADED: fetching[path] = ResourceLoader.load_threaded_get(path)
 return busy

## Strides laid over whatever the ruler's arms are doing.
class Stride extends SkeletonModifier3D:
 var phase = 0.0
 var reach = 0.0
 var bones = {}
 func _process_modification():
  if reach < 0.01: return
  var sk = get_skeleton()
  if sk == null: return
  for side in [1.0, -1.0]:
   var tag = ".L" if side > 0.0 else ".R"
   for limb in ["thigh", "shin"]:
    var name = limb + tag
    if not bones.has(name): bones[name] = sk.find_bone(name)
    if bones[name] < 0: continue
    var swing = side * sin(phase)
    var a = 0.42 * swing if limb == "thigh" else -0.75 * maxf(0.0, side * cos(phase))
    # Swing about the body's own side to side axis, whatever way the bone lies.
    var rest = sk.get_bone_global_rest(bones[name]).basis.get_rotation_quaternion()
    var turn = rest.inverse() * Quaternion(Vector3.RIGHT, -a * reach) * rest
    sk.set_bone_pose_rotation(bones[name], sk.get_bone_pose_rotation(bones[name]) * turn)

var set
var mood_mat
var elapsed = 99.0
var still_life = false
var stride
var consort
var consort_anim
var lead_anim
var sky_mat
var hull
var world
var level = 0.0

func _init(id):
 super(id)
 set = SCENES[id]

func bearing(az, el):
 var a = deg_to_rad(az)
 var e = deg_to_rad(el)
 return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))

func haze(): return Color(set.fog[0])
func stuff():
 if mood_mat == null:
  mood_mat = stage_mat.duplicate()
  mood_mat.set_shader_parameter("night", set.get("night", 0.0))
  mood_mat.set_shader_parameter("lone_ground", Color(set.floor[1]) if set.has("floor") else Color("6a5440"))
 return mood_mat

func rise(s, x, z):
 var form = s.land[0]
 if form == "flat" or form == "shore":
  var y = super({"land": ["steppe", "", "", s.land[3] if form == "flat" else 0.0]}, x, z)
  if form == "shore": y -= 0.14 + 3.4 * smoothstep(3.4, 9.0, -z)
  return y
 return super(s, x, z)

func light_stage(room, env, sky, sun, rim, lamp, motes):
 var dome = MeshInstance3D.new()
 dome.mesh = SphereMesh.new()
 dome.mesh.radius = 260.0
 dome.mesh.height = 520.0
 dome.mesh.radial_segments = 32
 dome.mesh.rings = 16
 sky_mat = ShaderMaterial.new()
 sky_mat.shader = load("res://art/stagesky.gdshader")
 var names = ["zenith", "middle", "horizon", "lit", "shade"]
 for i in 5: sky_mat.set_shader_parameter(names[i], Color(set.sky[i]))
 sky_mat.set_shader_parameter("cover", set.sky[5])
 sky_mat.set_shader_parameter("stars", set.sky[6])
 sky_mat.set_shader_parameter("streak", set.sky[7])
 sky_mat.set_shader_parameter("sun_dir", bearing(set.sun[0], set.sun[1]))
 sky_mat.set_shader_parameter("sun_col", Color(set.sun[2]))
 sky_mat.set_shader_parameter("disc", absf(set.sun[4]))
 sky_mat.set_shader_parameter("crescent", 1.0 if set.sun[4] < 0.0 else 0.0)
 if set.has("fire"): sky_mat.set_shader_parameter("fire", Color(Color(set.fire[0]), set.fire[1]))
 dome.material_override = sky_mat
 dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 room.add_child(dome)
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color(set.sky[2])
 env.sky = null
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(set.amb[0])
 env.ambient_light_energy = set.amb[1]
 env.fog_density = set.fog[1]
 env.fog_light_color = Color(set.fog[0])
 env.fog_light_energy = 0.8
 env.fog_sky_affect = 0.0
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = set.exp * 1.2
 env.tonemap_white = 3.2
 env.glow_enabled = true
 env.glow_intensity = 0.5
 env.glow_bloom = 0.04
 env.glow_hdr_threshold = 0.95
 env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
 env.adjustment_enabled = true
 env.adjustment_contrast = 1.04
 env.adjustment_saturation = 1.0
 aim(sun, set.sun)
 sun.light_specular = 0.25
 aim(rim, set.rim)
 # The ruler has lights of their own, so the key can be strong without scorching the floor.
 rim.light_cull_mask = 2
 rim.shadow_enabled = false
 lamp.light_cull_mask = 2
 var fill = OmniLight3D.new()
 fill.light_cull_mask = 2
 fill.position = Vector3(-sin(deg_to_rad(set.key[0])) * 2.6, set.top * 0.8, 3.2)
 fill.omni_range = 7.0
 fill.omni_attenuation = 0.5
 fill.light_color = Color(set.amb[0]).lerp(Color.WHITE, 0.45)
 fill.light_energy = 0.6
 fill.light_specular = 0.2
 room.add_child(fill)
 # Sky light bounced back on whatever faces the camera, or a set lit from behind would be all silhouette.
 var bounce = DirectionalLight3D.new()
 bounce.light_cull_mask = 1
 bounce.light_specular = 0.0
 bounce.light_color = Color(set.amb[0]).lerp(Color(set.sky[2]), 0.35)
 bounce.light_energy = 1.05 if absf(set.sun[0]) > 110.0 else 0.3
 bounce.look_at_from_position(Vector3(-3, 3.4, 6), Vector3.ZERO)
 room.add_child(bounce)
 lamp.look_at_from_position(bearing(set.key[0], set.key[1]) * 4.4 + Vector3(0, 0.7, 0), Vector3(0, set.top * 0.66, 0))
 lamp.spot_angle = 24.0
 lamp.spot_range = 7.5
 lamp.spot_attenuation = 0.6
 lamp.light_color = Color(set.key[2])
 lamp.light_energy = set.key[3] * 2.9
 weather(motes)

func aim(light, d):
 light.look_at_from_position(bearing(d[0], maxf(d[1], 12.0)) * 8.0, Vector3.ZERO)
 light.light_color = Color(d[2])
 light.light_energy = d[3]

## Snow, rain, sparks and the rest, all from the one emitter.
func weather(m):
 var kind = set.fx[0]
 m.amount = set.fx[1]
 var far = set.fx.size() > 2 and set.fx[2] == "far"
 var tint = Color(set.fx[2]) if set.fx.size() > 2 and not far else Color.WHITE
 m.position = Vector3(-1.0, 1.7, -2.2)
 m.emission_box_extents = Vector3(5.0, 2.2, 3.4)
 m.direction = Vector3(1, 0, 0)
 m.spread = 40.0
 m.preprocess = 6.0
 var mat = m.material_override
 match kind:
  "snow", "rain":
   m.position = Vector3(-1.0, 4.6, -3.0)
   m.emission_box_extents = Vector3(8.0, 0.6, 5.0)
   m.gravity = Vector3(0.12, -0.12, 0) if kind == "snow" else Vector3(-0.6, -8.0, 0)
   m.initial_velocity_min = 0.3 if kind == "snow" else 0.1
   m.initial_velocity_max = 0.8 if kind == "snow" else 0.3
   m.direction = Vector3(0.6, -1, 0.1)
   m.lifetime = 7.0 if kind == "snow" else 1.0
   m.scale_amount_min = 0.010
   m.scale_amount_max = 0.026
   mat.albedo_color = Color(0.94, 0.97, 1.0, 0.85)
   if kind == "rain":
    m.mesh = BoxMesh.new()
    m.mesh.size = Vector3(0.09, 9.0, 0.09)
    m.scale_amount_min = 0.03
    m.scale_amount_max = 0.05
    mat.albedo_color = Color(0.75, 0.84, 1.0, 0.17)
   if far: m.position.z = -13.5
  "embers":
   m.gravity = Vector3(0.12, 0.35, 0)
   m.lifetime = 4.5
   m.scale_amount_min = 0.006
   m.scale_amount_max = 0.02
   mat.albedo_color = Color(2.2, 0.75, 0.2, 0.95)
  "fireflies":
   m.gravity = Vector3(0, 0.01, 0)
   m.scale_amount_min = 0.008
   m.scale_amount_max = 0.018
   mat.albedo_color = Color(1.4, 1.2, 0.55, 0.75)
  "petals", "leaves":
   m.position.y = 3.4
   m.mesh = QuadMesh.new()
   m.mesh.size = Vector2(0.8, 0.5) if kind == "petals" else Vector2(1.3, 0.9)
   m.gravity = Vector3(0.12, -0.24, 0.02)
   m.lifetime = 7.0
   m.angle_min = -180.0
   m.angle_max = 180.0
   m.angular_velocity_min = -90.0
   m.angular_velocity_max = 90.0
   m.scale_amount_min = 0.022
   m.scale_amount_max = 0.042
   mat.cull_mode = BaseMaterial3D.CULL_DISABLED
   mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
   mat.albedo_color = tint
  "spray":
   m.position = Vector3(-4.0, 0.1, -1.0)
   m.emission_box_extents = Vector3(6.0, 0.2, 3.0)
   m.gravity = Vector3(0.6, -2.4, 0)
   m.initial_velocity_min = 1.0
   m.initial_velocity_max = 2.4
   m.direction = Vector3(0.6, 1, 0)
   m.lifetime = 1.5
   mat.albedo_color = Color(1, 1, 1, 0.5)
  _:
   m.scale_amount_min = 0.004
   m.scale_amount_max = 0.012
   m.gravity = Vector3(0.03, 0.01, 0)
   mat.albedo_color = Color(Color(set.sun[2]), 0.4)

func veil(b, at, size, tint, strength, shaft, tilt = 0.0):
 var n = MeshInstance3D.new()
 n.mesh = QuadMesh.new()
 n.mesh.size = size
 n.position = at
 n.rotation_degrees.z = tilt
 var m = ShaderMaterial.new()
 m.shader = load("res://art/stageveil.gdshader")
 m.set_shader_parameter("tint", Color(Color(tint), strength))
 m.set_shader_parameter("shaft", float(shaft))
 m.set_shader_parameter("seed", at.x * 1.7 + at.z)
 n.material_override = m
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(n)

func scenery(room):
 world = Node3D.new()
 room.add_child(world)
 var b = world
 if set.has("land"): landscape(b, {"land": set.land, "water": ""})
 if set.has("water"):
  var w = set.water
  var sea = MeshInstance3D.new()
  sea.mesh = PlaneMesh.new()
  sea.mesh.size = Vector2(320, 190)
  if w[3] > 0.0:
   sea.mesh.subdivide_width = 150
   sea.mesh.subdivide_depth = 110
  sea.position = Vector3(0, w[1], w[2] - 95.0 if w[2] < 0.0 else -80.0)
  var m = ShaderMaterial.new()
  m.shader = load("res://art/stagewater.gdshader")
  m.set_shader_parameter("deep", Color(w[0]))
  m.set_shader_parameter("far", Color(set.sky[2]).lerp(Color(set.fog[0]), 0.5))
  m.set_shader_parameter("high", Color(set.sky[1]))
  m.set_shader_parameter("sun_col", Color(set.sun[2]))
  m.set_shader_parameter("sun_dir", bearing(set.sun[0], maxf(4.0, set.sun[1])))
  m.set_shader_parameter("swell", w[3])
  m.set_shader_parameter("chop", 1.0 + w[3] * 6.0)
  sea.material_override = m
  sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  room.add_child(sea)
 if set.has("floor"):
  var f = set.floor
  var pave = MeshInstance3D.new()
  pave.mesh = PlaneMesh.new()
  pave.mesh.size = Vector2.ONE * f[3] * 2.6
  pave.position.y = 0.012
  var m = ShaderMaterial.new()
  m.shader = load("res://art/stagefloor.gdshader")
  m.set_shader_parameter("mode", f[0])
  m.set_shader_parameter("a", Color(f[1]))
  m.set_shader_parameter("b", Color(f[2]))
  m.set_shader_parameter("reach", float(f[3]))
  m.set_shader_parameter("gloss", f[4])
  pave.material_override = m
  b.add_child(pave)
 var built = load("res://art/stages/%s.glb" % key).instantiate()
 built.scale = Vector3.ONE * 16.0
 for n in built.find_children("*", "MeshInstance3D", true, false):
  n.material_override = stuff()
  if n.name.begins_with("Far"): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(built)
 for e in set.get("props", []): model(b, e[0], e[1], 0.02, e[2], e[3], e[4])
 for e in set.get("scatter", []):
  for i in e[1]:
   var x = 30.0 * sin(i * 12.9898 + 1.0)
   var z = lerpf(e[3], e[4], absf(sin(i * 78.233)))
   if absf(x) < 2.6 - z * 0.05: continue
   model(b, e[0], x, rise(set, x, z) - 0.05, z, 16.0 * e[2] * (0.75 + 0.5 * absf(sin(i * 3.7))), i * 2.4)
 for e in set.get("mist", []): veil(b, Vector3(-1.0, e[1], e[0]), Vector2(26.0 - e[0] * 1.9, 2.6 - e[0] * 0.13), e[3], e[2], 0)
 for e in set.get("smoke", []): veil(b, Vector3(e[0] + e[2] * 0.1, e[2] * 0.5, e[1]), Vector2(e[2] * 0.8, e[2]), e[3], e[4], 2)
 for e in set.get("shafts", []): veil(b, Vector3(e[0], e[1] - e[3] * 0.35, e[2]), Vector2(e[4], e[3]), e[6], e[7], 1, e[5])
 for e in set.get("fires", []): torch(b, e)

func torch(b, e):
 if e[3] > 0.0:
  var n = MeshInstance3D.new()
  n.mesh = QuadMesh.new()
  n.mesh.size = Vector2(1.15, 1.35) * e[3]
  n.position = Vector3(e[0], e[1] + 0.6 * e[3], e[2])
  var flame = ShaderMaterial.new()
  flame.shader = preload("res://art/brazier.gdshader")
  flame.set_shader_parameter("phase", e[0] * 13.0)
  n.material_override = flame
  b.add_child(n)
 var light = OmniLight3D.new()
 light.position = Vector3(e[0], e[1] + 0.3 + 0.5 * e[3], e[2] + 0.25)
 light.light_color = Color("ff8a3c") if e[3] > 0.0 else Color("ffb868")
 light.omni_range = e[4]
 light.light_energy = e[5]
 light.set_meta("glow", e[5])
 b.add_child(light)
 fire.append(light)

func flicker(t):
 for i in fire.size():
  var u = t * 1.77 + i * 5.1
  fire[i].light_energy = fire[i].get_meta("glow") * (1.0 + 0.08 * sin(u * 6.0) + 0.06 * sin(u * 11.0) + 0.07 * sin(u * 3.1))
 if set.has("bolt") and sky_mat:
  var k = fmod(t, 9.0)
  sky_mat.set_shader_parameter("bolt", maxf(0.0, 1.0 - absf(k - 5.0) * 9.0) + 0.7 * maxf(0.0, 1.0 - absf(k - 5.3) * 6.0))

func clothe(actor):
 var above = Color(set.sky[1]).lerp(Color(set.amb[0]), 0.5) * (0.65 + set.amb[1])
 var below = Color(set.floor[1] if set.has("floor") else "4a4a4a").darkened(0.35)
 for m in actor.find_children("*", "MeshInstance3D", true, false):
  m.material_override = null
  m.layers = 3
  for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, garment(m.mesh.surface_get_material(i).resource_name, above, below))
 var sk = actor.find_children("*", "Skeleton3D", true, false)
 if stride == null and sk.size():
  stride = Stride.new()
  sk[0].add_child(stride)
 # The empress rules beside her husband, and answers in her own way.
 if key == "Justinian" and consort == null:
  consort = load("res://art/court/Theodora.glb").instantiate()
  actor.get_parent().add_child(consort)
  consort.position = Vector3(-1.02, 0.02, -0.12)
  consort.rotation_degrees.y = 16.0
  clothe(consort)
  consort_anim = consort.find_children("*", "AnimationPlayer", true, false)[0]
  for a in ["Idle", "Talk"]: consort_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
  consort_anim.play("Idle")

func animate(player): lead_anim = player

func process_stage(actor, seconds, setup, calm, hostile):
 elapsed = 99.0 if setup or calm else seconds
 still_life = calm
 war = hostile
 var e = set.enter
 var u = clampf(elapsed / e[3], 0.0, 1.0)
 var k = 1.0 - pow(1.0 - u, 2.2)
 var gait = e[4]
 var from = Vector3(e[0], 0, e[1])
 actor.position = from * (1.0 - k) + Vector3(0, 0.02, 0)
 var yaw = lerp_angle(deg_to_rad(e[2]), deg_to_rad(set.yaw), smoothstep(0.35, 1.0, u) if gait != "turn" else smoothstep(0.1, 1.0, u))
 if gait == "still": yaw = deg_to_rad(set.yaw)
 actor.rotation.y = yaw
 if stride:
  var pace = 1.0 - smoothstep(0.72, 1.0, u)
  stride.phase = k * from.length() * (4.2 if gait != "stomp" else 3.4) + (u * 5.0 if gait == "turn" else 0.0)
  stride.reach = pace * {"walk": 1.0, "stomp": 1.35, "glide": 0.35, "turn": 0.4, "still": 0.0}[gait]
  if u < 1.0: actor.position.y -= stride.reach * 0.035 * (0.5 - 0.5 * cos(stride.phase * 2.0))
 # Aboard, the whole set rides the swell under a steady horizon.
 if set.cam[3] == "sea":
  var t = 0.0 if calm else seconds
  var a = deg_to_rad(set.cam[4])
  var tilt = Vector3(a * 0.35 * sin(t * 0.9), 0, a * 0.7 * sin(t * 0.7 + 1.0))
  world.position.y = 0.04 * set.cam[4] * sin(t * 0.8)
  world.rotation = tilt
  actor.position.y += world.position.y
  actor.rotation.z = tilt.z * 0.5
 if consort_anim and lead_anim:
  var now = lead_anim.current_animation
  if now and consort_anim.current_animation != now: consort_anim.play(now, 0.3)

func shot(cam, setup, _t, close, drift):
 var c = set.cam
 var rest = c[0]
 var go = c[1]
 var t = 1.0 if setup or still_life else smoothstep(0.0, 1.0, clampf(elapsed / c[2], 0.0, 1.0))
 var past = 0.0 if setup or still_life else maxf(0.0, elapsed - c[2] * 0.7)
 var az = go[0] * (1.0 - t)
 var el = lerpf(go[1], rest[0], t)
 var h = lerpf(go[2], rest[1] * (1.0 - 0.06 * close), t)
 var side = lerpf(go[3], rest[2], t)
 var lens = rest[3]
 var roll = 0.0
 var ease_in = smoothstep(0.0, 5.0, past)
 var amount = c[4]
 match c[3]:
  "orbit": az += amount * sin(past * 0.16)
  "push": h *= 1.0 - amount * smoothstep(0.0, 22.0, past)
  "crane": el += amount * sin(past * 0.2)
  "truck": side += amount * sin(past * 0.17)
  "vertigo": lens += amount * (0.5 - 0.5 * cos(past * 0.11))
  "breathe": h *= 1.0 + amount * sin(past * 0.35)
  "hand":
   drift += Vector3(sin(past * 1.7) + 0.6 * sin(past * 2.9), sin(past * 2.1 + 1.0) + 0.5 * sin(past * 3.7), 0) * amount * ease_in
   roll = 0.35 * amount * sin(past * 1.3)
  "wind":
   az += amount * (sin(past * 0.9) + 0.4 * sin(past * 2.3)) * ease_in
   roll = deg_to_rad(amount * 0.6 * sin(past * 0.7)) * ease_in
  "sea": roll = deg_to_rad(amount * 0.35 * sin(past * 0.7)) * ease_in
 if setup:
  h = 1.62
  side = 0.2
  el = clampf(rest[0], -5.0, 3.0)
 var top = set.top
 var center = top - (0.455 if setup else 0.435) * h
 var a = deg_to_rad(az)
 var e = deg_to_rad(el)
 var right = Vector3(cos(a), 0, -sin(a))
 var out = Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))
 var aspect = cam.get_viewport().size.aspect()
 var target = Vector3(0, center, 0) - right * h * aspect * side
 var far = h * 0.5 / tan(deg_to_rad(lens) * 0.5)
 var eye = target + out * far + drift
 eye.y = maxf(eye.y, 0.12)
 cam.fov = lens
 cam.look_at_from_position(eye, target + drift * 0.3)
 cam.rotate_object_local(Vector3.BACK, roll)
