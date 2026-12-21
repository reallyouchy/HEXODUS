"""New leader figures, built with the atelier helpers. python3.11 tools/leaders.py"""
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
for k,name in [(10,'Pachacuti'),(11,'WuZetian'),(12,'Kamehameha'),(13,'Harald')]:
 skin={10:'a8653f',11:'e8b68a',12:'8a5233',13:'e9c09a'}[k]
 cloth={10:'c9a227',11:'b8323a',12:'e0b030',13:'4c6a8a'}[k]
 accent={10:red,11:gold,12:red,13:gray}[k]
 hair={10:black,11:black,12:black,13:'c08a3a'}[k]
 leader=True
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
 if k in (0,3,6,8,11):
  for i in [-1,1]:
   rod((.161*i,0,.34),(.218*i,0,-.142),.092,hair,.119)
   if k==0:
    for j in range(3):cone((i*.215,0,-.126+j*.048),.12,.12,.017,gold)
 if k in [2,4,5,7,13]:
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
  if k==10:
   box(0,-.2,.3,.2,.03,.12,red)
   for j in range(3):rod((-.06+j*.06,.02,.33),(-.1+j*.1,.05,.66),.02,[ivory,dark,ivory][j],.006)
  if k==11:
   cone((0,0,.33),.2,.15,.24,gold,12)
   for i in [-1,1]:rod((.18*i,0,.42),(.2*i,-.02,.2),.012,gold,.012)
   box(0,0,.58,.3,.08,.03,dark)
  if k==12:
   tube((0,0,.3),[(0,.2,.21),(.1,.2,.2)],red,10)
   for j in range(5):gem(0,-.18+j*.09,.42+sin(j*.7)*.07,.05,.06,.06,gold)
  if k==13:
   cone((0,0,.3),.235,.06,.26,gray,8)
   box(0,-.21,.24,.04,.03,.14,gray)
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
roots=[o for o in bpy.context.scene.objects if not o.parent]
bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/leaders.glb'),export_format='GLB',export_yup=True,export_vertex_color='MATERIAL')
