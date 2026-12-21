"""Unit and wonder models added in Pass II polish, merged into the kit at run time. python3.11 tools/units.py"""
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
steel='7d8794'; dsteel='4c5560'; navy='2c3e5a'; olive='5f6b3a'; khaki='a89a6a'; white='ecece4'; stone='c9bca0'; jade='4fae8a'; bronze='b07a3a'; glass='8fd8f0'; skin='c89068'
def horse(y0=0,col=oak):
 tube((0,y0-.05,.55),[(0,.12,.13),(.5,.13,.14)],col,8,0,Matrix.Rotation(pi/2,3,'X'))
 rod((0,y0+.42,.68),(0,y0+.62,.98),.07,col,.06)
 gem(0,y0+.7,1.0,.06,.14,.06,col)
 for x in [-.08,.08]:
  for y in [y0-.0,y0+.4]:rod((x,y,.55),(x,y,.05),.035,col,.028)
def rider(y=.15,body=red,head=skin,helm=None):
 tube((0,y,.66),[(0,.12,.1),(.42,.13,.1),(.5,.1,.08)],body,8)
 gem(0,y,1.25,.085,.085,.1,head)
 if helm:gem(0,y,1.31,.095,.095,.07,helm)
def soldier(body,helm,gun=None):
 for x in [-.07,.07]:rod((x,0,0),(x,0,.62),.055,dsteel,.06)
 tube((0,0,.6),[(0,.17,.12),(.5,.2,.13),(.62,.12,.09)],body,8)
 gem(0,0,1.33,.1,.1,.12,skin)
 gem(0,0,1.42,.12,.12,.06,helm)
 if gun:rod((.16,-.05,.55),(.18,.35,1.15),.025,gun,.02)
# Chariot: wheeled car behind one horse
horse(.05)
box(0,-.42,.32,.34,.28,.24,oak)
for x in [-.2,.2]:tube((x,-.42,.25),[(-.02,.2,.2),(.02,.2,.2)],dark,10,0,Matrix.Rotation(pi/2,3,'Y'))
rider(-.42,red)
finish('Chariot')
horse(-.2,'8a6a4a');rider(-.05,'c8a050',skin,'9a8a6a');rod((.14,.1,.8),(.12,.75,1.05),.02,oak)
finish('Horseman')
horse(-.2,'d8d0c0');rider(-.05,steel,steel,steel);rod((.15,0,.9),(.12,.95,1.0),.025,white,.01)
box(0,-.25,.6,.36,.3,.08,red)
finish('Knight')
box(0,-.1,.18,.5,.35,.12,oak)
for x in [-.27,.27]:tube((x,-.1,.24),[(-.03,.24,.24),(.03,.24,.24)],dark,10,0,Matrix.Rotation(pi/2,3,'Y'))
rod((0,-.25,.3),(0,.55,.52),.11,'3a3a3a',.08)
finish('Cannon')
tube((0,0,0),[(0,.42,.14),(.25,.56,.2),(.42,.6,.24)],oak,10,0,None)
box(-.42,0,.42,.26,.4,.3,oak);rod((0,0,.4),(0,0,1.45),.03,oak);rod((-.25,0,.4),(-.25,0,1.15),.025,oak)
for z,w in [(.7,.42),(1.05,.34)]:box(0,0,z,.04,w*1.6,.28,ivory)
box(-.25,0,.75,.04,.5,.25,ivory)
finish('Galleon')
tube((0,0,0),[(0,.5,.13),(.22,.58,.18)],dsteel,10)
box(0,0,.22,.5,.24,.18,steel);rod((-.05,0,.4),(-.05,0,.75),.07,'2a2a2a',.06)
rod((.18,0,.36),(.48,0,.36),.04,'2a2a2a')
finish('Ironclad')
soldier(olive,'4c5a32',dark)
finish('Rifleman')
soldier(khaki,olive,dark);box(0,-.17,.75,.22,.1,.3,olive)
finish('Infantry')
tube((0,0,0),[(0,.62,.12),(.2,.68,.16)],steel,10)
box(.05,0,.2,.32,.2,.22,steel);box(.05,0,.42,.18,.14,.16,dsteel);rod((-.12,0,.36),(-.12,0,.66),.06,dsteel,.05)
rod((.35,0,.3),(.62,0,.32),.03,'2a2a2a');rod((-.35,0,.3),(-.6,0,.32),.03,'2a2a2a')
finish('Destroyer')
tube((0,-.6,.25),[(0,.04,.04),(.25,.11,.1),(1.0,.12,.1),(1.2,.03,.03)],steel,8,0,Matrix.Rotation(-pi/2,3,'X'))
for x in [-1,1]:tube((0,0,.25),[(0,.02,.32),(.6,.02,.12)],steel,4,0,Matrix.Rotation(pi/2*x,3,'Y'))
box(0,-.5,.25,.04,.25,.32,dsteel);gem(0,.35,.33,.06,.14,.05,glass)
finish('Jet')
tube((-.6,0,.12),[(0,.03,.03),(.15,.13,.13),(1.05,.13,.13),(1.2,.04,.04)],navy,10,0,Matrix.Rotation(pi/2,3,'Y'))
box(.05,0,.24,.22,.08,.18,navy)
finish('Submarine')
for x in [-.13,.13]:rod((x,0,0),(x,0,.55),.08,dsteel,.07)
box(0,0,.55,.42,.3,.45,steel);gem(0,.02,1.1,.13,.11,.1,glass)
for x in [-.27,.27]:rod((x,0,.95),(x,.05,.45),.06,dsteel)
rod((.3,0,.6),(.32,.5,.75),.05,'2a2a2a')
finish('Mech')
for x,y in [(-.35,-.35),(.35,-.35),(-.35,.35),(.35,.35)]:
 rod((0,0,.3),(x,y,.32),.03,dsteel);tube((x,y,.33),[(0,.18,.18),(.02,.18,.18)],glass,10)
gem(0,0,.3,.16,.16,.08,dsteel)
finish('Drone')
tube((0,-.7,.2),[(0,.06,.06),(.2,.2,.12),(1.1,.22,.12),(1.4,.05,.05)],white,8,0,Matrix.Rotation(-pi/2,3,'X'))
for x in [-1,1]:rod((0,-.2,.2),(.55*x,-.55,.15),.04,white,.02)
for x in [-.12,.12]:gem(x,-.75,.2,.07,.12,.07,glass)
finish('Warpship')
tube((0,0,0),[(0,.25,.25),(.12,.7,.7),(.18,.7,.7),(.3,.25,.25)],steel,16)
tube((0,0,.3),[(0,.12,.12),(.25,.12,.12)],dsteel,10)
for a in range(4):rod((0,0,.15),(cos(a*pi/2)*.95,sin(a*pi/2)*.95,.15),.04,glass)
finish('Station')
# Wonders
box(0,0,0,1.,1.,.18,stone);box(0,0,.18,.72,.72,.18,stone);box(0,0,.36,.44,.44,.18,stone)
for z,w in [(.18,1.),(.36,.72),(.54,.44)]:
 for a in range(8):gem(cos(a*pi/4)*w*.48,sin(a*pi/4)*w*.48,z+.02,.06,.06,.06,leaf)
cone((0,0,.54),.08,.08,.3,leaf)
finish('Gardens')
box(0,0,0,.5,.5,.2,stone)
for x in [-.08,.08]:rod((x,0,.2),(x*1.4,0,.75),.06,bronze,.07)
tube((0,0,.75),[(0,.13,.1),(.45,.15,.1)],bronze,8);gem(0,0,1.3,.1,.1,.12,bronze)
rod((.13,0,1.1),(.22,0,1.6),.03,bronze);gem(.22,0,1.65,.06,.06,.06,'ffd060')
finish('Colossus')
tube((0,0,0),[(0,.32,.32),(.25,.28,.28)],stone,8);tube((0,0,.25),[(0,.2,.2),(1.,.13,.13)],ivory,8)
tube((0,0,1.25),[(0,.16,.16),(.12,.16,.16)],stone,8);gem(0,0,1.43,.12,.12,.12,'ffd060')
finish('Lighthouse')
for x,y in [(-.4,-.4),(.4,-.4),(-.4,.4),(.4,.4)]:rod((x,y,0),(x*.3,y*.3,.7),.06,'6a5a4a',.04)
box(0,0,.35,.5,.5,.05,'6a5a4a');box(0,0,.7,.26,.26,.04,'6a5a4a')
rod((0,0,.7),(0,0,1.7),.07,'6a5a4a',.01)
finish('Tower')
box(0,0,0,.9,.9,.08,'9aa0a8');box(.3,0,.08,.08,.08,1.,'7a8088')
tube((0,0,.08),[(0,.12,.12),(1.05,.12,.12),(1.3,.03,.03)],white,10)
for a in range(3):rod((cos(a*2.1)*.12,sin(a*2.1)*.12,.12),(cos(a*2.1)*.22,sin(a*2.1)*.22,0),.04,white)
finish('Launchpad')
box(0,0,0,.9,.9,.4,'e0c8a8');gem(0,0,.4,.36,.36,.32,'c8a070',12)
for x,y in [(-.45,-.45),(.45,-.45),(-.45,.45),(.45,.45)]:rod((x,y,0),(x,y,.85),.05,'e0c8a8',.03)
finish('Dome')
box(0,0,0,1.,.7,.12,stone);box(0,0,.12,.8,.5,.3,red)
tube((0,0,.42),[(0,.62,.44),(.14,.3,.2)],'d8a030',4,pi/4)
finish('Palace')
for k in range(4):box(0,.3-k*.18,k*.15,1.-k*.12,.25,.15,'8a8a78')
box(.25,-.3,.6,.3,.2,.2,stone);box(-.2,-.3,.6,.25,.2,.18,stone)
finish('Terraces')
bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/units.glb'),export_format='GLB',export_yup=True,export_vertex_color='MATERIAL')
