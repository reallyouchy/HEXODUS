"""HEXODUS miniature workshop. blender -b -t 2 -P tools/atelier.py"""
import bpy, os, math, random
from mathutils import Vector, Matrix
from math import sin,cos,pi
random.seed(8)
bpy.ops.wm.read_factory_settings(use_empty=True)
gold='f7bc49'; oak='885337'; dark='322039'; ivory='fff0ca'; blue='167b9b'; red='d34932'; gray='8d929d'; leaf='4b984a'; black='231b2c'
V=[];F=[];C=[]
def face(ids,c):
 F.append(ids);C.append(c)
def tube(p,rings,c,n=8,rot=0,axis=None):
 start=len(V);p=Vector(p)
 for z,x,y,*shift in rings:
  for i in range(n):
   a=2*pi*i/n+rot
   v=Vector((x*cos(a),y*sin(a),z))
   if shift:v+=Vector((shift[0],shift[1],0))
   V.append(p+(axis@v if axis else v))
 face(list(reversed(range(start,start+n))),c)
 for k in range(len(rings)-1):
  for j in range(n):
   a=start+k*n+j;b=start+k*n+(j+1)%n
   face([a,b,b+n,a+n],c)
 end=len(V)-n
 face(list(range(end,end+n)),c)
def cone(p,r,t,h,c,n=8):
 tube(p,[(0,r,r),(h,t,t)],c,n)
def box(x,y,z,w,d,h,c,a=0):
 tube((x,y,z),[(0,w*.7071,d*.7071),(h,w*.7071,d*.7071)],c,4,pi/4,Matrix.Rotation(a,3,'Z') if a else None)
def gem(x,y,z,w,d,h,c,n=8):
 tube((x,y,z),[(sin(a)*h,max(.001,cos(a))*w,max(.001,cos(a))*d) for a in [-pi/2,-.65,0,.65,pi/2]],c,n)
def rod(a,b,r,c,t=None,n=7):
 v=Vector(b)-Vector(a);t=r if t is None else t
 tube(a,[(0,r,r),(v.length,t,t)],c,n,0,v.to_track_quat('Z','Y').to_matrix())
def finish(name):
 m=bpy.data.meshes.new(name);m.from_pydata(V,[],F);m.update()
 colors=m.color_attributes.new('Color','BYTE_COLOR','CORNER')
 for poly,c in zip(m.polygons,C):
  f=random.uniform(.87,1.07)
  col=tuple(min(1,int(c[i:i+2],16)/255*f) for i in (0,2,4))+(1,)
  for li in poly.loop_indices: colors.data[li].color_srgb=col
 o=bpy.data.objects.new(name,m);bpy.context.collection.objects.link(o)
 mat=bpy.data.materials.get('Enamel')
 if not mat:
  mat=bpy.data.materials.new('Enamel');mat.use_nodes=True
  nt=mat.node_tree;v=nt.nodes.new('ShaderNodeVertexColor');v.layer_name='Color'
  nt.links.new(v.outputs[0],nt.nodes.get("Principled BSDF").inputs['Base Color'])
 m.materials.append(mat);V.clear();F.clear();C.clear()
 return o
def house(x,y,s,wall=ivory,roof=red):
 box(x,y,0,s,s*.82,s*.72,wall)
 tube((x,y,s*.71),[(0,s*.83,s*.70),(s*.44,s*.36,.025)],roof,4,pi/4)
 box(x,y-.41*s,0,.24*s,s*.04,s*.47,oak)
 box(x+.33*s,y-.413*s,s*.35,.16*s,.04*s,s*.17,blue)
def flag(x,y,z):
 rod((x,y,z),(x,y,z+.87),.022,oak)
 box(x+.17,y,z+.59,.35,.045,.23,red)
 box(x+.17,y-.024,z+.61,.044,.02,.19,gold)
 gem(x,y,z+.89,.045,.045,.05,gold)
for i in range(3):
 cone((0,0,0),.095,.045,.78,oak)
 if i==0:
  for j,c in enumerate(['15544d','187559','3a9d60']): cone((0,0,.24+.24*j),.4-j*.071,.012,.58,c,7)
 else:
  for j in range(5):
   a=j*2.4;x=.24*cos(a);y=.24*sin(a);z=.65+.081*j
   rod((0,0,.31),(x,y,z),.058,oak,.028)
   gem(x,y,z,.33,.32,.34 if i==1 else .2,['25664c','388847','76ac38','559c46','a4c63d'][j],7)
  gem(0,0,1.12,.32,.31,.25,'88bd3f',7)
 finish(['Pine','Oak','Acacia'][i])
for k in range(3):
 for j in range(7):
  x=random.uniform(-.3,.3);y=random.uniform(-.24,.24);h=random.uniform(.3,.67)
  rod((x,y,0),(x+.09,y,h),.023,['d6a83e','85b741','459f89'][k],.014)
  gem(x+.095,y,h,.06,.06,.14,[gold,'acd840','61d2ac'][k],5)
 finish(['Grain','Reed','Kelp'][k])
for k,c in enumerate([gray,'cb7438','8d9caf',gold,'65dbc5']):
 for j in range(5):
  gem(.26*cos(j*2.5),.27*sin(j*2.5),.1,.26,.22,.24+.08*(j%3),c if j%2==0 else '535869',5)
 finish(['Rocks','Copper','Ore','Treasure','Crystal'][k])
for k in range(3):
 hide=['984927','ae6b32','c49150'][k]
 for i in (-1,1):
  for j in (-1,1):
   rod((.26*i,.13*j,0),(.22*i,.12*j,.45),.035,hide,.085)
 gem(0,0,.46,.4,.21,.2,hide)
 rod((.19,0,.43),(.36,0,.68),.15,hide,.1)
 gem(.41,0,.69,.18,.145,.14,hide)
 gem(.54,0,.65,.096,.11,.086,'edb58b')
 for i in [-1,1]:
  gem(.43,i*.129,.714,.025,.025,.025,black)
  rod((.34,i*.1,.73),(.29,i*.23,.81),.056,hide,.01)
  if k!=1:rod((.4,i*.08,.78),(.34,i*.25,.93),.036,ivory,.008)
  if k==2:rod((.38,i*.18,.86),(.5,i*.18,1.04),.023,ivory,.007)
 rod((-.32,0,.52),(-.46,0,.28),.041,oak,.027)
 finish(['Cattle','Fox','Stag'][k])
for k in range(3):
 tube((0,0,0),[(0,.51,.51),(.31,.34,.34,.04,0),(.64,.18,.18,-.04,0)],['777983','815848','72944a'][k],7)
 if k==0:cone((-.04,0,.64),.185,.01,.33,'eff6ff',7)
 if k==1:
  cone((-.04,0,.64),.18,.13,.05,'fa4920',7)
  cone((-.04,0,.69),.13,.115,.01,'ffbf33')
  for y in [-1,1]:rod((-.04,.16*y,.65),(.04,.36*y,.26),.027,'ed491e')
 if k==2:cone((-.04,0,.64),.18,.05,.078,'91b359',7)
 finish(['Peak','Crater','Hill'][k])
for i in range(8):
 if i==0:
  for x,y,r in [(-.21,.11,.29),(.24,.05,.21)]:
   cone((x,y,0),r,.014,r*1.86,'e5b573',7)
   cone((x,y-r*.61,0),r*.36,.001,r*.99,oak,5)
   for s in [-1,1]:rod((x+r*.85*s,y,0),(x-r*.24*s,y,r*2.17),.017,oak)
  for j in range(7):gem(.11*cos(j),-.246+.11*sin(j),.024,.05,.045,.037,gray)
  cone((0,-.246,0),.095,.01,.21,'ff5926');cone((0,-.27,0),.075,.01,.145,gold)
 else:
  for j in range(min(8,i+2)):
   a=j*pi/4;x=.368*cos(a);y=.368*sin(a)
   if i<=3: house(x,y,.22)
   else:
    h=(.27+.17*(j%4))*(.45+i*.13)
    box(x,y,0,.19,.17,h,blue if j%2 else ivory)
    for l in range(1,int(h*9)):box(x,y,l*.11,.204,.182,.022,'b6edff')
  if i<4:
   house(0,0,.39)
   if i>1:
    cone((0,0,0),.16,.14,.63,ivory)
    cone((0,0,.63),.21,.01,.25,blue)
  else:
   cone((0,0,0),.18,.109,i*.16,ivory,6);cone((0,0,i*.16),.12,.01,.27,gold,6)
   if i>=6:cone((0,0,.91),.29,.29,.043,blue,12)
 flag(-.31,.24,.045)
 finish("City"+str(i))
for i in range(3):
 for j in range(1+i):
  x=j*.48-.24*i
  if i==0:
   cone((x,0,0),.72,.005,.71,'edbc73',4);cone((0,0,.58),.14,.005,.16,gold,4)
  if i==1:
   box(x,0,0,.48,.27,.4,gray)
   for h in range(3):box(x+h*.16-.16,0,.4,.09,.27,.1,gray)
 if i==2:
  for j in range(18):
   a=j*pi/9
   box(.39*cos(a),.39*sin(a),0,.12,.073,.36,ivory,a)
  for z in [.16,.34]:cone((0,0,z),.46,.46,.05,'d9aa78',18)
 finish(['Pyramid','Wall','Arena'][i])
for j in range(6):box(j*.145-.36,0,.01,.098,.8,.055,leaf if j%2 else gold)
house(.21,.19,.31);finish('Farm')
for j in range(3):box(0,.195*j-.19,0,.84-.21*j,.21,.14+.14*j,gray)
for x in [-.23,.23]:box(x,0,0,.07,.07,.61,oak)
box(0,0,.61,.57,.08,.08,oak);finish('Mine')
box(0,0,.01,.33,.95,.05,'a29485')
for j in range(4):box(.01,.24*j-.38,.06,.029,.13,.018,ivory)
finish('Road')
for y in [-.31,.31]:
 rod((0,y,0),(0,y,.61),.04,oak);box(0,y,.49,.39,.055,.048,oak)
for x in [-.15,.15]:rod((x,-.31,.51),(x,.31,.51),.018,dark)
finish('Grid')
for z,r,h,c in [(0,.37,.13,gray),(.13,.27,.49,ivory),(.62,.33,.087,gold),(.707,.25,.24,blue)]:
 cone((0,0,z),r,r if z<.7 else 0,h,c)
finish("Temple")
for i in range(3):
 if i==0:
  tube((0,0,0),[(0,.39,.14),(.23,.57,.22)],oak)
  rod((0,0,.18),(0,0,.97),.027,oak)
  tube((0,0,.32),[(0,.075,.32),(.5,.053,.18)],ivory,6)
  flag(0,0,.14)
 elif i==1:
  gem(0,0,.26,.61,.116,.11,gray)
  gem(0,0,.26,.21,.59,.05,blue)
  gem(.21,0,.34,.18,.085,.056,'60cef2')
  rod((-.41,0,.26),(-.52,0,.54),.102,red,.056)
 else:
  cone((0,0,.12),.16,.14,.65,ivory);cone((0,0,.77),.14,.01,.28,red)
  for x in [-.18,.18]:cone((x,0,0),.081,.018,.51,blue)
 finish(['Ship','Plane','Rocket'][i])
for x in [-.22,.22]:
 rod((x,0,.21),(x,0,.47),.21,oak,.18)
 rod((x-.16,-.14,.42),(x+.08,-.45,.61),.084,gray)
box(0,0,.21,.57,.72,.27,'475958');box(0,0,.48,.41,.42,.16,'899367')
rod((0,0,.59),(0,-.71,.66),.057,'4a5951')
finish("Tank")
# Parent each rigid piece at its anatomical joint. Runtime plays poses via these pivots.
for k,name in enumerate(['Cleopatra','Alexander','Mansa','Tomyris','Warden','Envoy','Hunter','Soldier','Archer','Worker']):
 skin=['bd7148','e2a471','8d4a32','d68c58','b16a43','c17b51','b36c4a','bc764b','a96241','d9905d'][k]
 cloth=[ivory,red,'168e87','752d61','783835',blue,'bc6c31',blue,leaf,ivory][k]
 accent=[blue,gold,gold,red,gray,ivory,'eed087',gold,oak,red][k]
 hair=[black,'ae6227',black,'552425',oak,black,black,oak,dark,oak][k]
 leader=k<6
 for i in [-1,1]:
  rod((.125*i,0,.08),(.12*i,0,.73),.078,skin,.111)
  gem(.13*i,-.047,.069,.099,.15,.075,oak)
  cone((.13*i,0,.092),.089,.089,.165,oak)
 tube((0,0,0),[(.1 if k in [0,2,3,5] else .46,.312,.207),(.85,.191,.146),(1.18,.289,.173),(1.28,.204,.134)],cloth,10)
 cone((0,0,.78),.222,.222,.09,accent)
 box(0,-.217,.78,.113,.041,.105,gold)
 if leader:
  tube((0,.115,0),[(.092,.352,.134),(1.22,.302,.098)],accent)
  for j in range(3):gem(0,-.16,1.12+j*.067,.122+j*.055,.047,.055,[gold,accent,gold][j])
  for i in [-1,1]:
   gem(.244*i,0,1.221,.115,.18,.086,accent)
 else:
  rod((-.189,-.127,.86),(.192,-.128,1.251),.058,oak)
 cone((0,0,1.21),.104,.101,.24,skin)
 root=finish(name)
 def child(label,z,x=0):
  o=finish(name+label);o.parent=root;o.location=(x,0,z)
 q=1 if leader else 1.14
 tube((0,0,0),[(-.035,.094,.131,0,-.043),(.103,.187*q,.196*q),(.31,.192*q,.19*q),(.417,.117*q,.132*q)],skin,10,pi/10)
 for i in [-1,1]:
  gem(i*.184,0,.153,.047,.059,.073,skin)
  if leader:
   gem(i*.198,-.045,.075,.032,.032,.055,gold)
   gem(i*.082,-.183,.187,.052,.014,.022,ivory)
   gem(i*.079,-.198,.188,.019,.01,.023,black)
   rod((i*.028,-.192,.23),(i*.139,-.166,.251),.016,hair,.009)
  else:gem(i*.091,-.203,.151,.025,.02,.04,black)
 gem(0,-.189,.138,.032,.041,.051,skin,5)
 gem(0,-.185,.064,.055,.009,.014,'873938')
 gem(0,.065,.287,.227,.176,.195,hair)
 if k in (0,3,6,8):
  for i in [-1,1]:
   rod((.161*i,0,.34),(.218*i,0,-.142),.092,hair,.119)
   if k==0:
    for j in range(3):cone((i*.215,0,-.126+j*.048),.12,.12,.017,gold)
 if k in [2,4,5,7]:
  gem(0,-.057,.017,.146,.131,.129,hair)
  gem(0,-.18,.084,.098,.032,.024,hair)
 if k==1:
  for j in range(15):gem(.177*cos(j*2.4),.17*sin(j*2.4),.334+.06*(j%2),.074,.077,.083,hair)
 else:cone((0,0,.282),.223,.126,.194,hair)
 if leader or k==7:
  cone((0,0,.296),.238,.229,.061,gold if k!=4 else gray,12)
  if k in (0,2,3,5):
   cone((0,0,.354),.232,.176,.156,accent,12)
   cone((0,0,.49),.182,.189,.036,gold,12)
   gem(0,-.235,.369,.064,.041,.093,red if k!=3 else gold)
  if k==4:
   for i in [-1,1]:rod((.17*i,.01,.32),(.38*i,.028,.54),.074,ivory,.005)
 child("Head",1.348)
 for i in [-1,1]:
  rod((0,0,0),(.072*i,0,-.31),.108,cloth,.072)
  rod((.072*i,0,-.31),(.061*i,-.117,-.53),.078,skin,.054)
  gem(.061*i,-.117,-.56,.071,.075,.088,skin)
  cone((.062*i,-.101,-.497),.068,.072,.069,accent)
  if not leader and i==1:
   if k==8:
    for s in [-1,1]:rod((.07,-.31,-.55),(.07,-.08,-.55+s*.51),.036,oak,.019)
    rod((.07,-.08,-.04),(.07,-.08,-1.06),.008,ivory)
   else:
    rod((.051,-.17,-1.08),(.091,-.17,.6),.026,oak)
    if k==9:box(.08,-.17,.26,.32,.09,.16,gray)
    else:cone((.091,-.17,.58),.077,.005,.275,ivory,5)
  if i==-1 and k==7:gem(-.07,-.189,-.428,.267,.062,.333,red)
  child('Left' if i<0 else 'Right',1.176,i*.266)
# The armed forces are cut to a uniform footprint for the globe.
for side in (-1,1):
 for front in (-1,1):
  x=side*.31;y=.254*front
  rod((x,y-.07,.18),(x,y+.07,.18),.18,oak,n=10)
  rod((x,y-.076,.18),(x,y+.076,.18),.089,gold,n=8)
 rod((-.15,.226*side,.26),(0,0,.655),.04,oak)
 rod((.22,.226*side,.26),(0,0,.655),.04,oak)
box(0,0,.22,.82,.51,.097,oak)
rod((-.27,0,.22),(.31,0,1.06),.053,oak)
gem(.31,0,1.06,.19,.145,.073,oak)
gem(.31,0,1.13,.103,.103,.103,gray)
finish('Catapult')
for i in [-1,1]:
 box(.21*i,0,.025,.16,.73,.18,dark)
 for y in [-.24,-.08,.08,.24]:
  rod((i*.27,y,.1),(i*.305,y,.1),.084,gray)
box(0,0,.17,.603,.71,.21,'456658')
box(0,0,.368,.39,.46,.13,'5a7769')
rod((0,0,.43),(0,-.76,.505),.044,oak)
rod((0,-.59,.49),(0,-.76,.505),.067,gray)
finish("Armor")
for k in range(3):
 coat=['b77845','4a3034','d3b88f'][k];cloth=[red,'189c92','84449d'][k]
 for i in (-1,1):
  for j in (-1,1):
   rod((i*.14,j*.31,0),(i*.14,j*.25,.41),.035,coat,.078)
   cone((i*.14,j*.31,0),.051,.05,.071,black)
 gem(0,0,.445,.216,.448,.199,coat)
 rod((0,-.24,.48),(0,-.417,.804),.165,coat,.107)
 gem(0,-.485,.773,.128,.195,.111,coat)
 gem(0,-.601,.72,.102,.11,.097,'593427')
 for i in [-1,1]:
  gem(i*.114,-.514,.79,.021,.02,.019,black)
  rod((i*.078,-.372,.846),(i*.076,-.36,.965),.043,coat,.012)
  rod((i*.086,-.596,.703),(i*.161,-.094,.814),.017,gold)
  gem(i*.172,-.026,.56,.078,.16,.14,cloth)
 rod((0,.32,.506),(0,.498,.138),.08,black,.055)
 cone((0,0,.61),.169,.124,.325,cloth)
 gem(0,0,1.034,.122,.117,.153,['e99e72','8d4728','bd704a'][k])
 cone((0,0,1.07),.151,.094,.118,gold if k==0 else cloth)
 for x in [-.06,.06]:gem(x,-.111,1.033,.015,.016,.018,black)
 rod((-.126,0,.886),(-.22,-.095,.745),.049,cloth)
 rod((.126,0,.886),(.22,-.095,.745),.049,cloth)
 if k<2:
  gem(-.227,-.139,.76,.172,.062,.195,cloth)
  gem(-.227,-.184,.76,.076,.043,.09,gold)
  rod((.23,-.085,.565),(.23,-.085,1.36),.021,oak)
  cone((.23,-.085,1.36),.055,0,.16,ivory)
 else:
  for s in [-1,1]:rod((.22,-.22,.75),(.22,-.067,.75+.41*s),.027,oak,.011)
  rod((.22,-.067,.34),(.22,-.067,1.16),.008,ivory)
 finish(['Companion','Mandekalu','MountedBow'][k])
tube((0,0,0),[(0,.44,.09),(.19,.608,.221),(.245,.637,.23)],'593624')
for i in [-1,1]:
 for j in range(6):box(-.31+j*.12,.211*i,.142,.041,.032,.048,gold)
for x in [-.31,.03,.33]:
 rod((x,0,.21),(x,0,.927-abs(x)*.3),.022,oak)
 for z in [.31,.61]:
  tube((x,0,z),[(0,.057,.218),(.101,.08,.213),(.218,.043,.176)],ivory,5)
box(.114,0,.927,.22,.031,.12,red)
finish("Frigate")
for k in range(2):
 tube((0,0,0),[(.08,.397,.36),(.176,.497,.44),(.219,.338,.31)],blue if k==0 else gray)
 gem(0,0,.249,.213,.212,.118,'5ae4fa')
 cone((0,0,.052),.169,.192,.049,red)
 for x in [-1,1]:
  gem(x*.368,0,.166,.097,.512,.091,gold if k else ivory)
  gem(x*.367,.446,.16,.066,.161,.064,'38deff')
 if k:rod((0,0,.225),(0,-.758,.192),.054,gray,.023)
 finish('Cruiser' if k else 'Orbital')
# City building tokens occupy the peripheral blocks of a town.
for k in range(6):
 box(0,0,0,.65,.53,.49,ivory if k!=2 else gray)
 if k in (0,4):
  for i in range(4):cone((-.228+i*.146,-.315,0),.046,.045,.454,ivory)
  box(0,0,.452,.728,.79,.06,'d4b46e')
  tube((0,0,.503),[(0,.53,.537),(.245,.053,.414)],blue if k==0 else red,4,pi/4)
 elif k==1:
  for j in range(5):
   box(-.28+j*.14,0,.5,.14,.694,.055,red if j%2==0 else ivory)
   gem(-.28+j*.14,-.29,.154,.055,.046,.043,leaf if j%2 else gold)
 elif k==2:
  for x in [-.211,.073]:cone((x,.13,.48),.087,.062,.473,red,7)
  for j in range(3):box(-.2+j*.2,-.27,.211,.113,.031,.153,gold)
 elif k==3:
  cone((0,0,.46),.351,.019,.382,'7dddf3',8)
  for x in [-.231,.231]:box(x,-.28,.09,.09,.031,.319,blue)
 else:
  cone((0,0,.478),.409,.003,.248,oak,6)
  box(0,-.27,0,.108,.022,.281,oak)
 finish(['Library','Market','Factory','Fusion','Museum','Guild'][k])

# Store editable grouped rig hierarchies on a display grid in the .blend.
roots=[o for o in bpy.context.scene.objects if not o.parent]
for i,o in enumerate(roots):o.location=((i%9)*2.4,(i//9)*2.4,0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('tools/Atelier.blend'))
for o in roots:o.location=(0,0,0)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/kit.glb'),export_format='GLB',export_yup=True,export_vertex_color='MATERIAL')
