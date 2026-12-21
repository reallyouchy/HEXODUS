"""Editable field kit. Run blender -b -t 2 -P tools/fieldwork.py from the project root. Primitive helpers shared with atelier.py."""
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
from random import uniform as u,choice
random.seed(4302)
tau=2*pi
def vec(a,r,z=0):return Vector((cos(a)*r,sin(a)*r,z))
def sheet(points,c):
 i=len(V);V.extend(points);face(list(range(i,i+len(points))),c)
def crown(p,r,h,colors,n=6):
 # Irregular fans with lighter tops and a cooler understorey.
 ring=[p+vec(i*tau/n,r*u(.66,1.16),u(-.3,.12)*h) for i in range(n)]
 tip=p+vec(u(0,6),r*.26,h)
 for i in range(n):
  sheet([ring[i-1],ring[i],tip],choice(colors))
  sheet([ring[i],ring[i-1],p-Vector((0,0,h*.63))],colors[0])
for species,height,width,cols in [
 ('Fir',1.38,.28,['263e3c','365443','456446','4d6340','62754e']),
 ('Sprig',1.22,.35,['243b40','2b4e4b','395e53','47665c','688076']),
 ('Cedar',1.15,.39,['304239','45613d','5d7540','7b833e','808947'])]:
 rod((0,0,-.105),(0,0,height),.044,'5f4332',.008,6)
 for j in range(48):
  t=j/48;a=2.4*j+u(-.22,.22)
  z=height*(.22+.78*t)
  r=width*(1-t)**.72*u(.65,1.15)
  p=Vector((0,0,z)); end=p+vec(a,r,-.07*(1-t))
  spine=p+vec(a,r*.53,.054)
  color=choice(cols[int(2*t):int(3+2*t)])
  for side in [-1,1]:
   edge=p+vec(a+.53*side,r*.64,-.06)
   sheet([p,spine,edge],cols[1])
   sheet([edge,spine,end],color)
   # Split needle silhouette
   tip=p+vec(a+.29*side,r*.92,-.105*(1-t))
   sheet([edge,spine,tip],choice([cols[1],color]))
 crown(Vector((0,0,height*.93)),.05,.15,cols)
 finish(species)
for name,cols,wd,ht in [
 ('Alder',['485035','5b692f','838539','9b9a47'],.32,1.),
 ('Aspen',['745a2e','9a7832','c89339','edbc53'],.21,1.22),
 ('Rowan',['713b28','914d24','b66528','cd8631'],.32,.93),
 ('Canopy',['22473a','305f3d','4d7537','749442'],.43,1.28),
 ('Thorn',['574f27','767336','8b883c','9b964c'],.49,.75),
 ('Willow',['3c552c','587032','708740','97a955'],.36,.9),
 ('Birchwood',['56662e','718535','a5ac4d','b4bb67'],.24,1.1)]:
 bark='cfbfa3' if name in ['Birchwood','Aspen'] else '69503a'
 rod((0,0,-.08),(.032,0,ht*.84),.045,bark,.015,6)
 for j in range(11):
  a=j*2.4; t=j/11
  p=vec(a,wd*(1-t)*u(.54,1.15),ht*(.6+.39*t if name!='Thorn' else .89+.11*t))
  if j%2==0:rod((0,0,.3*ht),p,.021,bark,.009,4)
  crown(p,wd*u(.45,.79),wd*(.35 if name=='Thorn' else .68),cols)
  # Smaller satellites break up the outline of broadleaf crowns.
  for fan in range(3):
   q=p+vec(a+fan*2.09,.48*wd,.08*wd)
   color=cols[(j+fan)%len(cols)]
   for leaf in range(3):
    d=a+fan*2.09+leaf*.91
    sheet([q,q+vec(d,.18*wd,.28*wd),q+vec(d+.92,.22*wd,-.26*wd)],color)
  if name=='Willow':sheet([p,p+vec(a,.08),p+vec(a,.13,-.39)],choice(cols))
 finish(name)
for name in ['Palm','Mangrove','Snag','Cactus','SavannaGiant']:
 if name=='Cactus':
  rod((0,0,-.06),(0,0,.9),.083,'71804f',.064)
  for j in range(3):
   a=j*2.4;p=vec(a,.24,.26+j*.11)
   rod((0,0,.22+j*.11),p,.055,'687542')
   rod(p,p+Vector((0,0,.31)),.055,'899051',.04)
 elif name=='Palm':
  rod((0,0,-.1),(.16,0,1.),.062,oak,.027)
  for j in range(13):
   a=j*2.4;p=Vector((.16,0,1));q=p+vec(a,.26,u(.08,.23))
   for i in [-1,1]:
    e=q+vec(a+1.57*i,.093,-.06)
    sheet([p,q,e],choice(['47662d','58713d']))
    sheet([q,e,p+vec(a,.51,u(-.31,.05))],choice(['789342','426137']))
 else:
  rod((0,0,-.08),(0,0,.78),.16 if name=='SavannaGiant' else .055,'715741',.06)
  for j in range(7):
   a=j*2.4;p=vec(a,u(.15,.35),u(.65,1.))
   rod((0,0,.4),p,.036,'604335',.012)
   if name=='Mangrove':rod((0,0,.26),vec(a,.25,-.11),.029,oak,.016)
   if name!='Snag':crown(p,.2,.12,['42522d','61723c','78863c'])
 finish(name)
for name,cols in [('Sedge',['6c7031','8e943e','c5b355']),('Straw',['92703b','b99749','debe76']),('Fern',['4a612f','6b812a','8c9b45']),('Rush',['506438','678247','a09958']),('Heath',['68472d','a75928','c98037']),('Meadow',['778335','95a449','eed373'])]:
 for j in range(19):
  a=j*2.4;p=vec(a,u(.01,.32),-.07);h=u(.15,.44)
  q=p+vec(a,u(.13,.24),h)
  sheet([p-vec(a+1.57,.04),p+vec(a+1.57,.04),q],choice(cols))
  if name=='Meadow' and j%6==0:crown(q,.045,.04,['ffdfab','eff1ca'],4)
 finish(name)
for name,cols in [('Granite',['706961','867e70','988976']),('Shale',['4b4748','655750','706357']),('IceShard',['76abc1','aacdda','e3ebed']),('Redstone',['965433','bb7444','dc995e']),('Lichen',['575142','767252','84814e'])]:
 for j in range(6):
  r=.32/(1+j*.45);p=vec(j*2.4,.33 if j else 0)
  n=6;lo=[];hi=[]
  for i in range(n):
   a=i*tau/n
   lo.append(p+vec(a,r*u(.86,1.22),-r*.33))
   hi.append(p+vec(a,r*u(.32,.82),r*(u(.43,1.08) if name=='IceShard' else u(.25,.76))))
  for i in range(n):sheet([lo[i-1],lo[i],hi[i],hi[i-1]],choice(cols[:2]))
  top=p+vec(1.4,.22*r,r*(1.26 if name=='IceShard' else .73))
  for i in range(n):sheet([hi[i-1],hi[i],top],choice(cols[1:]))
 finish(name)
# Distant canopy proxy, with a dark skirt and a sunlit crest.
for name,colors in [('Woodlot',['324740','465d39','687538']),('Drylot',['675937','967a3a','b99c51'])]:
 crown(Vector((0,0,.45)),.36,.66,colors)
 finish(name)
# Stitched hide shelter, outward leaning poles, lashing and split door.
for label,palette in [('Lodge',['976141','b88050','c8925e','ba8559']),('PaleLodge',['ac8461','ceab7a','d6b68d','c99b71'])]:
 for j in range(16):
  a=j*tau/16-pi/2
  if j in [0,15]:continue
  prev=None
  base=choice(palette)
  for k in range(6):
   f=k/5;r=(1-f)**1.18*.51+.04
   pair=[vec(b,r,.89*f-.055+u(-.023,.016)) for b in [a,a+tau/16]]
   if prev:
    sheet([prev[0],prev[1],pair[1],pair[0]],base if k!=2 else choice(palette))
    if j%3==1:rod(prev[0],pair[0],.006,'70452e',n=4)
   prev=pair
 for j in range(7):
  a=j*tau/7
  rod(vec(a,.52,-.085),vec(a+pi,.12,u(.98,1.14)),.018,'573921',.012,6)
 for i in range(4):cone((0,0,.854+i*.014),.07,.069,.011,'c6a16d')
 sheet([(-.23,-.38,-.02),(.23,-.38,-.02),(0,-.072,.81)],'301f1a')
 for i in [-1,1]:
  rod((i*.216,-.48,-.05),(0,0,.95),.013,'795637')
  sheet([(i*.23,-.5,.02),(i*.36,-.4,.21),(0,-.08,.78)],palette[2])
 for i in range(4):
  a=1.57*i+.65
  rod(vec(a,.28,.49),vec(a,.72,-.04),.004,'af895a',n=4)
  rod(vec(a,.72,-.08),vec(a,.72,.066),.015,oak)
 finish(label)
for i in range(12):
 p=vec(i*tau/12,.36,.035);gem(*p,.109,.096,u(.08,.16),choice(['746254','968572','575053']),6)
for i in range(6):rod(vec(i*1.047,.29,.06),vec(i*1.047+pi,.15,.2),.05,'482c24')
finish('Hearth')
for i in range(13):
 p=vec(i*2.4,u(.03,.19),.14)
 rod(p,p+vec(i*.7,.056,u(.21,.53)),.086,choice(['ffd264','ff8621','ff4e13']),.004,5)
finish('Firelight')
for i in [-1,1]:
 for j in [-1,1]:rod((i*.48,j*.23,-.12),(i*.48,-j*.04,.84),.028,oak)
rod((-.62,0,.73),(.62,0,.73),.029,oak)
for j in range(5):
 x=j*.18-.36
 rod((x,0,.72),(x+.018,0,u(.28,.49)),.044,choice(['ad6036','6a3327','d7b483']),.062)
finish('Rack')
# Human scale in metres. The cloak, gaiters and spear are separate from the head pivot.
for name,hide in [('Tracker','a35b30'),('Ranger','5b6b4e')]:
 legs=[]
 for i in [-1,1]:
  p=(.114*i,.062*i,.44)
  rod((.115*i,.08*i,.09),p,.062,'623f2d',.077)
  rod(p,(.083*i,0,.91),.078,'985736',.105)
  gem(.115*i,.08*i-.042,.07,.081,.139,.069,'4c372c')
  for z in [.17,.24,.33]:cone((.115*i,.076*i,z),.073,.074,.019,'ae8054')
  pivot=Vector((.083*i,0,.91))
  for j in range(len(V)):V[j]=Vector(V[j])-pivot
  leg=finish(name+('LeftLeg' if i<0 else 'RightLeg'))
  legs.append((leg,pivot))
 tube((0,0,0),[(.59,.245,.165),(.93,.156,.14),(1.29,.237,.159),(1.38,.126,.103)],hide,14)
 cone((0,0,.92),.182,.183,.071,'513627')
 for i in range(17):
  a=i*2.4;rod(vec(a,.137,1.36),vec(a,.244,u(1.1,1.29)),.064,choice(['543927','644633','886040']),.018)
 for i in range(10):
  x=u(-.17,.17);rod((x,.107,1.27),(x*1.39,.23,u(.51,.8)),.068,choice(['83502b','946038','ab723e']),.013)
 for i in [-1,1]:
  p=(i*.292,.016,1.016);q=(i*.39,-.15,1.09 if i==1 else .78)
  rod((i*.21,0,1.27),p,.082,'a86744',.057)
  rod(p,q,.059,'ba754c',.038)
  gem(*q,.048,.055,.069,'ac663d')
 rod((.35,-.1,.01),(.44,-.204,2.06),.016,'654731')
 rod((.44,-.204,2.06),(.45,-.21,2.27),.052,'989697',.001,5)
 for i in range(4):cone((.44,-.204,2.+i*.02),.024,.025,.012,'e5d0a0')
 root=finish(name)
 gem(0,0,.14,.116,.123,.161,'ad6c49',10)
 gem(0,.022,.21,.142,.153,.135,'32241e',10)
 gem(0,-.104,.073,.093,.057,.082,'402d23')
 gem(0,-.13,.144,.023,.033,.031,'ba7a54')
 for i in [-1,1]:
  gem(i*.051,-.118,.18,.019,.011,.01,'241b19')
  gem(i*.118,.011,.13,.022,.033,.045,'a66b4d')
 for i in range(12):
  a=i*.37-.5;rod(vec(a,.123,.22),vec(a,.148,u(-.06,.076)),.042,'38291e',.012)
 head=finish(name+'Head');head.parent=root;head.location.z=1.35
 for leg,pivot in legs:leg.parent=root;leg.location=pivot
# Architecture supplements for settlement rings.
for name,wall,roof in [('Hall','d6be9a','713f34'),('SnowHall','927259','e4e7dc'),('Adobe','c78b56','e1ae70'),('Stilt','926546','a69758'),('TowerHouse','97adb0','425065')]:
 if name=='Adobe':
  box(0,0,0,1,.8,.74,wall);box(0,0,.72,1.05,.86,.09,roof)
  box(0,-.405,0,.22,.04,.46,'4b3426')
 elif name=='TowerHouse':
  box(0,0,0,.8,.8,1.7,wall)
  for j in range(6):box(0,0,.16+.25*j,.82,.82,.13,roof)
 else:
  house(0,0,.85,wall,roof)
 for i in [-1,1]:
  for j in [-1,1]:rod((i*.34,j*.3,-.24),(i*.34,j*.3,.62),.04,oak)
 finish(name)
# Antlered stag, gazelle, reindeer and desert camel.
for label,hide,belly,scale in [('Hart','875035','d9b78e',1.),('Gazelle','b67639','f5d49a',.87),('Caribou','654f41','d8c8ad',.93),('Camel','a47547','dab582',1.26)]:
 gem(0,0,.55,.36,.129,.177,hide,9)
 gem(.04,0,.49,.25,.105,.139,belly)
 if label=='Camel':gem(-.047,0,.72,.169,.12,.153,hide)
 for a in [-1,1]:
  for b in [-1,1]:
   p=(a*.215,b*.088,.53);q=(a*.247,b*.083,.23);r=(a*.27+b*.032,b*.089,.035)
   rod(p,q,.061,hide,.024,5)
   rod(q,r,.024,belly,.014,5)
   gem(*r,.038,.023,.025,'40342e',5)
 rod((.23,0,.57),(.38,0,.86),.12,hide,.064)
 gem(.409,0,.863,.099,.072,.089,hide)
 rod((.441,0,.86),(.563,0,.818),.071,hide,.041)
 gem(.562,0,.82,.024,.04,.024,'302622',6)
 rod((-.29,0,.61),(-.39,0,.52),.049,belly,.014)
 for side in [-1,1]:
  gem(.46,.059*side,.89,.016,.012,.011,'2d221b',5)
  rod((.37,0,.887),(.316,.106*side,.966),.049,hide,.006)
  if label=='Camel':continue
  prev=(.382,.034*side,.932)
  for j in range(4):
   spread=.04 if label=='Gazelle' else .073
   q=(.362-j*.035,(.045+spread*j)*side,.958+j*.078)
   rod(prev,q,.016,'4d382e' if label=='Gazelle' else 'dcc7a2',.008,5)
   if j in [1,2] and label!='Gazelle':rod(q,Vector(q)+Vector((.065,0,.085)),.012,'e2d1a5',.004,5)
   prev=q
 for j in range(len(V)):V[j]=Vector(V[j])*scale
 finish(label)
for s in [-1,1]:
 sheet([(0,0,.01),(s*.41,.02,.13),(s*.31,.16,.092)],'dedbd2')
 sheet([(s*.41,.02,.13),(s*.31,.16,.092),(s*.68,.24,.049)],'383b45')
gem(0,0,0,.058,.18,.048,'dcdad4',6)
finish('Gull')
bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/fieldwork.glb'),export_format='GLB',export_yup=True,export_vertex_color='MATERIAL')
# Arrange the editable source as a contact sheet. Runtime instances use local origins.
for i,o in enumerate([o for o in bpy.context.scene.objects if o.parent is None]):
 o.location=(i%8*2-7,i//8*2-5,0)
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.shading.color_type='VERTEX'
   area.spaces.active.region_3d.view_distance=18
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('tools/Fieldwork.blend'))
