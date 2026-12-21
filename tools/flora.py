"""Fuller trees and boulders for the painterly look. python3.11 tools/flora.py -> art/flora.glb"""
import bpy, bmesh, os, random, math
from mathutils import Vector, noise
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
mat=bpy.data.materials.new('Enamel');mat.use_nodes=True
nt=mat.node_tree;vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Color'
nt.links.new(vc.outputs[0],nt.nodes.get('Principled BSDF').inputs['Base Color'])
def hexc(h,f=1.):return tuple(min(1.,int(h[i:i+2],16)/255*f) for i in (0,2,4))+(1.,)
class Build:
    def __init__(s):s.bm=bmesh.new();s.col=s.bm.loops.layers.color.new('Color')
    def blob(s,c,r,col,sub=3,jit=.22,squash=(1,1,1),var=.12):
        g=bmesh.ops.create_icosphere(s.bm,subdivisions=sub,radius=r)
        for v in g['verts']:
            n=v.co.normalized()
            k=1+jit*(noise.noise(n*2.3+Vector(c))*1.0)
            v.co=Vector((v.co.x*k*squash[0],v.co.y*k*squash[1],v.co.z*k*squash[2]))+Vector(c)
        s.paint(g['verts'],col,var)
    def cone(s,c,r,h,col,seg=14,var=.1,droop=.0):
        g=bmesh.ops.create_cone(s.bm,cap_ends=True,segments=seg,radius1=r,radius2=0.,depth=h)
        for v in g['verts']:
            a=math.atan2(v.co.y,v.co.x)
            if v.co.z<0:
                k=1+.18*math.sin(a*3+random.random()*6)
                v.co.x*=k;v.co.y*=k;v.co.z-=droop*random.random()
            v.co+=Vector(c)+Vector((0,0,h/2))
        s.paint(g['verts'],col,var)
    def trunk(s,c,r,h,col):
        g=bmesh.ops.create_cone(s.bm,cap_ends=True,segments=7,radius1=r,radius2=r*.6,depth=h)
        for v in g['verts']:v.co+=Vector(c)+Vector((0,0,h/2))
        s.paint(g['verts'],col,.08)
    def paint(s,verts,col,var,lift=0.):
        vs=set(verts)
        zs=[v.co.z for v in verts];z0,z1=min(zs),max(zs)+1e-6
        for f in s.bm.faces:
            if all(v in vs for v in f.verts):
                k=random.uniform(1-var,1+var)
                top=sum(v.co.z for v in f.verts)/len(f.verts)
                k*=1-lift*.5+lift*(top-z0)/(z1-z0)
                c=hexc(col,k)
                for l in f.loops:l[s.col]=c
    def fir_tier(s,c,r,h,col,spikes=9):
        # A star-shaped skirt of drooping branches with ragged tips.
        bm=s.bm
        top=bm.verts.new(Vector(c)+Vector((0,0,h)))
        ring=[]
        n=spikes*2
        for i in range(n):
            a=i/n*math.tau+random.uniform(-.08,.08)
            rr=r*(1. if i%2==0 else .55)*random.uniform(.85,1.15)
            z=-random.uniform(.0,.08)*h if i%2==0 else .12*h
            ring.append(bm.verts.new(Vector(c)+Vector((math.cos(a)*rr,math.sin(a)*rr,z))))
        mid=bm.verts.new(Vector(c)+Vector((0,0,.15*h)))
        made=[]
        for i in range(n):
            made.append(bm.faces.new((top,ring[i],ring[(i+1)%n])))
            made.append(bm.faces.new((mid,ring[(i+1)%n],ring[i])))
        s.paint([top,mid]+ring,col,.12,lift=.8)
    def finish(s,name):
        bmesh.ops.recalc_face_normals(s.bm,faces=s.bm.faces)
        m=bpy.data.meshes.new(name);s.bm.to_mesh(m);s.bm.free()
        for p in m.polygons:p.use_smooth=True
        m.materials.append(mat)
        o=bpy.data.objects.new(name,m);bpy.context.collection.objects.link(o)
bark='5a4030'
# Conifers: tall, narrow, many ragged tiers, darker below and sunlit at the tips.
def conifer(name,height,width,tiers,cols,trunk_h):
    b=Build();b.trunk((0,0,0),.035,trunk_h,bark)
    for k in range(tiers):
        f=k/(tiers-1)
        z=trunk_h*.55+f*(height-trunk_h*.55)
        r=width*(1-f)**.9+.02
        b.fir_tier((0,0,z),r,height/tiers*1.9,cols[k%len(cols)],spikes=random.choice([7,8,9]))
    b.finish(name)
conifer('Pine',1.5,.32,9,['22402b','28492f','1f3a28'],.3)
conifer('Spruce',1.3,.28,8,['2d5134','33583a','2a4a30'],.25)
# Broadleaf in summer green, autumn gold and autumn red
for name,cols in [('Oak',['4c6a36','435f30','57773c']),('Birch',['b9923a','a8802e','c49f48']),('Maple',['a5552c','924524','b0663a'])]:
    b=Build();b.trunk((0,0,0),.05,.5,'d8d2c4' if name=='Birch' else bark)
    for j in range(6):
        a=j*1.05+random.random();r=random.uniform(.1,.2)
        b.blob((math.cos(a)*r,math.sin(a)*r,.55+random.uniform(-.05,.22)),random.uniform(.15,.22),cols[j%3],sub=2,jit=.35)
    for j in range(5):
        a=j*1.3+random.random();r=random.uniform(.05,.12)
        b.blob((math.cos(a)*r,math.sin(a)*r,.78+random.uniform(0,.15)),random.uniform(.11,.16),cols[(j+1)%3],sub=2,jit=.35)
    b.finish(name)
# Acacia: flat crown
b=Build();b.trunk((0,0,0),.04,.55,bark)
b.blob((0,0,.62),.32,'6f7a35',sub=2,jit=.2,squash=(1.2,1.2,.35));b.finish('Acacia')
# Boulders
b=Build();b.blob((0,0,.08),.18,'a39a8c',sub=2,jit=.35,squash=(1.3,1.,.75),var=.15);b.blob((.2,.05,.05),.1,'958c80',sub=1,jit=.3);b.finish('Rocks')
bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/flora.glb'),export_format='GLB',export_yup=True,export_vertex_color='MATERIAL')
