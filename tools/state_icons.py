"""Draws an icon for every city state into art/states.
The forty-eight of a common world and the seven harbors in space have a drawing each. Those of history carry a charge that
suits them (HISTORY) in a frame, and no two share both."""
import re, sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent

def C(x, y, r):
    return f"M{x-r} {y} a{r} {r} 0 1 0 {2*r} 0 a{r} {r} 0 1 0 {-2*r} 0 "

SEA = "M2 28 Q6 25 10 28 T18 28 T26 28 T30 27 "
# 32 x 32, strokes only.
OWN = {
    "Tyre": "M6 21 Q4 9 15 7 Q27 5 27 16 Q27 24 18 24 Q11 24 11 17 Q11 12 17 12 Q21 12 21 16 Q21 19 17 18 M6 21 L3 29 11 23 M9 10 L5 6 M15 7 V2 M22 8 L25 4",
    "Byblos": "M6 7 Q6 3 10 3 H26 Q22 3 22 7 V25 Q22 29 18 29 H6 Q2 29 2 25 H14 Q14 29 18 29 M6 7 V25 M22 8 H28 Q30 3 26 3 M10 9 H18 M10 14 H18 M10 19 H15",
    "Palmyra": "M16 29 Q14 20 16 11 M16 11 Q10 4 4 11 M16 11 Q22 4 28 11 M16 11 Q9 10 7 18 M16 11 Q23 10 25 18 M16 11 V3 M8 29 H24",
    "Argos": C(16, 16, 13) + "M9.5 23 L16 7 22.5 23 M12 17.5 H20",
    "Dodona": "M7 14 Q7 7 16 7 Q25 7 25 14Z M9 14 Q9 22 16 29 Q23 22 23 14 M16 7 Q16 4 19 2",
    "Bukhara": "M11 29 L13 11 H19 L21 29Z M10 11 V7 H22 V11Z M12 7 Q12 4 16 2 Q20 4 20 7 M12.3 17 H19.7 M11.6 23 H20.4 M8 29 H24",
    "Kish": "M16 29 V4 M10 29 L15 18 8 6 M22 29 L17 18 24 6 M11 19 H21 M8 6 L5 11 M8 6 L13 9 M24 6 L27 11 M24 6 L19 9 M16 4 L13 8 M16 4 L19 8",
    "Great Zimbabwe": "M11 29 V21 Q7 13 11 8 Q13 3 18 3 Q20 3 25 8 L19 9 Q23 15 19 21 V29 M8 21 H22 M7 29 H23 M12 12 L15 18",
    "Rapa Nui": "M9 29 V12 Q9 3 16 3 Q23 3 23 12 V29 M8 11 H24 M16 11 V19 M13.5 19 H18.5 M12.5 24 H19.5 M11.5 14.5 H13 M19 14.5 H20.5 M5 29 H27",
    "Nan Madol": "M5 20 V11 H27 V20 M5 15.5 H27 M12 11 V15.5 M20 15.5 V20 M10 11 V5 H22 V11 M1 24 Q5 21 9 24 T17 24 T25 24 T31 23 M1 29 Q5 26 9 29 T17 29 T25 29 T31 28",
    "Ragusa": "M7 30 V2 M7 4 H28 L23 11.5 28 19 H7 M13 8 V15 H18",
    "Kathmandu": "M3 26 Q3 16 16 16 Q29 16 29 26Z M10 16 V9 H22 V16 M12 9 L16 2 20 9 M13.5 12.5 H14 M18 12.5 H18.5 M1 29.5 H31",
    "Hattusa": "M4 29 V13 Q4 3 16 3 Q28 3 28 13 V29 M11 29 V17 Q11 11 16 11 Q21 11 21 17 V29 M4 18 H11 M21 18 H28 M6 7 L13 13 M26 7 L19 13 M2 29 H30",
    "Caral": "M2 6 Q16 11 30 6 M6 7 V23 M11 8.5 V29 M16 9 V19 M21 8.5 V29 M26 7 V23 M4.5 13 H7.5 M9.5 16 H12.5 M9.5 22 H12.5 M14.5 14 H17.5 M19.5 13 H22.5 M19.5 24 H22.5 M24.5 18 H27.5",
    "Cahokia": "M2 28 H30 L25 20 H7Z M9 20 L11 14 H21 L23 20 M13 14 V10 H19 V14 M10 10 L16 4 22 10Z",
    "Armagh": "M16 2 V30 M7 12 H25 M11 30 H21 M14 2 H18 M7 10 V14 M25 10 V14 " + C(16, 12, 5.5),
    "Beirut": "M16 29 V24 M16 3 Q13 8 9 10 H23 Q19 8 16 3Z M16 10 Q12 15 6 17 H26 Q20 15 16 10Z M16 17 Q11 22 3 24 H29 Q21 22 16 17Z M12 29 H20",
    "Doha": "M3 17 Q5 4 16 4 Q27 4 29 17 M3 17 Q16 24 29 17 M3 17 Q6 28 16 28 Q26 28 29 17 " + C(16, 14, 3.6),
    "Durban": "M9 19 Q13 7 22 4 Q19 13 25 19 M1 21 Q5 17 9 21 T17 21 T25 21 T31 20 " + SEA,
    "Havana": C(9, 9, 6) + C(23, 9, 6) + "M12 14.5 L20 29 M20 14.5 L12 29 M3.5 9 H14.5 M17.5 9 H28.5",
    "Kuala Lumpur": "M6 29 V11 L9.5 3 13 11 V29 M19 29 V11 L22.5 3 26 11 V29 M13 16 H19 M13 19 H19 M6 11 H13 M19 11 H26 M3 29 H29",
    "La Paz": "M1 28 L9 13 13 19 19 8 24 17 26 14 31 28Z M15.5 14 L19 16.5 22 13.5 " + C(8, 6, 3),
    "Nassau": "M8 12 Q8 2 16 2 Q24 2 24 12 Q24 16 21 17 V21 H11 V17 Q8 16 8 12Z M4 21 L28 30 M28 21 L4 30 " + C(12.5, 11.5, 1.4) + C(19.5, 11.5, 1.4),
    "Algiers": "M4 3 Q26 5 26 22 L21 25 Q21 12 4 3Z M17 23 L28 28 M23 25.5 L21 31",
    "Valletta": "M16 16 L10 2 16 6 22 2Z M16 16 L30 10 26 16 30 22Z M16 16 L22 30 16 26 10 30Z M16 16 L2 22 6 16 2 10Z",
    "Geneva": C(16, 18, 11) + "M16 18 V11 M16 18 L21 21 M16 7 V3 M12.5 3 H19.5 M24.5 9.5 L27 7",
    "Singapore": "M16 3 L20 6 25 6 26 11 30 15 26 20 25 26 19 26 16 30 13 26 7 26 6 20 2 15 6 11 7 6 12 6Z M10 13 H13 M19 13 H22 M14 17 H18 L16 19.5Z M16 19.5 V21 Q13 24 11 21 M16 21 Q19 24 21 21",
    "Zanzibar": "M16 30 V13 M16 15 L10 10 M16 15 L22 10 M12 7 Q16 1 20 7 Q20 12 16 12 Q12 12 12 7Z M16 23 Q7 23 5 16 Q13 15 16 23Z M16 26 Q25 26 27 19 Q19 18 16 26Z",
    "Maragheh": C(16, 18, 11.5) + C(16, 18, 5) + "M16 6.5 V3 M13 3 H19 M9 27 L23 9 M4.5 18 H11 M21 18 H27.5",
    "Venice": "M2 11 Q4 21 12 21 H21 Q28 21 28 9 H31 M11 21 L13 16 H19 L20 21 M9 21 L5 3 " + SEA,
    "Lhasa": "M16 3 L29 16 16 29 3 16Z M10 10 H22 V22 H10Z M10 16 H22 M16 10 V22",
    "Tiwanaku": "M3 29 V5 H29 V29 H21 V17 H11 V29Z M3 12 H29 M7 8.5 H10 M22 8.5 H25 " + C(16, 8.5, 1.7),
    "Reykjavik": "M16 22 V9 M16 10 Q10 9 10 3 M16 10 Q22 9 22 3 M16 15 Q6 15 5 8 M16 15 Q26 15 27 8 M5 28 Q8 22 16 22 Q24 22 27 28 M1 28 H31",
    "Panama": "M2 21 Q8 19 9 15 Q10 6 14 7 Q16 9 18 7 Q22 6 23 15 Q24 19 30 21 Q24 27 16 27 Q8 27 2 21Z M9 16 Q16 20 23 16",
    "Malacca": "M2 16 Q4 5 16 5 Q28 5 30 16 Q25 12 21 16 Q18 12 16 16 Q14 12 11 16 Q7 12 2 16Z M16 5 V2 M16 16 V26 Q16 30 20 29",
    "Muscat": "M7 19 H25 Q24 26 16 26 Q8 26 7 19Z M12 25.5 L10 30 H22 L20 25.5 M12 15 Q8 11 12 8 Q16 5 12 2 M20 15 Q17 12 20 9 Q23 6 20 3",
    "Petra": "M12 3 H20 M13 3 V9 Q5 12 5 19 Q5 29 16 29 Q27 29 27 19 Q27 12 19 9 V3 M13 5 Q5 4 7 13 M19 5 Q27 4 25 13 M5.5 18 H26.5",
    "Hong Kong": "M3 22 H29 L25 28 H7Z M17 22 V2 M17 4 Q28 7 27 18 H17 M13 8 Q6 11 6 18 H13Z M17 9 H25 M17 13.5 H27",
    "Timbuktu": "M7 29 L10 11 Q16 -1 22 11 L25 29Z M4 14 H12 M20 14 H28 M3 21 H11 M21 21 H29 M14 29 V25 Q16 22 18 25 V29",
    "Mogadishu": "M5 2 V30 M27 2 V30 M3 6 H29 M3 26 H29 M11 6 V26 M16 6 V26 M21 6 V26 M8 18 H24 M8 22 H24",
    "Novgorod": "M16 4 Q8 5 8 15 Q8 20 4 23 H28 Q24 20 24 15 Q24 5 16 4Z M16 4 V1 M13 26 Q16 31 19 26 M8 16 H24",
    "Riga": "M16 2 Q27 14 27 20 Q27 30 16 30 Q5 30 5 20 Q5 14 16 2Z M16 14 V25 M11 15 L16 19 21 15 M11 24 L16 19 21 24",
    "Vilnius": "M10 21 V8 H13 V11 H15 M22 21 V8 H19 V11 H15 M10 15 H22 M2 29 Q7 20 16 21 Q25 20 30 29Z M16 11 V2 L22 4 16 6",
    "Monaco": "M16 2 Q30 13 27 20 Q23 26 17.5 20 Q17.5 27 21 30 H11 Q14.5 27 14.5 20 Q9 26 5 20 Q2 13 16 2Z",
    "Santiago": C(9, 13, 3.2) + C(16, 13, 3.2) + C(23, 13, 3.2) + C(12.5, 19.5, 3.2) + C(19.5, 19.5, 3.2) + C(16, 26, 3.2) + "M16 9 V3 M16 6 Q22 0 28 5 Q22 9 16 6",
    "Benin City": "M9 13 Q9 3 16 3 Q23 3 23 13 Q23 21 16 23 Q9 21 9 13Z M6 23 H26 V29 H6Z M12 12 H14 M18 12 H20 M16 12 V16 M13.5 19 H18.5 M6 7 V18 M26 7 V18 M12.5 23 V29 M19.5 23 V29",
    "Yerevan": C(16, 18, 11) + "M12.5 7.5 L10 2 16 5 22 2 19.5 7.5 M16 12 V24 M11 15 V21 M21 15 V21",
    "Apia": "M2 14 Q5 21 16 21 Q27 21 30 14 M9 20 V27 M23 20 V27 M4 27 H28 M16 21 V2 Q28 9 16 17",
    "Threeways": "M16 17 V3 M11 8 L16 3 21 8 M16 17 L5 26 M5 19 V26 H12 M16 17 L27 26 M20 26 H27 V19",
    "Lantern Rock": "M9 11 H23 L25 25 H7Z M12 11 V7 H20 V11 M16 7 V2 M16 22 Q12 19 16 14 Q20 19 16 22Z M5 29 H27",
    "Oss Anchorage": C(16, 16, 14) + "M16 10 V25 M11 13 H21 M8 18 Q9 25 16 25 Q23 25 24 18 " + C(16, 8, 2),
    "Quiet Harbor": "M20 2 Q8 4 8 13 Q8 22 21 22 Q11 14 20 2Z M24 7 V11 M22 9 H26 " + SEA,
    "Mirrormoor": "M3 23 H29 M16 23 V11 M16 13 Q7 13 6 4 Q15 4 16 13Z M16 17 Q25 17 26 8 Q17 8 16 17Z M7 27 H25 M11 31 H21",
    "Tollgate": "M5 30 V4 M27 30 V4 M2 8 H30 M5 14 H27 M16 17 L18 21.5 H23 L19 24.5 20.5 29 16 26 11.5 29 13 24.5 9 21.5 H14Z",
    "Saint Ember": "M16 1 V21 M11 17 H21 M16 21 V26 M8 29 Q1 20 8 10 Q9 16 11 12 M24 29 Q31 20 24 10 Q23 16 21 12 M11 30 H21",
}
# Charges, bold enough to be read at a third of the size.
CHARGE = {
    "horse": "M8 30 V22 Q8 8 18 6 L20 2 23 7 Q29 14 28 19 L23 20 18 16 Q18 22 23 30 M8 14 L3 18",
    "yurt": "M3 29 V16 H29 V29Z M3 16 Q8 7 16 5 Q24 7 29 16 M13 29 V21 H19 V29 M16 5 V2",
    "bow": "M9 2 Q27 7 27 16 Q27 25 9 30 M9 2 V30 M2 16 H29 M24 11 L29 16 24 21",
    "stag": "M11 18 L16 30 21 18Z M12 18 Q4 15 5 3 M20 18 Q28 15 27 3 M5 9 L11 10 M27 9 L21 10",
    "paw": "M8 24 Q8 16 16 16 Q24 16 24 24 Q24 29 16 27 Q8 29 8 24Z " + C(5, 14, 2.4) + C(12, 7, 2.6) + C(20, 7, 2.6) + C(27, 14, 2.4),
    "camel": "M4 30 V20 Q5 10 10 16 Q14 6 18 16 Q21 20 24 14 V7 H30 V11 H27 V18 Q26 24 20 24 V30 M4 23 H20",
    "bull": "M2 5 Q3 13 10 12 H22 Q29 13 30 5 M10 12 L12 26 Q16 31 20 26 L22 12 M13 24 H19",
    "elephant": "M6 13 Q6 3 16 3 Q26 3 26 13 Q26 19 20 19 V26 Q20 31 14 29 M12 18 V24 M6 13 Q6 19 12 18 M20 8 Q14 12 20 17 M12 10 H12.1",
    "lion": C(16, 16, 13) + "M11 12 H13 M19 12 H21 M13 17 H19 L16 20Z M16 20 V22 M11 22 Q14 25 16 22 Q18 25 21 22",
    "eagle": "M16 30 L12 20 Q3 20 2 6 Q9 12 14 11 L13 6 16 3 20 6 18 11 Q23 12 30 6 Q29 20 20 20Z",
    "fish": "M2 16 Q12 4 23 16 Q12 28 2 16Z M23 16 L30 9 V23Z M8 15 H8.1",
    "snake": "M27 5 Q18 1 17 8 Q17 13 22 14 Q29 17 24 23 Q17 29 6 26 Q2 24 5 20 Q9 18 11 21 M27 5 L30 8",
    "turtle": "M7 18 Q7 7 16 7 Q25 7 25 18Z M25 16 H29 V11 M9 18 L7 24 M23 18 L25 24 M16 7 V18 M7 16 L3 19",
    "crescent": "M22 3 Q7 3 6 16 Q7 29 22 29 Q13 24 13 16 Q13 8 22 3Z",
    "star": "M16 2 L20 12 H30 L22 19 25 29 16 23 7 29 10 19 2 12 H12Z",
    "sun": C(16, 16, 6.5) + "M16 1 V5 M16 27 V31 M1 16 H5 M27 16 H31 M5.5 5.5 L8.5 8.5 M23.5 23.5 L26.5 26.5 M26.5 5.5 L23.5 8.5 M8.5 23.5 L5.5 26.5",
    "cross": "M12 2 H20 V11 H29 V19 H20 V30 H12 V19 H3 V11 H12Z",
    "lotus": "M16 26 Q8 16 16 4 Q24 16 16 26Z M16 26 Q4 25 5 11 Q11 12 13 17 M16 26 Q28 25 27 11 Q21 12 19 17",
    "rose": C(16, 16, 4) + C(16, 7, 4.6) + C(24.5, 13, 4.6) + C(21.5, 23.5, 4.6) + C(10.5, 23.5, 4.6) + C(7.5, 13, 4.6),
    "tree": "M16 30 V16 M16 21 L22 16 M8 18 Q1 14 6 9 Q8 2 16 3 Q24 2 26 9 Q31 14 24 18Z M10 30 H22",
    "palm": "M16 30 Q14 20 16 11 Q9 4 3 12 M16 11 Q23 4 29 12 M16 11 Q9 12 8 20 M16 11 Q23 12 24 20",
    "wheat": "M16 30 V4 M16 14 Q9 13 8 6 Q15 7 16 14 M16 14 Q23 13 24 6 Q17 7 16 14 M16 24 Q9 23 8 16 Q15 17 16 24 M16 24 Q23 23 24 16 Q17 17 16 24",
    "rice": "M12 30 Q12 12 20 5 Q28 2 29 12 M20 5 L16 10 M24 4 L22 11 M28 8 L25 14 M12 30 Q10 18 3 14",
    "maize": "M11 22 V10 Q11 2 16 2 Q21 2 21 10 V22 M11 9 H21 M11 15 H21 M16 30 Q5 29 5 14 Q12 18 16 30 Q20 18 27 14 Q27 29 16 30Z",
    "olive": "M4 28 Q18 22 27 4 M13 23 Q8 17 11 12 Q16 16 13 23 M20 15 Q15 9 19 4 Q23 9 20 15 M17 20 Q24 21 28 16 Q22 13 17 20",
    "spice": "M16 30 V4 M16 24 Q8 24 6 18 M16 18 Q24 18 26 12 M16 12 Q9 12 8 6 " + C(5, 15, 2.6) + C(27, 9, 2.6) + C(16, 4, 2.6),
    "mountain": "M1 28 L12 6 19 19 23 13 31 28Z M8 14 L12 17 15.5 12.5",
    "wave": "M2 26 Q4 6 18 6 Q28 7 27 16 Q21 11 17 16 Q15 24 30 26Z",
    "ship": "M3 21 H29 L24 29 H8Z M16 21 V3 M7 6 H25 Q22 11 25 16 H7 Q10 11 7 6Z",
    "dhow": "M3 22 H29 L24 29 H9Z M12 22 V9 M7 14 L25 2 Q27 12 21 18 H12",
    "canoe": "M1 13 Q6 23 16 23 Q26 23 31 13 M8 21 V29 M24 21 V29 M4 29 H28 M20 3 L12 18",
    "anchor": C(16, 5, 3) + "M16 8 V29 M9 13 H23 M3 19 Q5 29 16 29 Q27 29 29 19",
    "trident": "M16 30 V2 M5 4 V11 Q6 18 16 18 Q26 18 27 11 V4 M11 24 H21",
    "sword": "M16 2 L19 6 V20 H13 V6Z M8 20 H24 M16 20 V30",
    "axe": "M10 30 L18 3 M16 8 Q24 2 29 8 Q28 17 21 20 Q19 14 14.5 14",
    "spears": "M5 30 L25 6 M27 30 L7 6 M21 4 L28 3 27 10 M11 4 L4 3 5 10",
    "helmet": "M6 29 V15 Q6 6 16 6 Q26 6 26 15 V29 H20 V19 H12 V29Z M16 6 V1 Q26 1 29 9",
    "drum": "M5 9 Q5 4 16 4 Q27 4 27 9 Q27 14 16 14 Q5 14 5 9Z M5 9 L9 20 6 29 H26 L23 20 27 9 M9 20 H23",
    "mask": "M5 4 H27 V15 Q26 27 16 30 Q6 27 5 15Z M10 12 H13 M19 12 H22 M16 12 V18 M12 23 H20",
    "bell": "M16 4 Q8 5 8 16 L4 24 H28 L24 16 Q24 5 16 4Z M12 28 H20",
    "book": "M16 7 Q9 2 2 5 V26 Q9 23 16 28 Q23 23 30 26 V5 Q23 2 16 7Z M16 7 V28",
    "scales": "M16 3 V28 M10 28 H22 M4 8 H28 M4 8 L0 19 H8Z M28 8 L24 19 H32Z",
    "coin": C(16, 16, 13) + "M11 11 H21 V21 H11Z",
    "key": C(16, 9, 6.5) + "M16 15.5 V30 M16 23 H23 M16 29 H22",
    "crown": "M4 26 V8 L11 16 16 5 21 16 28 8 V26Z M4 21 H28",
    "tower": "M9 30 V12 H6 V4 H11 V7 H21 V4 H26 V12 H23 V30Z M14 30 V22 H18 V30",
    "gate": "M3 30 V6 H29 V30 M10 30 V19 Q10 12 16 12 Q22 12 22 19 V30 M3 6 V2 M12 6 V2 M20 6 V2 M29 6 V2",
    "pagoda": "M16 1 V5 M8 10 L16 5 24 10Z M11 10 V15 M21 10 V15 M4 19 L10 15 H22 L28 19Z M8 19 V29 M24 19 V29 M3 29 H29",
    "stupa": "M3 28 H29 M5 28 Q4 13 16 13 Q28 13 27 28 M12 13 V8 H20 V13 M16 8 V1",
    "dome": "M4 30 V20 H28 V30Z M6 20 Q4 9 16 5 Q28 9 26 20 M16 5 V1 M13 30 V25 H19 V30",
    "cube": "M4 9 L16 3 28 9 V24 L16 30 4 24Z M4 9 L16 15 28 9 M16 15 V30",
    "longhouse": "M2 17 L8 7 H24 L30 17Z M5 17 V24 H27 V17 M8 24 V30 M16 24 V30 M24 24 V30",
    "hammer": "M7 5 H22 L27 12 H7Z M14 12 V30 M18 12 V30 M14 30 H18",
    "pick": "M2 12 Q16 0 30 12 M16 6 V30",
    "ram": "M10 15 Q1 18 2 9 Q5 2 11 7 M22 15 Q31 18 30 9 Q27 2 21 7 M11 7 Q16 4 21 7 L22 16 Q21 28 16 29 Q11 28 10 16Z",
    "gem": "M9 5 H23 L30 13 16 29 2 13Z M2 13 H30 M9 5 L16 29 M23 5 L16 29",
    "pot": "M11 3 H21 M12 3 Q13 8 8 11 Q3 16 5 22 Q8 29 16 29 Q24 29 27 22 Q29 16 24 11 Q19 8 20 3 M5 18 H27",
    "ding": "M5 11 H27 V20 H5Z M9 11 V4 H13 V11 M19 11 V4 H23 V11 M8 20 V30 M24 20 V30",
    "jade": C(16, 16, 13.5) + C(16, 16, 5),
    "feather": "M5 30 L14 18 Q8 6 26 2 Q30 18 14 18 M14 18 L22 8",
    "flame": "M16 30 Q4 28 6 17 Q8 13 11 14 Q9 6 18 2 Q17 8 22 12 Q29 20 24 27 Q21 30 16 30Z",
    "wheel": C(16, 16, 13.5) + "M16 2.5 V29.5 M2.5 16 H29.5 M6.5 6.5 L25.5 25.5 M25.5 6.5 L6.5 25.5",
    "triskele": "M16 17 Q9 15 11 8 Q16 1 22 7 M16 17 Q21 12 26 17 Q29 25 20 27 M16 17 Q17 24 11 26 Q3 25 5 17",
    "harp": "M6 30 V4 Q14 10 24 5 Q28 7 27 12 Q22 26 6 30 M12 8 V26 M18 8 V21",
    "temple": "M2 13 L16 3 30 13Z M6 13 V26 M13 13 V26 M19 13 V26 M26 13 V26 M2 29 H30",
    "spire": "M6 30 L9 17 Q10 6 16 2 Q22 6 23 17 L26 30Z M9 17 H23 M10 11 H22 M14 30 V24 H18 V30",
    "mill": "M11 30 L13 15 H19 L21 30Z M16 13 L5 3 M16 13 L27 3 M16 13 L5 21 M16 13 L27 21",
}
HISTORY = {
    "horse": "Asmaka; Xianbei; Naiman; Nogai; Former Liang; Alans", "yurt": "Merkits; Kerait; White Horde; Tuyuhun; Moghuls",
    "bow": "Donghu; Tatars; Kidarites; Shawnee; Kinda", "stag": "Magyars; Picts; Thuringians; Buyeo; Kamarupa", "paw": "Jurchens; Sibir; Smolensk; Bavarians",
    "camel": "Qedar; Trarza; Tayma; Agadez; Sogdians; Zawila", "bull": "Kitara; Bunyoro; Sakalava; Moldavia; Wadai", "elephant": "Gondwana; Lan Xang; Gajapati; Jolof; Kedah",
    "lion": "Bavaria; Sennar; Flanders; Hesse; Kandy", "eagle": "Rome; Creek; Alodia; Shirvan", "fish": "Shilluk; Po-ni; Olbia; Lozi; Jenne-jeno",
    "snake": "Ardiaei; Spiro; Etowah; Luang Prabang", "turtle": "Wendat; Jamaica; Kutai", "crescent": "Fez; Aceh; Harar; Sulu; Ifat; Riyadh", "star": "Tahert; Futa Jallon; Monrovia; Maynila",
    "sun": "Natchez; Gao; Valabhi; Mewar; Zhangzhung", "cross": "Najran; Trebizond; Santo Domingo; Lazica; Ghassan", "lotus": "Kadamba; Haripunjaya; Pegu; Kashmir; Bali",
    "rose": "Rhodes; Sunda; Darfur; Tarnovo", "tree": "Britons; Lakhnauti; Libreville; Kantoli; Ahom", "palm": "Fezzan; Palmares; Medina; Yathrib; Bahrain",
    "wheat": "Lagash; Chernihiv; Takrur; Bucharest", "rice": "Jiaozhi; Pagaruyung; Samhan; Dvaravati", "maize": "Coosa; Choctaw; Managua; Ovimbundu", "olive": "Emporion; Zaragoza; Bithynia; Freetown",
    "spice": "Barus; Calicut; Kotte; Hadramawt; Travancore; Muziris", "mountain": "Guge; Ladakh; Gorkha; Nepal; Quito; Tairona", "wave": "Aden; Frisians; Ryukyu; Montevideo; Brunei",
    "ship": "Massalia; Barcelona; Lepcis; Panormus", "dhow": "Mombasa; Pate; Zeila; Rhapta; Mahilaka; Hormuz", "canoe": "Teke; Tondo; Butuan; Powhatan; Gowa; Kwararafa",
    "anchor": "Cape Town; Goa; Johor; Pasai", "trident": "Halych; Vengi; Madurai; Pontus", "sword": "Diriyah; Croats; Serbs; Ziyarids; Punjab", "axe": "Antes; Shimao; Don Cossacks",
    "spears": "Kazembe; Ndebele; Rozvi", "helmet": "Troy; Galatia; Baekje", "drum": "Dian; Bono; Kaabu", "mask": "Igbo-Ukwu; Kuba; Shu; Kongo", "bell": "Zhongshan; Rostov",
    "book": "Taxila; Mansura; Jaunpur; Videha; Song; Bidar", "scales": "Aleppo; Dilmun; Thatta", "coin": "Sijilmasa; Gujarat; Taras; Western Satraps; Kano; Suyab",
    "key": "Kabul; Daulatabad; Loulan", "crown": "Kakatiya; Malwa; Bikaner; Gojoseon", "tower": "Khiva; Wallachia; Astrakhan", "gate": "Wilusa; Kashgar; Gwalior",
    "pagoda": "Wu; Gaochang; Qocho", "stupa": "Gandhara; Kucha; Tsongkha", "dome": "Kalat; Multan; Mysore", "cube": "Mecca; Qarmatians", "longhouse": "Sarawak; Cherokee",
    "hammer": "Noricum; Mosul", "pick": "Pretoria; Khami", "ram": "Colchis; Murong", "gem": "Bloemfontein; Pandya", "pot": "Pukara; Paquime; Zuni", "ding": "Panlongcheng", "jade": "Yarkand; Yue; Khotan",
    "feather": "Guatemala", "flame": "Atropatene; Sistan", "wheel": "Vatsa; Volga Bulgars", "triskele": "Bretons; Tara", "harp": "Dublin", "temple": "Kition; Lihyan", "spire": "Chandela", "mill": "New Amsterdam",
}
# [outline, middle of the charge, its size]
FRAMES = [
    ["M3 3 H29 V16 Q28 26 16 31 Q4 26 3 16Z", 15, 0.56], [C(16, 16, 14.8), 16, 0.6], ["M3 2 H29 V31 L16 25.5 3 31Z", 13.5, 0.58],
    ["M16 1 L30 8.5 V23.5 L16 31 2 23.5 V8.5Z", 16, 0.58], ["M3 30.5 V13 Q4 1.5 16 1.5 Q28 1.5 29 13 V30.5Z", 17, 0.6], ["M2 2 H30 V30 H2Z", 16, 0.66]]

def line(d, width=1.8, more=""):
    return f'<path {more}d="{d.strip()}" stroke="white" stroke-width="{width:.3g}" stroke-linejoin="round" stroke-linecap="round" fill="none"/>'

def slug(n): return re.sub(r"[^a-z]+", "_", n.lower()).strip("_")

towns = re.findall(r'"([^"]+)"', (root / "src/archetypes.gd").read_text().split("const TOWNS = {")[1].split("}")[0])[1::2]
towns = [n for v in towns for n in v.split("; ")]
drawn = {n: line(d) for n, d in OWN.items()}
turn = 0
for kind, names in HISTORY.items():
    for j, n in enumerate(names.split("; ")):
        assert n not in drawn and j < len(FRAMES), n
        edge, y, size = FRAMES[(turn + j) % len(FRAMES)]
        drawn[n] = line(edge, 1.6) + line(CHARGE[kind], 1.7 / size, f'transform="translate({16 - 16 * size:.2f} {y - 16 * size:.2f}) scale({size})" ')
    turn += 1
lost = [n for n in towns if n not in drawn] + [n for n in drawn if n not in towns]
if lost: sys.exit("No match: " + ", ".join(lost))
out = root / "art/states"
out.mkdir(exist_ok=True)
for n, d in drawn.items():
    (out / f"{slug(n)}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 32 32">{d}</svg>')
assert len({slug(n) for n in drawn}) == len(set(drawn.values())) == len(drawn)
print(len(drawn), "icons,", len(CHARGE.keys() - HISTORY.keys()), "charges unused")
