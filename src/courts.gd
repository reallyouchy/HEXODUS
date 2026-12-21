extends RefCounted
## Shot azimuth, camera elevation, framing height, shoulder turn, chin tilt,
## greeting bow, left/right arm lift, pace, costume dye and secondary thread.
const PROFILES={
 "Cleopatra":[-14,1.78,1.43,17,-5,6,12,3,.86,"116276","37d9d0"],
 "Alexander":[21,1.12,1.55,-24,3,11,5,16,1.14,"942d36","203f67"],
 "Mansa":[10,1.61,1.48,14,-4,14,17,2,.78,"203975","f6eaca"],
 "Tomyris":[-24,1.31,1.52,21,6,4,3,11,1.09,"61233d","54c4bd"],
 "Pachacuti":[-9,1.02,1.68,-14,-2,8,13,4,.94,"982b29","f9bd36"],
 "WuZetian":[16,1.94,1.38,-18,5,9,4,5,.81,"651932","e95040"],
 "Kamehameha":[-19,1.08,1.74,19,-4,5,16,2,.91,"b92622","ffcf37"],
 "Harald":[25,1.29,1.58,-21,-6,15,4,12,1.06,"203451","a2b7bd"],
 "Cyrus":[-18,1.59,1.51,12,3,12,8,5,.84,"46256e","41beb1"],
 "Himiko":[12,2.03,1.63,16,-7,19,3,7,.76,"81313e","f8ebcd"],
 "Moctezuma":[-6,1.17,1.86,-13,5,7,15,3,.99,"086969","41c88e"],
 "Amanirenas":[20,1.24,1.48,-16,-3,3,8,14,1.02,"1b3c61","ea7542"],
 "Pakal":[8,.86,1.72,-11,-9,8,9,4,.84,"1d6a52","2fd6a4"]
}
const GOLD="efb850"
const DARK="332335"
var key
var p
var mats={}
func _init(id):
 key=id
 p=PROFILES.get(id)

func shot(cam,setup,t,close,drift):
 # Each entrance approaches from a different landmark or height.
 var move={"Cleopatra":[-26,.4],"Alexander":[37,-.87],"Mansa":[-19,.85],"Tomyris":[33,-.53],"Pachacuti":[-12,1.65],"WuZetian":[0,.57],"Harald":[-36,-.69],"Cyrus":[24,.71],"Himiko":[-27,1.15],"Amanirenas":[31,-.89]}.get(key,[p[3]*.69,0.])
 var a=deg_to_rad(p[0]+(1.-t)*move[0])
 var right=Vector3(cos(a),0,-sin(a))
 var out=Vector3(sin(a),0,cos(a))
 var h=p[2]
 var center=1.54+(h-1.45)*.38
 if key=="Moctezuma":center+=.105
 if key=="Mansa":center+=.074
 var elevation=p[1]
 var offset=.185
 if not setup:
  h=lerp(2.78,h*lerp(1.09,.86,close),t)
  center=lerp(1.18,center+.095*close+.038,t)
  elevation=lerp(1.32+move[1],elevation,t)
  offset=.097
 var ritual=key=="Moctezuma"
 if ritual:
  h=1.14 if setup else lerp(2.18,lerp(1.25,.83,close),t)
  center=1.87 if setup else lerp(1.52,1.84+.045*close,t)
  elevation=.79 if setup else lerp(.33,1.02,t)
  offset=.147 if setup else .024
 else:
  h*=.72 if setup else lerp(.91,.71,t)
  center+=.116 if setup else .07*t
  elevation+=(p[1]-1.54)*.38
 if key=="Kamehameha":
  h=lerp(2.89,1.89 if setup else (1.86 if war else 1.64),t)
  center=lerp(1.02,1.52,t)
  elevation=lerp(1.56,1.93,t)
  offset=.123 if setup else .082
  right=Vector3.RIGHT.rotated(Vector3.UP,deg_to_rad(p[0]))
  out=right.cross(Vector3.UP)
 cam.fov=30.
 var target=path_offset+Vector3.UP*center-right*h*cam.get_viewport().size.aspect()*offset
 cam.look_at_from_position(target+out*h*1.866+Vector3.UP*(elevation-center)+drift,target+drift*.28)

func part(parent,c,x,y,z,w,h,d,shape="box",angle=0.):
 var n=MeshInstance3D.new()
 var mesh
 if shape=="box":mesh=BoxMesh.new()
 elif shape=="bead":
  mesh=SphereMesh.new()
  mesh.radial_segments=10
  mesh.rings=5
 else:
  mesh=CylinderMesh.new()
  mesh.height=1.
  mesh.radial_segments=4 if shape=="pyramid" else 16
  mesh.rings=1
  if shape in ["cone","pyramid"]:mesh.top_radius=0.
  if shape=="robe":mesh.bottom_radius=.33
  if shape=="roof":mesh.top_radius=.23
 n.mesh=mesh
 if not mats.has(c):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.43 if c==GOLD else .86
  if c==GOLD:m.metallic=.42
  if c in ["ffdb86","ff9452"]:
   m.emission_enabled=true
   m.emission=Color(c)
   m.emission_energy_multiplier=1.35
  mats[c]=m
 n.material_override=mats[c]
 n.position=Vector3(x,y,z)
 n.scale=Vector3(w,h,d)
 n.rotation_degrees.z=angle
 parent.add_child(n)
 return n

func pin(s,bone):
 var a=BoneAttachment3D.new()
 s.add_child(a)
 a.bone_name=bone
 return a

func dress(actor):
 var s=actor.find_children("*","Skeleton3D",true,false)[0]
 var chest=pin(s,"chest")
 var head=pin(s,"head")
 var large=s.get_bone_global_rest(s.find_bone("head")).origin.y>1.6
 var r=1. if large else .78
 var dye=p[9]
 var silk=p[10]
 actor.rotation_degrees.y=p[0]+p[3]
 # Fitted mantles, collars and regalia follow the skinned body.
 if key in ["Alexander","Harald","Kamehameha","Cyrus","Mansa","Tomyris","Amanirenas","Moctezuma","Pakal"]:
  part(chest,dye,0,-.29,-.166,.87*r,1.02,.17,"roof")
  for side in [-1,1]:
   part(chest,dye,.245*r*side,.119,-.02,.32*r,.22,.38*r,"bead")
   part(chest,GOLD,.208*r*side,.13,.161*r,.076,.076,.035,"bead")
 if key in ["WuZetian","Mansa","Cyrus","Alexander","Amanirenas","Pachacuti","Himiko"]:
  part(chest,dye,0,-.035,0,.57*r,.4,.402*r,"robe")
  part(chest,GOLD,0,-.212,0,.421*r,.041,.301*r,"tube")
 if key in ["Cleopatra","Pachacuti","Amanirenas","Moctezuma","Kamehameha","Mansa","Pakal"]:
  for j in 3:
   for i in range(-7,8):
    var a=i*.154
    part(chest,[GOLD,silk,dye][j] if i%3 else GOLD,sin(a)*(.204+j*.023)*r,.188-cos(a)*(.103+j*.041),cos(a)*(.209+j*.009)*r,.045*r,.051,.023,"bead" if key in ["Mansa","Kamehameha"] else "box",a*32).rotation.y=a
  part(chest,GOLD,0,-.048,.235*r,.104,.104,.029,"bead" if key=="Pachacuti" else "box",45)
  part(chest,silk,0,-.048,.254*r,.052,.052,.021,"bead")
 match key:
  "Cleopatra":
   part(head,"123653",0,.286,-.02,.31,.19,.31,"robe")
   part(head,GOLD,0,.21,0,.312,.028,.326,"tube")
   part(head,GOLD,0,.27,.164,.041,.113,.033,"bead")
   for side in [-1,1]:
    for j in 6:part(head,GOLD if j%2 else dye,side*.149,.144-j*.047,.067,.049,.048,.097,"tube")
  "Alexander":
   for i in range(-4,5):
    part(head,"a83027",0,.319-.004*i*i,-.041*i,.078,.178,.071,"bead").rotation.x=-i*.18
   for j in 4:part(chest,GOLD,0,.093-.051*j,.202-.009*j,.25-.03*j,.012,.023)
  "Tomyris":
   for j in 3:part(head,[silk,GOLD,dye][j],.116+.045*j,.33,-.06,.053,.37,.035,"bead",-24-10*j)
   for j in 9:part(chest,"c49a71",-.237+j*.059,.158-abs(j-4)*.007,.103,.094,.109,.106,"bead")
  "Mansa":
   for j in 3:part(head,silk,0,.272+j*.049,-.028,.417-j*.038,.134,.396,"bead",j*6-6)
   part(head,GOLD,0,.312,.17,.086,.086,.036,"box",45)
  "WuZetian","Himiko":
   for side in [-1,1]:
    part(chest,silk,.069*side,.025,.162,.047,.338,.018,"box",-side*36)
    for j in 3:
     part(head,GOLD,side*(.15+j*.032),.255-j*.019,0,.147,.025,.029,"bead",side*(32-j*20))
     part(head,GOLD,side*(.18+j*.03),.17,.035,.011,.15,.011)
     part(head,dye if key=="WuZetian" else "8af5be",side*(.18+j*.03),.085,.035,.027,.049,.026,"bead")
   if key=="WuZetian":part(head,DARK,0,.325,-.082,.259,.231,.23,"bead")
  "Pachacuti":
   for i in range(-4,5):part(head,dye,i*.032,.203,.167,.027,.058,.016)
   for i in range(-5,6):part(chest,silk,i*.03,-.048,.244,.016,.184,.016,"cone",-i*19)
  "Kamehameha":
   walking_rig=s
   part(head,"c51e18",0,.264,-.054,.348,.246,.43,"bead")
   part(head,"ffcb29",0,.321,-.062,.136,.319,.515,"bead")
   for j in 17:
    var a=j*.166-1.31
    part(head,"e93613" if j%4 else "ffb917",0,.309+.154*cos(a),-.063+.237*sin(a),.102,.111,.075,"bead").rotation.x=a
   for i in range(-6,7):part(chest,silk if i%2 else dye,i*.055,.099-abs(i)*.008,.16,.081,.215,.07,"bead",i*7)
  "Harald":
   for i in range(-7,8):part(chest,["716454","968779","524b45"][i%3],i*.049,.184-abs(i)*.009,.084,.119,.143+(.04 if i%2 else 0.),.224,"bead",i*6)
   part(chest,silk,0,.074,.217,.126,.126,.038,"bead")
  "Cyrus":
   for i in range(-2,3):
    for j in range(4):part(chest,GOLD if (i+j)%2 else silk,i*.066,.105-j*.078,.203-.009*j-.009*i*i,.046,.046,.022,"box",45)
  "Moctezuma":
   pigment(actor)
   for side in [-1,1]:
    part(head,"180d16",side*.052,.133,.155,.119,.028,.034,"bead",side*23)
    part(head,GOLD,side*.149,.037,.023,.071,.095,.036,"bead")
    part(head,"36cbbf",side*.149,.037,.045,.046,.062,.015,"bead")
   for i in range(-5,6):
    var a=i*.216
    part(head,GOLD,.158*sin(a),.194,.162*cos(a),.027,.029,.014,"box",45).rotation.y=a
   part(head,"0ce0cf",0,.214,.172,.046,.049,.022,"box",45)
   for i in range(-10,11):
    var a=i*.134
    part(head,["12564b",silk,"1a9290"][i%3],.439*sin(a),.145+.451*cos(a),-.172,.087,.502,.042,"bead",-rad_to_deg(a))
    part(head,GOLD,.317*sin(a),.145+.314*cos(a),-.119,.048,.063,.03,"bead",-rad_to_deg(a))
  "Pakal":
   # Jade mosaic crown, quetzal plumes and a jade bead pectoral.
   part(head,"1f7a5c",0,.27,-.03,.33,.2,.34,"robe")
   part(head,GOLD,0,.2,0,.34,.03,.35,"tube")
   for i in range(-3,4):part(head,"39c79a",i*.045,.25,.165,.04,.05,.02,"box",45)
   part(head,"e8e0c8",0,.33,.15,.07,.09,.03,"bead")
   for i in range(-9,10):
    var a=i*.15
    part(head,["0f6e4d","1fb07c","0b4f3a"][(i+9)%3],.36*sin(a),.3+.5*cos(a),-.2,.06,.62,.035,"bead",-rad_to_deg(a))
   for j in 9:part(chest,"2fd6a4" if j%2 else "1d8a66",-.2+j*.05,.04-abs(j-4)*.012,.21,.05,.05,.05,"bead")
   for side in [-1,1]:part(head,"2fd6a4",side*.15,.04,.03,.05,.05,.05,"bead")
  "Amanirenas":
   part(head,GOLD,0,.371,-.024,.219,.219,.041,"bead")
   for side in [-1,1]:part(head,dye,side*.098,.373,-.068,.089,.346,.067,"bead",-side*14)

func animate(player):
 # Work on local copies so returning to a court never accumulates offsets.
 var lib=AnimationLibrary.new()
 for name in player.get_animation_list():
  var clip=player.get_animation(name).duplicate(true)
  lib.add_animation(name,clip)
  if name=="RESET":continue
  for i in clip.get_track_count():
   if clip.track_get_type(i)!=Animation.TYPE_ROTATION_3D:continue
   var bone=str(clip.track_get_path(i)).get_slice(":",1)
   var count=clip.track_get_key_count(i)
   for j in count:
    var t=clip.track_get_key_time(i,j)/clip.length
    if key in ["Moctezuma","Kamehameha"] and bone in ["upperarm.R","forearm.R","hand.R"]:
     # Brace the staff to one side throughout the audience.
     var idle=player.get_animation("Idle")
     var track=idle.find_track(clip.track_get_path(i),Animation.TYPE_ROTATION_3D)
     if track>=0:clip.track_set_key_value(i,j,idle.rotation_track_interpolate(track,t*idle.length))
    var beat=sin(PI*t)*sin(PI*t) if name=="Greet" else .24*sin(TAU*t)
    var e=Vector3.ZERO
    match bone:
     "head":e=Vector3(p[5]*beat,-p[3]*.68,p[4]*(.55+beat))
     "neck":e.y=-p[3]*.24
     "spine":e.x=beat*p[5]*.42
     "upperarm.L":e.z=p[6]*(.48+beat)
     "upperarm.R":e.z=-p[7]*(.48+beat)
     "forearm.L":e.x=p[6]*(.7+beat)
     "forearm.R":e.x=p[7]*(.7+beat)
     _:continue
    if key=="Moctezuma" and bone=="head":e.x+=19.;e.z*=.27
    if name=="Greet":
     var sweep=sin(TAU*t)*beat
     match key:
      "Cleopatra":
       if bone=="head":e.y+=15*sweep
      "Alexander":
       if bone=="spine":e.y+=14*beat
      "Mansa":
       if bone=="forearm.L":e.z+=17*beat
      "Tomyris":
       if bone=="head":e.x-=11*beat
      "Pachacuti":
       if bone=="upperarm.R":e.z-=16*beat
      "WuZetian":
       if bone=="neck":e.z+=9*beat
      "Kamehameha":
       if bone=="spine":e.y-=17*sweep
      "Harald":
       if bone=="upperarm.R":e.x+=21*beat
      "Cyrus":
       if bone=="upperarm.L":e.z+=23*beat
      "Himiko":
       if bone=="spine":e.x+=14*beat
      "Moctezuma":
       if bone=="head":e.y-=8*beat
      "Amanirenas":
       if bone=="neck":e.x-=8*beat
      "Pakal":
       if bone=="head":e.x-=14*beat
       if bone=="upperarm.L":e.z+=19*beat
    clip.track_set_key_value(i,j,(clip.track_get_key_value(i,j)*Quaternion.from_euler(e*PI/180.)).normalized())
 for old in player.get_animation_library_list():player.remove_animation_library(old)
 player.add_animation_library("",lib)
 player.speed_scale=p[8]

func scenery(room):
 var b=Node3D.new()
 room.add_child(b)
 b.rotation_degrees.y=p[0]
 if key=="Kamehameha":
  kona(b)
  return
 if key=="Pakal":
  lakamha(b)
  return
 signature(b)
 var stone="ceb288"
 var wood="672f26"
 var roof="243447"
 var sea="237f92"
 var red="ae3629"
 var dye=p[9]
 for i in range(-6,6):
  var h=1.55+1.9*abs(sin(i*3.74))
  if key in ["Pachacuti","Harald","Himiko","Kamehameha"]:h+=2.
  part(b,"526478" if key!="Kamehameha" else "245f53",i*3,0,-13,7,h*2,6,"cone")
  if key in ["Pachacuti","Harald","Himiko"]:part(b,"cbdde0",i*3,h*.87,-13,2.11,h*.31,2.11,"cone")
 if key in ["Kamehameha","Harald","Himiko","Moctezuma","Cleopatra"]:
  part(b,sea if key!="Harald" else "3f596b",0,.05,-8,32,.1,14)
  for i in 31:part(b,"96cad1",7*sin(i*32.),.108,-1.6-i*.23,.29+abs(sin(i)),.009,.043)
 for side in [-1,1]:
  var x=side*(1.89 if side<0 else 2.47)
  match key:
   "Cleopatra","Amanirenas":
    for i in 3:
     var y=(3.37 if side<0 else 4.3)-i*.74
     var w=y*(1.65 if key=="Cleopatra" else .69)
     part(b,stone if key=="Cleopatra" else "b36a43",side*(4.2+i*2.4),y*.5,-6-i,w,y,w,"pyramid").rotation.y=.78
    part(b,stone,x,1.8,-1.65,.49,3.6,.49,"tube" if key=="Cleopatra" else "box")
    for j in 8:part(b,[dye,GOLD,"29778a",red][j%4],x,.34+j*.39,-1.65,.51,.094,.51,"tube" if key=="Cleopatra" else "box")
    if key=="Amanirenas":
     for j in 4:part(b,wood,x+.32*side,1.48,-2-j*.33,.076,2.96,.076)
   "Alexander","Cyrus":
    for i in 5:
     var u=side*(1.52+i*.78)
     part(b,"ede1bd",u,1.45,-2-i*.71,.32,2.9,.32,"tube")
     for y in [.23,2.67,2.85]:part(b,GOLD if key=="Cyrus" else stone,u,y,-2-i*.71,.477,.12,.477,"tube")
     if i%2==0:part(b,dye,u+.38*side,1.95,-2.34-i*.71,.56,1.72,.04)
     if key=="Cyrus":part(b,"147580",u,1.3,-2-i*.71,.34,.88,.34,"tube")
    part(b,stone,0,3,-2,14,.35,.62)
    if key=="Cyrus":part(b,"326550",x*.55,1,-5,.85,3.2,.85,"bead")
   "Mansa":
    for j in 6:
     var u=side*(2.5+j*1.3)
     var h=3.3-.42*(j%3)
     part(b,"b97147",u,h*.5,-5,1.74,h,1.7,"roof")
     part(b,stone,u,h+.1,-5,.21,.33,.21,"bead")
     for n in 5:part(b,wood,u,.42+.49*n,-4.35,.084,.087,1.25)
    part(b,dye,x,3.19,-1.51,3.79,.16,2.45,"box",side*17)
   "Tomyris":
    for j in 3:
     var u=side*(2.51+j*2.45)
     part(b,stone,u,.62,-4-j,2.64,1.24,2.64,"tube")
     part(b,"ead8b6",u,1.68,-4-j,3.1,.94,3.1,"cone")
     part(b,dye,u,1.15,-4-j,2.67,.16,2.67,"tube")
    part(b,wood,x,1.56,-2,.052,3.12,.052)
    for j in 8:part(b,red,x+side*(j+.5)*.17,2.71+.09*sin(j*.85),-2,.186,.64-j*.068,.042)
   "Pachacuti","Moctezuma":
    for j in 9:
     var w=5.-j*.4
     part(b,"726965" if key=="Pachacuti" else "c8ad88",x*1.89,.19+j*.34,-6,w,.36,w)
     if key=="Pachacuti":part(b,"789037",x*1.89,.38+j*.34,-6,w,.07,w)
    if key=="Moctezuma":
     part(b,red,x*1.89,3.48,-6,1.,.77,1.02)
     part(b,roof,x*1.89,3.96,-6,1.24,.23,1.24)
    else:
     for j in 4:part(b,"827b65",side*2.26,.22+j*.42,-1.7,2.36-.19*j,.4,.73)
   "WuZetian","Himiko":
    if key=="WuZetian":
     for j in 4:
      part(b,red,x*1.79,.52+j*.92,-5,2.52-j*.35,.95,1.78)
      part(b,roof,x*1.79,1.+j*.92,-5,4.3-j*.51,.61,3.4,"roof")
     for j in 3:
      part(b,"ff9452",x,2.68-j*.63,-1.64,.39,.48,.39,"bead")
      part(b,GOLD,x,2.43-j*.63,-1.64,.054,.17,.054)
    else:
     part(b,red,side*2.4,1.37,-4,.29,2.74,.28,"tube")
     if side==1:
      for y in [2.16,2.71]:part(b,red,0,y,-4,6.6,.19,.23)
      part(b,roof,0,2.87,-4,7.2,.15,.47)
     for j in 18:part(b,["edb0bd","bd7390","f4d3dc"][j%3],side*(2.7+sin(j)*1.27),2.78+.46*cos(j*4.),-2-.17*(j%4),.87,.54,.64,"bead")
   "Harald":
    part(b,wood,side*3.7,.39,-5,4,.69,.78,"bead")
    part(b,wood,side*3.7,1.68,-5,.11,3.36,.11)
    for j in 9:part(b,red if j%2 else stone,side*3.7+(j-4)*.31,1.99,-5,.313,1.86,.081)
    for j in 6:part(b,dye if j%2 else GOLD,side*3.7+(j-2.5)*.45,.54,-4.65,.42,.42,.08,"bead")

# Project pigment in bind space so it follows speech and facial animation.
func pigment(actor):
 var node=actor.find_children("*","MeshInstance3D",true,false)[0]
 var ar=node.mesh.surface_get_arrays(0)
 var uv=PackedVector2Array()
 var depth=PackedVector2Array()
 for v in ar[Mesh.ARRAY_VERTEX]:
  uv.append(Vector2(v.x,v.y))
  depth.append(Vector2(v.z,0))
 ar[Mesh.ARRAY_TEX_UV]=uv
 ar[Mesh.ARRAY_TEX_UV2]=depth
 var painted=ArrayMesh.new()
 painted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
 node.mesh=painted
 var material=ShaderMaterial.new()
 material.shader=preload("res://art/festival.gdshader")
 node.material_override=material

var fire=[]
func flicker(t):
 for i in fire.size():
  var u=t*1.77+i*5.1
  fire[i].light_energy=(1.82 if i==0 else 1.24)*(1.+.071*sin(u*6.)+.056*sin(u*11.)+.065*sin(u*3.1))

func brazier(room,x,y,z,r):
 part(room,"3f1722",x,y-.77,z,.29*r,1.5,.29*r,"tube")
 part(room,"70351d",x,y-.13*r,z,.59*r,.25*r,.59*r,"robe")
 part(room,GOLD,x,y-.021*r,z,.61*r,.047*r,.61*r,"tube")
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=Vector2(1.15,1.15)*r
 n.position=Vector3(x,y+.508*r,z)
 var flame=ShaderMaterial.new()
 flame.shader=preload("res://art/brazier.gdshader")
 flame.set_shader_parameter("phase",x*13.)
 n.material_override=flame
 room.add_child(n)
 var light=OmniLight3D.new()
 light.position=Vector3(x,y+.23*r,z)
 light.light_color=Color("ff5918")
 light.omni_range=2.15*r
 room.add_child(light)
 fire.append(light)

const LIGHTS={
 "Cleopatra":["281943","ff8840","54c9ff"],"Alexander":["132643","efb070","86cbff"],
 "Mansa":["182653","eead4f","50cee1"],"Tomyris":["481a38","ff7744","fdb96b"],
 "Pachacuti":["22507d","ffc17a","9fdfff"],"WuZetian":["170c26","ea4934","ffac55"],
 "Kamehameha":["19346d","ff875a","74e8ff"],"Harald":["061733","367996","7efee1"],
 "Cyrus":["221237","d6776b","f3b45a"],"Himiko":["241736","ca7eac","87b6ff"],
 "Moctezuma":["010316","321129","51acfe"],"Amanirenas":["401432","fa6229","ffca68"],
 "Pakal":["02040d","1b2440","7fa6ff"]}
func light_stage(room,env,sky,sun,rim,lamp,motes):
 var palette=LIGHTS[key]
 sky.sky_top_color=Color(palette[0])
 sky.sky_horizon_color=Color(palette[1])
 sky.sky_curve=.32
 sky.sun_angle_max=1.
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color(palette[2])
 env.ambient_light_energy=.19
 env.fog_light_color=Color(palette[0])
 env.fog_density=.079
 sun.light_color=Color(palette[1]).lightened(.21)
 sun.light_energy=.37
 rim.light_color=Color(palette[2])
 rim.light_energy=1.46
 var side=1. if p[0]<0 else -1.
 lamp.look_at_from_position(Vector3(side*1.48,2.36,1.66),Vector3(0,1.72,0))
 lamp.spot_angle=21.
 lamp.spot_range=4.
 lamp.light_color=Color(palette[1]).lightened(.54)
 lamp.light_energy=2.15
 if key=="Kamehameha":
  sea_sky=sky
  sky.sky_top_color=Color("0c71c4")
  sky.sky_horizon_color=Color("a2ecff")
  sky.sky_curve=.21
  env.fog_density=.013
  env.fog_light_color=Color("95e4ed")
  env.ambient_light_energy=.35
  sun.light_energy=.78
  lamp.light_energy=1.32
  motes.emitting=false
 if key=="Pakal":
  var stars=PanoramaSkyMaterial.new()
  stars.panorama=load("res://art/firmament.jpg")
  stars.energy_multiplier=1.35
  env.sky.sky_material=stars
  env.background_energy_multiplier=1.2
  env.ambient_light_color=Color("4c5f9a")
  env.ambient_light_energy=.22
  env.fog_density=.012
  env.fog_light_color=Color("05110e")
  env.fog_sky_affect=0.
  sun.light_color=Color("9fb8ff")
  sun.light_energy=.32
  rim.light_color=Color("8fb0ff")
  rim.light_energy=1.15
  lamp.light_color=Color("ffa060")
  lamp.light_energy=1.05
  motes.amount=90
  motes.gravity=Vector3(0,.12,0)
  motes.material_override.albedo_color=Color("ffb46a")
  for sx in [-1,1]:brazier(room,sx*1.15,1.12,-.35,.8)
  return
 if key!="Moctezuma":return
 sun.light_energy=.027
 lamp.look_at_from_position(Vector3(-.26,1.06,.87),Vector3(0,1.88,0))
 lamp.light_color=Color("ff853d")
 lamp.spot_angle=32.
 lamp.spot_range=2.1
 lamp.shadow_enabled=false
 fire.append(lamp)
 var wash=OmniLight3D.new()
 wash.position=Vector3(.66,2.6,.48)
 wash.light_color=Color("3bbdff")
 wash.light_energy=.55
 wash.omni_range=2.
 room.add_child(wash)
 rim.look_at_from_position(Vector3(.99,2.35,-1.86),Vector3(0,1.65,0))
 rim.light_energy=1.54
 env.ambient_light_energy=.059
 env.fog_density=.105
 env.fog_light_color=Color("160c24")
 motes.amount=180
 motes.gravity=Vector3(.035,.19,0)
 motes.lifetime=3.8
 motes.position=Vector3(0,.63,-.38)
 motes.emission_box_extents=Vector3(2.,1.2,.72)
 motes.material_override.albedo_color=Color("ff923a")
 motes.scale_amount_min=.003
 motes.scale_amount_max=.014
 for sign_x in [-1,1]:
  brazier(room,sign_x*.95,1.29,.12,.85)
  for j in 4:
   var x=sign_x*(1.18+j*.88)
   var z=-2.3-j*.43
   var y=2.71+j*.55
   part(room,"351534",x,y*.5,z,.41,y,.41)
   part(room,"a44b28",x,y-.26,z,.51,.08,.52)
   brazier(room,x,y,z,.78)

var sea_material
var sea_sky
var fleet=[]
var walking_rig
var war=false
var path_offset=Vector3.ZERO
var shadows
func sail(root_node,z,r):
 var boat=Node3D.new()
 root_node.add_child(boat)
 boat.position=Vector3(0,.16,z)
 boat.scale=Vector3.ONE*r
 fleet.append(boat)
 for side in [-1,1]:
  part(boat,"593122",0,0,.33*side,3.8,.29,.23,"bead")
  for end in [-1,1]:part(boat,"512121",1.71*end,.11,.33*side,.68,.098,.13,"bead",end*26)
 for i in 6:part(boat,"a86536",-.95+i*.38,.109,0,.114,.09,.98)
 part(boat,"5c3726",.38,1.28,0,.046,2.59,.046,"tube",-8)
 # Stitched triangular oceanic sail with a curved leech.
 for i in 24:
  var t=i/24.
  var a=.18+.35*t
  var w=1.59*t*(.74+.26*t)
  part(boat,"b95029" if i in [5,6,17,21] else "ffe3aa",a-w*.5,.24+t*2.27,.028+.14*sin(t*PI),w+.055,.106,.036,"box",-6)
 part(boat,"603622",-.46,1.4,.03,.044,2.75,.044,"tube",28)
 part(boat,"da5533",.365,2.51,0,.48,.098,.035)

func kona(b):
 var coast=MeshInstance3D.new()
 coast.mesh=PlaneMesh.new()
 coast.mesh.size=Vector2(400,400)
 coast.position.y=.143
 var surf=ShaderMaterial.new()
 surf.shader=preload("res://art/kona.gdshader")
 sea_material=surf
 coast.material_override=surf
 b.add_child(coast)
 sail(b,-6.8,.93)
 sail(b,-11.,.77)
 sail(b,-16.,1.38)
 shadows=part(b,"775b40",0,.145,0,1.06,.008,.45,"bead")
 for i in 4:
  var x=2.26+i*1.45
  var z=-1.6-i*2.1
  var h=3.25+i*.43
  part(b,"835235",x+.43,h*.48,z,.19,h*1.08,.19,"tube",16)
  for j in 10:
   var a=TAU*j/10.
   for k in 3:
    var r=.38+k*.65
    var leaf=part(b,["166a4c","539b37","357f34"][j%3],x+r*cos(a),h-.155*k*k+.17*sin(j),z+r*sin(a),1.,.115,.45-.073*k,"bead",-k*22)
    leaf.rotation.y=-a
  for j in 6:part(b,"418538",x+.28*j,.27,z+.5,.18,.78,.21,"bead",j*24-53)
 for j in 14:
  var x=-26+j*3.8
  part(b,"fffada",x,4.1+.95*sin(j*6.04),-32,6.,.43+.36*cos(j*4.),1.6,"bead")

func process_stage(actor,elapsed,setup,calm,hostile):
 if not walking_rig:return
 war=hostile
 sea_material.set_shader_parameter("storm",float(war))
 if sea_sky:
  sea_sky.sky_top_color=Color("1a1d31" if war else "0c71c4")
  sea_sky.sky_horizon_color=Color("856f74" if war else "a2ecff")
 var seconds=7.2
 var u=1. if calm else clampf(elapsed/seconds,0.,1.)
 var phase=u*TAU*5.
 var stride=1.-smoothstep(.79,1.,u)
 var route=Vector3(1.1,0,-3.4)*(1.-u)
 path_offset=route.rotated(Vector3.UP,deg_to_rad(p[0]))
 actor.position=path_offset+Vector3(0,.145-stride*.056*abs(sin(phase)),0)
 actor.rotation_degrees.y=-37.+smoothstep(.62,1.,u)*(22. if war else 41.)
 shadows.position=route+Vector3.UP*.145
 for side in [-1,1]:
  var leg=".L" if side==1 else ".R"
  var bend=max(0.,cos(phase)*side)*stride
  for limb in ["thigh","shin"]:
   var id=walking_rig.find_bone(limb+leg)
   var swing=(side*.43*sin(phase)*stride+.23*bend) if limb=="thigh" else -.59*bend
   if war:swing+=side*.23 if limb=="thigh" else -.19
   walking_rig.set_bone_pose_rotation(id,walking_rig.get_bone_rest(id).basis.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,swing))
 var hand=walking_rig.find_bone("hand.R")
 var pose=walking_rig.get_bone_global_pose_no_override(hand)
 pose.basis=Basis(Vector3.UP,-.64 if war else 0.)*Basis(Vector3.RIGHT,.94 if war else .035*sin(phase)*stride)*pose.basis
 walking_rig.set_bone_global_pose_override(hand,pose,1. if war else 0.,war)
 for i in fleet.size():
  var boat=fleet[i]
  var t=0. if calm else elapsed
  boat.position.x=[-3.12,-7.68,6.54][i]+sin(t*.071+i)*1.1
  boat.position.y=.225+.058*sin(t*1.42+i)
  boat.rotation.z=.042*sin(t*1.34+i)

func signature(b):
 match key:
  "Cleopatra":
   # The Nile with palms along both banks under a setting sun.
   part(b,"2a6f7e",-1.2,.06,-5.5,40.,.04,3.4)
   part(b,"ffcf7a",-3.8,.09,-5.5,1.6,.01,3.2)
   for j in 12:
    var x=-14.+j*2.5
    for bank in [-3.4,-7.6]:
     var h=2.2+abs(sin(j*1.7+bank))*1.3
     part(b,"6b4a2a",x+.3*sin(j),h*.5,bank,.12,h,.12,"tube",8*sin(j*3.))
     for k in 7:part(b,["2f6b32","4c8a36"][k%2],x+.3*sin(j)+.5*cos(k*.9),h+.05*sin(k),bank+.5*sin(k*.9),.9,.08,.3,"bead",k*25)
   # Nile barque and setting sun.
   part(b,"ffdb86",-3.8,2.79,-9,1.53,1.53,.13,"bead")
   part(b,GOLD,-1.82,.32,-4,2.49,.34,.42,"bead")
   part(b,"643426",-1.71,.97,-4,.046,1.69,.046)
   for j in 14:part(b,"fbe6bb",-1.74,.58+j*.081,-4+.14*sin(j*.22),1.21-j*.031,.087,.05)
  "Alexander":
   # The army's camp at dusk: tents, campfires and Bucephalus close by.
   for j in 14:
    var x=2.5+(j%7)*1.9
    var z=-5.-int(j/7)*2.6-sin(j)*.5
    part(b,"d8c9a2" if j%3 else "b9a57c",x,.62,z,1.5,1.24,1.5,"pyramid").rotation.y=.4*j
    if j%3==0:part(b,"ff9452",x-.9,.18,z+.9,.25,.3,.25,"cone")
   part(b,"1e1714",1.9,.95,-1.6,1.25,.55,.42,"bead")
   part(b,"1e1714",2.55,1.25,-1.6,.22,.62,.2,"bead",-55)
   part(b,"1e1714",2.85,1.48,-1.6,.32,.2,.18,"bead",-15)
   for k in [-1,1]:
    for e in [-1,1]:part(b,"1e1714",1.9+e*.45,.4,-1.6+k*.13,.08,.85,.08,"tube")
  "Alexander":
   for j in 12:
    var x=-3.9+j*.32
    part(b,"733622",x,1.41,-2.5,.037,2.84,.037,"tube",-19)
    part(b,"ede2bd",x+.49,2.86,-2.5,.11,.35,.11,"cone",-19)
    part(b,"997736",x,.91,-1.86,.57,.57,.13,"bead")
    part(b,GOLD,x,.91,-1.77,.18,.18,.05,"bead")
  "Mansa":
   # A gold caravan of camels crossing toward the city.
   for i in 6:
    var x=2.4+i*1.35
    var z=-4.2-i*.35
    part(b,"b98a55",x,1.15,z,1.05,.5,.4,"bead")
    part(b,"b98a55",x,1.42,z,.42,.4,.32,"bead")
    part(b,"b98a55",x+.55,1.45,z,.14,.6,.14,"bead",-40)
    part(b,"a27748",x+.78,1.72,z,.26,.14,.14,"bead")
    for k in [-1,1]:
     for e in [-1,1]:part(b,"8a6440",x+e*.36,.5,z+k*.12,.07,1.,.07,"tube")
    part(b,GOLD,x-.1,1.25,z+.24,.28,.22,.12)
  "Mansa":
   for i in 3:
    var x=-1.19-i*.36
    part(b,"8b4527",x,.55,-.74,.36,1.1,.4)
    for j in 4+i:part(b,GOLD,x,1.12+.083*j,-.74,.24,.078,.17,"roof")
   for j in 8:part(b,"ffdb86",-2.56+j*.25,2.48-.32*sin(j*.41),-1.2,.079,.18,.079,"bead")
  "Tomyris":
   # Open steppe to the horizon, tufted grass and a grazing herd.
   for j in 90:part(b,["8a8a4c","a09a55","6f7a40"][j%3],12.*sin(j*7.1),.14,-1.-abs(cos(j*3.7))*16.,.35,.28,.35,"cone")
   for i in 5:
    var x=3.+i*1.6
    var z=-7.-i*.9
    part(b,"5a3524",x,.9,z,1.,.45,.35,"bead")
    part(b,"5a3524",x+.5,.92,z,.18,.55,.16,"bead",-60)
    part(b,"3b2318",x+.75,.72,z,.2,.3,.16,"bead",-20)
    for k in [-1,1]:
     for e in [-1,1]:part(b,"3b2318",x+e*.32,.4,z+k*.1,.07,.8,.07,"tube")
   part(b,"ff9452",-3.,2.42,-8,2.1,2.1,.19,"bead")
   for i in 4:
    var x=-1.5-i*1.74
    part(b,"452331",x,.86,-3,1.18,.54,.39,"bead")
    part(b,"452331",x+.48,1.19,-3,.31,.93,.29,"bead",-21)
    part(b,"452331",x+.71,1.53,-3,.6,.24,.22,"bead",-23)
    for k in [-1,1]:part(b,"452331",x+k*.38,.4,-3,.126,.86,.14,"tube",k*9)
  "Pachacuti":
   # Llamas on the terraces and a condor circling the peaks.
   for i in 4:
    var x=2.2+i*1.2
    var z=-3.4-i*.5
    part(b,["efe6d3","8b5a3a","d9c3a0"][i%3],x,.72,z,.7,.42,.32,"bead")
    part(b,["efe6d3","8b5a3a","d9c3a0"][i%3],x+.36,1.05,z,.13,.62,.13,"tube",-8)
    part(b,["efe6d3","8b5a3a","d9c3a0"][i%3],x+.42,1.38,z,.2,.16,.14,"bead")
    for k in [-1,1]:
     for e in [-1,1]:part(b,"5b4632",x+e*.24,.27,z+k*.09,.06,.55,.06,"tube")
   part(b,"14100e",-3.5,5.2,-9,.5,.16,.22,"bead")
   for side in [-1,1]:part(b,"14100e",-3.5+side*.95,5.28,-9,1.5,.05,.34,"box",side*8)
  "Pachacuti":
   for i in 27:
    var x=(i-13)*.23
    var y=1.25+.128*x*x
    part(b,"804e2a",x,y,-2.54,.24,.09,.84,"box",x*14)
    for z in [-2.16,-2.91]:part(b,"b48245",x,y+.46,z,.255,.045,.048,"box",x*14)
    if i%2==0:part(b,"9c6537",x,y+.22,-2.16,.047,.49,.044)
  "WuZetian":
   # Palace pond with drifting lanterns and a tall pagoda behind.
   part(b,"0f2a3a",3.6,.03,-4.,6.,.03,3.4,"tube")
   for j in 7:part(b,"8b1427" if j%2 else "2a1a22",-5.5,.6+j*1.05,-8.,2.6-j*.28,.45,2.6-j*.28,"roof")
   for j in 16:part(b,"ff9452",3.6+2.6*sin(j*2.3),.9+1.6*abs(sin(j*1.3))+.1*(j%3),-2.6-2.*abs(cos(j*1.9)),.16,.22,.16,"bead")
  "WuZetian":
   for j in 19:
    var a=(j-9)*.112
    part(b,"8b1427",1.35*sin(a),1.27+1.35*cos(a),-1.36,.32,1.78,.045,"box",-rad_to_deg(a))
    part(b,GOLD,1.35*sin(a),1.27+1.35*cos(a),-1.32,.017,1.79,.029,"box",-rad_to_deg(a))
  "Harald":
   # Fjord walls with snow, a dragon-prowed longship and low dawn mist.
   for side in [-1,1]:
    for j in 7:
     var x=side*(7.+j*2.6)
     var h=7.+4.*abs(sin(j*2.3))
     part(b,"3c4650",x,h*.45,-9-j*3.,5.,h,4.,"cone")
     part(b,"e6eef2",x,h*.82,-9-j*3.,1.6,h*.2,1.3,"cone")
   part(b,"4a2a1c",-2.6,.2,-6.5,4.2,.36,.8,"bead")
   part(b,"4a2a1c",-4.6,.62,-6.5,.16,.9,.16,"box",-28)
   part(b,"c9a24a",-4.82,1.05,-6.5,.24,.2,.16,"bead")
   part(b,"4a2a1c",-.6,.5,-6.5,.14,.7,.14,"box",30)
   part(b,"5a3a24",-2.6,1.7,-6.5,.06,2.8,.06)
   for k in 6:part(b,"a52a24" if k%2 else "eadfc6",-2.6,1.05+k*.3,-6.42,1.7,.3,.03)
   for k in 7:part(b,["9c2f25","c9a24a","2f4d6b"][k%3],-4.2+k*.52,.42,-6.1,.3,.3,.06,"bead")
   for j in 9:part(b,"d6e2ea",-16+j*4.,.5+.2*sin(j),-12.,6.,.5,2.5,"bead")
   for j in 16:part(b,"57342c",0,.11,.99-j*.32,3.48,.11,.302)
   for side in [-1,1]:
    for j in 5:
     part(b,"563720",side*1.48,.49,.26-j*.72,.19,1.,.19,"tube")
     part(b,"bb6329",side*1.46,.8,.26-j*.72,.21,.61,.64,"bead")
    part(b,"d6aa66",side*1.48,.94,-1.17,.07,.07,3.53)
  "Cyrus":
   # Winged guardian bulls flank the gate to the garden.
   for side in [-1,1]:
    var x=side*3.3
    part(b,"b9a27a",x,1.,-3.2,.7,1.1,1.6)
    part(b,"b9a27a",x,1.75,-2.55,.5,.6,.45,"bead")
    part(b,"3a2a22",x,1.62,-2.3,.32,.55,.12,"bead")
    part(b,GOLD,x,2.12,-2.55,.42,.2,.36,"tube")
    part(b,"a8906a",x+side*.05,1.55,-3.4,.12,1.,1.4,"box",side*12)
  "Cyrus":
   for i in 5:
    var x=-2.75+i*.4
    part(b,"244c48",x,1.02,-2.84,.41,2.25-.21*i,.66,"bead")
    for j in 4:part(b,"ea7382",x+.09*sin(j*3.),.95+j*.16,-2.49,.13,.12,.12,"bead")
   part(b,"59bcbf",-1.32,.17,-1.64,1.1,.18,3.11)
   for j in 9:part(b,"76d0e3",-1.32,.79,-1.64,.044,1.42,.04,"tube",j*5-20)
  "Himiko":
   # A lone snow-capped volcano over a still lake at dusk.
   part(b,"4a5468",3.5,3.2,-26,22.,6.4,14.,"cone")
   part(b,"eef2f6",3.5,5.6,-26,6.,1.6,3.8,"cone")
   part(b,"203247",0,.07,-11,34.,.03,9.)
  "Himiko":
   part(b,"ffdb86",-2.89,2.09,-6,1.53,1.53,.15,"bead")
   for j in 14:
    var x=3.78*sin(j*11.)
    part(b,"ff9452",x,.29,-1.7-.47*j,.27,.35,.27)
    part(b,"482636",x,.49,-1.7-.47*j,.34,.07,.34)
  "Moctezuma":
   # Canoes on Lake Texcoco and floating chinampa gardens.
   for i in 4:
    var x=-5.+i*3.2
    var z=-6.-i*.9
    part(b,"4a2c1c",x,.12,z,1.9,.14,.32,"bead")
    part(b,"2a1a12",x+.3,.45,z,.08,.5,.1,"bead")
   for j in 6:
    part(b,"3f6a2c",4.+(j%3)*2.1,.1,-8.-int(j/3)*2.4,1.6,.12,1.,"box")
    part(b,"5e9a3a",4.+(j%3)*2.1,.3,-8.-int(j/3)*2.4,1.,.3,.5,"bead")
  "Amanirenas":
   # War elephants of Kush beside the queen's guard.
   for i in 2:
    var x=3.+i*2.4
    var z=-3.8-i*1.2
    part(b,"6e665f",x,1.45,z,1.9,1.2,.95,"bead")
    part(b,"6e665f",x+1.,1.7,z,.75,.75,.7,"bead")
    part(b,"6e665f",x+1.38,1.1,z,.16,1.,.16,"tube",-12)
    for side in [-1,1]:
     part(b,"5f5852",x+.95,1.75,z+side*.36,.08,.55,.42,"bead")
     part(b,"efe6cf",x+1.3,1.3,z+side*.16,.05,.4,.05,"cone",-60)
    for k in [-1,1]:
     for e in [-1,1]:part(b,"5f5852",x+e*.6,.5,z+k*.28,.3,1.,.3,"tube")
    part(b,"8a3a22",x,2.15,z,.9,.15,.8)
  "Amanirenas":
   for i in 6:
    var x=-1.48-i*.38
    part(b,"653134",x,1.41,-1.44,.043,2.8,.044,"tube",14)
    part(b,"d39752",x-.36,2.86,-1.44,.129,.42,.129,"cone",14)
    part(b,"733224",x,.96,-1.2,.48,1.23,.11,"bead")
    part(b,GOLD,x,.96,-1.13,.093,.78,.061,"box",32)

## Lakamha': the king stands on the summit of his temple at night, the Milky Way overhead
## and the dark jungle canopy far below.
func lakamha(b):
 var lime="b8b3a0"
 var shade="6f6b5e"
 part(b,lime,0,-.18,0,3.4,.36,2.8)
 part(b,shade,0,-.02,0,3.0,.05,2.4)
 # Shrine with a pierced roof comb behind him.
 part(b,lime,0,.95,-1.75,3.0,1.9,1.1)
 for i in 3:part(b,"1c1a18",(i-1)*.92,.7,-1.19,.5,1.3,.05)
 part(b,shade,0,2.05,-1.75,3.3,.3,1.3)
 part(b,lime,0,2.9,-1.95,2.2,1.4,.25)
 for i in 4:part(b,"1c1a18",(i-1.5)*.5,2.9,-1.82,.22,.6,.05)
 part(b,"a8452f",0,1.92,-1.19,2.9,.12,.05)
 # Nine terraces falling away toward the camera.
 for j in 10:
  var w=3.8+j*1.55
  part(b,lime if j%2 else shade,0,-.55-j*.62,1.1+j*.62,w,.62,w*.55)
  part(b,"d3cdb8",0,-.4-j*.62,1.2+j*.62,1.4,.16,.5)
 # Jungle canopy below to the horizon.
 for i in 120:
  var x=sin(i*12.9898)*42.
  var z=-6.-abs(cos(i*78.233))*55.
  var r=1.6+abs(sin(i*4.1))*2.4
  part(b,["0a1f16","0d2a1c","07160f","123526"][i%4],x,-7.5+sin(i*.7)*.8,z,r*2.3,r*1.4,r*2.1,"bead")
 for side in [-1,1]:
  for i in 18:
   var x=side*(5.+abs(sin(i*3.3))*18.)
   var z=6.-i*2.
   part(b,["0a1f16","0d2a1c","07160f"][i%3],x,-6.+sin(i)*1.2,z,3.,2.,3.,"bead")
 # Distant temples breaking the canopy.
 for t in [[-14.,-30.,5.],[19.,-38.,6.5],[-27.,-48.,4.]]:
  for j in 6:part(b,shade,t[0],-6.5+j*t[2]*.22,t[1],t[2]*(1.6-j*.22),t[2]*.22,t[2]*(1.6-j*.22))
  part(b,lime,t[0],-6.5+6*t[2]*.22+.3,t[1],t[2]*.35,.7,t[2]*.3)
