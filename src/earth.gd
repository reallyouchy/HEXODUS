extends RefCounted
## The real Earth, set by hand over the survey maps. A globe of a thousand cells cannot hold every coast, so the
## things that make the map worth playing are claimed first and in order: the great straits, the land bridges,
## the inland seas, then the islands, each with open water all round it. Ranges stand where they do, and every
## one of them has its passes.

## Straits that decide wars. Nothing may close them.
const STRAITS = [
[[36.0, -8.5], [35.95, -5.5], [36.6, -2.5], [37.6, 3.5], [38.2, 8.0], [37.0, 11.4], [34.6, 16.5], [33.9, 22.0], [33.4, 27.5], [33.2, 31.5]],
[[35.6, 26.2], [38.6, 25.2], [40.2, 26.2], [40.8, 28.2], [41.6, 29.6], [43.0, 32.0], [43.3, 37.5]],
[[27.6, 34.4], [24.0, 36.6], [20.0, 38.8], [16.0, 41.2], [12.6, 43.4], [12.0, 46.5]],
[[28.6, 49.8], [26.6, 52.2], [26.2, 55.8], [24.8, 58.6]],
[[6.8, 95.0], [5.2, 98.0], [2.9, 100.9], [1.2, 103.6], [3.4, 105.6]],
[[48.8, -6.5], [49.6, -2.4], [50.9, 2.0], [54.0, 3.8]],
[[57.8, 9.6], [57.2, 11.4], [55.4, 13.4], [56.6, 18.4], [59.6, 21.6]]]
## Land bridges between continents and peninsulas.
const BRIDGES = [
[[29.6, 31.0], [30.4, 32.5], [29.4, 33.6], [31.0, 34.8]],
[[17.0, -95.0], [15.6, -91.0], [13.8, -88.5], [12.4, -86.0], [10.0, -84.0], [8.6, -81.0], [9.1, -78.8], [7.4, -76.8], [5.8, -75.2]],
[[14.0, 99.6], [10.4, 99.0], [7.4, 100.0], [4.4, 102.0]],
[[45.2, 10.0], [43.2, 12.2], [41.4, 14.4], [39.2, 16.4]],
[[41.4, 22.4], [39.4, 22.2], [37.6, 22.2]],
[[52.4, 9.6], [54.6, 9.3], [56.2, 9.1]],
[[40.4, 126.6], [38.2, 127.0], [36.0, 128.0]],
[[32.4, -115.8], [29.0, -114.0], [26.0, -112.0], [23.6, -110.0]],
[[33.0, -83.0], [30.2, -82.6], [27.4, -81.4]],
[[60.5, 26.0], [63.0, 26.5], [66.0, 25.0]],
[[41.0, 30.5], [39.4, 33.0], [39.0, 37.0]],
[[55.8, 161.0], [59.0, 163.0], [62.4, 168.0]],
[[43.0, -4.0], [40.0, -4.5], [37.8, -5.0]]]
## Quieter waters, opened wherever nothing above needs the ground.
const SEAS = [
[[59.6, 21.6], [59.9, 25.5]], [[60.6, 19.4], [63.4, 21.0]],
[[45.4, 13.2], [43.0, 15.8], [40.4, 18.8], [37.6, 18.8]],
[[40.2, 12.4], [38.8, 13.2]], [[41.8, 5.6], [40.4, 6.4]],
[[65.2, -169.0], [67.4, -168.8]], [[61.6, -174.0], [65.2, -169.0]],
[[21.4, 116.0], [24.0, 118.9], [26.2, 121.0], [29.6, 123.4]],
[[33.2, 127.0], [34.7, 129.4], [37.6, 131.6], [41.0, 134.6], [44.4, 138.6], [47.6, 140.6], [51.4, 141.6]],
[[34.0, 122.8], [36.6, 123.2], [38.6, 120.2]],
[[-9.6, 138.0], [-10.2, 142.2], [-10.4, 145.4]], [[-39.4, 142.6], [-39.6, 146.2], [-39.4, 149.6]],
[[31.0, -114.0], [28.0, -111.6], [24.0, -108.6]],
[[60.6, -64.5], [61.8, -70.0], [62.4, -77.0], [59.6, -84.0], [57.6, -88.0], [54.0, -81.0]],
[[-6.0, 105.0], [-5.0, 109.6], [-4.6, 114.8], [-6.0, 119.0]], [[4.0, 118.9], [0.0, 118.6], [-4.0, 117.6]],
[[1.4, 107.4], [-3.0, 107.6]], [[8.6, 102.4], [11.6, 100.9]], [[20.4, 107.6], [18.4, 106.9]],
[[-41.0, 174.6], [-41.4, 173.0]], [[24.4, -81.0], [23.6, -84.4], [21.7, -85.9]], [[20.0, -73.9], [18.0, -74.9]],
[[46.0, -60.0], [48.4, -62.0], [49.6, -66.0]], [[51.4, -56.6], [48.4, -62.0]],
[[66.0, 36.0], [68.6, 42.0]], [[-52.8, -69.0], [-53.6, -72.0], [-52.6, -75.0]], [[66.6, -58.0], [71.0, -64.0]],
[[-12.0, 43.6], [-17.0, 41.4], [-22.0, 40.8]], [[12.6, 53.2], [11.6, 47.4]], [[-1.6, 129.4], [-4.6, 131.6]], [[-7.6, 127.0], [-10.4, 128.0]],
[[54.0, -4.9], [51.8, -5.8]], [[30.0, -88.6], [28.6, -92.0]], [[9.2, 80.0], [7.8, 78.6]], [[45.8, 142.0], [45.6, 145.0]]]
## Islands in order of the claim they have: name, then points along the spine. One cell is enough.
const ISLANDS = [
["Britain", [51.6, -1.2], [53.6, -1.8], [56.8, -4.2]], ["Honshu", [34.6, 134.4], [36.2, 138.6], [39.6, 141.0]], ["Iceland", [64.9, -18.5]], ["Ireland", [53.2, -8.0]],
["Sicily", [37.5, 14.1]], ["Crete", [35.2, 24.9]], ["Cyprus", [35.0, 33.2]], ["Sardinia", [40.1, 9.0], [42.1, 9.1]], ["Java", [-6.9, 107.4], [-7.6, 111.6], [-8.0, 113.6]],
["Sumatra", [3.4, 97.8], [-0.5, 101.4], [-4.0, 104.2]], ["Borneo", [4.4, 116.2], [1.0, 114.0], [-1.6, 113.0], [1.4, 110.6]], ["Luzon", [16.8, 121.2], [14.2, 121.4]], ["Mindanao", [7.6, 125.2]],
["Taiwan", [23.7, 121.0]], ["Lanka", [7.4, 80.8]], ["Madagascar", [-15.4, 48.8], [-19.4, 46.6], [-23.6, 45.4]], ["Cuba", [22.6, -82.4], [21.8, -79.0], [20.6, -76.2]], ["Hispaniola", [18.9, -71.0]],
["New Guinea", [-2.6, 134.0], [-4.4, 138.4], [-6.0, 143.6], [-8.6, 147.6]], ["Sulawesi", [0.4, 121.0], [-3.4, 120.8]], ["North Island", [-38.6, 176.0]], ["South Island", [-43.6, 171.0], [-45.4, 168.6]],
["Tasmania", [-42.0, 146.6]], ["Hokkaido", [43.4, 142.8]], ["Kyushu", [32.6, 131.0]], ["Sakhalin", [47.6, 142.8], [52.4, 143.2]], ["Newfoundland", [48.8, -56.2]], ["Hainan", [19.2, 109.7]],
["Hawaii", [19.6, -155.5]], ["Oahu", [21.4, -158.1]], ["Rapa Nui", [-27.1, -109.4]], ["Nan Madol", [6.9, 158.3]], ["Fiji", [-17.8, 178.0]], ["Tahiti", [-17.6, -149.4]], ["Samoa", [-13.8, -172.0]],
["Tonga", [-21.2, -175.2]], ["Marquesas", [-9.4, -140.0]], ["New Caledonia", [-21.4, 165.4]], ["Solomons", [-8.6, 159.6]], ["Vanuatu", [-16.0, 167.2]], ["Guam", [13.4, 144.8]], ["Azores", [38.5, -28.0]],
["Canaries", [28.3, -16.5]], ["Cape Verde", [15.1, -23.6]], ["Bermuda", [32.3, -64.8]], ["Jamaica", [18.1, -77.3]], ["Puerto Rico", [18.2, -66.5]], ["Bahamas", [25.0, -77.4]], ["Martinique", [14.6, -61.0]],
["Majorca", [39.6, 2.9]], ["Rhodes", [36.3, 28.1]], ["Corfu", [38.4, 20.4]], ["Gotland", [57.5, 18.5]], ["Faroe", [62.0, -6.9]], ["Shetland", [60.4, -1.3]], ["Svalbard", [78.5, 17.0]], ["Novaya Zemlya", [73.4, 56.0]],
["Timor", [-9.2, 125.0]], ["Moluccas", [-3.2, 128.8]], ["Bali", [-8.5, 116.6]], ["Palawan", [9.8, 118.6]], ["Okinawa", [26.5, 128.0]], ["Kurils", [46.8, 151.8]], ["Aleutians", [52.0, -174.0], [53.6, -167.0]],
["Haida Gwaii", [53.2, -132.4]], ["Kodiak", [57.4, -153.6]], ["Galápagos", [-0.6, -90.5]], ["Falklands", [-51.7, -59.5]], ["South Georgia", [-54.4, -36.6]], ["Tierra del Fuego", [-54.4, -68.4]], ["Chiloé", [-42.8, -74.6]],
["Socotra", [12.5, 54.0]], ["Zanzibar", [-6.2, 39.9]], ["Comoros", [-11.8, 43.6]], ["Mauritius", [-20.2, 57.5]], ["Seychelles", [-4.7, 55.5]], ["Maldives", [3.2, 73.2]], ["Andamans", [12.4, 92.8]], ["São Tomé", [0.3, 6.8]],
["St Helena", [-16.0, -5.7]], ["Kerguelen", [-49.3, 69.4]], ["Christmas", [1.9, -157.4]], ["Palau", [7.4, 134.6]], ["Midway", [28.2, -177.4]]]
## Mountain chains. "pass" lists the gaps through which roads, armies and ideas have always gone.
const RANGES = [
[[62.6, -146.0], [61.0, -139.0], [57.0, -127.0], [53.0, -118.6], [49.0, -114.4], [45.0, -110.6], [40.6, -106.2], [37.4, -105.6], [35.4, -105.8]],
[[48.6, -121.2], [44.0, -121.6], [40.4, -121.4], [37.0, -118.6], [34.4, -117.6]],
[[31.0, -108.6], [27.0, -106.6], [23.6, -104.2], [19.6, -102.0], [17.6, -98.0]],
[[46.0, -70.6], [43.6, -73.8], [40.6, -77.6], [37.6, -80.6], [35.4, -83.4]],
[[8.4, -72.6], [5.6, -73.0], [1.4, -77.2], [-3.0, -78.8], [-8.6, -77.8], [-12.0, -75.6], [-15.4, -71.0], [-19.0, -68.8], [-24.0, -67.4], [-29.0, -69.6], [-33.4, -70.0], [-38.0, -71.0], [-43.0, -72.0], [-48.6, -73.0]],
[[69.0, 20.6], [66.0, 14.8], [62.6, 9.6], [60.4, 7.4]],
[[42.9, -1.6], [42.5, 1.6]],
[[44.4, 6.8], [46.0, 7.8], [46.8, 10.4], [47.2, 13.4]],
[[49.2, 20.0], [48.0, 24.6], [45.6, 25.4]],
[[44.6, 16.4], [42.6, 19.8], [41.0, 21.0]],
[[43.4, 40.6], [42.8, 43.8], [41.8, 47.2]],
[[67.0, 65.0], [62.6, 59.4], [58.0, 59.2], [53.6, 58.4]],
[[31.4, -7.6], [33.0, -4.0], [35.4, 1.0], [35.6, 6.4]],
[[37.2, 30.6], [37.4, 34.6], [38.4, 39.0], [38.6, 43.0]],
[[37.0, 45.0], [34.0, 47.6], [31.0, 51.4], [28.6, 54.6]],
[[36.6, 50.0], [36.2, 54.0]],
[[14.0, 39.4], [11.0, 38.6], [8.0, 38.8]], [[1.0, 34.6], [-3.1, 37.4], [-8.6, 33.8]], [[0.4, 29.9], [-2.6, 28.8]],
[[-28.0, 29.0], [-30.6, 28.4], [-32.4, 24.4]],
[[35.4, 69.0], [36.4, 73.0], [34.4, 77.0], [31.6, 79.6], [29.2, 83.2], [28.0, 87.0], [28.4, 92.0], [28.4, 97.0]],
[[37.4, 72.6], [39.6, 74.0], [41.8, 77.6], [42.6, 82.0], [43.2, 87.4]],
[[36.2, 78.6], [36.0, 84.0], [36.2, 90.0], [36.0, 96.0]],
[[49.8, 86.6], [48.0, 90.6], [46.0, 95.6]],
[[52.4, 98.6], [53.8, 109.0], [56.6, 118.0], [57.4, 126.0]],
[[66.0, 138.0], [63.4, 143.0], [66.4, 150.0]],
[[30.8, 102.4], [27.4, 100.4], [24.4, 98.8]],
[[34.0, 108.0], [32.0, 109.4]],
[[12.4, 75.8], [16.4, 73.9], [19.6, 73.9]],
[[17.4, 106.0], [14.6, 107.8]],
[[-37.0, 148.2], [-33.6, 150.2], [-28.4, 152.2]],
[[-4.2, 137.6], [-6.0, 144.0]], [[-43.6, 170.6]], [[36.2, 137.8]],
[[-21.0, -43.8], [-22.8, -45.4]], [[5.0, -61.4]]]
const PASSES = [[42.3, -108.6], [51.4, -116.4], [32.2, -107.6], [39.3, -120.4], [46.0, -121.0], [38.9, -79.4], [36.6, -83.7], [42.9, -74.6], [-0.2, -78.4], [-5.8, -78.8], [-13.6, -72.0], [-22.6, -66.4], [-32.8, -70.0], [-40.6, -71.8],
[63.4, 12.0], [43.0, -1.4], [47.0, 11.5], [45.2, 6.8], [49.5, 18.0], [47.0, 25.2], [43.2, 17.8], [42.7, 44.6], [60.4, 59.6], [56.8, 60.0], [34.0, -4.4], [37.3, 34.8], [34.4, 46.2], [30.0, 51.8], [36.4, 51.8],
[34.1, 71.1], [32.2, 77.2], [27.7, 85.3], [27.4, 89.0], [40.4, 73.4], [43.0, 79.8], [45.3, 82.6], [37.2, 75.4], [36.0, 94.6], [47.0, 92.8], [55.0, 113.6], [34.4, 109.4], [28.6, 101.4], [10.7, 76.7], [18.7, 73.4], [16.0, 107.0], [-35.4, 149.4], [9.0, 40.0], [-29.2, 28.8]]
## What the ground is known for. [latitude, longitude, deposit]
const DEPOSITS = [
["Oil", [27.0, 49.6], [30.4, 47.6], [31.4, 49.2], [24.0, 53.6], [31.8, -101.6], [29.6, -94.6], [40.4, 49.6], [9.8, -66.0], [57.6, 2.0], [61.6, 74.0], [28.6, 19.6], [5.0, 6.4], [69.6, -149.0], [56.4, -114.0], [46.4, 125.0], [35.4, -119.0], [18.0, -92.6], [-9.0, 12.6]],
["Coal", [51.5, 7.4], [53.4, -1.5], [38.0, -81.4], [37.8, 112.4], [48.2, 38.4], [50.2, 19.0], [-23.0, 148.2], [-26.4, 29.4], [54.0, 86.6], [23.6, 86.0], [43.0, -106.6], [41.8, 123.6], [-33.0, 150.8]],
["Iron", [67.4, 20.4], [-20.0, -43.6], [-22.6, 118.2], [47.8, 33.6], [47.4, -92.6], [49.4, 6.0], [40.0, 35.0], [22.4, 85.6], [40.2, 116.0], [51.6, 36.6], [42.8, 10.6], [-27.8, 23.0], [53.0, 58.4], [11.6, -9.6], [52.8, -67.0], [35.6, 58.6]],
["Copper", [35.0, 33.0], [-24.0, -69.0], [-12.6, 28.0], [33.0, -110.4], [47.0, -88.6], [28.8, 34.2], [23.8, 57.0], [60.4, 15.6], [51.0, 68.0], [-15.0, -71.8], [30.0, 117.6], [38.0, -6.8], [40.8, 43.4], [36.6, 60.4]],
["Tin", [50.4, -4.8], [4.4, 101.2], [-18.4, -66.8], [50.6, 13.0], [23.6, 103.4], [40.0, -8.0], [37.6, 67.2], [9.6, 8.8], [-41.8, 145.6]],
["Gold", [20.8, 33.6], [-26.2, 27.8], [38.6, -120.8], [64.0, -139.0], [6.6, -1.8], [-37.2, 143.8], [6.6, -75.0], [12.6, -11.4], [-20.2, 30.0], [59.6, 150.6], [38.4, 28.0], [15.0, 76.8], [-30.8, 121.4], [42.6, -7.2]],
["Silver", [-19.6, -65.8], [37.8, 23.9], [22.8, -102.6], [39.2, -119.6], [49.2, 15.4], [-10.8, -76.2], [35.2, 132.4], [37.4, 36.0]],
["Horses", [48.0, 41.0], [47.0, 106.0], [49.0, 66.0], [40.4, -101.6], [24.6, 45.4], [-35.6, -62.6], [47.0, 20.6], [38.4, 58.4], [37.6, -5.6], [35.4, 50.4], [44.4, 118.0], [31.0, -98.4], [14.2, 5.0]],
["Spices", [-3.2, 128.6], [10.2, 76.6], [-2.0, 102.4], [7.4, 80.6], [-15.6, 48.0], [15.8, 105.0], [15.4, 45.0]],
["Tea", [24.6, 101.0], [26.6, 93.2], [26.8, 118.0], [6.9, 80.8], [34.8, 138.0], [-0.6, 35.4], [29.0, 113.4]],
["Coffee", [7.4, 36.4], [14.8, 43.8], [4.6, -75.8], [-21.4, -46.6], [9.8, -84.0], [-7.4, 108.4], [13.0, 108.0]],
["Cocoa", [15.6, -90.2], [6.4, -5.6], [18.0, -93.4], [-1.4, -79.4], [4.6, 11.4], [-13.6, -39.6]],
["Sugar", [21.8, -79.4], [-8.2, -35.8], [24.0, 88.4], [18.8, -71.0], [-6.2, 143.8], [22.8, 113.4], [-27.0, 153.0]],
["Cotton", [27.0, 68.2], [33.2, -90.6], [30.6, 31.0], [21.0, 77.6], [40.6, 64.6], [-6.6, -78.8], [14.2, 33.0], [32.0, -83.6]],
["Bananas", [-6.0, 145.0], [0.4, 32.5], [-1.9, 30.1], [10.2, -83.8], [-2.2, -79.6], [12.4, 122.6], [10.4, 77.0]],
["Dates", [30.6, 47.6], [26.2, 32.4], [33.0, 6.4], [24.4, 39.6], [27.4, 57.0]],
["Salt", [22.6, -4.2], [47.6, 13.2], [14.2, 40.6], [27.0, 71.0], [40.8, -112.6], [31.2, 35.6], [52.2, 20.4], [-23.6, -68.2]],
["Diamonds", [16.4, 79.8], [-28.6, 24.8], [-6.2, 23.6], [-21.4, 25.4], [62.6, 113.8], [-17.6, -43.8], [8.4, -11.0], [-16.4, 128.4]],
["Rubies", [22.8, 96.6], [-10.6, 38.0]],
["Emeralds", [5.6, -74.2], [36.8, 70.8], [28.6, 33.8], [57.6, 60.0]],
["Sapphires", [-18.8, 47.4], [7.0, 80.7], [33.4, 76.0]],
["Jade", [25.6, 96.3], [36.9, 80.0], [15.0, -89.8], [-44.0, 169.0]],
["Opals", [-29.0, 134.8], [-29.4, 147.9], [21.0, -100.2]],
["Furs", [62.0, 105.0], [55.0, -75.0], [57.0, -108.0], [60.6, 45.0], [63.6, -152.0], [60.0, 128.0], [46.0, -74.0], [58.0, 160.0]],
["Marble", [44.0, 10.4], [38.0, 23.4], [36.6, 4.0], [27.2, 78.0], [40.0, 118.0], [-5.6, 145.0]],
["Whales", [41.0, -66.4], [66.6, -14.0], [-56.0, -40.0], [59.0, -178.0], [-37.6, 151.8], [41.6, 145.6], [-34.6, 16.8], [71.6, -5.0]],
["Pearls", [25.8, 52.0], [8.8, 79.2], [11.4, -64.0], [-18.4, 121.4], [21.2, 109.0], [-17.2, -147.6]],
["Fish", [45.0, -51.6], [55.0, 4.4], [-12.6, -79.4], [37.6, 132.6], [16.4, -18.4], [57.4, -164.0], [54.4, 154.0], [58.0, 17.6], [35.0, 21.6], [43.4, 34.0], [34.4, 126.0], [10.0, 109.6], [62.6, 3.4]],
["Rice", [30.8, 119.0], [10.6, 105.8], [24.6, 89.8], [-7.2, 110.4], [16.4, 80.6], [15.4, 100.4], [35.6, 139.6], [13.6, -4.4]],
["Wheat", [36.6, 40.6], [49.4, 32.4], [38.6, -98.4], [45.2, 10.6], [30.8, 73.4], [35.0, 114.6], [30.0, 31.4], [51.4, -105.6], [-34.4, -60.4], [-34.0, 147.0], [49.0, 2.6], [36.2, 9.4]],
["Corn", [19.4, -99.4], [41.8, -93.4], [16.8, -91.6], [-8.0, -78.8], [38.8, -89.4], [-26.4, 27.4]],
["Potatoes", [-14.4, -71.6], [53.0, -7.6], [52.4, 16.6], [54.0, 28.6], [-42.6, -73.4]],
["Barley", [31.6, 45.8], [55.6, -3.2], [29.6, 91.0], [36.6, 127.6], [14.0, 39.0], [55.4, 9.4]],
["Grapes", [44.8, 0.2], [42.0, 44.6], [38.6, -122.6], [37.8, 22.8], [-33.4, -70.8], [-34.6, 138.8], [-33.8, 19.0], [41.6, 12.8]],
["Cattle", [-33.0, -57.4], [30.4, -97.6], [23.4, 78.4], [7.6, 31.0], [-2.0, 36.4], [46.8, 2.0], [-22.6, 145.0], [-19.8, 46.4], [-27.4, 31.0]],
["Sheep", [-44.0, 171.6], [53.6, -1.9], [39.4, -3.4], [32.4, 36.4], [-31.6, 146.0], [38.6, 33.6], [-46.4, -70.0], [32.4, 51.2], [43.0, 75.0]],
["Uranium", [18.4, 8.0], [45.0, 67.0], [57.6, -105.4], [-11.0, 26.6], [-12.8, 132.6], [38.6, -109.0], [50.4, 13.2], [50.0, 118.0]],
["Camels", [24.0, 48.0], [28.0, 2.0], [18.0, 30.0], [42.0, 104.0], [27.0, 72.0], [-25.0, 134.0]],
["Llamas", [-13.6, -71.4], [-20.0, -67.4], [-9.6, -76.6]],
["Ivory", [-3.0, 37.6], [-19.0, 24.6], [6.0, -5.0], [12.4, 104.6], [11.6, 76.4]],
["Silk", [30.4, 120.4], [31.4, 104.6], [35.6, 138.6], [40.2, 71.8], [45.4, 9.4]],
["Incense", [17.2, 54.2], [15.0, 46.0], [10.6, 48.6]],
["Obsidian", [38.4, 34.4], [19.8, -98.8], [36.7, 24.4], [44.0, 143.0], [-0.9, 36.3], [44.4, -110.6]],
["Amber", [54.9, 20.6], [55.6, 11.0], [18.6, -69.8], [51.4, 27.0]],
["Meteorite", [35.0, -111.0], [-27.6, 61.7], [71.6, 102.0], [-27.6, -61.7]],
["Lobsters", [44.0, -67.0], [48.5, -5.5], [-31.0, 114.6], [24.5, -81.0], [57.0, 7.0]],
["Crabs", [38.0, -76.2], [57.8, -153.0], [51.0, 1.6], [34.0, 133.4]],
["Dyes", [33.6, 35.0], [36.2, -5.6], [15.8, -97.4]],
["Sea turtles", [10.4, -83.4], [-0.6, -90.4], [-23.6, 152.2], [20.6, 58.8], [16.0, -61.6]],
["Bison", [42.6, -101.0]],
["Reindeer", [61.0, 100.0]]]
## Country the coarse climate survey blurs: [latitude, longitude, reach in degrees, biome].
const BIOMES = [[-4.0, -62.0, 11.0, "Jungle"], [0.6, 21.0, 7.0, "Jungle"], [1.0, 113.6, 5.0, "Jungle"], [-5.6, 142.0, 6.0, "Jungle"], [-1.0, 101.6, 4.0, "Jungle"], [39.6, -98.6, 7.0, "Grassland"], [49.4, -104.0, 5.0, "Grassland"],
[34.4, -88.0, 6.0, "Forest"], [41.0, -78.0, 5.0, "Forest"], [48.0, 36.0, 6.0, "Grassland"], [48.4, 62.0, 7.0, "Grassland"], [47.4, 106.0, 5.0, "Grassland"], [42.6, 104.6, 4.0, "Desert"], [39.0, 83.0, 5.0, "Desert"], [50.4, 11.0, 5.0, "Forest"],
[27.0, 72.0, 3.0, "Desert"], [21.4, 76.6, 4.0, "Savannah"], [26.4, 80.6, 3.6, "Grassland"], [30.6, 114.6, 4.2, "Forest"], [35.6, 115.0, 4.0, "Grassland"], [23.0, 12.0, 14.0, "Desert"], [23.0, 46.0, 8.0, "Desert"], [-34.6, -62.0, 5.0, "Grassland"], [-24.0, -68.8, 3.4, "Desert"],
[-25.0, 128.0, 9.0, "Desert"], [-33.0, 147.6, 4.0, "Grassland"], [-23.0, 17.0, 4.0, "Desert"], [-3.0, 35.4, 4.0, "Savannah"], [13.0, 4.0, 5.0, "Savannah"], [33.0, 43.6, 2.6, "Grassland"], [31.0, 45.6, 2.0, "Grassland"],
# The rain forests of monsoon Asia: the Ghats, Odisha, Bengal and Assam, Burma to Vietnam, Malaya, the Philippines, and the south of China up to the Nanling hills.
[9.4, 77.0, 3.0, "Jungle"], [14.4, 75.6, 3.2, "Jungle"], [18.4, 73.8, 2.4, "Jungle"], [20.6, 84.0, 4.2, "Jungle"], [23.6, 89.6, 4.0, "Jungle"], [26.4, 93.2, 3.4, "Jungle"],
[21.6, 95.6, 4.6, "Jungle"], [16.6, 98.0, 4.0, "Jungle"], [16.6, 103.4, 5.6, "Jungle"], [12.4, 106.4, 5.0, "Jungle"], [20.8, 104.0, 4.6, "Jungle"], [23.8, 100.6, 3.4, "Jungle"], [4.0, 102.0, 5.0, "Jungle"], [12.0, 122.6, 8.0, "Jungle"],
[-25.7, -54.0, 4.4, "Jungle"], [23.4, 107.6, 4.2, "Jungle"], [24.0, 112.4, 4.0, "Jungle"], [25.2, 117.4, 4.2, "Jungle"], [19.2, 109.8, 2.0, "Jungle"], [23.6, 121.0, 2.0, "Jungle"],
# The Great Basin and the deserts south of it, ranges and all: Nevada and Utah, the Mojave, the Colorado Plateau, Sonora and Chihuahua.
[40.2, -116.6, 4.6, "Desert", true], [39.4, -113.0, 3.2, "Desert", true], [36.6, -115.6, 3.8, "Desert", true], [36.8, -110.4, 3.6, "Desert", true], [32.8, -112.6, 4.4, "Desert", true], [29.4, -105.4, 3.8, "Desert", true]]

const NILE = ["Nile", [-2.0, 30.0], [4.0, 30.6], [12.0, 29.6], [18.0, 28.4], [24.0, 28.6], [28.0, 29.6], [30.6, 30.2], [33.0, 30.0]]
## Great rivers from source to mouth, the greatest first. A later one that meets an earlier becomes its tributary.
const RIVERS = [
["Nile", [-2.0, 30.0], [-1.0, 33.0], [2.0, 32.5], [4.0, 31.6], [9.5, 31.0], [12.0, 32.5], [15.6, 32.5], [18.0, 33.9], [19.8, 33.0], [22.0, 31.5], [24.1, 32.9], [27.0, 31.2], [30.0, 31.2], [31.5, 31.0]],
["Amazon", [-15.0, -71.5], [-10.0, -74.0], [-4.5, -73.6], [-3.2, -68.0], [-3.1, -60.0], [-2.5, -55.0], [-1.5, -52.0], [-0.3, -50.0]],
["Congo", [-11.0, 27.0], [-6.0, 26.5], [0.0, 25.2], [2.1, 22.5], [1.0, 17.5], [-2.0, 16.2], [-4.3, 15.3], [-6.0, 12.3]],
["Niger", [10.0, -10.5], [13.0, -7.5], [16.3, -3.0], [16.0, 0.5], [13.5, 2.1], [11.0, 4.0], [7.8, 6.7], [5.3, 6.4]],
["Mississippi", [47.2, -95.2], [44.9, -93.1], [41.5, -90.6], [38.7, -90.2], [37.0, -89.2], [35.1, -90.1], [32.3, -90.9], [30.4, -91.2], [29.0, -89.3]],
["Missouri", [45.0, -111.5], [47.5, -111.2], [47.6, -106.0], [46.8, -100.8], [44.4, -100.3], [41.3, -96.0], [39.1, -94.6], [38.8, -90.2]],
["Yangtze", [33.0, 91.0], [32.5, 97.5], [27.0, 100.0], [28.8, 104.6], [29.6, 106.5], [30.8, 111.3], [30.6, 114.3], [31.2, 118.5], [31.4, 121.8]],
["Yellow River", [35.0, 96.0], [36.0, 103.8], [40.8, 107.0], [40.5, 111.0], [37.0, 110.5], [34.6, 110.3], [34.8, 114.0], [36.7, 117.0], [37.8, 119.0]],
["Mekong", [33.0, 94.0], [30.0, 97.5], [24.0, 99.8], [20.3, 100.1], [18.0, 102.6], [15.0, 105.8], [11.6, 104.9], [10.0, 106.5]],
["Ganges", [30.9, 79.0], [29.9, 78.1], [27.0, 80.0], [25.4, 82.0], [25.6, 85.1], [25.0, 87.8], [23.0, 90.0], [22.0, 90.6]],
["Indus", [31.0, 81.5], [34.0, 77.6], [35.5, 75.0], [33.0, 72.0], [30.5, 71.0], [28.0, 69.0], [25.4, 68.4], [24.0, 67.5]],
["Brahmaputra", [29.4, 84.0], [29.3, 90.0], [29.3, 94.5], [28.0, 95.3], [26.2, 91.7], [25.3, 89.7], [23.5, 90.0]],
["Tigris", [39.0, 40.0], [37.4, 42.6], [35.0, 43.5], [33.3, 44.4], [31.0, 47.4], [30.0, 48.5]],
["Euphrates", [39.5, 38.5], [36.8, 38.0], [35.0, 40.4], [33.3, 43.0], [31.0, 46.0], [31.0, 47.4]],
["Danube", [48.0, 8.2], [48.4, 10.0], [48.2, 16.4], [47.5, 19.0], [45.3, 19.0], [44.8, 20.5], [44.6, 22.6], [43.7, 24.5], [44.1, 27.0], [45.2, 28.5], [45.2, 29.6]],
["Volga", [57.0, 33.0], [57.6, 39.9], [56.3, 44.0], [55.8, 49.1], [53.2, 50.2], [48.7, 44.5], [46.4, 48.0], [45.8, 47.9]],
["Rhine", [46.6, 8.6], [47.6, 9.7], [47.6, 7.6], [49.0, 8.4], [50.0, 8.3], [51.8, 6.1], [51.9, 4.0]],
["Ob", [50.0, 87.0], [53.3, 83.8], [58.0, 82.0], [61.0, 69.0], [66.5, 66.5], [67.5, 72.5]],
["Yenisei", [50.5, 95.0], [53.7, 91.4], [56.0, 92.9], [58.4, 92.2], [61.5, 90.0], [67.5, 86.5], [72.0, 82.5]],
["Lena", [54.0, 108.0], [57.0, 108.0], [60.0, 114.0], [61.2, 121.0], [62.0, 129.7], [66.0, 123.5], [70.0, 127.0], [72.4, 126.5]],
["Amur", [53.0, 121.5], [50.3, 127.5], [48.0, 132.5], [48.5, 135.1], [50.6, 137.0], [53.0, 140.5]],
["Mackenzie", [61.0, -117.5], [62.0, -121.0], [65.3, -126.8], [68.0, -133.8], [69.2, -135.0]],
["Yukon", [60.7, -135.0], [63.0, -139.0], [66.6, -145.0], [65.0, -152.0], [62.5, -160.0], [62.6, -164.5]],
["St Lawrence", [43.5, -79.0], [45.5, -73.6], [46.8, -71.2], [48.5, -68.5], [49.5, -65.0]],
["Paraná", [-21.0, -48.0], [-23.0, -53.7], [-27.0, -55.9], [-27.5, -58.8], [-31.6, -60.7], [-33.9, -59.0], [-34.5, -58.0]],
["Orinoco", [3.5, -66.0], [4.0, -67.6], [7.0, -66.5], [8.0, -63.5], [8.4, -61.5], [8.6, -60.5]],
["Zambezi", [-11.5, 24.0], [-15.0, 22.7], [-17.9, 25.9], [-16.0, 29.0], [-15.6, 30.4], [-16.5, 33.0], [-18.0, 35.4], [-18.8, 36.3]],
["Murray", [-36.0, 148.0], [-35.0, 144.0], [-34.2, 140.5], [-35.5, 139.3]],
["Columbia", [50.0, -116.0], [52.0, -118.0], [49.0, -118.0], [46.2, -119.2], [45.7, -121.5], [46.2, -124.0]],
["Colorado", [40.0, -106.0], [38.3, -109.5], [36.0, -111.8], [36.1, -114.5], [34.0, -114.5], [32.7, -114.6], [31.8, -115.0]],
["Rio Grande", [37.8, -107.0], [35.0, -106.6], [32.0, -106.5], [29.5, -104.4], [29.0, -101.0], [26.0, -98.0], [25.9, -97.2]],
["Chattahoochee", [34.0, -84.0], [32.0, -84.8], [30.4, -84.9], [29.7, -85.0]],
["Dnieper", [55.0, 33.0], [52.5, 31.0], [50.4, 30.6], [48.4, 35.1], [46.7, 32.6], [46.0, 31.6]],
["Don", [53.8, 38.6], [51.0, 39.6], [49.0, 42.8], [47.4, 40.6], [46.6, 38.6]],
["Vistula", [49.6, 19.4], [50.6, 21.8], [52.4, 20.6], [53.0, 18.6], [54.6, 18.9]],
["Elbe", [50.1, 15.0], [51.1, 13.6], [53.0, 11.2], [53.8, 9.0], [54.4, 7.6]],
["Rhône", [46.4, 8.0], [45.8, 4.9], [43.9, 4.8], [42.8, 4.6]],
["Po", [44.9, 7.6], [45.1, 10.4], [45.0, 12.4], [44.8, 13.4]],
["Seine", [47.6, 4.6], [48.9, 2.4], [49.4, 0.2], [50.2, -1.0]],
["Tagus", [40.4, -2.2], [39.9, -4.6], [39.2, -8.6], [38.6, -9.8]],
["Orange", [-29.2, 28.6], [-29.8, 25.0], [-28.6, 20.4], [-28.6, 16.4], [-28.7, 15.0]],
["Senegal", [11.4, -10.6], [14.4, -12.0], [16.5, -14.6], [16.0, -17.2]],
["Limpopo", [-24.6, 27.0], [-22.3, 29.8], [-23.6, 32.4], [-25.4, 33.8]],
["Volta", [11.6, -2.0], [8.4, -1.0], [5.6, 0.6], [4.6, 0.8]],
["Blue Nile", [12.0, 37.4], [10.4, 37.0], [11.4, 34.8], [15.6, 32.5]],
["Irrawaddy", [26.4, 97.4], [22.0, 95.8], [18.8, 95.2], [15.6, 95.2]],
["Pearl River", [25.0, 104.6], [23.6, 108.6], [23.2, 112.4], [21.8, 113.8]],
["Godavari", [19.8, 74.4], [18.8, 78.6], [17.4, 81.4], [16.2, 82.6]],
["Amu Darya", [37.2, 72.0], [37.2, 67.2], [39.4, 62.8], [42.4, 59.6], [44.4, 59.8]],
["Syr Darya", [41.0, 73.0], [41.4, 69.2], [44.4, 65.6], [46.0, 61.4]],
["Ural", [54.0, 59.0], [51.6, 57.4], [51.2, 51.6], [47.0, 51.6], [45.6, 51.2]],
["Ohio", [40.6, -79.6], [39.0, -83.4], [37.8, -87.4], [37.0, -89.2]],
["Arkansas", [38.6, -105.0], [37.8, -99.4], [35.6, -95.4], [33.9, -91.2]],
["Nelson", [51.4, -114.6], [52.8, -108.0], [53.2, -101.0], [55.4, -96.0], [57.0, -92.4], [57.8, -90.0]],
["São Francisco", [-20.0, -46.0], [-14.4, -43.8], [-9.4, -40.6], [-10.4, -36.2]],
["Tocantins", [-15.4, -48.6], [-9.6, -48.2], [-4.4, -49.4], [-0.4, -48.0]],
["Magdalena", [2.4, -75.8], [6.4, -74.4], [10.6, -74.8], [11.6, -74.9]],
["Madeira", [-15.0, -65.6], [-10.6, -65.4], [-6.4, -62.2], [-3.4, -58.8]],
["Darling", [-28.4, 148.6], [-30.6, 145.4], [-33.6, 142.0], [-34.2, 140.6]],
["Red River", [24.4, 101.6], [21.6, 104.8], [20.2, 106.6]],
["Northern Dvina", [60.6, 44.0], [62.6, 43.6], [64.6, 40.6], [65.6, 39.0]],
["Kolyma", [62.0, 148.0], [65.6, 151.6], [69.4, 161.4], [70.4, 161.8]]]

## Where a people goes when its first homeland is already taken: other places it truly held, best first.
const SECOND = {"Mansur": [[34.03, -5.0], [30.4, -9.6]], "Quanah": [[32.0, -102.0], [36.8, -102.5]], "Lincoln": [[41.9, -87.6], [39.8, -89.6]], "Darius": [[32.2, 48.3], [34.8, 48.5]], "Timur": [[34.35, 62.2], [38.5, 68.8]], "MariaTheresa": [[47.07, 15.4], [50.08, 14.4]], "Samudragupta": [[26.8, 82.2], [23.2, 75.8], [25.4, 81.9]], "Rajaraja": [[9.9, 78.1], [7.9, 80.8]], "Tamar": [[42.3, 42.7], [41.6, 41.6]], "Casimir": [[52.4, 16.9], [52.2, 21.0]], "Askia": [[16.77, -3.0], [13.5, 2.1]], "Gustavus": [[59.86, 17.6], [58.4, 15.6]], "Cnut": [[55.5, 9.7], [57.0, 9.9]], "Ram": [[14.35, 100.57], [18.8, 99.0]], "Otto": [[50.1, 8.7], [51.75, 11.1]], "Stephen": [[47.5, 19.05], [46.8, 21.0]], "Conqueror": [[50.9, 0.5], [38.1, 13.4]], "Cleopatra": [[31.2, 29.9], [25.7, 32.6]], "Ramses": [[25.7, 32.6], [22.3, 31.6]], "Alexander": [[37.9, 27.3], [41.7, 26.5]], "Tomyris": [[45.0, 60.0], [48.0, 47.0]], "WuZetian": [[34.6, 112.4], [31.2, 120.6]], "QinShiHuang": [[30.7, 104.0], [38.0, 106.3], [28.2, 112.9]],
"Harald": [[59.9, 10.7], [59.3, 18.0]], "Cyrus": [[34.8, 48.5], [36.3, 59.6]], "Amanirenas": [[19.6, 30.4], [13.6, 33.6]], "Pakal": [[20.7, -88.6], [15.0, -89.1]], "Moctezuma": [[17.0, -96.7], [21.0, -101.3]], "Augustus": [[45.5, 9.2], [40.8, 14.3], [43.3, 5.4]], "Julius": [[45.4, 9.2], [43.8, 4.4], [40.5, 17.2]],
"Ashoka": [[23.5, 77.7], [20.3, 85.8]], "Akbar": [[31.5, 74.3], [23.0, 72.6]], "Genghis": [[49.0, 89.0], [44.4, 111.0]], "Elizabeth": [[53.9, -1.1], [55.9, -3.2]], "Boudicca": [[55.9, -3.2], [53.4, -8.0], [48.2, -2.9]], "Napoleon": [[45.8, 4.8], [44.8, -0.6]], "Charlemagne": [[48.4, 10.9], [49.6, 6.6], [45.2, 9.2]],
"Washington": [[42.4, -71.1], [33.7, -84.4]], "Hiawatha": [[43.7, -79.4], [41.5, -81.7]], "Saladin": [[36.2, 37.2], [31.2, 35.7]], "Suleyman": [[39.9, 32.9], [41.7, 26.5], [36.9, 30.7]], "Justinian": [[40.6, 22.9], [38.7, 35.5], [36.2, 36.2]], "Harun": [[36.0, 38.9], [36.6, 61.8], [35.6, 51.4]], "Sargon": [[36.7, 41.0], [35.9, 47.0]],
"Ashurbanipal": [[36.9, 39.0], [38.5, 43.4]], "Gilgamesh": [[26.2, 50.5], [30.0, 48.0], [32.2, 48.3]], "Nebuchadnezzar": [[27.6, 38.5], [34.7, 38.2], [30.3, 40.3]], "Hammurabi": [[34.5, 40.9], [33.0, 47.4], [31.6, 53.4]], "Pericles": [[38.4, 27.1], [35.5, 24.0], [40.0, 23.4]], "Leonidas": [[40.5, 17.2], [35.3, 25.1], [32.8, 21.9]],
"David": [[30.6, 35.0], [32.8, 36.6], [29.6, 35.0]], "Dido": [[36.5, -6.3], [38.1, 13.4], [39.0, 8.4]], "Isabella": [[42.3, -3.7], [37.4, -6.0]], "JohnII": [[41.1, -8.6], [32.7, -16.9]], "William": [[53.2, 6.6], [50.9, 4.4]], "Frederick": [[54.7, 20.5], [51.1, 17.0]], "Attila": [[46.0, 26.0], [47.0, 39.0]], "Catherine": [[55.8, 37.6], [56.3, 44.0]],
"Nobunaga": [[35.7, 139.7], [33.6, 130.4]], "Sejong": [[35.8, 129.2], [39.0, 125.8]], "Gajah": [[-3.0, 104.8], [-6.2, 106.8]], "Jayavarman": [[16.4, 104.6], [11.6, 104.9]], "Mansa": [[16.8, -3.0], [14.7, -17.4]], "Ezana": [[9.0, 38.7], [15.4, 44.2]], "Nzinga": [[-5.9, 12.4], [-12.4, 15.8]], "Shaka": [[-25.7, 28.2], [-33.0, 27.9]],
"PedroII": [[-12.9, -38.5], [-23.5, -46.6]], "Bolivar": [[10.5, -66.9], [-0.2, -78.5]], "Pachacuti": [[-12.0, -77.0], [-16.5, -68.2]], "Kamehameha": [[21.4, -158.1]], "Kupe": [[-38.6, 176.0], [-43.6, 171.0]]}
## Where the free cities and the clans of the world truly stood.
const STATE_HOMES = {"Nassau": [25.0, -77.4], "Algiers": [36.7, 3.1], "Tyre": [33.3, 35.2], "Byblos": [34.1, 35.7], "Palmyra": [34.6, 38.3], "Argos": [37.6, 22.7], "Dodona": [39.5, 20.8], "Bukhara": [39.8, 64.4], "Kish": [32.5, 44.6], "Great Zimbabwe": [-20.3, 30.9], "Rapa Nui": [-27.1, -109.4], "Nan Madol": [6.9, 158.3], "Ragusa": [42.7, 18.1], "Kathmandu": [27.7, 85.3], "Hattusa": [40.0, 34.6], "Caral": [-10.9, -77.5], "Cahokia": [38.7, -90.1], "Armagh": [54.4, -6.7], "Beirut": [33.9, 35.5], "Doha": [25.3, 51.5], "Durban": [-29.9, 31.0], "Havana": [23.1, -82.4], "Kuala Lumpur": [3.1, 101.7], "La Paz": [-16.5, -68.1],
"Valletta": [35.9, 14.5], "Geneva": [46.2, 6.1], "Singapore": [1.3, 103.8], "Zanzibar": [-6.2, 39.2], "Maragheh": [37.4, 46.2], "Venice": [45.4, 12.3], "Lhasa": [29.7, 91.1], "Tiwanaku": [-16.6, -68.7], "Reykjavik": [64.1, -21.9], "Panama": [9.0, -79.5], "Malacca": [2.2, 102.2], "Muscat": [23.6, 58.4],
"Petra": [30.3, 35.4], "Hong Kong": [22.3, 114.2], "Timbuktu": [16.8, -3.0], "Mogadishu": [2.0, 45.3], "Novgorod": [58.5, 31.3], "Riga": [56.9, 24.1], "Vilnius": [54.7, 25.3], "Monaco": [43.7, 7.4], "Santiago": [-33.4, -70.7], "Benin City": [6.3, 5.6], "Yerevan": [40.2, 44.5], "Apia": [-13.8, -171.8],
"Wolf clan": [52.4, 12.4], "Iron clan": [49.4, 87.6], "Sea wolves": [58.4, 14.5], "Horse lords": [47.6, 66.0], "Stone kin": [-33.4, 146.4], "Ash people": [56.0, 159.5], "Dune riders": [25.5, 11.0],
"Vine people": [-4.0, -63.0], "Mire folk": [7.5, 30.5], "Frost kin": [70.0, 95.0], "River rats": [53.2, 49.5], "Lion clan": [-2.5, 35.0], "Fog islanders": [48.6, -56.0], "Reef pirates": [-5.7, 151.0]}

static func latlon(h, w): return w.from_latlon(h[0], h[1])

## Raise and sink the grid. `e` is height, `lakes` the inland water found by the survey.
static func shape(w, e, lakes, share):
 var lock = {}
 # `most` is how solid the survey's land may be before a minor water has to leave it alone.
 var line = func(path, land, most):
  for id in w.trace(path) if path.size() > 1 else [w.nearest(latlon(path[0], w))]:
   if lock.has(id) or not land and share[id] > most: continue
   lock[id] = land
   lakes.erase(id)
   e[id] = maxf(e[id], 0.045) if land else minf(e[id], -0.05)
 var small = w.tiles.size() < 2000
 if w.heritage: w.Heritage.claim(w, e, lakes, lock)
 # Suez and Panama come before everything.
 for k in 2: line.call(BRIDGES[k], true, 2.0)
 for k in STRAITS.size(): line.call(STRAITS[k], false, 0.6 if small and k >= 5 else 2.0)
 for path in BRIDGES: line.call(path, true, 2.0)
 # The inland seas and lakes hold their places too.
 for q in w.EARTH_LAKES:
  var id = w.nearest(latlon(q, w))
  if lock.has(id): continue
  lakes[id] = true
  lock[id] = false
  e[id] = minf(e[id], -0.03)
 for id in lakes: lock[id] = false
 # Islands: land with a moat. Where the grid is too coarse for both the island and its strait, the coast behind gives way,
 # and where even that is held by something above, the island moves to the nearest free water or is left out.
 # Ground already given to a wonder of the islands belongs to whatever island it lies on.
 var given = w.heritage.get("cells", {}).keys().filter(func(id): return lock.get(id, false) and w.heritage.cells[id] in w.Heritage.ISLANDERS)
 for k in ISLANDS.size():
  # Britain and Honshu are too large and too storied to lose a cell to a lesser channel.
  if k == 2: for path in SEAS: line.call(path, false, 0.7 if small else 0.9)
  var row = ISLANDS[k]
  if row[0] == "Galápagos" and w.heritage and 27 in w.heritage.cells.values(): continue
  var most = 2.0 if k < 2 else (0.45 if small else (0.6 if w.tiles.size() < 4000 else 0.8))
  var cells = []
  for p in w.trace(row.slice(1)) if row.size() > 2 else [w.nearest(latlon(row[1], w))]:
   if p in given or fits(w, p, lock, cells + given, share, most): cells.append(p)
  if cells.is_empty():
   var home = latlon(row[1], w)
   var around = w.rings(w.nearest(home), 1).keys()
   around.sort_custom(func(a, b): return w.tiles[a].p.dot(home) > w.tiles[b].p.dot(home))
   for p in around:
    if fits(w, p, lock, cells + given, share, most):
     cells = [p]
     break
  # Whatever the survey itself shows as part of the same island comes along if it touches nothing else.
  for p in cells:
   lakes.erase(p)
   lock[p] = true
   e[p] = maxf(e[p], 0.05)
  for p in cells:
   for a in w.tiles[p].adj:
    if a in cells: continue
    if e[a] > 0.0 and not lock.has(a) and row.size() > 2 and cells.size() < 14 and w.tiles[a].adj.all(func(b): return e[b] < 0.0 or b in cells or lock.get(b, false) == false and w.tiles[b].adj.any(func(c): return c in cells)) and near_spine(w, a, row):
     cells.append(a)
     lock[a] = true
     continue
    lock[a] = lock.get(a, false)
    if not lock[a]: e[a] = minf(e[a], -0.05)
 drain(w, e, lakes)
 return lock

## Lakes give way to land. None may lie against the sea, and a small globe has room for only the greatest of them.
static func drain(w, e, lakes):
 var n = w.tiles.size()
 var cap = 1 if n < 2000 else (2 if n < 4000 else (4 if n < 8000 else 99))
 var keep_ = w.Heritage.kept(w)
 var fill = func(id):
  if id in keep_: return
  lakes.erase(id)
  e[id] = maxf(e[id], 0.05)
 var again = true
 while again:
  again = false
  for id in lakes.keys():
   if id not in keep_ and w.tiles[id].adj.any(func(a): return e[a] <= 0.0 and not lakes.has(a)):
    fill.call(id)
    again = true
 var seen = {}
 var bodies = []
 # The heart of a lake goes last.
 var named = w.EARTH_LAKES.map(func(q): return w.nearest(latlon(q, w)))
 var rank = func(id): return named.find(id) if id in named else 99
 for id in lakes.keys():
  if seen.has(id): continue
  var body = [id]
  seen[id] = true
  for j in body:
   for a in w.tiles[j].adj:
    if lakes.has(a) and not seen.has(a):
     seen[a] = true
     body.append(a)
  bodies.append(body)
 bodies.sort_custom(func(a, b): return a.size() > b.size())
 for k in bodies.size():
  # The Caspian keeps two cells everywhere.
  var keep = maxi(cap, 2) if k == 0 else cap
  if n < 2000 and k >= 4: keep = 0
  bodies[k].sort_custom(func(a, b): return rank.call(a) < rank.call(b))
  for id in bodies[k].slice(keep): fill.call(id)

static func near_spine(w, a, row):
 for k in range(1, row.size()): if w.tiles[a].p.angle_to(latlon(row[k], w)) < w.spacing * 0.95 + 0.02: return true
 return false

## An island cell must be free itself and must not touch ground that belongs to anything else.
static func fits(w, p, lock, own, share, most):
 if lock.has(p): return false
 for a in w.tiles[p].adj:
  if a in own: continue
  if lock.get(a, false) or share[a] > most and not lock.has(a): return false
 return true

## Ranges go up after the coasts are fixed. A pass is open hill country between two walls.
static func raise(w, e, lakes, homes):
 var gaps = {}
 for q in PASSES: gaps[w.nearest(latlon(q, w))] = true
 for path in RANGES:
  var run = 0
  var cells = w.trace(path) if path.size() > 1 else [w.nearest(latlon(path[0], w))]
  for id in cells:
   if e[id] <= 0.0 or lakes.has(id) or homes.has(id) or w.heritage.get("cells", {}).has(id): continue
   var gap = gaps.has(id) or run >= 5
   run = 0 if gap else run + 1
   e[id] = clampf(e[id], 0.12, 0.16) if gap else maxf(e[id], 0.3)

## Climate the survey blurs, then the deposits everyone knows of.
static func settle(w, starts):
 for b in BIOMES:
  var at = latlon(b, w)
  for t in w.tiles:
   if t.water or t.get("natural_id", 0) > 0 or t.kind in ["Mountains", "Volcano"] and not (b[3] == "Desert" and b.size() > 4) or t.bio in ["Ice", "Bog", "Swamp", "Marsh"]: continue
   if t.p.angle_to(at) < deg_to_rad(b[2]) and not (b[3] == "Desert" and b.size() < 5 and (t.river >= 0 or t.adj.any(func(a): return w.tiles[a].river >= 0 and not w.tiles[a].water))): t.bio = b[3]
 # On small globes the richest few of each kind are enough.
 var most = 5 if w.tiles.size() < 2000 else (8 if w.tiles.size() < 4000 else 99)
 var set_ = {}
 for row in DEPOSITS:
  var sea = row[0] in ["Whales", "Pearls", "Fish", "Crabs", "Lobsters", "Dyes", "Sea turtles"]
  for k in range(1, mini(row.size(), most + 1)):
   var at = latlon(row[k], w)
   var id = w.nearest(at)
   var spot = [id] + w.tiles[id].adj
   for j in spot:
    var t = w.tiles[j]
    if set_.has(j) or j in starts or t.get("natural_id", 0) > 0 or t.kind in ["Mountains", "Volcano", "Lake"] or t.water != sea or t.bio in ["Ice", "Sea ice"]: continue
    t.res = row[0]
    set_[j] = true
    break

static func on(w): return w.opts.get("type", "") == "terra"

## Cuts every great river into the grid: one unbroken course from its source to the sea or to an older river.
static func rivers(w, e):
 var few = 24 if w.tiles.size() < 2000 else (44 if w.tiles.size() < 4000 else RIVERS.size())
 var cells = w.heritage.get("cells", {})
 var hosts = {}
 # The rivers that carry a wonder come first and keep exactly to the cells chosen for them.
 for k in w.Heritage.COURSES.get(w.tiles.size(), {}):
  if k not in cells.values(): continue
  var course = w.Heritage.COURSES[w.tiles.size()][k]
  for j in course.size() - 1:
   var t = w.tiles[course[j]]
   if t.water: continue
   t.river = course[j + 1]
   t.flow = maxf(t.flow, 5.0 + j * 1.4)
   e[course[j]] = minf(e[course[j]], 0.2)
   hosts[course[j]] = k
  if k == 25: w.tiles[course[0]].inlet = w.Heritage.LAKES[w.tiles.size()][2]
 for row in RIVERS.slice(0, few):
  if w.Heritage.HOSTED.values().any(func(name): return name == row[0] and w.Heritage.HOSTED.find_key(name) in hosts.values()): continue
  var chain = []
  # On the smallest globe the true Nile would fall into the Red Sea.
  if row[0] == "Nile" and w.tiles.size() < 2000: row = NILE
  for id in w.trace(row.slice(1)):
   # A course that doubles back on a coarse grid is cut short at the loop.
   if id in chain: chain = chain.slice(0, chain.find(id) + 1)
   else: chain.append(id)
  # Shortcut corners, so that the river does not run beside itself.
  var line = []
  var k = 0
  while k < chain.size():
   line.append(chain[k])
   var nxt = k + 1
   for j in range(mini(chain.size() - 1, k + 4), k, -1):
    if chain[j] in w.tiles[chain[k]].adj:
     nxt = j
     break
   k = nxt
  while line and w.tiles[line[0]].water: line.pop_front()
  if line.is_empty(): continue
  # On to the nearest open water if the coast lies further out here than in the world.
  if not w.tiles[line.back()].water and w.tiles[line.back()].river < 0:
   var from = {line.back(): -1}
   var front = [line.back()]
   var mouth = -1
   while front and mouth < 0:
    var step = []
    for i in front:
     for a in w.tiles[i].adj:
      if from.has(a) or a in line: continue
      from[a] = i
      if w.tiles[a].water or w.tiles[a].river >= 0:
       mouth = a
       break
      step.append(a)
     if mouth >= 0: break
    front = step
   var tail = []
   while mouth >= 0 and mouth != line.back():
    tail.push_front(mouth)
    mouth = from[mouth]
   line += tail
  # A source on ground an older river already drains moves down to where this one goes its own way.
  while line.size() > 2 and w.tiles[line[0]].river >= 0 and w.tiles[line[1]].river >= 0: line.pop_front()
  if w.tiles[line[0]].river >= 0: line.pop_front()
  # No other river may cross a wonder. One that would starts below it, or is left out if it ends there.
  for j in range(line.size() - 1, -1, -1):
   if cells.has(line[j]) and not w.tiles[line[j]].water:
    line = line.slice(j + 1)
    break
  if line.size() < 2: continue
  for j in line.size() - 1:
   var a = line[j]
   var b = line[j + 1]
   if w.tiles[a].water: continue
   if w.tiles[a].river >= 0: break
   w.tiles[a].river = b
   w.tiles[a].flow = maxf(w.tiles[a].flow, 3.0 + j * 1.6)
   # Through the ranges it runs in a valley.
   e[a] = minf(e[a], 0.2)
   if w.tiles[b].water and w.tiles[b].kind != "Lake": break
