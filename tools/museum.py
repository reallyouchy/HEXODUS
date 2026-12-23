"""Photographs of real great works, all in the public domain, cropped to the piece and saved for the game.
Run from the project root: python3 tools/museum.py <folder of downloads> [name ...]   (downloads what is missing)"""
import sys, os, subprocess, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
MET = 'https://storage.googleapis.com/gcs-public-data--met/%s/0.jpg'   # The Met's open access pictures (CC0)
def slug(name):
    for a, b in ('āa', 'ṣs', 'üu', 'ée'): name = name.lower().replace(a, b)
    return re.sub('[^a-z0-9_]', '', name.replace(' ', '_').replace('-', '_'))
# name: [source, crop as left, top, right, bottom fractions]
WORKS = {
"The Great Wave": [MET % 45434, (0, 0, 1, 1)], "Young Woman with a Water Pitcher": [MET % 437881, (.018, .012, .985, .985)],
"Aristotle with a Bust of Homer": [MET % 437394, (.014, .012, .986, .986)], "Bridge over a Pond of Water Lilies": [MET % 437127, (.006, .006, .994, .992)],
"Wheat Field with Cypresses": [MET % 436535, (.018, .018, .984, .982)], "Antioch chalice": [MET % 468346, (.04, .1, .96, .94)],
"Blue Qur'an": [MET % 454662, (0, 0, 1, 1)], "Cloisters Cross": [MET % 470305, (.14, .03, .88, .97)], "Marble harp player": [MET % 254587, (.1, .17, .9, .9)],
"William the hippopotamus": [MET % 544227, (.03, .24, .97, .8)], "Monteleone chariot": [MET % 247020, (.08, .12, .98, .96)], "Panathenaic amphora": [MET % 248902, (.05, .03, .95, .97)],
"Astrolabe of Umar ibn Yusuf": [MET % 444408, (.1, .09, .92, .91)], "Mask of Queen Idia": [MET % 318622, (.12, .08, .88, .92)]}
def main(folder, *names):
    for name in names or WORKS:
        url, box = WORKS[name]; f = os.path.join(folder, slug(name) + os.path.splitext(url)[1].lower())
        if not os.path.exists(f): subprocess.run(['curl', '-sfL', '-m', '90', '-o', f, url], check=True)
        m = Image.open(f).convert('RGB'); w, h = m.size; m = m.crop((int(box[0] * w), int(box[1] * h), int(box[2] * w), int(box[3] * h)))
        m.thumbnail((1000, 800), Image.LANCZOS); m.save('art/works/%s.webp' % slug(name), quality=84); print(slug(name), m.size)
if __name__ == '__main__': main(*sys.argv[1:])
