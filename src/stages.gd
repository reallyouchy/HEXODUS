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
const Bearing = preload("res://src/bearing.gd")
const SCENES = {
 "Cleopatra": {"sky": ["2a3868", "c8788a", "ffb868", "ffd8a0", "7a5a78", 0.42, 0.25, 2.4], "sun": [150, 11, "ffb868", 1.5, 0.02], "rim": [160, 20, "ffb060", 2.4], "key": [-34, 28, "ffe2bc", 1.15], "amb": ["a088a8", 0.38], "fog": ["e8a880", 0.0062], "exp": 0.94, "water": ["1f5a74", -1.15, -6.6, 0.012], "floor": [0, "dcc49a", "a8885e", 26, 0.35], "fx": ["petals", 40, "f8d0c8"], "mist": [[-24, 0.6, 0.4, "f0c0a0"]],
  "cam": [[1.0, 3.1, 0.2, 32.0], [-30, 3.0, 4.0, 0.05], 5.4, "truck", 0.03], "enter": [-0.8, -1.3, 40, 3.2, "glide"], "yaw": 12, "top": 1.9,
  "lines": ["The lighthouse saw your sails an hour before you saw my city. What do you offer?", "The river remembers a generous hand. So shall I.", "Rome has tried that tone with me. Rome stayed for supper."]},
 "Alexander": {"sky": ["34609c", "a8b8c8", "ffd09a", "ffe8c8", "8a8c9c", 0.36, 0.0, 1.8], "sun": [-62, 18, "ffd49a", 1.6, 0.0], "rim": [150, 26, "ffd8a0", 1.7], "key": [28, 28, "fff0dc", 0.8], "amb": ["98a4c0", 0.36], "fog": ["ecc8a0", 0.0058], "exp": 0.89, "land": ["flat", "a08a58", "b89c68", 2.5], "floor": [6, "a88a5c", "8a6e48", 26, 0.0], "fx": ["dust", 130], "smoke": [[-10.0, -20, 8, "e8d8c0", 0.3]],
  "cam": [[-3.0, 3.1, 0.2, 31.0], [36, 1.0, 3.6, 0.12], 4.6, "wind", 1.0], "enter": [1.2, -1.6, -40, 2.8, "stomp"], "yaw": -12, "top": 1.92,
  "lines": ["Babylon by noon, and there is still daylight after that. Speak plainly.", "Good. Ride with me, and they will argue for a thousand years about who had the idea.", "I cut the last knot somebody showed me. You are welcome to be the next."]},
 "Mansa": {"sky": ["2f6cb0", "9cc0d8", "f8deb0", "fff4dc", "c0b8b0", 0.24, 0.0, 1.4], "sun": [-52, 46, "fff0cc", 1.7, 0.0], "rim": [146, 36, "ffe4b0", 1.5], "key": [32, 28, "fff0d8", 0.95], "amb": ["a8b0c4", 0.4], "fog": ["ecd0a0", 0.005], "exp": 0.88, "land": ["dunes", "d0a060", "e0b878", 3.0], "floor": [10, "d0a468", "b88850", 26, 0.0], "fx": ["dust", 100],
  "cam": [[-4.0, 3.2, 0.2, 34.0], [-20, 9.0, 5.2, 0.05], 5.8, "crane", 1.2], "enter": [0.9, -1.2, -36, 3.8, "walk"], "yaw": 10, "top": 2.0,
  "lines": ["Mind the baskets. I left some gold in Cairo once, and the price has not recovered.", "Then let a hundred camels carry my thanks, and stay to see the library.", "I could buy your kingdom before the evening prayer. Do not tempt an honest man."]},
 "Tomyris": {"sky": ["3a2448", "b04a50", "ff9048", "ffb878", "5a3450", 0.5, 0.2, 2.8], "sun": [162, 7, "ff9a50", 1.4, 0.03], "rim": [-150, 18, "ff8a48", 2.9], "key": [38, 26, "ffd4ac", 1.35], "amb": ["94708c", 0.36], "fog": ["d8784c", 0.0074], "exp": 0.93, "land": ["steppe", "8a7a40", "a08c4c", 3.0], "floor": [11, "8a7c42", "6a6034", 26, 0.0], "fx": ["dust", 120], "fires": [[-1.9, 0.75, -2.6, 0.55, 3.4, 1.0]],
  "cam": [[-1.0, 3.0, 0.2, 30.0], [-40, 0.0, 3.0, 0.2], 4.4, "wind", 1.3], "enter": [-1.4, -1.8, 50, 2.8, "walk"], "yaw": -14, "top": 1.95,
  "lines": ["My riders counted your fires three nights ago. Do you come in peace?", "Drink from this. It is only mare's milk. The other cup I keep for liars.", "I promised a great king his fill of blood, and I kept my word. Ask his head."]},
 "Pachacuti": {"sky": ["3a78b8", "b8d0dc", "f8f0dc", "ffffff", "a8b8c4", 0.6, 0.0, 1.0], "sun": [58, 34, "fff0cc", 1.6, 0.0], "rim": [-148, 32, "fff0d0", 1.7], "key": [-30, 28, "fff2de", 0.85], "amb": ["a4b8cc", 0.4], "fog": ["d8e0dc", 0.0105], "exp": 0.86, "land": ["shore", "6f8f3e", "7f9a4a", 1.5], "floor": [0, "a8a294", "8a8678", 26, 0.0], "fx": ["dust", 50], "mist": [[-9, 0.6, 0.55, "f4f8f8"], [-24, 5.0, 0.85, "f8fbfb"], [-34, 9.0, 0.7, "f0f6f8"]],
  "cam": [[-7.0, 3.2, 0.2, 37.0], [22, 10.0, 6.2, 0.05], 6.2, "crane", 1.4], "enter": [0.0, 0.0, 70, 2.8, "turn"], "yaw": 14, "top": 2.02,
  "lines": ["You have climbed above the condors. Catch your breath before you bargain.", "The Sun is my father, and he approves of you. See, he has moved the cloud.", "I am called the one who overturns the world. It was not a boast. It was a report."]},
 "WuZetian": {"sky": ["100c1c", "2a1a30", "6a3a40", "8a5a58", "1c1424", 0.4, 0.4, 1.0], "sun": [-126, 38, "ffd09a", 0.7, 0.0], "rim": [152, 30, "ffb070", 2.3], "key": [-36, 30, "ffe2be", 1.55], "amb": ["9a6a60", 0.42], "fog": ["6a3428", 0.013], "exp": 0.98, "night": 0.5, "floor": [1, "7a3a24", "4a2016", 40, 0.7], "fx": ["dust", 90], "fires": [[-6.4, 3.9, -6.2, 0.0, 6.0, 1.2], [-1.0, 4.2, -6.4, 0.0, 6.0, 1.2], [5.9, 3.9, -6.0, 0.0, 6.0, 1.0]], "smoke": [[-2.5, -2.9, 2.6, "f0dcc8", 0.34], [2.3, -2.9, 2.6, "f0dcc8", 0.3]],
  "cam": [[-1.0, 3.1, 0.2, 35.0], [0, 7.0, 6.4, 0.0], 6.6, "push", 0.05], "enter": [0.0, -2.6, 0, 4.8, "glide"], "yaw": 10, "top": 1.86,
  "lines": ["The court has read your letters aloud. Say what the scrolls left out.", "So there is a wit abroad after all. You may approach one step.", "I was told a woman could not sit in that chair. I had the chair made larger."]},
 "Kamehameha": {"sky": ["1f3a74", "c06a80", "ffa060", "ffc898", "5a4468", 0.5, 0.3, 2.0], "sun": [-154, 9, "ffa860", 1.35, 0.026], "rim": [-140, 20, "ffa058", 2.5], "key": [36, 28, "ffdcb8", 1.35], "amb": ["9080ac", 0.4], "fog": ["e09878", 0.0052], "exp": 0.93, "fire": ["ff6a28", 0.4], "land": ["shore", "c8a878", "b89868", 1.0], "water": ["1c5a80", -0.75, -9.5, 0.022], "floor": [10, "d0ac7c", "a88458", 26, 0.0], "fx": ["embers", 26], "smoke": [[-16.0, -60, 34, "6a4a50", 0.5]],
  "cam": [[-2.0, 3.2, 0.2, 33.0], [28, 1.0, 4.0, 0.15], 5.0, "breathe", 0.025], "enter": [1.2, -1.4, -44, 3.0, "stomp"], "yaw": 12, "top": 2.2,
  "lines": ["The mountain is awake tonight, and she is in a better mood than I am. Sit, and speak.", "Then let the old ones and the children lie down on the roadside in safety. That is my law.", "I threw an army off a cliff at Nu'uanu. The view there is very fine. Shall I show you?"]},
 "Harald": {"sky": ["0a1430", "1c3a58", "5a7a90", "7a90a8", "1a2438", 0.34, 0.9, 1.4], "sun": [148, 30, "b8d0f0", 0.95, 0.0], "rim": [156, 26, "9cd8d8", 2.4], "key": [-38, 28, "ffd8b0", 1.7], "amb": ["6a86ac", 0.46], "fog": ["3c5870", 0.0078], "exp": 1.0, "night": 0.55, "land": ["shore", "5a6a58", "6a7468", 1.5], "water": ["12304a", -0.5, -5.0, 0.012], "floor": [7, "dfe6ec", "5a5248", 26, 0.0], "fx": ["snow", 170], "aurora": 1.0, "fires": [[-6.2, 1.4, -3.6, 0.0, 5.0, 1.3]],
  "cam": [[-3.0, 3.2, 0.2, 35.0], [-34, 0.0, 4.0, 0.12], 5.2, "hand", 0.01], "enter": [-1.4, -1.8, 46, 3.0, "stomp"], "yaw": -12, "top": 2.02,
  "lines": ["I have served emperors, robbed cities and buried brothers. Give me a reason to sail home.", "Ha! Fill the horn. This one may sit on my side of the fire.", "Seven feet of ground is what they offer men like me. You will need less."]},
 "Cyrus": {"sky": ["2a70b8", "94c4e0", "fae8c4", "fffaf0", "b0b8c0", 0.3, 0.0, 1.2], "sun": [-54, 40, "fff0cc", 1.65, 0.0], "rim": [148, 32, "ffeabc", 1.5], "key": [30, 28, "fff2de", 0.85], "amb": ["a4b8d0", 0.4], "fog": ["ecdcbc", 0.0052], "exp": 0.86, "land": ["flat", "7f9450", "98a45c", 2.0], "floor": [0, "dcc8a0", "b89c70", 26, 0.15], "fx": ["petals", 50, "f8c8d0"],
  "cam": [[-6.0, 3.2, 0.2, 36.0], [4, 14.0, 6.6, 0.0], 6.2, "crane", 1.0], "enter": [-1.0, -2.0, -14, 4.0, "walk"], "yaw": 12, "top": 2.02,
  "lines": ["Twenty peoples built this hall, and each carved it in their own fashion. What would you add?", "Keep your gods, your roof and your roads. I ask only for your friendship.", "I opened the gates of Babylon without a battle. Do not oblige me to do it the other way."]},
 "Moctezuma": {"sky": ["0c1030", "2c2450", "8a4460", "a86a78", "1c1834", 0.42, 0.8, 2.2], "sun": [-140, 34, "c8b8f0", 0.9, -0.024], "rim": [152, 28, "ff9a58", 2.6], "key": [-36, 28, "ffd4a4", 1.75], "amb": ["7a6aa0", 0.48], "fog": ["5a3a58", 0.0085], "exp": 1.02, "night": 0.6, "fire": ["ff6a30", 0.35], "floor": [0, "a89078", "786450", 26, 0.3], "fx": ["embers", 44], "fires": [[-1.9, 1.12, -2.6, 0.6, 4.0, 1.4], [2.2, 1.12, -2.8, 0.6, 4.0, 1.3], [-8.8, 1.12, -4.3, 0.6, 4.0, 1.1]],
  "cam": [[-7.0, 3.3, 0.2, 36.0], [18, -14.0, 5.0, 0.1], 6.0, "crane", 1.0], "enter": [0.0, 0.0, -80, 3.0, "turn"], "yaw": 12, "top": 2.45,
  "lines": ["The lake city sees far. I have had you painted since you left the coast.", "Bring cacao, the good cups, and flowers. We have a guest, not an omen.", "There are a hundred and fourteen steps up that temple. You would not walk down."]},
 "Amanirenas": {"sky": ["3a1a34", "b83c34", "ff8a3c", "ffb070", "5a2430", 0.44, 0.0, 2.6], "sun": [156, 9, "ffa050", 1.5, 0.045], "rim": [160, 20, "ff9448", 2.8], "key": [-36, 28, "ffd8b0", 1.7], "amb": ["a87070", 0.42], "fog": ["d86a3c", 0.0066], "exp": 0.95, "land": ["dunes", "b8683c", "d08450", 3.5], "floor": [10, "c8784a", "a05a34", 26, 0.0], "fx": ["dust", 140],
  "cam": [[-4.0, 3.2, 0.2, 33.0], [30, 0.0, 3.8, 0.15], 5.2, "orbit", 4.0], "enter": [1.2, -1.6, -40, 3.0, "stomp"], "yaw": 14, "top": 1.98,
  "lines": ["Mind your feet. That is Caesar under the step, and I like him where he is.", "Good. The Kandake keeps her friends as she keeps her eye: the one that is left is sharp.", "Rome sent me arrows and called them a gift. I told them they would need them back."]},
 "Pakal": {"sky": ["060a20", "142a4a", "3a5a68", "5a7a88", "0e1a2c", 0.3, 1.3, 1.0], "sun": [142, 40, "b0c8f0", 1.0, 0.0], "rim": [154, 28, "8ad8d0", 2.4], "key": [-34, 28, "ffd6a8", 1.7], "amb": ["5a86a0", 0.5], "fog": ["2c4c54", 0.0095], "exp": 1.04, "night": 0.55, "floor": [0, "8a9080", "5a6456", 26, 0.2], "fx": ["fireflies", 90], "mist": [[-9, 0.7, 0.5, "7aa8a8"], [-20, 2.0, 0.5, "88b4b8"]], "fires": [[-1.9, 0.9, -2.4, 0.5, 3.8, 1.3], [2.0, 0.9, -2.5, 0.5, 3.8, 1.2]],
  "cam": [[-8.0, 3.2, 0.2, 36.0], [-14, -16.0, 5.4, 0.05], 6.4, "crane", 1.4], "enter": [0.0, 0.0, 60, 3.0, "turn"], "yaw": 10, "top": 2.35,
  "lines": ["The stars turned before your people were born, and they will turn after. Speak.", "It is written, then. I shall have it carved where the rain cannot read it.", "I have already built my tomb. Few men are so well prepared for a quarrel."]},
 "Augustus": {"sky": ["2468b8", "88b8e4", "f4ead4", "ffffff", "a8b4c4", 0.36, 0.0, 1.1], "sun": [-56, 44, "fff4dc", 1.65, 0.0], "rim": [148, 34, "fff0d0", 1.5], "key": [32, 28, "fff4e6", 0.75], "amb": ["a4b8d8", 0.38], "fog": ["e8e0d0", 0.0046], "exp": 0.84, "floor": [0, "e4d8c0", "c0b098", 40, 0.25], "fx": ["petals", 30, "e06070"],
  "cam": [[-6.0, 3.1, 0.2, 35.0], [-24, 4.0, 4.6, 0.06], 5.6, "orbit", -4.0], "enter": [-1.1, -1.8, 20, 3.6, "walk"], "yaw": 13, "top": 1.88,
  "lines": ["I found a city of brick. Tell me what you mean to build.", "Make haste slowly, and we shall do very well together.", "I closed the doors of war with my own hands. They open just as easily."]},
 "Ashoka": {"sky": ["2c3468", "b86a7c", "ffb070", "ffd4a8", "6a4c70", 0.4, 0.3, 2.0], "sun": [164, 9, "ffb870", 1.35, 0.03], "rim": [156, 20, "ffb468", 2.3], "key": [-34, 28, "ffe0bc", 1.35], "amb": ["a088a4", 0.42], "fog": ["e0a080", 0.0062], "exp": 0.95, "land": ["flat", "8a8a4c", "a09a58", 1.5], "floor": [0, "d0a47c", "a87a54", 26, 0.15], "fx": ["petals", 50, "ffb040"], "fires": [[-3.0, 0.2, -2.6, 0.0, 3.4, 0.8], [2.6, 0.2, -2.6, 0.0, 3.4, 0.7]],
  "cam": [[-6.0, 3.2, 0.2, 35.0], [-10, 9.0, 5.8, 0.02], 6.4, "breathe", 0.02], "enter": [-0.8, -1.8, 16, 4.4, "walk"], "yaw": 12, "top": 1.95,
  "lines": ["I counted the dead at Kalinga. I have not finished counting. Let us speak of something better.", "This gives me more joy than a province. I shall set it in stone, and spare the elephants.", "I put down the sword. I did not forget where I put it."]},
 "Genghis": {"sky": ["1f5cb0", "7cb0e0", "e8eef0", "ffffff", "98a8bc", 0.4, 0.0, 2.6], "sun": [-58, 28, "fff0d4", 1.6, 0.0], "rim": [148, 28, "fff0d4", 1.7], "key": [32, 26, "fff0e0", 0.85], "amb": ["9cb4d4", 0.4], "fog": ["d4dce0", 0.0050], "exp": 0.86, "land": ["steppe", "a09858", "b0a468", 3.0], "floor": [11, "a49a58", "7c7844", 26, 0.0], "fx": ["snow", 60], "smoke": [[-5.2, -9.6, 7, "f0f0f0", 0.25], [7.2, -13, 6, "f0f0f0", 0.25]],
  "cam": [[-3.0, 3.1, 0.2, 34.0], [-44, 1.0, 4.6, 0.12], 5.0, "wind", 1.1], "enter": [0.0, 0.0, 110, 2.6, "turn"], "yaw": -12, "top": 1.92,
  "lines": ["Everything the sky covers has been promised to me. Which part did you say was yours?", "Good. You may keep your walls. My horses do not like walls, but they like you.", "An arrow alone is easily broken. I have brought all of them."]},
 "Elizabeth": {"sky": ["5a7898", "a8b8c4", "f0e4cc", "fff6e4", "78889a", 0.6, 0.0, 1.4], "sun": [152, 24, "fff0d0", 1.3, 0.0], "rim": [154, 30, "fff0d4", 1.9], "key": [-34, 30, "ffeedc", 1.35], "amb": ["a89c98", 0.46], "fog": ["c0b4a0", 0.0062], "exp": 0.93, "water": ["3a5c70", -1.6, -9.0, 0.01], "floor": [1, "8a5c38", "5a3820", 40, 0.6], "fx": ["dust", 90], "shafts": [[-5.55, 5.6, -5.6, 8, 2.4, 24, "fff0d0", 0.34], [-2.05, 5.6, -5.6, 8, 2.4, 24, "fff0d0", 0.34], [1.45, 5.6, -5.6, 8, 2.4, 24, "fff0d0", 0.3]],
  "cam": [[-1.0, 3.1, 0.2, 34.0], [-22, 2.0, 4.6, 0.1], 5.8, "truck", 0.03], "enter": [-1.4, -1.0, 60, 4.0, "glide"], "yaw": -10, "top": 1.96,
  "lines": ["You find us between tides. Be brief, and be worth the hearing.", "We are pleased. Do note it down, for it is not a thing we say twice.", "I have the heart and stomach of a king. Pray do not ask to see the temper."]},
 "Shaka": {"sky": ["2f6cac", "a8c0c8", "ffd890", "fff0d0", "a09890", 0.4, 0.0, 1.6], "sun": [60, 26, "ffdc98", 1.7, 0.0], "rim": [-150, 28, "ffd890", 1.8], "key": [-30, 28, "fff0d4", 1.1], "amb": ["a4acb8", 0.42], "fog": ["e8c88c", 0.0060], "exp": 0.9, "land": ["flat", "98863c", "b09a50", 2.5], "floor": [6, "a87c4c", "8a6238", 26, 0.0], "fx": ["dust", 160], "props": [["~Cow", -4.4, -9.5, 85, 0.7], ["~Cow", 3.4, -11.0, 85, -0.8], ["~Cow", 5.0, -12.6, 85, 0.4], ["~Cow", -2.4, -12.0, 85, 2.0]], "smoke": [[-10.6, -11, 6, "e8e0d0", 0.26]],
  "cam": [[-3.0, 3.1, 0.2, 33.0], [40, -2.0, 3.4, 0.15], 4.2, "hand", 0.012], "enter": [1.4, -1.8, -40, 2.4, "stomp"], "yaw": 14, "top": 2.0,
  "lines": ["You walked past ten thousand shields to stand here. Good. You have courage.", "Bayete! Let the regiments drum it. This one eats with us tonight.", "My men dance barefoot on thorns when I ask it. What do yours do?"]},
 "Napoleon": {"sky": ["5a6c88", "c0a8a0", "ffc88c", "ffe4c4", "8a8490", 0.55, 0.0, 1.8], "sun": [-160, 10, "ffd08c", 1.35, 0.035], "rim": [-146, 22, "ffd090", 2.3], "key": [38, 28, "ffeedc", 1.25], "amb": ["a4a8bc", 0.44], "fog": ["dcc4ac", 0.0125], "exp": 0.93, "land": ["flat", "7a7c4c", "8c8a58", 2.0], "floor": [11, "7c7a48", "62603a", 26, 0.0], "fx": ["dust", 70], "mist": [[-6.0, 0.5, 0.5, "f4e0c8"], [-14, 0.9, 0.65, "f8e4cc"], [-26, 1.8, 0.6, "f8dcc0"]],
  "cam": [[-1.0, 3.0, 0.2, 31.0], [-26, 1.0, 4.2, 0.12], 5.0, "breathe", 0.02], "enter": [-1.3, -1.5, 40, 3.2, "walk"], "yaw": -12, "top": 1.82,
  "lines": ["You have a quarter of an hour. Nations have changed hands in less.", "Excellent. A soldier will fight long and hard for a bit of ribbon, and I for a good clause.", "That is the sun of Austerlitz behind you. Two emperors found it rather in their eyes."]},
 "Quanah": {"sky": ["243058", "a85a68", "ff9c50", "ffc080", "6a4460", 0.46, 0.35, 3.0], "sun": [-156, 8, "ffa458", 1.35, 0.03], "rim": [-140, 20, "ff9850", 2.7], "key": [40, 26, "ffd8b0", 1.35], "amb": ["8a78a0", 0.38], "fog": ["d88a68", 0.0066], "exp": 0.95, "land": ["flat", "8a7a44", "a89050", 2.4], "floor": [6, "9a7a4a", "7c6438", 26, 0.0], "fx": ["dust", 150], "smoke": [[-5.6, -7.2, 6.4, "d8c0a8", 0.3], [5.6, -9.2, 6, "d8c0a8", 0.24]], "fires": [[1.6, 0.3, -4.4, 0.8, 5.0, 1.6]], "cam": [[-2.0, 3.1, 0.2, 32.0], [-42, -2.0, 4.4, 0.14], 5.6, "wind", 1.1], "enter": [-1.5, -1.4, 56, 3.0, "walk"], "yaw": 12, "top": 1.98, "lines": ["I have been one people's war chief and another's judge. Which of us did you come to see?", "Good. My mother's people wrote things down. Mine remembered. We will do both.", "I never surrendered a fight, only a season. Do not mistake the two."]},
 "Lincoln": {"sky": ["6a7c94", "a8b0b8", "e4dcd0", "f4eee4", "7a8490", 0.7, 0.0, 1.5], "sun": [-64, 22, "ffe8c8", 1.25, 0.0], "rim": [152, 28, "e4ecff", 1.6], "key": [30, 30, "fff0dc", 1.0], "amb": ["a0acbc", 0.42], "fog": ["c8ccd0", 0.0082], "exp": 0.9, "land": ["flat", "6f7448", "868658", 1.6], "floor": [11, "7a7850", "5e5c3c", 26, 0.0], "fx": ["leaves", 26, "a8702c"], "mist": [[-20, 1.0, 0.45, "d8dce0"]], "cam": [[-1.0, 3.2, 0.2, 30.0], [-14, 6.0, 5.4, 0.05], 6.4, "push", 0.03], "enter": [-0.9, -2.0, 20, 4.4, "walk"], "yaw": -11, "top": 2.2, "lines": ["Sit down, friend. I am told I am two-faced. If I had another, would I be wearing this one?", "That puts me in mind of a farmer who mended his fence with his neighbor's rails. He gave them back. So shall we.", "I have walked through four Aprils of this war. You will find I do not tire of being right."]},
 "Darius": {"sky": ["1f62b4", "74acdc", "ffe6b4", "fff6e0", "b4b0b4", 0.18, 0.0, 1.6], "sun": [-48, 34, "ffecc0", 1.75, 0.0], "rim": [142, 30, "ffe0a0", 1.7], "key": [34, 30, "fff0d8", 0.8], "amb": ["b0b4cc", 0.42], "fog": ["f0d8a8", 0.0048], "exp": 0.85, "land": ["flat", "b8a070", "c8b080", 1.4], "floor": [2, "dcc8a0", "2f7f94", 30, 0.3], "fx": ["petals", 60, "f0a0b0"], "shafts": [[-4.6, 10.0, -11.0, 18, 2.6, 16, "ffe8b8", 0.22]], "cam": [[-6.0, 3.2, 0.2, 35.0], [30, 12.0, 6.4, 0.04], 6.2, "crane", 1.1], "enter": [1.0, -2.2, -18, 4.8, "glide"], "yaw": -13, "top": 2.05, "lines": ["Twenty-three nations climbed that stair this morning. You make twenty-four. Did you bring a lamb?", "It is carved, then. In three languages, on a cliff no one can reach to correct it.", "By the grace of the Wise Lord I put down nineteen battles in one year. Shall we say twenty?"]},
 "Timur": {"sky": ["2a5494", "90a8c4", "f0cc94", "ffe8c4", "a89a94", 0.3, 0.0, 3.4], "sun": [64, 20, "ffdca0", 1.6, 0.0], "rim": [-146, 24, "ffd898", 2.1], "key": [-36, 28, "ffecd0", 1.0], "amb": ["98a8c4", 0.38], "fog": ["e4c898", 0.0074], "exp": 0.9, "land": ["flat", "b89c6c", "c8ac7c", 1.6], "floor": [5, "d8c49a", "2a8fa8", 28, 0.35], "fx": ["dust", 240], "mist": [[-24, 1.2, 0.4, "ecd4a8"]], "cam": [[-7.0, 3.0, 0.2, 31.0], [44, -6.0, 3.6, 0.16], 4.8, "hand", 0.012], "enter": [1.5, -1.5, -46, 3.4, "stomp"], "yaw": -15, "top": 1.95, "lines": ["I play chess on a board of a hundred and ten squares. I found the small one lacked elephants. Sit.", "Then Samarkand gains a friend, and you keep your roof tiles. Everyone builds something today.", "If you doubt our power, look upon our buildings. If you still doubt, look for yours."]},
 "MariaTheresa": {"sky": ["1a2348", "4a4a78", "c88878", "e0a898", "2c2c50", 0.4, 0.6, 1.8], "sun": [-174, 9, "ffc8a8", 0.4, 0.0], "rim": [158, 34, "ffd8a0", 1.9], "key": [-32, 30, "ffe4bc", 1.8], "amb": ["b0987c", 0.42], "fog": ["6a5448", 0.0035], "exp": 0.95, "night": 0.35, "floor": [3, "c8a070", "8a5a34", 30, 0.6], "fx": ["dust", 60], "fires": [[-3.2, 2.6, -3.6, 0.0, 4.6, 1.3], [3.4, 2.6, -3.8, 0.0, 4.6, 1.3], [0.0, 5.2, -8.0, 0.0, 8.0, 1.6]], "cam": [[-2.0, 3.2, 0.2, 33.0], [0, 8.0, 6.6, 0.0], 7.0, "push", 0.035], "enter": [0.0, -2.4, 6, 5.2, "glide"], "yaw": 9, "top": 1.95, "lines": ["Forgive the noise. Sixteen children, one harpsichord. Now, which of my provinces have you come about?", "Splendid. You must stay for the concert. The little boy from Salzburg has proposed to my daughter.", "I came to this throne without money, without an army, and with child. I kept it. Consider that."]},
 "Samudragupta": {"sky": ["3468a4", "c8b0a8", "ffd484", "ffecbc", "b89c9c", 0.36, 0.0, 2.0], "sun": [-150, 16, "ffd880", 1.5, 0.024], "rim": [-138, 28, "ffd484", 2.2], "key": [34, 28, "ffecd0", 1.15], "amb": ["b0a0ac", 0.42], "fog": ["f4d4a0", 0.0082], "exp": 0.9, "land": ["shore", "b89c64", "c8ac74", 2.0], "water": ["3a7884", -1.0, -6.4, 0.016], "floor": [9, "c88a5a", "e0c084", 24, 0.05], "fx": ["petals", 90, "ffb030"], "smoke": [[2.8, -5.0, 6, "e8dcc8", 0.34]], "fires": [[2.8, 0.7, -5.0, 1.0, 5.0, 1.7]], "cam": [[-3.0, 3.2, 0.2, 33.0], [-32, 8.0, 5.2, 0.08], 6.0, "orbit", 3.0], "enter": [-1.1, -1.7, 30, 4.0, "walk"], "yaw": 12, "top": 1.98, "lines": ["One moment. The veena is not quite in tune, and neither, I hear, are our borders.", "Then I shall do as I did in the south: win, and hand it all back with a garland.", "I have uprooted kings the way a gardener does. Ask the forest which of us is patient."]},
 "Rajaraja": {"sky": ["4a5c88", "d88a5c", "ffb450", "ffd48c", "8a6468", 0.34, 0.0, 1.8], "sun": [154, 12, "ffb858", 1.45, 0.028], "rim": [162, 24, "ffb450", 2.6], "key": [-38, 28, "ffe0b8", 1.4], "amb": ["b08c80", 0.38], "fog": ["eca868", 0.0058], "exp": 0.94, "land": ["flat", "a8804c", "b8905c", 1.2], "floor": [10, "c8986a", "a87850", 28, 0.12], "fx": ["embers", 40], "smoke": [[-3.0, -4.6, 4, "f0dcc0", 0.3], [3.2, -4.8, 4, "f0dcc0", 0.3]], "fires": [[-3.0, 1.1, -4.6, 0.5, 3.6, 1.3], [3.2, 1.1, -4.8, 0.5, 3.6, 1.3]], "cam": [[-9.0, 3.3, 0.2, 37.0], [16, -15.0, 5.6, 0.04], 6.6, "crane", 1.5], "enter": [0.0, 0.0, 72, 3.2, "turn"], "yaw": -12, "top": 2.05, "lines": ["The capstone went up a ramp four miles long. Your request, I trust, is lighter.", "My fleets shall carry word of it, with pepper, bronzes and a poet. The poet is not optional.", "The sea between us is a road. I have already paved it, as Lanka will tell you."]},
 "Tamar": {"sky": ["2c5cac", "88b4e0", "f0ece4", "ffffff", "98acc8", 0.42, 0.0, 1.8], "sun": [-68, 30, "fff0d8", 1.6, 0.0], "rim": [136, 26, "dce8ff", 2.0], "key": [36, 28, "fff0e0", 0.85], "amb": ["a0b8e0", 0.42], "fog": ["ccd8e4", 0.0076], "exp": 0.86, "land": ["steppe", "7a8450", "8f945c", 3.0], "floor": [6, "a8987c", "8c7c60", 20, 0.0], "fx": ["petals", 40, "f4e8f0"], "mist": [[-18, 1.4, 0.55, "e4ecf4"], [-40, 3.0, 0.6, "e8f0f8"]], "cam": [[-4.0, 3.1, 0.2, 34.0], [34, 3.0, 5.0, 0.1], 5.8, "truck", 0.025], "enter": [1.2, -1.0, -54, 4.2, "glide"], "yaw": 13, "top": 1.96, "lines": ["They crowned me King, since there was no word for what I am. You may bow first and choose one after.", "A poet has written of this day already. He asks only for a look. You need give only wine.", "The Sultan offered me marriage or chains. I offered him the valley of Basian. Ask him how it was."]},
 "Casimir": {"sky": ["5c6c88", "a8b4c8", "ecdcd4", "f8f0ec", "78869c", 0.74, 0.0, 1.2], "sun": [58, 14, "ffe0c8", 1.1, 0.0], "rim": [-150, 26, "d4e0ff", 2.0], "key": [-30, 28, "fff0e0", 1.2], "amb": ["a4b0c8", 0.46], "fog": ["ccd4e0", 0.0105], "exp": 0.92, "land": ["flat", "d8dee8", "c4ccd8", 1.4], "floor": [0, "c8ccd4", "98a0ac", 24, 0.1], "fx": ["snow", 190], "smoke": [[-9.0, -13.0, 8, "e0e0e4", 0.3], [8.4, -15.0, 8, "e0e0e4", 0.26]], "fires": [[-2.6, 0.8, -3.2, 0.8, 4.4, 1.7]], "cam": [[-2.0, 3.1, 0.2, 32.0], [-30, 4.0, 4.8, 0.1], 5.4, "breathe", 0.02], "enter": [-1.2, -1.8, 34, 3.6, "walk"], "yaw": -12, "top": 1.98, "lines": ["Come in out of the snow. I found this country built of wood, and the drafts were terrible.", "Settled. We will feast on it at Wierzynek's. Bring four kings, there is room.", "I have fifty castles and none of them were built for the view."]},
 "Askia": {"sky": ["2f5ca4", "c4a880", "ffcc78", "ffe4b0", "b0907c", 0.22, 0.0, 3.2], "sun": [-162, 14, "ffcc78", 1.55, 0.028], "rim": [-144, 26, "ffc870", 2.4], "key": [38, 28, "ffe8cc", 1.3], "amb": ["b8a090", 0.4], "fog": ["f0c484", 0.0078], "exp": 0.91, "land": ["shore", "c89458", "d8a468", 2.0], "water": ["4a8a94", -1.1, -8.0, 0.012], "floor": [6, "c8925c", "a87444", 26, 0.0], "fx": ["dust", 130], "smoke": [[10.0, -18.0, 6, "e8d4b8", 0.22]], "cam": [[-3.0, 3.2, 0.2, 35.0], [20, 11.0, 6.0, 0.06], 6.2, "crane", 1.2], "enter": [1.0, -2.0, -24, 4.4, "walk"], "yaw": 11, "top": 2.0, "lines": ["In Timbuktu a book fetches more than a camel. Tell me something worth the price of ink.", "God is generous. My scholars will copy it four times, and the river will carry it to three seas.", "I came to this throne by asking its owner one question three times. I have asked you once."]},
 "Gustavus": {"sky": ["2c3a4c", "64748a", "b8c0c4", "d8dcdc", "3c4856", 0.84, 0.0, 2.6], "sun": [146, 18, "e8ecf4", 0.95, 0.0], "rim": [158, 26, "c4d8f0", 2.4], "key": [-36, 28, "ffe8cc", 1.55], "amb": ["7c90ac", 0.44], "fog": ["8c9cac", 0.0112], "exp": 0.97, "water": ["2c4454", -1.3, -5.2, 0.05], "floor": [3, "8a6844", "5c4430", 22, 0.2], "fx": ["rain", 140], "mist": [[-12, 0.8, 0.5, "b8c4cc"], [-30, 2.0, 0.6, "c0ccd4"]], "fires": [[-2.7, 1.9, -3.0, 0.0, 4.0, 1.6]], "cam": [[-2.0, 3.1, 0.2, 32.0], [38, 0.0, 4.0, 0.14], 4.6, "hand", 0.014], "enter": [1.4, -1.6, -44, 2.6, "stomp"], "yaw": 14, "top": 2.02, "lines": ["Mind the guns, they are new. Three to a man where others have one. Speak quickly, they get restless.", "Good! God with us, and a brisk wind behind. That is all the strategy anyone needs.", "I ride at the front without a breastplate. Guess how little you frighten me."]},
 "Cnut": {"sky": ["4c6474", "9cb0b4", "e8e0c4", "f4f0dc", "6c7c84", 0.62, 0.0, 3.6], "sun": [66, 16, "fff0c8", 1.25, 0.0], "rim": [-144, 24, "e8f0e4", 1.9], "key": [-34, 28, "fff0dc", 1.1], "amb": ["94a8b4", 0.44], "fog": ["c0ccc8", 0.0086], "exp": 0.91, "land": ["shore", "b8a878", "c4b48c", 1.2], "water": ["3c6470", -0.32, -2.0, 0.045], "floor": [6, "b4a47c", "98885f", 18, 0.35], "fx": ["spray", 110], "mist": [[-16, 0.9, 0.45, "dce4e0"]], "cam": [[0.0, 3.1, 0.2, 33.0], [-38, 2.0, 4.4, 0.12], 5.6, "truck", 0.035], "enter": [-1.0, -0.8, 64, 3.4, "walk"], "yaw": -10, "top": 1.96, "lines": ["Mind your shoes. The tide pays no heed to kings, and I have a chair here to prove it to my courtiers.", "Denmark, England, Norway, and now you. The sea is getting smaller, and I never had to order it.", "I cannot command the waves. I can, however, command two hundred ships that sit on them."]},
 "Ram": {"sky": ["0c1434", "243058", "6a4868", "8a6888", "181c3c", 0.3, 1.1, 1.4], "sun": [-146, 36, "dce4ff", 0.7, 0.03], "rim": [150, 28, "ffb870", 2.3], "key": [-34, 28, "ffd8a0", 1.85], "amb": ["6c6c9c", 0.48], "fog": ["3c3858", 0.0068], "exp": 1.02, "night": 0.75, "water": ["1c3050", -0.7, -4.6, 0.01], "floor": [9, "a87c58", "8a6040", 18, 0.15], "fx": ["fireflies", 70], "fires": [[-2.6, 0.7, -3.2, 0.35, 4.2, 1.5], [2.8, 0.7, -3.4, 0.35, 4.2, 1.5], [0.0, 0.3, -7.0, 0.0, 8.0, 1.4]], "cam": [[-5.0, 3.2, 0.2, 35.0], [-20, 8.0, 5.6, 0.06], 6.6, "breathe", 0.018], "enter": [-0.7, -2.0, 18, 4.6, "glide"], "yaw": 11, "top": 1.98, "lines": ["There is a bell at my gate. Anyone may ring it, and I come. You rang rather hard.", "In the water there are fish, in the fields there is rice, and at my table there is you. Float a candle.", "I taught this people letters. Do not make me teach you the word for regret."]},
 "Otto": {"sky": ["0c0a10", "1c1820", "3a2c28", "5a4438", "12101a", 0.1, 0.0, 1.0], "sun": [-132, 46, "c8d4ff", 0.6, 0.0], "rim": [156, 36, "ffc070", 2.5], "key": [-40, 32, "ffdcac", 1.75], "amb": ["80706c", 0.38], "fog": ["3c2c20", 0.0125], "exp": 0.98, "night": 0.7, "floor": [2, "b8a890", "6a3a34", 34, 0.45], "fx": ["dust", 110], "shafts": [[3.8, 9.4, -9.0, -18, 2.2, 20, "b8ccff", 0.26], [-3.6, 9.4, -13.0, -18, 1.8, 18, "b8ccff", 0.2]], "fires": [[-2.6, 1.8, -3.4, 0.35, 4.4, 1.5], [2.7, 1.8, -3.6, 0.35, 4.4, 1.5], [0.0, 5.6, -8.0, 0.0, 9.0, 1.9]], "cam": [[-8.0, 3.2, 0.2, 36.0], [6, -12.0, 6.2, 0.02], 6.8, "crane", 1.3], "enter": [0.0, -2.6, -8, 4.6, "walk"], "yaw": -11, "top": 2.1, "lines": ["Lower your voice, the monks are at prayer. The empire can hear you without shouting.", "Amen. It shall be sealed in gold, and my brother shall witness it. He has rebelled only twice.", "I broke the Magyars at the Lech with a lance that held a nail of the Cross. Bring what you like."]},
 "Stephen": {"sky": ["5474ac", "c4b4cc", "ffd4bc", "ffe8dc", "8c90b0", 0.48, 0.0, 1.4], "sun": [-140, 10, "ffd4b0", 1.25, 0.022], "rim": [-150, 24, "ffd0b4", 2.3], "key": [32, 28, "fff0e4", 1.2], "amb": ["a8a8cc", 0.44], "fog": ["e0ccd0", 0.0092], "exp": 0.92, "land": ["shore", "dce2ec", "c8d0dc", 2.0], "water": ["4c6c8c", -1.2, -9.0, 0.01], "floor": [11, "d4d8e0", "a8acb4", 24, 0.05], "fx": ["snow", 90], "mist": [[-14, 1.0, 0.55, "f4e4e4"], [-34, 2.4, 0.6, "f8e8e4"]], "cam": [[-1.0, 3.1, 0.2, 32.0], [24, 5.0, 5.0, 0.08], 6.0, "push", 0.025], "enter": [1.1, -1.6, -30, 4.0, "walk"], "yaw": -13, "top": 2.0, "lines": ["The crown arrived this morning, from Rome. The tents, as you see, have not all been told.", "Peace, then. A country of one tongue and one custom is weak. We shall borrow some of yours.", "My uncle disagreed with me. He is on the gates of four towns. I took no joy in it."]},
 "Conqueror": {"sky": ["3c4c60", "8494a4", "d4ccb8", "ece4d4", "58646f", 0.8, 0.0, 2.2], "sun": [-58, 24, "fff0d0", 1.2, 0.0], "rim": [144, 30, "d8e4f8", 1.8], "key": [34, 26, "ffecd4", 1.05], "amb": ["98a4b4", 0.42], "fog": ["b0b8bc", 0.0098], "exp": 0.92, "land": ["flat", "6c7248", "7e8254", 2.2], "floor": [6, "8c7a58", "6c5c42", 24, 0.1], "fx": ["leaves", 18, "7a6a34"], "smoke": [[-9.0, -16.0, 7, "d0d4d8", 0.3], [11.0, -20.0, 7, "d0d4d8", 0.26]], "mist": [[-22, 1.2, 0.5, "d0d8dc"]], "cam": [[-5.0, 3.0, 0.2, 31.0], [-46, -4.0, 3.8, 0.15], 4.4, "hand", 0.01], "enter": [-1.5, -1.7, 48, 2.6, "stomp"], "yaw": 15, "top": 1.96, "lines": ["Every ox, every plough, every mill. I have it all written down. What have you, and where do you keep it?", "Bien. My clerks will enter you under 'friends'. It is a short page.", "They called me the Bastard at Alençon. I had their hands. Choose a better word."]},
 "Mansur": {"sky": ["1c5cb8", "6cb0e4", "fcecc8", "fffaf0", "b8bccc", 0.2, 0.0, 2.4], "sun": [56, 40, "fff0c8", 1.75, 0.0], "rim": [-140, 32, "ffe8b8", 1.6], "key": [-32, 26, "fff2dc", 0.8], "amb": ["b0b8d0", 0.42], "fog": ["f0e0c0", 0.0042], "exp": 0.85, "land": ["flat", "b88a5c", "c89a6c", 1.0], "floor": [5, "f0e4cc", "2f8f6a", 26, 0.4], "fx": ["petals", 70, "fff4e8"], "shafts": [[-6.2, 8.0, -9.0, 22, 1.8, 14, "fff0c8", 0.16]], "cam": [[-4.0, 3.2, 0.2, 34.0], [42, 10.0, 5.8, 0.08], 6.0, "orbit", -3.0], "enter": [1.2, -1.9, -38, 4.4, "glide"], "yaw": 12, "top": 2.04, "lines": ["Marble from Italy, paid for in sugar, pound for pound. Sit by the water. What do you weigh in?", "Then our caravans shall be cousins. Take an orange. They are the only gold I give away.", "My army crossed the Sahara with cannon on camels. You live rather closer than Timbuktu."]},
 "Warden": {"sky": ["28384c", "7a8898", "d8c4a8", "e8dcc8", "4a5664", 0.72, 0.0, 1.6], "sun": [150, 16, "ffe0b0", 1.2, 0.0], "rim": [154, 24, "ffd8a4", 2.2], "key": [-38, 28, "fff0dc", 1.4], "amb": ["8098ac", 0.44], "fog": ["a8b0b0", 0.0092], "exp": 0.95, "land": ["flat", "5f6c44", "6f7a50", 2.5], "floor": [11, "66704a", "4c5438", 26, 0.0], "fx": ["leaves", 30, "c88a3a"], "mist": [[-7, 0.6, 0.5, "d0d8d8"], [-18, 1.6, 0.6, "d8dcdc"]], "fires": [[-2.2, 0.25, -2.95, 0.7, 4.2, 1.4]],
  "cam": [[-3.0, 3.1, 0.2, 34.0], [-28, 0.0, 3.8, 0.12], 5.0, "breathe", 0.02], "enter": [-1.0, -1.6, 40, 3.2, "walk"], "yaw": -10, "top": 1.95,
  "lines": ["Even a stranger may share the fire, for the right price.", "Then the stones have heard it, and they forget nothing.", "Your road ends at the tree line. So have other people's."]},
 "Envoy": {"sky": ["2478b8", "8ccce0", "faf0d4", "ffffff", "a8bcc8", 0.34, 0.0, 1.2], "sun": [-54, 40, "fff4d8", 1.65, 0.0], "rim": [148, 30, "fff0d0", 1.6], "key": [32, 26, "fff2e0", 0.95], "amb": ["a0bccc", 0.42], "fog": ["dce4dc", 0.0050], "exp": 0.86, "water": ["1c6a84", -1.2, -5.9, 0.014], "floor": [0, "d8c4a0", "b09870", 26, 0.1], "fx": ["dust", 50],
  "cam": [[-2.0, 3.1, 0.2, 34.0], [26, 4.0, 4.4, 0.08], 5.0, "truck", 0.03], "enter": [1.0, -1.4, -36, 3.2, "walk"], "yaw": 12, "top": 1.84,
  "lines": ["Our gates are open. Will your merchants follow?", "Then we understand each other. Take a fig, and bring ships.", "We are a small city with a long memory and a great many creditors. Consider it."]},
 "David": {"sky": ["3a5c9c", "d8a0a0", "ffc880", "ffe4b8", "8a7a98", 0.42, 0.0, 2.2], "sun": [-150, 13, "ffd08c", 1.45, 0.026], "rim": [-146, 24, "ffcc84", 2.3], "key": [36, 28, "ffe8cc", 1.25], "amb": ["b0a0b4", 0.44], "fog": ["ecc49c", 0.0058], "exp": 0.92, "land": ["flat", "a09058", "b8a068", 2.0], "floor": [0, "dcc090", "b49668", 26, 0.12], "fx": ["dust", 90], "shafts": [[-3.6, 9.0, -14.0, 20, 3.4, 20, "ffe4b0", 0.3], [1.8, 9.0, -16.0, 20, 2.6, 16, "ffe4b0", 0.24]], "fires": [[2.5, 1.9, -2.9, 0.0, 3.6, 1.0]],
  "cam": [[-4.0, 3.1, 0.2, 34.0], [-26, 6.0, 5.0, 0.06], 5.8, "orbit", -3.5], "enter": [-1.0, -1.6, 24, 3.6, "walk"], "yaw": 13, "top": 1.88,
  "lines": ["I kept sheep on that hill before I kept a kingdom. Sit. What do you need?", "Then I will make a song of it, and they will still be singing it when we are dust.", "They sent a giant once, in bronze to the eyebrows. I had five stones, and used one."]},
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
  "lines": ["The keys of this city are cold in the hand. Tell me quickly what warms you to our cause.", "We shall sell a jewel or two if we must. My husband has already counted what they fetch.", "I have worn the same shirt through a siege. My patience is of the same cloth."]},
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

const Troupe = preload("res://src/cast.gd")
## A ruler's scene is written here; everyone else's comes from the company (tools/cast.py). Never shared, never altered.
## `more` holds those written as the game runs: people of other species (src/xeno.gd).
static var more = {}
static func scene(k): return SCENES[k] if SCENES.has(k) else Troupe.Data.SCENES.get(k, more.get(k, {}))
static func has(k): return SCENES.has(k) or Troupe.Data.SCENES.has(k) or more.has(k)
static func line(k, which):
 var said = scene(k).get("lines", [])
 var i = {"greet": 0, "Pleased": 1, "Angry": 2}[which]
 return TranslationServer.translate(said[i]) if i < said.size() else ""
static func tone(k, i): return scene(k).sky[[0, 2][i]] if has(k) else LIGHTS[k][i]
## Rulers who reign as a pair: who stands beside them, where, and turned how far.
const CONSORTS = {"Justinian": ["Theodora", Vector3(-1.02, 0.02, -0.12), 16.0], "Isabella": ["Ferdinand", Vector3(0.98, 0.02, -0.16), -14.0]}
static func files(k): return ["res://art/court/%s.glb" % k, "res://art/stages/%s.glb" % k] + (["res://art/court/%s.glb" % CONSORTS[k][0]] if CONSORTS.has(k) else [])
static func gather(k):
 for path in files(k):
  if fetching.has(path) or not ResourceLoader.exists(path): continue
  fetching[path] = null
  ResourceLoader.load_threaded_request(path)
  # In a browser there is no background to load in, so one file at a time, with a picture drawn in between.
  if not OS.has_feature("threads"): return
static func gathering(k):
 var busy = false
 for path in files(k):
  if not fetching.has(path) or fetching[path] != null: continue
  match ResourceLoader.load_threaded_get_status(path):
   ResourceLoader.THREAD_LOAD_IN_PROGRESS: busy = true
   ResourceLoader.THREAD_LOAD_LOADED: fetching[path] = ResourceLoader.load_threaded_get(path)
 if not busy:
  for path in files(k):
   if fetching.has(path) or not ResourceLoader.exists(path): continue
   gather(k)
   return true
 return busy

## Strides laid over whatever the ruler's arms are doing.
const Shots = preload("res://src/shots.gd")
const Life = preload("res://src/life.gd")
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
var lives = []
var halo
var consort
var consort_anim
var lead_anim
var sky_mat
var hull
var world
var level = 0.0
var temper = ""
var frame_of = [0.4, 1.7, -4.0, 32.0, -12, 0.0, false]
var flip = 1.0
var beside = 0.0  # where in a small picture the figure stands when words fill the rest of it
var eye_line = 1.6
var ire = 0.0
var joy = 0.0
var clock = 0.0
var busy = 0.0          # one while they are at their work and have not seen you
var answer = ""         # what the one who rules beside them is about to do, and when
var answer_in = 0.0
var consort_life
var lights = {}
var glass

func _init(id):
 super(id)
 set = scene(id)
 frame_of = Shots.OF.get(id, Troupe.Data.SHOTS.get(id, frame_of))
 flip = -1.0 if frame_of[6] else 1.0

func bearing(az, el):
 var a = deg_to_rad(az)
 var e = deg_to_rad(el)
 return Vector3(flip * sin(a) * cos(e), sin(e), cos(a) * cos(e))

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
 sky_mat.set_shader_parameter("aurora", set.get("aurora", 0.0))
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
 fill.position = Vector3(-flip * sin(deg_to_rad(set.key[0])) * 2.6, set.top * 0.8, 3.2)
 fill.omni_range = 7.0
 fill.omni_attenuation = 0.5
 fill.light_color = Color(set.amb[0]).lerp(Color.WHITE, 0.45)
 fill.light_energy = 0.5
 fill.light_specular = 0.2
 room.add_child(fill)
 # A small warm light beside the lens finds the eyes and lifts the face out of its own shadow.
 var catch = OmniLight3D.new()
 catch.light_cull_mask = 2
 catch.position = Vector3(-0.55 if set.key[0] * flip > 0.0 else 0.75, set.top + 0.12, 2.1)
 catch.omni_range = 3.2
 catch.omni_attenuation = 0.8
 catch.light_color = Color(set.key[2]).lerp(Color("fff1e0"), 0.5)
 catch.light_energy = 0.5 + 0.4 * set.get("night", 0.0)
 catch.light_specular = 1.6
 room.add_child(catch)
 # Air between the ruler and what lies behind them, brightest round the head, so the figure stands clear.
 halo = MeshInstance3D.new()
 halo.mesh = QuadMesh.new()
 halo.mesh.size = Vector2(5.4, 4.6)
 halo.position = Vector3(0.1, set.top - 0.25, -1.5)
 var glow = ShaderMaterial.new()
 glow.shader = load("res://art/halo.gdshader")
 glow.set_shader_parameter("tint", Color(Color(set.sky[3]).lerp(Color(set.sun[2]), 0.5), 0.2 if set.get("night", 0.0) < 0.3 else 0.13))
 halo.material_override = glow
 halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 room.add_child(halo)
 bokeh(room)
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
 lamp.light_energy = set.key[3] * 2.75
 rim.light_energy *= 1.25
 lights = {"fill": [fill, fill.light_energy], "key": [lamp, lamp.light_energy], "rim": [rim, rim.light_energy], "env": [env, env.tonemap_exposure]}
 if Shots.level > 0 and Shots.lens > 0:
  glass = MeshInstance3D.new()
  glass.mesh = QuadMesh.new()
  glass.mesh.size = Vector2(2, 2)
  glass.extra_cull_margin = 4000.0
  glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var look = ShaderMaterial.new()
  look.shader = load("res://art/lens.gdshader")
  look.render_priority = -128
  look.set_shader_parameter("taps", Shots.taps())
  glass.material_override = look
  # It hangs in the room, unseen, until the camera takes it up, so that it is never left without an owner.
  room.add_child(glass)
 weather(motes)

func breath():
 var fade = Gradient.new()
 fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
 fade.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
 return fade

## Dust and sparks drifting close to the lens, far out of focus.
func bokeh(room):
 var m = CPUParticles3D.new()
 m.amount = Shots.motes(16)
 preload("res://src/motes.gd").still(m)
 m.lifetime = 9.0
 m.preprocess = 9.0
 m.position = Vector3(-0.5, set.top - 0.5, 1.7)
 m.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 m.emission_box_extents = Vector3(1.9, 0.9, 0.5)
 m.gravity = Vector3(0.004, 0.006, 0)
 m.initial_velocity_min = 0.01
 m.initial_velocity_max = 0.05
 m.scale_amount_min = 0.018
 m.scale_amount_max = 0.06
 m.mesh = QuadMesh.new()
 m.color_ramp = breath()
 var mat = ShaderMaterial.new()
 mat.shader = load("res://art/bokeh.gdshader")
 mat.set_shader_parameter("tint", Color(Color("ffb060") if set.has("fires") else Color(set.sun[2]), 0.16))
 m.material_override = mat
 room.add_child(m)

func aim(light, d):
 light.look_at_from_position(bearing(d[0], maxf(d[1], 12.0)) * 8.0, Vector3.ZERO)
 light.light_color = Color(d[2])
 light.light_energy = d[3]

## Snow, rain, sparks and the rest, all from the one emitter.
func weather(m):
 var kind = set.fx[0]
 m.amount = Shots.motes(set.fx[1])
 preload("res://src/motes.gd").still(m)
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
   m.mesh = blade_of(Vector2(0.8, 0.5) if kind == "petals" else Vector2(1.3, 0.75))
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
   m.scale_amount_min = 0.005
   m.scale_amount_max = 0.014
   m.gravity = Vector3(0.03, 0.01, 0)
   mat.albedo_color = Color(Color(set.sun[2]), 0.3)
 # Dust, sparks and fireflies are points of light, not solids: soft discs that face the lens.
 if not kind in ["snow", "rain", "petals", "leaves", "spray"]:
  var spark = ShaderMaterial.new()
  spark.shader = load("res://art/bokeh.gdshader")
  spark.set_shader_parameter("tint", mat.albedo_color)
  spark.set_shader_parameter("soft", 1.0)
  m.mesh = QuadMesh.new()
  m.material_override = spark
  m.color_ramp = breath()

## A falling leaf or petal: pointed at both ends and folded a little along its rib.
func blade_of(size):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var w = size.x / 2.0
 var h = size.y / 2.0
 for side in [1.0, -1.0]:
  var edge = [Vector3(-w, 0, 0), Vector3(-w * 0.4, side * h * 0.9, 0.16 * h), Vector3(w * 0.25, side * h, 0.2 * h), Vector3(w, 0, 0)]
  for i in 2:
   for p in [edge[0], edge[i + 1], edge[i + 2]]: st.add_vertex(p)
 st.generate_normals()
 return st.commit()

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

## What was modelled for this one scene.
func built(b):
 var set_ = load("res://art/stages/%s.glb" % key).instantiate()
 set_.scale = Vector3.ONE * 16.0
 for n in set_.find_children("*", "MeshInstance3D", true, false):
  n.material_override = stuff()
  if n.name.begins_with("Far"): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(set_)

func scenery(room):
 world = Node3D.new()
 room.add_child(world)
 var b = Node3D.new()
 b.scale.x = flip
 world.add_child(b)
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
 built(b)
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
  for i in m.mesh.get_surface_count(): 
   var mat = garment(m.mesh.surface_get_material(i).resource_name, above, below)
   if mat is ShaderMaterial: mat.set_shader_parameter("breeze", air())
   m.set_surface_override_material(i, mat)
 var sk = actor.find_children("*", "Skeleton3D", true, false)
 if sk.size() and actor != consort:
  var e = sk[0].find_bone("eye.L")
  if e >= 0: eye_line = sk[0].get_bone_global_rest(e).origin.y
 if stride == null and sk.size():
  stride = Stride.new()
  sk[0].add_child(stride)
 if sk.size():
  var life = Life.new()
  life.seed_ = float(hash(actor.name) % 100)
  life.nature = Troupe.Data.TEMPERS.get(key if actor != consort else CONSORTS[key][0], "stern")
  sk[0].add_child(life)
  lives.append(life)
  if actor == consort: consort_life = life
 # A husband or wife who rules too stands beside them, and answers in their own way.
 if CONSORTS.has(key) and consort == null:
  var pair = CONSORTS[key]
  consort = load("res://art/court/%s.glb" % pair[0]).instantiate()
  actor.get_parent().add_child(consort)
  consort.position = pair[1]
  consort.rotation_degrees.y = pair[2]
  clothe(consort)
  consort_anim = consort.find_children("*", "AnimationPlayer", true, false)[0]
  for a in ["Idle", "Talk"]: consort_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
  consort_anim.play("Idle")
  consort_anim.seek(1.7)
  consort_anim.speed_scale = 0.93
  consort_anim.animation_finished.connect(func(_a): consort_anim.play("Idle", 0.5))

func animate(player): lead_anim = player

## How much the air moves: a gale at sea, hardly a breath indoors.
func air():
 if Shots.level == 0: return 0.0
 return {"wind": 1.5, "sea": 1.7, "hand": 0.9}.get(set.cam[3], 0.7 if set.has("land") or set.has("water") else 0.3)

func process_stage(actor, seconds, setup, calm, hostile):
 elapsed = 99.0 if setup or calm else seconds
 still_life = calm
 war = hostile
 for life in lives:
  life.calm = calm
  life.mood = temper
  life.busy = move_toward(life.busy, busy, 0.045)
 var step = clampf(seconds - clock, 0.0, 0.1)
 clock = seconds
 ire = move_toward(ire, 1.0 if temper == "Angry" or (hostile and not setup) else 0.0, step * 0.9)
 joy = move_toward(joy, 1.0 if temper == "Pleased" else 0.0, step * 0.8)
 if lights:
  lights.key[0].light_energy = lights.key[1] * (1.0 + 0.16 * ire + 0.1 * joy)
  lights.fill[0].light_energy = lights.fill[1] * (1.0 - 0.7 * ire + 0.5 * joy)
  lights.rim[0].light_energy = lights.rim[1] * (1.0 + 0.45 * ire + 0.1 * joy)
  lights.env[0].tonemap_exposure = lights.env[1] * (1.0 - 0.13 * ire + 0.05 * joy)
 var e = set.enter
 var u = clampf(elapsed / e[3], 0.0, 1.0)
 var k = 1.0 - pow(1.0 - u, 2.2)
 var gait = e[4]
 var from = Vector3(e[0] * flip, 0, e[1])
 actor.position = from * (1.0 - k) + Vector3(0, 0.02, 0)
 var yaw = lerp_angle(deg_to_rad(e[2] * flip), deg_to_rad(frame_of[4]), smoothstep(0.35, 1.0, u) if gait != "turn" else smoothstep(0.1, 1.0, u))
 if gait == "still": yaw = deg_to_rad(frame_of[4])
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
  var now = Bearing.plain(lead_anim.current_animation)
  # They listen first: eyes go to whoever is speaking, and the answer comes a breath later and is their own.
  consort_life.partner = actor if now in ["Talk", "Greet"] else null
  consort_life.talking = false
  if now and now != answer:
   answer = now
   answer_in = {"Pleased": 0.55, "Angry": 0.8, "Greet": 0.35}.get(now, 0.0)
  if answer_in > 0.0:
   answer_in -= step
   if answer_in <= 0.0: consort_anim.play(answer, 0.35)
  elif answer in ["Idle", "Talk", "Work"] and consort_anim.current_animation != "Idle" and not consort_anim.current_animation in ["Pleased", "Angry", "Greet"]: consort_anim.play("Idle", 0.5)

## The settled picture is the ruler's own (src/shots.gd). While they speak the camera drifts round and in; anger brings
## it low and near with the light gone hard; pleasure lets it back and warms the room.
func shot(cam, setup, _t, close, drift):
 for life in lives:
  life.eye_on = cam
  life.talking = close > 0.02 and life != consort_life
 var c = set.cam
 var go = c[1]
 var f = frame_of
 var t = 1.0 if setup or still_life else smoothstep(0.0, 1.0, clampf(elapsed / c[2], 0.0, 1.0))
 var past = 0.0 if setup or still_life else maxf(0.0, elapsed - c[2] * 0.7)
 var way = -1.0 if f[4] > 0 or (f[4] == 0 and go[0] > 0) else 1.0
 var az = go[0] * flip * (1.0 - t) + way * (5.0 + absf(f[4]) * 0.08) * close * t + way * 5.0 * ire
 var el = lerpf(go[1], f[2], t) - (4.0 * ire - 1.5 * joy) * t
 var tight = f[1] * (1.0 - 0.1 * close) * (1.0 - 0.17 * ire + 0.05 * joy)
 var h = lerpf(go[2], tight, t)
 var side = lerpf(go[3] * signf(f[0] + 0.001) * 2.0, f[0] * (1.0 - 0.35 * ire), t)
 var lens = lerpf(lerpf(38.0, f[3], 0.5), f[3], t)
 var roll = deg_to_rad(f[5] + signf(f[0] + 0.01) * 2.5 * ire) * t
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
   roll += 0.35 * amount * sin(past * 1.3)
  "wind":
   az += amount * (sin(past * 0.9) + 0.4 * sin(past * 2.3)) * ease_in
   roll += deg_to_rad(amount * 0.6 * sin(past * 0.7)) * ease_in
  "sea": roll += deg_to_rad(amount * 0.35 * sin(past * 0.7)) * ease_in
 var line = 0.3
 if beside:
  side = beside
  h = tight * 0.8
 if setup:
  h = 1.25
  side = 0.4
  el = clampf(f[2], -5.0, 2.0)
  az = 0.0
  lens = 28.0
  roll = 0.0
  line = 0.44
 # Eyes on the upper third, unless a tall crown needs the room.
 var crown = maxf(set.top, eye_line + 0.14) - eye_line
 line = clampf(maxf(line, crown / h + (0.02 if setup else 0.085)), 0.2, 0.56)
 if still_life == false and t < 1.0: line = lerpf(maxf(line, 0.4), line, t)
 var center = eye_line - (0.5 - line) * h
 var a = deg_to_rad(az)
 var e = deg_to_rad(el)
 var right = Vector3(cos(a), 0, -sin(a))
 var out = Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))
 if not cam.is_inside_tree(): return
 var aspect = cam.get_viewport().size.aspect()
 var target = Vector3(0, center, 0) - right * h * aspect * 0.5 * side
 var far = h * 0.5 / tan(deg_to_rad(lens) * 0.5)
 var eye = target + out * far + drift * clampf(h / 2.2, 0.4, 1.0)
 eye.y = maxf(eye.y, 0.12)
 cam.fov = lens
 cam.look_at_from_position(eye, target + drift * 0.3)
 cam.rotate_object_local(Vector3.BACK, roll)
 if glass:
  if glass.get_parent() != cam: glass.reparent(cam, false)
  var look = glass.material_override
  look.set_shader_parameter("focus", eye.distance_to(Vector3(0, eye_line, 0)))
  look.set_shader_parameter("wide", [0.0, 0.0065, 0.0125][Shots.lens] * clampf(1.75 / h, 0.45, 1.35))
