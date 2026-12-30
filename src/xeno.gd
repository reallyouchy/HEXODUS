extends "res://src/stages.gd"
## Scenes for people who were never human: the same stage, lights and camera as every other ruler and governor, with a
## country, clothes and gestures of their own. Xeno.cast(name, look, lines, world) enters somebody in the book and gives back
## the key that stage_view() takes. `look` is what Aliens.species() or Heavens.look() returns, `world` what Aliens.wild() returns.

const Aliens = preload("res://src/aliens.gd")
## What an unnamed voice says: on meeting, when pleased, when angry.
const VOICE = ["You came a long way to stand here. Look about you.", "Good. This will be remembered on more worlds than one.", "We have ended friendships for less than that."]

## Each kind's home country.
## sky: zenith, middle, horizon, lit and shaded cloud, cover, stars, streak. sun: azimuth, height, colour, strength, disc.
## land and water as for any stage. grow: [plant, height, how many, nearest, farthest]. house: see HOMES. moons: [azimuth, height, size, colour, ringed]
const LANDS = {
"Strider": {"sky": ["3a5a8c", "d8a878", "ffd8a0", "ffe8c8", "a08478", 0.22, 0.0, 2.6], "sun": [152, 15, "ffc888", 1.5, 0.03], "key": [-34, 28, "ffecd0", 1.2], "amb": ["b8a8b0", 0.42], "fog": ["e8c49c", 0.0062], "land": ["dunes", "b88450", "dcb078", 5.0], "fx": ["dust", 50], "grow": [[5, 5.0, 9, -5, -26], [10, 2.6, 8, -4, -16]], "moons": [[-24, 21, 9.0, "f0c89c", 1], [16, 30, 3.0, "d8dce8", 0]], "cloth": ["b8542c", "e8c878"], "mist": [[-30, 1.6, 0.5, "f8dcb4"]]},
"Winged": {"sky": ["1c4c9c", "5c98d8", "d8d4dc", "ffffff", "8094bc", 0.5, 0.0, 1.8], "sun": [-54, 34, "fff0d0", 1.25, 0.0], "key": [32, 28, "fff2dc", 0.8], "amb": ["a8bcd8", 0.42], "fog": ["94b0d0", 0.005], "land": ["peaks", "50683c", "847c74", 26.0, 13.0], "fx": ["petals", 34, "f4ecd8"], "grow": [[3, 3.4, 8, -4, -18], [7, 4.4, 7, -7, -26]], "moons": [[-20, 26, 6.0, "e8ecf4", 0]], "cloth": ["2c4a8c", "f0dca0"], "mist": [[-32, 3.0, 0.5, "d0dcf0"]]},
"Cephalid": {"sky": ["123048", "2c7088", "8cc8c0", "c0e8dc", "28485c", 0.55, 0.15, 1.6], "sun": [156, 18, "c8f4e4", 1.1, 0.0], "key": [-32, 28, "e4fcf4", 1.35], "amb": ["6ca4b0", 0.5], "fog": ["78b0b0", 0.009], "night": 0.4, "land": ["shore", "4a6a64", "7c9484", 2.0], "water": ["0c4a5c", -0.55, -5, 0.05], "fx": ["fireflies", 40], "grow": [[2, 3.2, 8, -3, -14], [8, 3.8, 8, -5, -20], [11, 5.0, 3, -10, -20]], "moons": [[-22, 24, 12.0, "a8d8d8", 1]], "cloth": ["1c6478", "f0b8a0"], "mist": [[-9, 0.4, 0.5, "b8e4dc"], [-24, 1.4, 0.7, "a8d4d0"]]},
"Mantid": {"sky": ["3c1c34", "a04c38", "f4a048", "ffc880", "5c2c38", 0.4, 0.1, 2.4], "sun": [-158, 10, "ffb050", 1.45, 0.034], "key": [34, 26, "ffe4b8", 1.35], "amb": ["a4785c", 0.46], "fog": ["d08850", 0.0085], "night": 0.25, "land": ["steppe", "7c5c2c", "a8803c", 4.0], "fx": ["embers", 26], "grow": [[9, 4.4, 9, -4, -20], [5, 6.0, 6, -8, -28]], "moons": [[22, 25, 5.0, "e8a878", 0], [28, 18, 2.6, "c88868", 0]], "cloth": ["8c2c34", "f0c050"], "mist": [[-16, 0.8, 0.6, "f0b070"]]},
"Saurian": {"sky": ["241c2c", "6c3434", "d87840", "e8a070", "342430", 0.66, 0.0, 1.6], "sun": [160, 14, "ff9850", 1.3, 0.02], "key": [-34, 28, "ffdcbc", 1.35], "amb": ["8c7468", 0.48], "fog": ["a0644c", 0.0095], "night": 0.35, "land": ["volcano", "3c4428", "4c3c34", 24.0], "fx": ["embers", 50], "grow": [[3, 4.0, 10, -4, -20], [7, 5.4, 8, -6, -26]], "moons": [], "cloth": ["6c2c28", "d8a040"], "mist": [[-11, 0.6, 0.6, "c88c6c"], [-28, 2.4, 0.7, "a87058"]], "fires": [[-2.3, 0.0, -2.6, 0.9, 7.0, 1.6], [2.5, 0.0, -3.2, 0.9, 7.0, 1.4]]},
"Fungal": {"sky": ["101c30", "284c50", "6c9870", "a8c890", "20302c", 0.5, 0.35, 1.2], "sun": [148, 26, "d0f0b8", 1.0, 0.0], "key": [-32, 28, "f4ffdc", 1.3], "amb": ["78a088", 0.5], "fog": ["5c8c78", 0.0115], "night": 0.5, "land": ["hills", "3c5034", "5c6440", 3.0], "fx": ["fireflies", 70], "grow": [[0, 6.0, 10, -4, -22], [6, 4.4, 8, -4, -18], [4, 5.0, 5, -6, -20]], "moons": [[-20, 28, 7.0, "c8e8b8", 0]], "cloth": ["4c3464", "e0c878"], "mist": [[-6, 0.3, 0.5, "b0d8b8"], [-14, 0.8, 0.7, "98c8b0"], [-30, 2.6, 0.8, "88b8a8"]]},
"Crystalline": {"sky": ["080c28", "28206c", "7c4ca0", "b890e0", "181444", 0.26, 1.3, 1.6], "sun": [150, 28, "d8c8ff", 1.15, 0.0], "key": [-34, 28, "f4ecff", 1.35], "amb": ["8478c0", 0.52], "fog": ["5c4898", 0.007], "night": 0.55, "aurora": 0.7, "land": ["peaks", "4c4878", "8478a8", 20.0, 99.0], "fx": ["snow", 40], "grow": [], "moons": [[-23, 22, 14.0, "c0a0e8", 1], [20, 32, 3.0, "a0d8f0", 0]], "cloth": ["3c3c94", "a8f0f0"], "mist": [[-14, 0.6, 0.6, "a890e0"]]},
"Colossus": {"sky": ["34506c", "7490a8", "d8c8b0", "f8f4ec", "6c7888", 0.72, 0.0, 1.6], "sun": [-60, 22, "ffe8c8", 1.35, 0.0], "key": [32, 30, "fff0dc", 1.15], "amb": ["a0acbc", 0.42], "fog": ["8c9cac", 0.0055], "land": ["peaks", "5c5c48", "7c786c", 24.0, 10.0], "fx": ["snow", 60], "grow": [[1, 4.0, 6, -5, -22], [10, 3.2, 8, -4, -18]], "moons": [[-22, 24, 10.0, "dcdcd8", 0]], "cloth": ["5c4434", "d0a850"], "mist": [[-26, 1.4, 0.4, "c0ccd4"]]},
"Radial": {"sky": ["1c2c5c", "a86890", "ffb8a0", "ffd8c8", "5c4878", 0.4, 0.3, 2.0], "sun": [154, 12, "ffc0a0", 1.3, 0.03], "key": [-32, 28, "ffe8dc", 1.25], "amb": ["a48cac", 0.46], "fog": ["d89ca0", 0.0072], "night": 0.2, "land": ["shore", "a87c70", "d0a890", 1.6], "water": ["3c3c78", -0.6, -7, 0.0], "fx": ["dust", 50], "grow": [[2, 3.6, 8, -4, -16], [10, 4.2, 8, -5, -22]], "moons": [[-22, 24, 9.0, "f4c8c0", 0]], "cloth": ["7c3460", "f4d090"], "mist": [[-12, 0.5, 0.5, "f0c0c0"]]},
"Myriapod": {"sky": ["2c2820", "6c5c3c", "c8a868", "e8d0a0", "403828", 0.6, 0.0, 1.4], "sun": [-150, 18, "f8d890", 1.2, 0.0], "key": [32, 28, "fff0cc", 1.25], "amb": ["98886c", 0.48], "fog": ["b09868", 0.0105], "night": 0.2, "land": ["hills", "4c4028", "6c5c38", 4.0], "fx": ["leaves", 30, "b8883c"], "grow": [[6, 5.4, 10, -4, -20], [0, 7.0, 6, -7, -26]], "moons": [], "cloth": ["3c5c40", "e0a848"], "mist": [[-10, 0.6, 0.6, "d8c090"]]},
"Floater": {"sky": ["384c94", "c890b8", "ffd8c0", "fff0e8", "7c70a8", 0.8, 0.0, 1.4], "sun": [152, 22, "ffe0c8", 1.4, 0.03], "key": [-32, 28, "fff0e8", 1.15], "amb": ["b0a4cc", 0.46], "fog": ["ecc8cc", 0.009], "land": ["flat", "9888a8", "c8acb8", 1.0], "fx": ["fireflies", 30], "grow": [[1, 5.4, 7, -5, -24], [4, 4.6, 7, -4, -18]], "moons": [[-21, 23, 13.0, "f4dcd0", 1]], "cloth": ["5c4c9c", "ffd0a0"], "mist": [[-7, 0.5, 0.7, "fce4e4"], [-18, 1.6, 0.8, "f8dce0"], [-36, 4.4, 0.9, "f4d4dc"]]},
"Swarm": {"sky": ["343820", "7c8038", "d8c860", "f0e8a0", "4c4c28", 0.5, 0.0, 2.0], "sun": [156, 16, "f4e078", 1.3, 0.0], "key": [-32, 28, "fff8d0", 1.25], "amb": ["9c9c68", 0.46], "fog": ["b8b060", 0.0095], "night": 0.2, "land": ["steppe", "6c6830", "948840", 3.0], "fx": ["dust", 120], "grow": [[9, 3.8, 10, -4, -20], [2, 4.2, 6, -5, -20]], "moons": [[21, 25, 5.0, "e8e0a0", 0]], "cloth": ["5c4c18", "f0d850"], "mist": [[-15, 0.8, 0.6, "d8d08c"]]},
"Machine": {"sky": ["04060c", "101c30", "30506c", "5c7c98", "0c1420", 0.3, 1.0, 1.6], "sun": [-54, 24, "d0e8ff", 1.2, 0.0], "key": [32, 28, "ecf6ff", 1.35], "amb": ["6c88a8", 0.5], "fog": ["2c4458", 0.007], "night": 0.55, "land": ["flat", "4c5058", "6c7078", 1.0], "fx": ["embers", 24], "grow": [], "moons": [[-23, 23, 12.0, "90a8c0", 1]], "cloth": ["2c3c50", "6ce0f0"], "mist": [[-16, 0.8, 0.5, "6c90ac"]]},
"Rooted": {"sky": ["2c5460", "7cac90", "f0ecb0", "fcfce0", "6c9080", 0.45, 0.0, 1.4], "sun": [150, 26, "fff0b0", 1.5, 0.0], "key": [-32, 28, "fffadc", 1.15], "amb": ["9cb898", 0.44], "fog": ["c0d4a0", 0.0098], "land": ["hills", "446034", "6c8444", 3.0], "fx": ["leaves", 40, "e0c050"], "grow": [[11, 8.0, 6, -7, -24], [4, 6.4, 9, -4, -22], [9, 3.2, 8, -3, -14]], "moons": [], "cloth": ["6c5024", "f0d890"], "mist": [[-9, 0.5, 0.6, "e4f0c8"], [-24, 1.8, 0.7, "d0e4b8"]]},
"Shelled": {"sky": ["2c6c9c", "8cd0d8", "f8f0d4", "ffffff", "98b8bc", 0.36, 0.0, 1.6], "sun": [-56, 38, "fff4d8", 1.65, 0.0], "key": [32, 28, "fff8e8", 1.05], "amb": ["a8c8d0", 0.42], "fog": ["dcecdc", 0.006], "land": ["shore", "c8b088", "e4d0a8", 1.6], "water": ["1c8090", -0.6, -5, 0.08], "fx": ["spray", 24], "grow": [[3, 3.4, 8, -3, -14], [8, 3.0, 8, -4, -16]], "moons": [[22, 27, 5.0, "f0f4f4", 0]], "cloth": ["b84c3c", "f8e8c0"], "mist": [[-26, 1.2, 0.5, "f0f8f0"]]},
"Serpent": {"sky": ["1c1438", "5c2c60", "e07850", "f8a880", "382048", 0.44, 0.4, 2.2], "sun": [-160, 9, "ff9c68", 1.35, 0.034], "key": [34, 26, "ffe0c4", 1.35], "amb": ["906c8c", 0.48], "fog": ["b86c64", 0.0082], "night": 0.35, "land": ["river", "5c5434", "84683c", 3.0], "fx": ["fireflies", 34], "grow": [[1, 5.6, 9, -4, -22], [3, 3.6, 9, -4, -18]], "moons": [[-22, 22, 8.0, "f4b090", 0]], "cloth": ["2c5c54", "f0b048"], "mist": [[-12, 0.6, 0.6, "e0a090"]]},
}
## What each kind builds: sides (above 8 is round), then rings of [half width, height], both in metres, then the rows of lights.
const HOMES = {
"Strider": [4, [[2.4, 0], [1.9, 3.4], [1.5, 6.0], [2.0, 6.2], [1.1, 9.6], [0.2, 15.0], [0.0, 16.0]], [2.2, 4.4, 7.4], "d8b48c"],
"Winged": [16, [[0.8, 0], [0.5, 6.0], [0.6, 9.0], [2.6, 10.2], [2.8, 10.8], [2.2, 11.0], [1.6, 13.0], [0.1, 18.0], [0.0, 19.0]], [11.8], "e8e0d4"],
"Cephalid": [24, [[2.6, 0], [3.6, 1.2], [4.0, 2.8], [3.4, 4.6], [2.0, 5.8], [0.6, 6.4], [0.3, 7.6], [0.0, 8.2]], [1.6, 3.2, 4.8], "7cc0b8"],
"Mantid": [6, [[2.2, 0], [2.8, 2.0], [2.0, 3.8], [2.6, 5.6], [1.8, 7.6], [2.2, 9.4], [1.2, 11.6], [0.0, 14.0]], [2.2, 5.6, 9.2], "c88838"],
"Saurian": [4, [[5.6, 0], [5.2, 1.8], [4.2, 1.8], [3.8, 3.8], [3.0, 3.8], [2.6, 5.8], [1.8, 5.8], [1.6, 8.0], [2.0, 8.2], [0.0, 9.0]], [1.0, 2.9, 7.0], "8c6c54"],
"Fungal": [28, [[1.3, 0], [0.9, 1.6], [0.8, 4.4], [1.0, 5.2], [3.8, 5.0], [4.2, 5.5], [3.7, 6.8], [2.2, 8.0], [0.6, 8.5], [0.0, 8.6]], [1.6, 3.0], "b88c9c"],
"Crystalline": [6, [[1.4, 0], [1.9, 3.0], [1.6, 9.0], [0.0, 14.0]], [3.4], "8c84d0"],
"Colossus": [5, [[3.4, 0], [3.1, 2.4], [2.6, 2.6], [2.5, 7.0], [3.1, 7.4], [2.9, 9.4], [0.0, 9.8]], [5.0], "908c84"],
"Radial": [10, [[3.0, 0], [2.0, 1.4], [3.2, 3.0], [1.9, 5.0], [2.6, 6.4], [0.8, 8.6], [0.0, 11.0]], [2.9, 6.2], "d89c98"],
"Myriapod": [24, [[3.8, 0], [4.0, 0.9], [3.3, 1.6], [3.5, 2.5], [2.7, 3.2], [2.9, 4.1], [1.9, 4.8], [1.9, 5.6], [0.0, 6.4]], [0.9, 2.5, 4.1], "7c6840"],
"Floater": [24, [[0.1, 0], [0.1, 6.0], [1.2, 6.6], [3.0, 8.2], [3.4, 10.0], [2.6, 12.0], [1.0, 13.2], [0.0, 13.4]], [8.0, 10.0], "e8c8d0"],
"Swarm": [9, [[2.8, 0], [2.0, 2.4], [2.3, 3.4], [1.4, 5.8], [1.7, 7.0], [0.8, 10.4], [0.0, 13.6]], [3.4, 7.0], "b09848"],
"Machine": [8, [[2.4, 0], [2.4, 3.6], [1.8, 3.8], [1.8, 8.8], [2.1, 9.0], [2.1, 10.0], [0.5, 10.4], [0.15, 17.0], [0.0, 17.2]], [1.8, 5.2, 7.0, 9.5], "788898"],
"Rooted": [12, [[2.8, 0], [1.6, 1.2], [1.2, 4.0], [1.5, 6.6], [3.0, 7.4], [3.6, 8.8], [2.6, 10.4], [0.0, 11.2]], [2.6, 5.0], "746040"],
"Shelled": [24, [[3.0, 0], [3.4, 1.0], [2.5, 2.2], [2.7, 3.0], [1.9, 4.2], [2.0, 4.8], [1.2, 6.0], [1.2, 6.5], [0.5, 7.8], [0.0, 10.0]], [1.0, 3.0, 4.8], "f0d8c0"],
"Serpent": [20, [[1.8, 0], [2.2, 0.8], [1.5, 1.6], [1.9, 2.5], [1.3, 3.4], [1.7, 4.3], [1.1, 5.3], [1.4, 6.2], [0.7, 7.4], [0.9, 8.2], [0.0, 10.4]], [2.5, 6.2], "5c8c70"],
}
## The body, one unit tall: [eyes, neck, shoulder, crown, half width of the shoulders, the metres this kind stands]
const BODY = {
"Strider": [0.885, 0.74, 0.69, 1.0, 0.1, 1.95], "Winged": [0.855, 0.77, 0.69, 0.98, 0.08, 1.8], "Cephalid": [0.68, 0.56, 0.53, 0.97, 0.09, 1.95], "Mantid": [0.865, 0.77, 0.7, 1.0, 0.08, 1.95],
"Saurian": [0.895, 0.79, 0.71, 0.96, 0.12, 1.95], "Fungal": [0.62, 0.55, 0.5, 0.9, 0.09, 2.0], "Crystalline": [0.77, 0.63, 0.56, 1.0, 0.11, 1.95], "Colossus": [0.876, 0.8, 0.74, 0.97, 0.2, 2.2],
"Radial": [0.82, 0.72, 0.68, 1.0, 0.09, 1.9], "Myriapod": [0.94, 0.82, 0.74, 1.03, 0.08, 2.0], "Floater": [0.7, 0.53, 0.5, 1.0, 0.09, 2.1], "Swarm": [0.88, 0.77, 0.7, 0.98, 0.14, 1.9],
"Machine": [0.885, 0.79, 0.74, 1.0, 0.16, 2.0], "Rooted": [0.762, 0.7, 0.66, 1.03, 0.11, 2.1], "Shelled": [0.93, 0.7, 0.6, 1.0, 0.08, 1.9], "Serpent": [0.925, 0.84, 0.74, 1.0, 0.08, 1.95]}
## The path of each kind's arm: shoulder, elbow, wrist, and how thick it is.
const ARMS = {
"Strider": [Vector3(0.09, 0.7, 0), Vector3(0.17, 0.58, -0.01), Vector3(0.16, 0.45, 0.07), Vector3(0.1, 0.4, 0.15), 0.044], "Winged": [Vector3(0.075, 0.66, 0.03), Vector3(0.12, 0.55, 0.08), Vector3(0.06, 0.5, 0.16), Vector3(0.05, 0.49, 0.18), 0.034],
"Cephalid": [Vector3(0.08, 0.5, 0.03), Vector3(0.19, 0.46, 0.07), Vector3(0.2, 0.38, 0.16), Vector3(0.14, 0.4, 0.22), 0.045], "Mantid": [Vector3(0.075, 0.7, 0.02), Vector3(0.16, 0.54, 0.1), Vector3(0.14, 0.7, 0.19), Vector3(0.08, 0.48, 0.23), 0.045],
"Saurian": [Vector3(0.11, 0.7, 0), Vector3(0.19, 0.56, 0), Vector3(0.17, 0.45, 0.11), Vector3(0.17, 0.42, 0.15), 0.055], "Fungal": [Vector3(0.07, 0.47, 0.02), Vector3(0.17, 0.4, 0.05), Vector3(0.18, 0.28, 0.13), Vector3(0.18, 0.26, 0.15), 0.045],
"Crystalline": [Vector3(0.12, 0.55, 0.02), Vector3(0.19, 0.4, 0.06), Vector3(0.15, 0.35, 0.18), Vector3(0.14, 0.34, 0.26), 0.05], "Colossus": [Vector3(0.19, 0.74, -0.01), Vector3(0.3, 0.56, 0), Vector3(0.27, 0.36, 0.1), Vector3(0.26, 0.3, 0.14), 0.085],
"Radial": [Vector3(0.035, 0.66, 0.05), Vector3(0.118, 0.74, 0.162), Vector3(0.159, 0.62, 0.218), Vector3(0.125, 0.47, 0.172), 0.042], "Myriapod": [Vector3(0.06, 0.71, 0), Vector3(0.15, 0.68, 0.03), Vector3(0.14, 0.69, 0.08), Vector3(0.13, 0.69, 0.11), 0.026],
"Floater": [Vector3(0.06, 0.52, 0.06), Vector3(0.13, 0.42, 0.13), Vector3(0.07, 0.36, 0.2), Vector3(0.06, 0.345, 0.23), 0.032], "Swarm": [Vector3(0.16, 0.68, 0.02), Vector3(0.19, 0.58, 0.03), Vector3(0.19, 0.48, 0.03), Vector3(0.19, 0.41, 0.04), 0.075],
"Machine": [Vector3(0.165, 0.7, 0), Vector3(0.21, 0.515, 0.01), Vector3(0.19, 0.39, 0.1), Vector3(0.19, 0.36, 0.13), 0.054], "Rooted": [Vector3(0.1, 0.67, 0), Vector3(0.235, 0.5, 0.045), Vector3(0.2, 0.42, 0.1), Vector3(0.175, 0.33, 0.15), 0.066],
"Shelled": [Vector3(0.08, 0.52, 0.15), Vector3(0.17, 0.42, 0.19), Vector3(0.1, 0.36, 0.28), Vector3(0.09, 0.35, 0.31), 0.036], "Serpent": [Vector3(0.06, 0.56, 0.03), Vector3(0.16, 0.48, 0.07), Vector3(0.12, 0.4, 0.17), Vector3(0.115, 0.385, 0.2), 0.036]}
## How each kind moves: [pace, reach of the arms, bend of the body, turn of the head, wings, light, tail, tentacles]
const MANNER = {
"Strider": [0.9, 0.8, 1.2, 1.0, 0.0, 0.0, 0.0, 0.0], "Winged": [1.25, 1.0, 0.7, 1.5, 1.0, 0.0, 0.0, 0.0], "Cephalid": [0.75, 1.1, 0.8, 0.7, 0.0, 0.3, 0.0, 1.0], "Mantid": [1.5, 0.7, 0.6, 1.9, 0.0, 0.0, 0.2, 0.0],
"Saurian": [1.0, 1.2, 1.0, 1.1, 0.0, 0.0, 1.0, 0.0], "Fungal": [0.7, 0.9, 0.8, 0.8, 0.0, 1.0, 0.0, 0.25], "Crystalline": [0.85, 0.8, 0.35, 0.9, 0.0, 1.4, 0.0, 0.0], "Colossus": [0.6, 1.0, 0.7, 0.6, 0.0, 0.2, 0.0, 0.0],
"Radial": [1.0, 1.0, 0.6, 1.6, 0.0, 0.4, 0.0, 0.3], "Myriapod": [1.5, 0.9, 1.1, 1.3, 0.0, 0.2, 0.6, 0.0], "Floater": [0.6, 1.1, 0.8, 0.5, 0.0, 1.2, 0.0, 1.0], "Swarm": [1.7, 0.8, 0.5, 1.0, 0.0, 1.5, 0.0, 0.6],
"Machine": [0.9, 1.0, 0.4, 1.2, 0.0, 1.3, 0.0, 0.0], "Rooted": [0.5, 0.8, 0.6, 0.6, 0.0, 0.5, 0.0, 0.0], "Shelled": [0.6, 0.9, 0.8, 1.0, 0.0, 0.2, 0.0, 0.0], "Serpent": [0.85, 1.1, 1.5, 1.1, 0.0, 0.3, 0.0, 0.35]}
const FALLBACK_MANNER = [0.9, 0.0, 1.0, 0.8, 0.0, 0.5, 0.3, 0.4]

## Enter somebody in the book of scenes.
## With `left` set they stand on the left of a wide picture, as great people do, and the whole scene is turned about.
static func cast(who, look, lines = VOICE, world = {}, left = false):
 var k = "Xeno " + who
 if more.has(k): return k
 var r = RandomNumberGenerator.new()
 r.seed = hash(who)
 var kind = look.base if LANDS.has(look.base) else "Strider"
 var s = LANDS[kind].duplicate(true)
 # No two of a kind stand under quite the same sky or on quite the same spot.
 var turn = r.randf_range(-0.05, 0.05)
 for i in 5: s.sky[i] = shift(s.sky[i], turn)
 for e in s.mist: e[3] = shift(e[3], turn)
 s.fog[0] = shift(s.fog[0], turn)
 s.land[1] = shift(s.land[1], turn)
 s.land[2] = shift(s.land[2], turn)
 s.cloth = [shift(s.cloth[0], r.randf_range(-0.12, 0.12)), s.cloth[1]]
 if world:
  # Their own planet gives the ground, the sea and the air.
  s.land[1] = world.leaf.lerp(world.rock, 0.45).to_html(false)
  s.land[2] = world.sand.lerp(world.rock, 0.3).to_html(false)
  s.sky[1] = Color(s.sky[1]).lerp(world.air, 0.4).to_html(false)
  if s.has("water"): s.water[0] = world.sea.darkened(0.3).to_html(false)
 s.sun[0] += r.randf_range(-12, 12)
 s.world = world if world else {"leaf": Color(s.land[1]).lerp(Color.from_hsv(r.randf(), 0.5, 0.55), 0.5), "bloom": Color.from_hsv(r.randf(), 0.6, 0.85), "bark": Color(s.land[2]).darkened(0.4)}
 var body = BODY.get(look.base, [0.8, 0.7, 0.62, 1.0, 0.1, 1.9])
 var tall = body[5] * look.tall
 s.merge({"folk": look, "kind": kind, "rim": [-150 if s.key[0] > 0 else 150, 24, s.sun[2], 2.1], "exp": 0.94, "top": body[3] * tall + 0.06, "eyes": body[0] * tall, "size": tall,
  "floor": [[0, 5, 8, 9][r.randi() % 4], Color(HOMES[kind][3]).lightened(0.12).to_html(false), Color(HOMES[kind][3]).darkened(0.22).to_html(false), 5.0, 0.3],
  "cam": [[-1.0, 1.8, 0.2, 29], [-22 if s.key[0] < 0 else 22, 3.0, 1.45 * tall, 0.1], 4.2, ["push", "truck", "breathe", "orbit"][r.randi() % 4], 0.05], "enter": [0.0, 0.0, 50 if s.key[0] < 0 else -50, 1.8, "turn"], "lines": lines, "seed": r.randi()})
 s.frame = [0.38, 0.88 * tall, -1.5, 30.0, 16 if s.key[0] < 0 else -16, 0.0, false]
 if left:
  s.frame[0] *= -1.0
  s.frame[4] *= -1.0
  s.frame[6] = true
 more[k] = s
 return k

static func shift(c, by):
 var q = Color(c)
 return Color.from_hsv(fposmod(q.h + by, 1.0), q.s, q.v).to_html(false)

static func known(k): return more.has(k)

func _init(id):
 super(id)
 frame_of = set.frame
 eye_line = set.eyes

# ---- shaping

## Turned shapes, in the units and surface codes of everything else that is built.
var st
var grain = 1.0  # the size of one unit in the mesh being made
func open(size = 1.0):
 grain = size
 st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
func corner(p, col, code, motion):
 if grain != 1.0 and motion == 0.0: motion = 10.0  # worn, so never taken for a wing
 st.set_color(col.srgb_to_linear())
 st.set_uv(Vector2(code, motion))
 st.add_vertex(p * grain)
func close():
 st.generate_normals()
 return st.commit()
func lathe(rings, n, col, code, at = Vector3.ZERO, sx = 1.0, sz = 1.0, from = 0.0, to = TAU, motion = 0.0, both = false):
 st.set_smooth_group(0 if n > 8 else -1)
 for j in rings.size() - 1:
  for i in n:
   var a = from + (to - from) * i / n
   var b = from + (to - from) * (i + 1) / n
   var q = []
   for e in [[rings[j], a], [rings[j], b], [rings[j + 1], a], [rings[j + 1], b]]:
    q.append(at + Vector3(sin(e[1]) * e[0][0] * sx, e[0][1], cos(e[1]) * e[0][0] * sz))
   for t in [0, 2, 1, 1, 2, 3]: corner(q[t], col, code, motion)
   if both: for t in [0, 1, 2, 1, 3, 2]: corner(q[t] * Vector3(0.985, 1, 0.985), col.darkened(0.35), code, motion)
func ball(at, r, col, code, motion = 0.0, sy = 1.0):
 lathe(range(7).map(func(i): return [r * sin(PI * i / 6.0), -r * sy * cos(PI * i / 6.0)]), 12, col, code, at, 1, 1, 0.0, TAU, motion)
func shaft(from, to, r, col, code, motion = 0.0):
 st.set_smooth_group(0)
 var d = (to - from).normalized()
 var u = d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized()
 var v = d.cross(u)
 for i in 8:
  var a = (u * cos(TAU * i / 8) + v * sin(TAU * i / 8)) * r
  var b = (u * cos(TAU * (i + 1) / 8) + v * sin(TAU * (i + 1) / 8)) * r
  for p in [from + a, from + b, to + a, from + b, to + b, to + a]: corner(p, col, code, motion)

func place(b, mesh, at, size, yaw, far = false):
 var n = MeshInstance3D.new()
 n.mesh = mesh
 n.material_override = stuff()
 n.position = at
 n.rotation.y = yaw
 n.scale = Vector3.ONE * size
 if far: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(n)
 return n

# ---- the country behind them

func built(b):
 var r = RandomNumberGenerator.new()
 r.seed = set.seed
 # Woods to both sides, thinning towards the middle so that the view runs on to the horizon.
 for row in set.grow:
  var plant = Aliens.dress("Xeno %d" % row[0], shade(set.world.leaf, r), shade(set.world.bloom, r), set.world.bark)
  var scale = row[1] / plant.get_aabb().size.y
  for i in row[2] * 2:
   var z = lerpf(row[3], row[4], pow(r.randf(), 0.8))
   var x = (-1.0 if i % 2 else 1.0) * (1.9 + absf(z) * r.randf_range(0.18, 0.75))
   place(b, plant, Vector3(x, rise(set, x, z) - 0.08, z), scale * r.randf_range(0.6, 1.25), r.randf() * TAU, z < -10)
 var flower = Aliens.dress("Bloom %d" % (r.randi() % 4), set.world.leaf, set.world.bloom, set.world.bloom.lightened(0.4))
 var unit = 0.75 / flower.get_aabb().size.y
 for i in 14:
  var z = r.randf_range(-1.6, -8.0)
  var x = (-1.0 if i % 2 else 1.0) * r.randf_range(1.7, 5.5)
  place(b, flower, Vector3(x, rise(set, x, z) - 0.03, z), unit * r.randf_range(0.6, 1.3), r.randf() * TAU)
 # Their town: one great house close by, others going away behind it.
 var home = HOMES[set.kind]
 var wall = Color(home[3]).lerp(set.folk.trim, 0.12)
 for i in 9:
  var near = i == 0
  var z = -23.0 if near else -r.randf_range(30.0, 78.0)
  var x = (-6.4 if near else (r.randf_range(-0.55, 0.62) * absf(z)))
  var big = r.randf_range(0.6, 1.3) if not near else 1.0
  if set.has("water") and set.kind != "Cephalid": z = maxf(z, -26.0)
  open()
  var k = 1.0 / 16.0
  var rings = home[1].map(func(e): return [e[0] * k, e[1] * k])
  lathe(rings, home[0], wall.darkened(r.randf() * 0.16), 15 if home[0] > 8 else 1 if set.kind in ["Strider", "Saurian"] else 6 if set.kind in ["Crystalline", "Machine", "Mantid"] else 13)
  # Lit openings in rows, set into whatever wall is at that height.
  for h in home[2]:
   var reach = girth(home[1], h) * (0.72 if home[0] == 4 else 0.93)
   var n = clampi(int(reach * 4.0), 4, 14)
   for j in n: ball(Vector3(sin(TAU * j / n + PI / home[0]) * reach, h, cos(TAU * j / n + PI / home[0]) * reach) * k, 0.15 * k, Color("ffd890").lerp(set.world.bloom, 0.25), 9, 0.0, 1.7)
  place(b, close(), Vector3(x, rise(set, x, z) - 0.25, z), 16.0 * big, r.randf() * TAU, not near)
 if set.kind in ["Crystalline", "Machine"]: outcrops(b, r)
 # Two posts of their own make mark the edge of the terrace.
 open()
 for side in [-1.0, 1.0]:
  lathe([[0.17, 0.0], [0.17, 0.1], [0.1, 0.16], [0.075, 0.9], [0.15, 1.0], [0.15, 1.08], [0.0, 1.1]].map(func(e): return [e[0] / 16.0, e[1] / 16.0]), home[0], wall.lightened(0.1), 6, Vector3(side * 2.35, 0, -2.5) / 16.0)
  ball(Vector3(side * 2.35, 1.24, -2.5) / 16.0, 0.15 / 16.0, set.world.bloom.lightened(0.3), 9)
 place(b, close(), Vector3.ZERO, 16.0, 0.0)
 for m in set.moons: moon(b, m)

static func girth(rings, h):
 for i in rings.size() - 1:
  if h >= rings[i][1] and h <= rings[i + 1][1] and rings[i + 1][1] > rings[i][1]: return lerpf(rings[i][0], rings[i + 1][0], (h - rings[i][1]) / (rings[i + 1][1] - rings[i][1]))
 return rings[0][0]

func shade(c, r): return Color.from_hsv(fposmod(c.h + r.randf_range(-0.04, 0.04), 1.0), c.s, clampf(c.v * r.randf_range(0.85, 1.15), 0.0, 1.0))

## Where nothing grows, the ground itself does: clusters of crystal, or masts with lamps.
func outcrops(b, r):
 for i in 26:
  var z = -r.randf_range(2.6, 26.0)
  var x = (-1.0 if i % 2 else 1.0) * (2.0 + absf(z) * r.randf_range(0.15, 0.7))
  open()
  for j in 5:
   var h = r.randf_range(0.5, 2.6) * (0.5 + absf(z) * 0.06) / 16.0
   var at = Vector3(r.randf_range(-0.6, 0.6), -0.05, r.randf_range(-0.6, 0.6)) / 16.0
   if set.kind == "Machine":
    lathe([[0.012, 0], [0.012, h * 0.7], [0.005, h * 0.72], [0.004, h * 1.4]], 6, Color("5c6c7c"), 6, at)
    ball(at + Vector3(0, h * 1.42, 0), 0.006, set.world.bloom, 9)
   else: lathe([[h * 0.13, 0], [h * 0.17, h * 0.7], [0, h]], 6, Color("8c7cd8").lerp(set.world.bloom, r.randf() * 0.5), 9 if j == 0 else 6, at)
  var n = place(b, close(), Vector3(x, rise(set, x, z), z), 16.0, r.randf() * TAU, z < -12)
  n.rotation.x = r.randf_range(-0.18, 0.18)

func moon(b, m):
 var n = MeshInstance3D.new()
 n.mesh = SphereMesh.new()
 var mat = ShaderMaterial.new()
 mat.shader = MOON
 mat.set_shader_parameter("tint", Color(m[3]))
 mat.set_shader_parameter("air", Color(set.sky[1]))
 mat.set_shader_parameter("sun", bearing(-62 if set.sun[0] < 0 else 62, 34))
 mat.set_shader_parameter("clear", 0.9 if set.get("night", 0.0) > 0.3 else 0.62)
 n.material_override = mat
 n.position = bearing(180 + absf(m[0]) * 0.42, m[1] * 0.42) * 210.0
 n.scale = Vector3.ONE * m[2] * 2.6
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(n)
 if m[4]:
  var ring = MeshInstance3D.new()
  open()
  lathe([[0.72, 0.0], [1.2, 0.001]], 64, Color.WHITE, 0, Vector3.ZERO, 1, 1, 0, TAU, 0.0, true)
  ring.mesh = close()
  var band = mat.duplicate()
  band.set_shader_parameter("ring", 1.0)
  ring.material_override = band
  ring.rotation = Vector3(0.32, 0, 0.36)
  n.add_child(ring)

static var MOON = made_shader("""shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Solid, so that the lens and the mist treat it as part of the sky; its dark side takes the colour of the air.
uniform vec4 tint : source_color; uniform vec4 air : source_color; uniform vec3 sun; uniform float clear=.7; uniform float ring=0.;
varying vec3 p; varying vec3 n;
void vertex(){p=VERTEX;n=mat3(MODEL_MATRIX)*NORMAL;}
void fragment(){
	float band=.5+.5*sin(p.y*34.+sin(p.x*9.+p.z*5.)*.9);
	if(ring>.5){float d=length(p.xz);float g=.5+.5*sin(d*44.);if(d<.76||g<.12)discard;ALBEDO=mix(air.rgb,tint.rgb,clear*(.45+.4*g));}
	else{float lit=smoothstep(-.3,.8,dot(normalize(n),sun));ALBEDO=mix(air.rgb,tint.rgb*(.8+.2*band),clear*(.12+.88*lit));}
}""")
static func made_shader(code):
 var s = Shader.new()
 s.code = code
 return s

# ---- the one who stands there

## Everything that lives and is built shares one paint. This is the same paint with a body underneath that can bend: where the
## paint has set its corner, the pose moves it. The alpha of the colour says how far down an arm a corner is.
const POSE_UNIFORMS = """
uniform float unit=.06; uniform float neck=.75; uniform vec3 shoulder; uniform vec3 elbow; uniform vec3 grip; uniform float hand=-1.;
uniform float lean=0.; uniform float twist=0.; uniform float sway=0.; uniform float nod=0.; uniform float turn=0.; uniform float tilt=0.;
uniform float lift_l=0.; uniform float lift_r=0.; uniform float fold=0.; uniform float spread=0.; uniform float wing=0.; uniform float pulse=0.;
uniform float tail=0.; uniform float coil=0.; uniform float wings=0.; uniform float breath=1.;
vec2 spun(vec2 v,float r){float c=cos(r),s=sin(r);return vec2(v.x*c-v.y*s,v.x*s+v.y*c);}
"""
const POSE = """
	{
	vec3 p=VERTEX/unit; vec3 q=NORMAL; float now=TIME*breeze;
	float arm=motion==8.?1.:(1.-COLOR.a)*1.02;
	float side=motion==8.?hand:p.x<0.?-1.:1.;
	// What they hold goes where the hand goes, but stays upright.
	vec3 held=motion==8.?p-grip:vec3(0.);
	p-=held;
	if(arm>.01){
		float up=side==hand?lift_r:lift_l;
		float w=smoothstep(.0,.3,arm);
		vec3 e=elbow*vec3(side,1.,1.); vec3 o=shoulder*vec3(side,1.,1.);
		float f=-fold*max(0.,up)*smoothstep(.42,.62,arm);
		p-=e; p.yz=spun(p.yz,f); q.yz=spun(q.yz,f); p+=e;
		p-=o; p.yz=spun(p.yz,-up*w); q.yz=spun(q.yz,-up*w);
		p.xy=spun(p.xy,side*spread*w); q.xy=spun(q.xy,side*spread*w); p+=o;
	}
	p+=held;
	if(wings>.5&&motion<6.5&&abs(p.x)>.085&&p.z<-.045&&p.y>.15){
		float a=side*(wing*.95+.05*sin(now*1.7));
		p-=vec3(side*.09,.7,-.06); p.xy=spun(p.xy,a); p.xz=spun(p.xz,-side*wing*.25); p+=vec3(side*.09,.7,-.06); q.xy=spun(q.xy,a);
	}
	if(motion==7.){float k=clamp((neck-p.y)/neck,0.,1.); p.z-=k*k*(.035+.03*sin(now*1.3+p.x*9.)+.02*sin(now*2.1+p.x*17.)); p.x+=k*k*.02*sin(now*.9);}
	p.x+=tail*step(p.y,.5)*max(0.,-p.z-.1)*(.42*sin(now*1.5+p.z*5.));
	float rad=length(p.xz);
	// No angle has been given to the very middle.
	float round_=rad>1e-4?atan(p.x,p.z):0.;
	float low=1.-smoothstep(.12,.42,p.y);
	p.xz+=coil*low*rad*.2*vec2(sin(now*1.2+round_*3.+rad*14.),cos(now*1.05+round_*2.+rad*12.));
	p.y+=coil*low*smoothstep(.12,.3,rad)*.035*(1.+sin(now*1.6+round_*4.));
	float chest=smoothstep(.3,.5,p.y)*(1.-smoothstep(neck-.1,neck,p.y));
	p.xz*=1.+breath*chest*.014*sin(now*1.55);
	float h=smoothstep(neck-.02,neck+.05,p.y)*(1.-step(.01,arm));
	p.y-=neck; p.yz=spun(p.yz,nod*h); p.xy=spun(p.xy,-tilt*h); p.zx=spun(p.zx,turn*h); q.yz=spun(q.yz,nod*h); q.zx=spun(q.zx,turn*h); p.y+=neck;
	float b=smoothstep(.22,.62,p.y);
	p.y-=.32; p.yz=spun(p.yz,(lean+breath*.008*sin(now*.8))*b); p.xy=spun(p.xy,(sway+breath*.01*sin(now*.55))*b); p.zx=spun(p.zx,twist*b); q.yz=spun(q.yz,lean*b); q.zx=spun(q.zx,twist*b); p.y+=.32;
	VERTEX=p*unit; NORMAL=dot(q,q)>1e-8?normalize(q):NORMAL;
	}
"""
static var skin_shader
static func bending():
 if skin_shader == null:
  var code = preload("res://art/works.gdshader").code
  code = code.replace("void vertex(){", POSE_UNIFORMS + "void vertex(){").replace("\trise=VERTEX.y;", POSE + "\trise=VERTEX.y;")
  # Their lamps breathe with them and brighten as they speak.
  code = code.replace("glow=col*(.35+1.7*night)*f;", "glow=col*(.5+1.2*night+2.2*pulse)*f;")
  skin_shader = made_shader(code)
 return skin_shader

var skin
var hand = -1.0  # which hand holds something: the one turned away from us, so that it never hides the face
func company():
 hand = 1.0 if frame_of[4] > 0 else -1.0
 var sp = set.folk
 var actor = Node3D.new()
 var m = Aliens.figure(sp)
 m.name = "Body"
 var body = BODY.get(sp.base, [0.8, 0.7, 0.62, 1.0, 0.1, 1.9])
 var way = MANNER.get(sp.base, FALLBACK_MANNER)
 var unit = sp.tall / m.scale.y
 skin = ShaderMaterial.new()
 skin.shader = bending()
 var fixed = {"lone": 1.0, "hide": 1.0, "gait": 0.0, "night": set.get("night", 0.0), "unit": unit, "neck": body[1], "tail": way[6], "coil": way[7], "wings": 1.0 if way[4] > 0 else 0.0, "lone_ground": Color(set.land[1])}
 for e in fixed: skin.set_shader_parameter(e, fixed[e])
 var path = ARMS.get(sp.base)
 if path:
  skin.set_shader_parameter("shoulder", path[0])
  skin.set_shader_parameter("elbow", path[1])
  skin.set_shader_parameter("grip", path[3] * Vector3(hand, 1, 1))
  skin.set_shader_parameter("hand", hand)
  m.mesh = jointed(m.mesh, path, unit)
 m.material_override = skin
 m.extra_cull_margin = 2.0
 m.scale *= set.size / sp.tall
 actor.add_child(m)
 var worn = MeshInstance3D.new()
 worn.mesh = wardrobe_of(sp, body, path, unit)
 worn.material_override = skin
 worn.extra_cull_margin = 2.0
 m.add_child(worn)
 actor.add_child(gestures(way))
 return actor

## Mark every corner that belongs to an arm with how far along the arm it lies.
static func jointed(mesh, path, unit):
 var rows = mesh.surface_get_arrays(0)
 var at: PackedVector3Array = rows[Mesh.ARRAY_VERTEX]
 var cols: PackedColorArray = rows[Mesh.ARRAY_COLOR]
 var whole = path[0].distance_to(path[1]) + path[1].distance_to(path[2]) + path[2].distance_to(path[3])
 for i in at.size():
  var p = at[i] / unit
  p.x = absf(p.x)
  var best = path[4] * (1.0 if p.distance_to(path[3]) > 0.07 else 1.9)
  var gone = 0.0
  for j in 3:
   var on = Geometry3D.get_closest_point_to_segment(p, path[j], path[j + 1])
   var d = p.distance_to(on)
   if d < best:
    best = d
    cols[i].a = 1.0 - clampf((gone + path[j].distance_to(on)) / whole, 0.0, 1.0)
   gone += path[j].distance_to(path[j + 1])
 rows[Mesh.ARRAY_COLOR] = cols
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rows)
 return out

## Clothes and signs of office, no two people alike: a cloak or a mantle, something on the head and something in the hand.
func wardrobe_of(sp, body, path, unit):
 var r = RandomNumberGenerator.new()
 r.seed = set.seed + 7
 var cloth = Color(set.cloth[0])
 var gold = Color(set.cloth[1])
 var lamp = set.world.bloom.lightened(0.25)
 var sh = body[2]
 var w = body[4]
 open(unit)
 if not sp.base in ["Winged", "Mantid", "Floater", "Serpent", "Swarm", "Shelled", "Myriapod"]:
  var hem = 0.05 if r.randf() < 0.6 else 0.3
  var back = [1.2, PI * 2 - 1.2] if r.randf() < 0.5 else [1.5, PI * 2 - 1.5]
  var rings = []
  for i in 9:
   var f = i / 8.0
   rings.append([w * 1.12 + 0.03 + (0.1 + 0.05 * f) * f, lerpf(sh + 0.05, hem, f)])
  rings.push_front([w * 0.62, sh + 0.075])
  rings.reverse()
  lathe(rings, 26, cloth, 0, Vector3(0, 0, -0.02), 1, 0.95, back[0], back[1], 7.0, true)
  var low = rings[0]
  lathe([[low[0] * 1.012, low[1]], [low[0] * 1.02, low[1] + 0.03]], 26, gold, 6, Vector3(0, 0, -0.02), 1, 0.95, back[0], back[1], 7.0, true)
  for q in [-1.0, 1.0]: ball(Vector3(q * w * 0.86, sh + 0.035, w * 0.62), 0.021, lamp, 9)
 else:
  # Wings and many legs leave no room for a cloak, so rank hangs in front.
  for q in [-1.0, 0.0, 1.0]: shaft(Vector3(q * 0.035, sh - 0.02, w + 0.035), Vector3(q * 0.045, sh - 0.2 + absf(q) * 0.05, w + 0.05), 0.011, cloth if q else gold, 0)
  ball(Vector3(0, sh - 0.03, w + 0.04), 0.022, lamp, 9)
 var crown = body[3]
 match r.randi() % 3 if sp.base != "Fungal" else 2:
  0: # a ring of lights that stands behind the head
   for i in 13:
    var a = -2.0 + 4.0 * i / 12.0
    ball(Vector3(sin(a) * 0.17, body[0] + 0.02 + cos(a) * 0.17, -0.1), 0.009 if i % 3 else 0.017, gold if i % 3 else lamp, 6 if i % 3 else 9)
    if i: shaft(Vector3(sin(a) * 0.17, body[0] + 0.02 + cos(a) * 0.17, -0.1), Vector3(sin(a - 0.333) * 0.17, body[0] + 0.02 + cos(a - 0.333) * 0.17, -0.1), 0.005, gold, 6)
  1: # a tall collar of blades
   for i in 9:
    var a = -1.7 + 3.4 * i / 8.0
    shaft(Vector3(-sin(a) * w * 0.9, sh + 0.05, -cos(a) * w * 0.8), Vector3(-sin(a) * (w + 0.09), sh + 0.16 + 0.1 * cos(a), -cos(a) * (w + 0.07)), 0.011, gold if i % 2 else cloth, 6)
  2: # beads hung across the chest
   for i in 15:
    var a = -1.0 + 2.0 * i / 14.0
    ball(Vector3(a * w * 0.95, sh - 0.02 - 0.1 * cos(a * 1.5), w * 0.98 - 0.35 * w * a * a + 0.02), 0.013 if i != 7 else 0.024, gold if i % 2 else lamp, 6 if i % 2 else 9)
 if path:
  var grip = path[3] * Vector3(hand, 1, 1) + Vector3(0.012 * hand, -0.02, 0.03)
  match r.randi() % 3 if sp.base != "Fungal" else 1 + r.randi() % 2:
   0:
    grip += Vector3(-0.004 * hand, 0, -0.014)
    shaft(Vector3(grip.x, 0.02, grip.z), Vector3(grip.x, crown + 0.1, grip.z), 0.0085, gold.darkened(0.45), 6, 8.0)
    ball(Vector3(grip.x, crown + 0.13, grip.z), 0.036, lamp, 9, 8.0)
    for i in 5: ball(Vector3(grip.x + 0.055 * sin(TAU * i / 5), crown + 0.1, grip.z + 0.055 * cos(TAU * i / 5)), 0.011, gold, 6, 8.0)
   1:
    ball(grip + Vector3(0, 0.05, 0.01), 0.04, lamp, 9, 8.0)
    lathe([[0.03, 0.0], [0.045, 0.012], [0.04, 0.02]], 14, gold, 6, grip + Vector3(0, 0.005, 0.01), 1, 1, 0, TAU, 8.0)
   2:
    shaft(grip + Vector3(-0.07, 0.02, 0.0), grip + Vector3(0.07, 0.02, 0.0), 0.017, Color("e8dcb8"), 0, 8.0)
    for q in [-1.0, 1.0]: ball(grip + Vector3(q * 0.075, 0.02, 0.0), 0.021, gold, 6, 8.0)
 return close()

## What the body does, by the same names as any ruler's.
func gestures(way):
 var ap = AnimationPlayer.new()
 var book = AnimationLibrary.new()
 var arm = way[1]
 var bow = way[2]
 var head = way[3]
 # Each row: a joint, then where it is at even steps through the movement.
 var moves = {
  "Idle": [7.0, {"nod": [0.02, 0.06, 0.0, 0.04, 0.02], "turn": [0.0, 0.14, 0.05, -0.12, 0.0], "tilt": [0, 0.04, 0, -0.05, 0], "sway": [0, 0.025, 0, -0.025, 0], "twist": [0, 0.04, 0, -0.04, 0], "lift_l": [0.05, 0.12, 0.06, 0.1, 0.05], "lift_r": [0.3, 0.34, 0.3, 0.36, 0.3], "wing": [0, 0.08, 0.02, 0.06, 0], "pulse": [0.1, 0.35, 0.1, 0.3, 0.1]}],
  "Talk": [4.4, {"nod": [0.03, 0.13, -0.02, 0.15, 0.04, 0.1, 0.03], "turn": [0, 0.1, 0.16, 0, -0.12, -0.06, 0], "tilt": [0, 0.08, 0.02, -0.08, -0.03, 0.05, 0], "lean": [0.02, 0.06, 0.03, 0.08, 0.02, 0.05, 0.02], "twist": [0, 0.09, 0.05, -0.07, -0.09, 0.03, 0], "lift_l": [0.1, 0.8, 0.55, 0.95, 0.3, 0.7, 0.1], "lift_r": [0.3, 0.4, 0.62, 0.4, 0.7, 0.45, 0.3], "spread": [0, 0.15, 0.05, 0.22, 0.05, 0.12, 0], "wing": [0.05, 0.25, 0.1, 0.3, 0.12, 0.2, 0.05], "pulse": [0.2, 0.9, 0.35, 1.0, 0.3, 0.8, 0.2]}],
  "Greet": [3.0, {"lean": [0, 0.1, 0.34, 0.3, 0.08, 0], "nod": [0, 0.1, 0.32, 0.26, 0.02, 0.03], "lift_l": [0.05, 0.9, 1.1, 0.9, 0.3, 0.1], "lift_r": [0.3, 0.35, 0.3, 0.3, 0.3, 0.3], "spread": [0, 0.3, 0.45, 0.3, 0.05, 0], "wing": [0, 0.7, 1.0, 0.8, 0.2, 0.05], "pulse": [0.1, 0.8, 1.3, 0.9, 0.4, 0.2]}],
  "Work": [5.0, {"nod": [0.26, 0.3, 0.24, 0.32, 0.26], "turn": [-0.3, -0.18, -0.34, -0.2, -0.3], "lean": [0.12, 0.15, 0.11, 0.15, 0.12], "twist": [-0.14, -0.05, -0.16, -0.06, -0.14], "lift_l": [0.65, 1.05, 0.7, 1.0, 0.65], "lift_r": [0.75, 0.6, 0.85, 0.62, 0.75], "wing": [0.05, 0.12, 0.05, 0.1, 0.05], "pulse": [0.3, 0.7, 0.35, 0.65, 0.3]}],
  "Pleased": [3.2, {"nod": [0, -0.16, 0.08, -0.12, 0.02], "lean": [0, -0.05, 0.05, -0.03, 0], "lift_l": [0.1, 1.35, 1.1, 1.3, 0.1], "lift_r": [0.3, 1.0, 0.8, 0.95, 0.3], "spread": [0, 0.55, 0.35, 0.5, 0], "tilt": [0, 0.12, -0.1, 0.1, 0], "sway": [0, 0.05, -0.05, 0.04, 0], "wing": [0, 1.1, 0.6, 1.0, 0.05], "pulse": [0.2, 1.6, 0.9, 1.5, 0.2]}],
  "Angry": [3.0, {"nod": [0, 0.2, 0.26, 0.2, 0.05], "lean": [0, 0.24, 0.16, 0.22, 0.03], "lift_l": [0.1, 1.5, 0.5, 1.2, 0.1], "lift_r": [0.3, 0.8, 0.9, 0.7, 0.3], "turn": [0, -0.1, 0.12, -0.06, 0], "twist": [0, 0.16, -0.14, 0.06, 0], "wing": [0, 1.2, 1.0, 1.1, 0.05], "pulse": [0.1, 2.0, 0.4, 1.8, 0.1]}]}
 var gain = {"nod": bow, "lean": bow, "sway": bow, "turn": head, "tilt": head, "twist": bow, "lift_l": arm, "lift_r": arm, "spread": arm, "wing": way[4], "pulse": way[5]}
 for name in moves:
  var a = Animation.new()
  a.length = moves[name][0] / way[0]
  for joint in gain:
   var t = a.add_track(Animation.TYPE_VALUE)
   a.track_set_path(t, "Body:material_override:shader_parameter/" + joint)
   a.track_set_interpolation_type(t, Animation.INTERPOLATION_CUBIC)
   var keys = moves[name][1].get(joint, [0.0])
   for i in keys.size(): a.track_insert_key(t, a.length * i / maxf(1.0, keys.size() - 1), float(keys[i]) * gain[joint])
  book.add_animation(name, a)
 ap.add_animation_library("", book)
 return ap

func clothe(actor):
 skin.set_shader_parameter("fold", 0.55)
 for m in actor.find_children("*", "MeshInstance3D", true, false): m.layers = 3
