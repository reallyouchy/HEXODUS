"""The painted icons of the bars and menus: art/icons/color/. Each has the name of a line icon, which stays in use where
an icon takes the colour of a people or stands on a gold button (src/ui.gd, painted)."""
from pathlib import Path
out = Path('art/icons/color'); out.mkdir(exist_ok=True)
# Shades every icon can fill with: name -> (light, dark), lit from the top.
G = dict(gold=('ffe9a0','d9952a'), deep=('e8ab3c','9a5c14'), steel=('f3f8fb','8fa3b3'), iron=('9fb0bf','55677a'), wood=('c98a52','7d4a26'), stone=('eceae0','a7a596'),
 marble=('ffffff','cfc6b2'), leaf=('b8ec6a','4f9a36'), pine=('5fbf62','23683c'), sea=('7fd8ff','2673c9'), navy=('5a86d8','27407f'), red=('ff8d6e','c23a2c'), wine=('d9668a','7f2247'),
 violet=('c3a2ff','6a45c4'), paper=('fffaf0','e3d3ad'), fire=('ffd75e','f0632a'), teal=('86f0dc','1f9486'), soil=('a8734a','5f3a22'), skin=('ffe0bd','d79f70'), night=('4a5a7a','1f2a44'), sand=('f6d99a','c99a52'))
EDGE = '#0b2226'
def g(k): return f'url(#{k})'
def p(d, f, more=''): return f'<path d="{d}" fill="{g(f) if f in G else f}" {more}/>'
def c(x, y, r, f, more=''): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{g(f) if f in G else f}" {more}/>'
def l(d, col, w=1.4, more=''): return f'<path d="{d}" stroke="{g(col) if col in G else col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" fill="none" {more}/>'
def save(name, *parts):
    body = ''.join(parts)
    defs = ''.join(f'<linearGradient id="{k}" gradientUnits="userSpaceOnUse" x1="10" y1="3" x2="20" y2="30"><stop offset="0" stop-color="#{a}"/><stop offset="1" stop-color="#{b}"/></linearGradient>' for k, (a, b) in G.items() if f'#{k})' in body)
    (out / f'{name}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32"><defs>{defs}</defs>{body}</svg>')
S = f'stroke="{EDGE}" stroke-width="1.1" stroke-linejoin="round" stroke-linecap="round"'
W = 'stroke="#ffffff" stroke-opacity=".7" stroke-width="1.1" stroke-linecap="round" stroke-linejoin="round"'

save('Knowledge', p('M2 8 Q9 5 16 9 Q23 5 30 8 V27 Q23 24 16 28 Q9 24 2 27Z','navy',S), p('M4 6.500 Q10 3.500 16 8 V25.500 Q10 21.500 4 24.500Z','paper',S), p('M28 6.500 Q22 3.500 16 8 V25.500 Q22 21.500 28 24.500Z','paper',S), l('M7 10.500 Q10 9.500 13 11.500 M7 14.500 Q10 13.500 13 15.500 M7 18.500 Q10 17.500 13 19.500 M19 15.500 Q22 13.500 25 14.500 M19 19.500 Q22 17.500 25 18.500','#8d7a58',1.2), p('M20 5.300 L24 5.200 V13 L22 11.300 20 13Z','red'))
save('Culture', p('M7 4 Q1 10 5 18 Q8 24 16 24 Q24 24 27 18 Q31 10 25 4 L22.500 6.500 Q25.500 11 23 16 Q21 20 16 20 Q11 20 9 16 Q6.500 11 9.500 6.500Z','gold',S), p('M6.500 8 H25.500 V10.800 H6.500Z','deep',S), l('M12 11 V20 M16 11 V20.500 M20 11 V20','#fff6d8',1.1), p('M14 24 H18 L20 28 H12Z','deep',S), p('M9 27.500 H23 V30 H9Z','gold',S))
save('Religion', ''.join(p('M16 1 L18.200 7.500 H13.800Z','gold',f'{S} transform="rotate({k*45} 16 16)"') for k in range(8)), c(16,16,8.2,'fire',S), c(16,16,5.4,'#fff3c4'), p('M16 11.500 Q20 15.500 18.300 18.500 Q16 21.500 13.700 18.500 Q12 15.500 16 11.500Z','fire'))
save('Economy', p('M14.800 5 H17.200 V26 H14.800Z','deep',S), p('M4 8.500 Q16 5 28 8.500 L27.500 11 Q16 7.800 4.500 11Z','gold',S), c(16,5,2.6,'gold',S), l('M6.500 10 L2.500 18.500 M6.500 10 L10.500 18.500 M25.500 10 L21.500 18.500 M25.500 10 L29.500 18.500','#e9c987',1), p('M1.500 18.500 H11.500 Q10.500 23.500 6.500 23.500 Q2.500 23.500 1.500 18.500Z','gold',S), p('M20.500 18.500 H30.500 Q29.500 23.500 25.500 23.500 Q21.500 23.500 20.500 18.500Z','gold',S), c(6.5,16.500,2.1,'fire'), c(25.5,16.500,2.1,'leaf'), p('M9 26 H23 L25 29.500 H7Z','deep',S))
save('Government', p('M2 12.500 L16 2.500 30 12.500 V14.500 H2Z','marble',S), p('M7.500 11.500 L16 5.600 24.500 11.500Z','red'), *[p(f'M{x} 15 H{x+3.4} V25 H{x}Z','marble',S) for x in (4.3,10.8,17.8,24.3)], p('M3 25 H29 V27.300 H3Z','stone',S), p('M1.500 27.300 H30.500 V30 H1.500Z','marble',S))
save('Diplomacy', p('M15 30 Q3 27 2.500 12 Q6 13 7 17 Q7 23 15 27Z','pine',S), p('M17 30 Q29 27 29.500 12 Q26 13 25 17 Q25 23 17 27Z','pine',S), l('M3.500 14 Q5 23 13 27.500 M28.500 14 Q27 23 19 27.500','#c9f29a',.9), c(16,13,10,'sea',S), p('M10 6.500 Q15 3.500 18 6 Q16 9 13 9.500 Q12 13 9 12.500 Q7 10 10 6.500Z M18 12 Q23 9.500 25 13 Q24 18 20 20.500 Q17 17 18 12Z M9 16 Q12 15 13 18 Q12 20.500 11 20.500 Q9 18.500 9 16Z','leaf'), l('M9.500 8.500 Q11.500 5.500 14.500 4.800','#ffffff',1.2,'stroke-opacity=".7"'))
save('Space', l('M4 21.500 Q0 26.500 9 23.500 Q18 20.500 25.500 14.500','sand',3), c(16,16,9,'violet',S), p('M7.500 13 Q15 16.500 24.500 13 L25 16 Q16 20 7 16.500Z','#e8b7ff','fill-opacity=".5"'), p('M9 21.500 Q16 23.500 23 21.500 Q20 25 16 25 Q12 25 9 21.500Z','#3b2390','fill-opacity=".45"'), l('M7 24.200 Q17 20.500 25.500 14.500 Q32.500 8 25.500 9.500','sand',2.4), l('M10 11.500 Q12 8.800 15 8.500','#ffffff',1.2,'stroke-opacity=".7"'), p('M27 2 L27.900 4.600 30.500 5.500 27.900 6.400 27 9 26.100 6.400 23.500 5.500 26.100 4.600Z','#fff3c4'), c(4,6,1,'#fff3c4'))
save('Environment', p('M3 27 Q16 20 29 27 L27 30 H5Z','soil',S), l('M16 25 V14','pine',2.6), p('M16 18 Q5 18.500 3.500 7 Q15 7 16 18Z','leaf',S), p('M16 14.500 Q16.500 3.500 28.500 2.500 Q29 14 16 14.500Z','leaf',S), l('M6.500 9.500 Q11 11.500 14.500 16.500 M25.500 5 Q20.500 7.500 17.800 12.500','#f0ffd0',1))
save('Legends', p('M7 5 Q1 13 5.500 22 Q9 28 15 29 Q8 21 9 14Z','gold',S), p('M25 5 Q31 13 26.500 22 Q23 28 17 29 Q24 21 23 14Z','gold',S), l('M4.500 12 L8 14 M5 18 L8.500 19 M8 24 L11 23.500 M27.500 12 L24 14 M27 18 L23.500 19 M24 24 L21 23.500','#a5661a',1.1), p('M16 5 L18.900 11.700 26 12.300 20.700 17 22.300 24 16 20.300 9.700 24 11.300 17 6 12.300 13.100 11.700Z','fire',S))
save('Victory', l('M8 6.500 H3 Q3 15 10 15.500 M24 6.500 H29 Q29 15 22 15.500','gold',2.4), p('M7 3 H25 Q25.500 17 16 19 Q6.500 17 7 3Z','gold',S), p('M10 5 H13 Q13 13 15 17 Q10 14 10 5Z','#fffbe0','fill-opacity=".75"'), p('M14.300 18 H17.700 L18.500 24 H13.500Z','deep',S), p('M9.500 24 H22.500 L24 29.500 H8Z','wood',S), p('M12 25.800 H20 V28 H12Z','gold'))
save('Military', p('M4 3 L9 4 24 21 20.500 24.500 5 9Z','steel',S), l('M6 5 L21.500 22','#ffffff',1), p('M28 3 L23 4 8 21 11.500 24.500 27 9Z','steel',S), l('M26 5 L10.500 22','#ffffff',1), l('M5.500 19.500 L12.500 26.500 M26.500 19.500 L19.500 26.500','deep',2.6), l('M8 24.500 L4.500 28.500 M24 24.500 L27.500 28.500','wood',3), c(4,29,1.7,'gold',S), c(28,29,1.7,'gold',S))
save('Gold', c(12,20,9,'deep',S), c(19.5,12.500,10,'gold',S), c(19.5,12.500,7,'deep'), c(19.5,12.500,6.2,'gold'), p('M19.500 7.800 L21 11 24.500 11.400 22 13.800 22.600 17.200 19.500 15.500 16.400 17.200 17 13.800 14.500 11.400 18 11Z','#fffbe0'))
save('Food', l('M16 30 V9','deep',2), *[p(f'M16 {y} Q8.500 {y-.5} 7.500 {y-7} Q14.500 {y-6.500} 16 {y}Z M16 {y} Q23.500 {y-.5} 24.500 {y-7} Q17.500 {y-6.500} 16 {y}Z','gold',S) for y in (26,20,14)], p('M16 1.500 Q20.500 6 16 11.500 Q11.500 6 16 1.500Z','gold',S))
save('Mine', p('M13.500 9 L16.800 11.500 8 29 4.500 27Z','wood',S), p('M6 6 Q18 1.500 28.500 19.500 Q21.500 12.500 6 6Z','steel',S), l('M10 6.500 Q19 6.500 25.500 14.500','#ffffff',1), p('M14 6.500 L20 11 17.500 14 12 9.500Z','iron',S))
save('Workshop', p('M3 29 V15 L11 9.500 V15 L19 9.500 V15 L22 13 H29 V29Z','red',S), p('M23 13 L24 3 H27.500 L28.500 13Z','iron',S), l('M25.500 2 Q21 1.500 19 3.500','#e8f0f2',1.8), *[p(f'M{x} 18.500 H{x+4} V22 H{x}Z','fire') for x in (6,13,20)], p('M12 25 H18 V29 H12Z','night'))
save('Power', p('M18.500 1.500 L6 18 H14 L11.500 30.500 26.500 12.500 H18Z','fire',S), l('M17 5 L10 15.500','#fffbe0',1.3))
save('Water', p('M16 2 Q27 14 26 20.500 A10 10 0 0 1 6 20.500 Q5 14 16 2Z','sea',S), l('M10 19 Q10.500 24 15 25.500','#ffffff',1.8,'stroke-opacity=".8"'))
save('Wood', p('M14 21 H18 V30 H14Z','wood',S), p('M16 12 L27 24.500 H5Z','pine',S), p('M16 7 L25 18 H7Z','pine',S), p('M16 1.500 L22.500 11.500 H9.500Z','leaf',S))
save('Stone', p('M2.500 23 L7.500 11 18 5 28 13.500 30 24 20 28.500 6 27Z','iron',S), p('M7.500 11 L18 5 28 13.500 16 16.500Z','marble'), p('M2.500 23 L7.500 11 16 16.500 14 27.700 6 27Z','stone'))
save('Citizen', p('M4 29.500 Q4 17.500 16 17.500 Q28 17.500 28 29.500Z','teal',S), p('M12.500 17.800 L16 22.500 19.500 17.800Z','#fff3e0'), c(16,10,6.500,'skin',S), p('M9.500 9.500 Q9.500 2.500 16 2.500 Q22.500 2.500 22.500 9.500 Q19 6.500 16 7.500 Q12 8.500 9.500 9.500Z','wood',S))
save('Home', p('M21 4 H25 V11 H21Z','stone',S), p('M6 14 H26 V29 H6Z','paper',S), p('M2 16 L16 3.500 30 16 27.500 18 16 8 4.500 18Z','red',S), p('M13 20 H19 V29 H13Z','wood',S), c(17.700,25,.7,'gold'))
save('Hunter', l('M7 3 Q29 5 28.500 26','wood',2.8), l('M7 3 L28.500 26','#f6ead0',.9), l('M6 27.500 L24 8.500','sand',1.8), p('M28 4 L26.500 11.500 21 6Z','steel',S), p('M3 30.500 L4 24.500 9.500 24 8.500 29.500Z','red',S))
save('Basket', l('M8 14 Q16 -1 24 14','wood',2.2), c(11,13,3.300,'red',S), c(16.500,11.500,3.600,'wine',S), c(21.500,13,3.200,'leaf',S), p('M3.500 14.500 H28.500 L25.500 29 H6.500Z','sand',S), l('M5 19 H27.500 M6 24 H26.500 M11 15 L12 28.500 M16 15 V28.500 M21 15 L20 28.500','#94642c',1.1))
save('Camp', l('M13.500 2 L19 9 M18.500 2 L13 9','wood',1.6), p('M16 5.500 L29.500 28.500 H2.500Z','sand',S), p('M16 5.500 L20.500 28.500 H11.500Z','soil',S), p('M16 12 L18.500 28.500 H13.500Z','night'), l('M8 19.500 L11 20.500 M24 19.500 L21 20.500 M6 24 L10 25 M26 24 L22 25','#b5472f',1.4))
save('Farm', p('M1.500 30 V22 Q16 14 30.500 22 V30Z','leaf',S), l('M5 29 L11 20 M12 29 L14.500 19 M20 29 L17.500 19 M27 29 L21 20','pine',1.4), p('M10 17 V9 L16 4.500 22 9 V17Z','red',S), p('M8.500 9.800 L16 3.500 23.500 9.800','none','stroke="#fff3e0" stroke-width="1.600" stroke-linecap="round" stroke-linejoin="round"'), p('M14 11.500 H18 V17 H14Z','paper'))
save('Pillage', p('M16.500 1.500 Q18 8.500 23 12.500 Q28 18.500 24.500 25 Q21 30.500 16 30.500 Q8.500 30.500 7 23 Q6 17 10.500 12.500 Q11.500 16 14 16.500 Q12.500 8.500 16.500 1.500Z','red',S), p('M16 14.500 Q22 20 20.500 25.500 Q19 29.500 16 29.500 Q12 29 11.500 25 Q12 20 16 14.500Z','fire'), p('M16 21.500 Q18.500 25 16 28.500 Q13.500 25 16 21.500Z','#fffbe0'))
save('Hour', p('M8 5 H24 Q24 12 17.500 16 Q24 20 24 27 H8 Q8 20 14.500 16 Q8 12 8 5Z','#dff6ff',f'{S} fill-opacity=".85"'), p('M10.500 9.500 H21.500 Q20 13 16 15.500 Q12 13 10.500 9.500Z M16 20 Q20.500 23 21.500 27 H10.500 Q11.500 23 16 20Z','sand'), l('M16 15 V21','#c99a52',1), p('M6 2.500 H26 V5.500 H6Z','wood',S), p('M6 26.500 H26 V29.500 H6Z','wood',S))
star = 'M16 2.500 L20.200 11.400 29.800 12.600 22.700 19.200 24.500 28.800 16 24 7.500 28.800 9.300 19.200 2.200 12.600 11.800 11.400Z'
save('Star', p(star,'gold',S), p('M16 2.500 L16 24 7.500 28.800 9.300 19.200 2.200 12.600 11.800 11.400Z','#fffbe0','fill-opacity=".45"'))
save('Ability', p(star,'teal',S), p('M16 2.500 L16 24 7.500 28.800 9.300 19.200 2.200 12.600 11.800 11.400Z','#ffffff','fill-opacity=".35"'))
save('Idea', p('M16 2 Q25.500 2.500 25.500 11.500 Q25 16.500 21 19.500 L20.500 23 H11.500 L11 19.500 Q7 16.500 6.500 11.500 Q6.500 2.500 16 2Z','fire',S), l('M12.500 12 L16 15 19.500 12 M16 15 V22','#fffbe0',1.2), p('M11.500 23.500 H20.500 V26 H11.500Z','iron',S), p('M13 26.500 H19 L17.500 30 H14.500Z','iron',S))
shield = 'M16 2.500 L27.500 6 V15 Q27.500 25 16 30 Q4.500 25 4.500 15 V6Z'
half = p('M16 5 L25.300 7.800 V15 Q25 23 16 27.300Z','#0b2226','fill-opacity=".22"')
save('Fortify', p(shield,'steel',S), p('M16 5 L25.300 7.800 V15 Q25 23 16 27.300 Q7 23 6.700 15 V7.800Z','navy'), half, p('M14.500 6 H17.500 V26 L16 27 14.500 26Z M7 12.500 H25 V15.500 H7Z','gold'))
save('Guard', p(shield,'steel',S), p('M16 5 L25.300 7.800 V15 Q25 23 16 27.300 Q7 23 6.700 15 V7.800Z','teal'), half, p('M8 15 Q16 7.500 24 15 Q16 22.500 8 15Z','paper',S), c(16,15,3.200,'navy'), c(17,14,1,'#ffffff'))
save('Intercept', p(shield,'steel',S), p('M16 5 L25.300 7.800 V15 Q25 23 16 27.300 Q7 23 6.700 15 V7.800Z','red'), half, l('M10.500 15.500 L15 20 22 11','#fffbe0',2.8))
save('Museum', p('M3 11.500 L16 3 29 11.500 V14 H3Z','sand',S), p('M5 14 H27 V26.500 H5Z','wine',S), p('M12.500 15.500 H19.500 L18.500 17.500 Q21 21 18.500 25.500 H13.500 Q11 21 13.500 17.500Z','gold',S), p('M5 14 H8.500 V26.500 H5Z M23.500 14 H27 V26.500 H23.500Z','marble',S), p('M2 26.500 H30 V29.500 H2Z','stone',S))
save('Atlas', p('M2.500 7 L11.500 3.500 20.500 7 29.500 3.500 V25 L20.500 28.500 11.500 25 2.500 28.500Z','paper',S), p('M11.500 3.500 L20.500 7 V28.500 L11.500 25Z','sand'), p('M4.500 13 Q9 10 13 13 Q17 17 14 21 Q9 22.500 6 20 Q3.500 17 4.500 13Z M20 10 Q25 8 27.500 11 Q28 15 24 16.500 Q20.500 15 20 10Z','leaf'), l('M8 16.500 L13 18.500 18 14 23.500 21.500','#c23a2c',1.4,'stroke-dasharray="1.800 2"'), l('M22 20 L25 23 M25 20 L22 23','#c23a2c',1.7))
save('Rocket', p('M9 18 L4 22.500 5.500 28 11 24Z M23 18 L28 22.500 26.500 28 21 24Z','red',S), p('M16 1.500 Q23.500 7.500 22.500 17.500 L20.500 25 H11.500 L9.500 17.500 Q8.500 7.500 16 1.500Z','marble',S), p('M16 1.500 Q19.500 4.300 21.200 8 H10.800 Q12.500 4.300 16 1.500Z','red'), c(16,13.500,3.200,'sea',S), p('M12.500 25.500 H19.500 Q19 29 16 31 Q13 29 12.500 25.500Z','fire'))
save('Supply', p('M1.500 8 H19 V23 H1.500Z','sand',S), l('M7 8.500 V22.500 M13 8.500 V22.500','#94642c',1), p('M19 12 H25 L30.500 17 V23 H19Z','teal',S), p('M21 14 H24.500 L27.500 17 H21Z','#dff6ff'), c(8,24,3.700,'night',S), c(24,24,3.700,'night',S), c(8,24,1.500,'steel'), c(24,24,1.500,'steel'))
save('Repair', p('M27.500 7 L23 11.500 19.500 8 24 3.500 Q17.500 1.500 15 7 Q14.500 9.500 15 11.500 L3.500 23 Q2.500 27 5 28.500 Q7 29.500 8.500 28.500 L20 17 Q26 18 28 12.500 Q28.500 9.500 27.500 7Z','steel',S), c(6.800,25.300,1.400,'night'), l('M17 13 L7 22.500','#ffffff',1.1,'stroke-opacity=".8"'))
save('Lock', l('M10 15 V10 Q10 4 16 4 Q22 4 22 10 V15','steel',3), p('M6 14 H26 V29 H6Z','gold',S), c(16,20,2.300,'night'), p('M15 21 H17 L17.800 26 H14.200Z','night'))
save('Crypto', p('M16 2 L28 9 V23 L16 30 4 23 V9Z','violet',S), p('M16 2 L28 9 16 16 4 9Z','#e8d9ff','fill-opacity=".55"'), p('M16 16 V30 L4 23 V9Z','#ffffff','fill-opacity=".12"'), l('M16 9 L21.500 12.300 V19.300 L16 22.500 10.500 19.300 V12.300Z','#fff3c4',1.7))
save('Target', c(16,16,12.500,'marble',S), c(16,16,9.500,'red'), c(16,16,6.200,'marble'), c(16,16,3,'red'), l('M16 1 V7 M16 25 V31 M1 16 H7 M25 16 H31','#0b2226',1.500))
save('Road', p('M10 3 H22 L30 29.500 H2Z','iron',S), l('M16 5 V9 M16 13 V18 M16 22.500 V29','#fff3c4',2), l('M10 4 L3.500 28.500 M22 4 L28.500 28.500','#ffffff',1,'stroke-opacity=".6"'))
save('Promote', p('M16 3.500 L28 14 V19.500 L16 9.500 4 19.500 V14Z','gold',S), p('M16 13.500 L28 24 V29.500 L16 19.500 4 29.500 V24Z','deep',S))
save('Pin', p('M16 30.500 Q3.500 18 5 10.500 Q7 2 16 2 Q25 2 27 10.500 Q28.500 18 16 30.500Z','red',S), c(16,12,4.300,'paper',S))
save('Sow', p('M4 26.500 Q16 21 28 26.500 V29.500 H4Z','soil',S), l('M16 25 V14','pine',2.4), p('M16 17.500 Q6 17.500 5 8 Q15 8 16 17.500Z','leaf',S), p('M16 14 Q17 4 27 4 Q26.500 14 16 14Z','leaf',S))
save('Gather', (out / 'Basket.svg').read_text().split('</defs>')[1].replace('</svg>', ''))
save('Governor', p('M10 17 L6.500 30 12 27.500 16 30.500 20 27.500 25.500 30 22 17Z','wine',S), c(16,11.500,9.500,'gold',S), c(16,11.500,6.800,'violet'), p('M16 5.800 L17.700 9.500 21.600 10 18.700 12.700 19.500 16.600 16 14.700 12.500 16.600 13.300 12.700 10.400 10 14.300 9.500Z','#fff3c4'))

# The figures of the top bar wear the colour of the victory they lead to: shades of one colour, from dark to light.
import re
ROADS = {'Gold': ('7a4a08', 'f0ae2c', 'fff0b0'), 'Knowledge': ('123a86', '3f8ef0', 'd6ecff'), 'Culture': ('4a2088', 'a96bf0', 'f0dcff'),
 'Religion': ('8f8a78', 'e9e4d4', 'ffffff'), 'Diplomacy': ('0f5a34', '35c274', 'd2ffe0'), 'Military': ('7a1512', 'ee4a3c', 'ffd8cc')}
def shade(ramp, h):
    rgb = lambda s: [int(s[i:i+2], 16) for i in (0, 2, 4)]
    r, gr, b = rgb(h)
    f = min(1, max(0, ((r*.3 + gr*.59 + b*.11) / 255 - .12) / .84))
    lo, hi, t = (ramp[0], ramp[1], f / .6) if f < .6 else (ramp[1], ramp[2], (f - .6) / .4)
    return '#' + ''.join('%02x' % round(x + (y - x) * t) for x, y in zip(rgb(lo), rgb(hi)))
(out / 'bar').mkdir(exist_ok=True)
for name, ramp in ROADS.items():
    s = (out / f'{name}.svg').read_text()
    (out / 'bar' / f'{name}.svg').write_text(re.sub(r'#([0-9a-f]{6})\b', lambda m: m.group(0) if m.group(0) == EDGE else shade(ramp, m.group(1)), s))
print(len(list(out.glob('*.svg'))), 'painted')
