extends Control
const Almanac=preload("res://src/almanac.gd")
var game
var globe
var ui
## The minimap is one mesh: every explored cell keeps its own colour in the middle and
## blends into its neighbours toward the corners.
var mini_mesh=ArrayMesh.new()
var mini_of=[null,-1]
var mini_cells={}
var mini_tints={}
var mini_points=PackedVector2Array()
var mini_colors=PackedColorArray()
var mini_index=PackedInt32Array()
const MINI_SEA=Color("0d2435")
var weather=[]
var elapsed=0.
var hovered=-1
var last_mouse=Vector2.ZERO
var last_view=Vector3.ZERO
var wind=0
var guiding=false
var cloud=false
var land_marks={}
var last_lanes={}
var flash_until=0
var flash_partner=-1
var flash_owner=-1
var show={"wonders":true,"res":false,"yield":false,"names":true,"units":true}
var mover=null
var route_key=[]
var preview=[]
var map_origin=Vector2(26,651)
const SIZE=Vector2(236,118)

func rebuild(full=true):
	var partners=[]
	for lane in game.p.get("lanes",[]):
		if lane.partner!=game.active and lane.partner not in partners:
			partners.append(lane.partner)
			if game.active in last_lanes and lane.partner not in last_lanes[game.active]:flash_trade(lane.partner)
	last_lanes[game.active]=partners
	route_key=[]
	refresh_mini(full)
	weather.clear()
	var rng=RandomNumberGenerator.new()
	rng.seed=game.turn
	for j in 135:weather.append(Vector2(rng.randf()*1440,rng.randf()*810))

func flat(v):return Vector2(atan2(v.x,v.z)/TAU+.5,(1.-v.y)*.5)

func add_mini(i):
	var t=game.world.tiles[i]
	var pt=flat(t.p)
	var base=mini_points.size()
	var beside=[]
	if absf(t.p.y)>.999999:
		# A cell centered on a pole has a full turn of longitude. Project it as a thin cap
		# so its boundary cannot cross itself at the map seam.
		var edge=flat(t.corners[0]).y
		mini_points.append_array([Vector2(0,pt.y),Vector2(1,pt.y),Vector2(1,edge),Vector2(0,edge)])
		mini_index.append_array([base,base+1,base+2,base,base+2,base+3])
	else:
		var n=t.corners.size()
		for c in t.corners:
			var q=flat(c)
			if q.x-pt.x>.5:q.x-=1.
			elif pt.x-q.x>.5:q.x+=1.
			mini_points.append(q.lerp(pt,.72))
			mini_points.append(q)
			# The two neighbours that share this corner.
			var a=-1
			var b=-1
			var da=-2.
			var db=-2.
			for j in t.adj:
				var d=c.dot(game.world.tiles[j].p)
				if d>da:
					b=a
					db=da
					a=j
					da=d
				elif d>db:
					b=j
					db=d
			beside.append([a,b])
		for k in n:
			var x=base+2*k
			var y=base+2*((k+1)%n)
			if k>0 and k<n-1:mini_index.append_array([base,x,y])
			mini_index.append_array([x,x+1,y+1,x,y+1,y])
	mini_colors.resize(mini_points.size())
	mini_cells[i]=[base,beside]

func refresh_mini(full):
	var tiles=game.world.tiles
	if not is_same(mini_of[0],tiles) or mini_of[1]!=game.active:
		mini_of=[tiles,game.active]
		mini_cells.clear()
		mini_tints.clear()
		mini_points.clear()
		mini_colors.clear()
		mini_index.clear()
	var dirty={}
	for i in game.p.seen:
		var fresh=not mini_cells.has(i)
		if fresh:add_mini(i)
		elif not full:continue
		var c=globe.tint(i)
		if not fresh and mini_tints[i]==c:continue
		mini_tints[i]=c
		dirty[i]=true
		for j in tiles[i].adj:dirty[j]=true
	if dirty.is_empty():return
	for i in dirty:
		if not mini_cells.has(i):continue
		var cell=mini_cells[i]
		var own=mini_tints[i]
		if cell[1].is_empty():
			for k in 4:mini_colors[cell[0]+k]=own
		for k in cell[1].size():
			mini_colors[cell[0]+2*k]=own
			mini_colors[cell[0]+2*k+1]=(own+mini_tints.get(cell[1][k][0],MINI_SEA)+mini_tints.get(cell[1][k][1],MINI_SEA))/3.
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=mini_points
	arrays[Mesh.ARRAY_COLOR]=mini_colors
	arrays[Mesh.ARRAY_INDEX]=mini_index
	mini_mesh.clear_surfaces()
	mini_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

func _process(delta):
	if not visible or not game:return
	elapsed+=delta
	if elapsed<.038:return
	wind+=1
	var mouse=get_global_mouse_position()
	var view=Vector3(globe.lat,globe.lon,globe.range_now)
	if mouse!=last_mouse or not last_view.is_equal_approx(view):
		last_view=view
		hovered=globe.pick(mouse)
		last_mouse=mouse
	queue_redraw()
	elapsed=0.

func tag(pos,caption,col=Color("f0cf8d"),r=14):
	var w=ui.BODY.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,r).x+19
	var rect=Rect2(pos-Vector2(w/2.,14),Vector2(w,27))
	draw_rect(rect,Color("071826ea"))
	draw_rect(rect,col,false,1.)
	draw_string(ui.BODY,rect.position+Vector2(9,18),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,r,col)

func _draw():
	if not game or not globe or not visible:return
	effects()
	if cloud and globe.motion and globe.local_weather!="" and globe.range_now<10.:
		for start in weather:
			var snow=globe.local_weather=="Snow"
			var pos=(start+Vector2(-wind*2.,wind*(1.7 if snow else 13.))).posmodv(Vector2(1440,810))
			if snow:draw_circle(pos,1.8,Color(1,1,1,.66))
			else:draw_line(pos,pos+Vector2(-4,13),Color(.6,.85,1,.35),1.4)
	if globe.motion and globe.range_now<6. and globe.center_id in game.p.seen:
		var tile=game.world.tiles[globe.center_id]
		if tile.bio in ["Forest","Swamp","Grassland"] and absf(tile.p.y)>.34 and Almanac.season(game.turn,tile.p.y)==2:
			for j in mini(26,weather.size()):
				var leaf=(weather[j]+Vector2(1.45*wind+24*sin(.06*wind+j),wind*(.8+j*.028))).posmodv(Vector2(1440,810))
				draw_line(leaf,leaf+Vector2.from_angle(.087*wind+j)*5.,Color("d2853cb8") if j%2 else Color("dfad4eb0"),2.)
	var idx=globe.current
	var moving=mover and mover in game.units
	var path=movement_path() if moving else []
	var previewing=not path.is_empty() and path.back()==hovered
	if globe.range_now<14:
		for i in game.p.seen:
			var t=game.world.tiles[i]
			var r=game.shown_res(t)
			if not r or t.cooldown or (globe.lens!=3 and i!=hovered and not show.res):continue
			if previewing and i==hovered and globe.lens!=3:continue
			tag(globe.screen(i,.23),r,ui.TEXT,14)
	if show.yield and globe.range_now<12:
		for i in game.p.seen:
			var t=game.world.tiles[i]
			var pos=globe.screen(i,.1)
			if pos.x<0 or pos.y<70 or pos.x>1440 or pos.y>810:continue
			var food=game.food_yield(t)
			var w=10*food
			draw_rect(Rect2(pos-Vector2(w/2.+3,6),Vector2(w+6,12)),Color("071826c0"))
			for k in food:draw_circle(pos+Vector2(-w/2.+5+k*10,0),3.6,Color("bfd382"))
	if show.wonders and globe.range_now<18:
		for i in game.world.naturals:
			if game.world.tiles[i].get("natural_id",-1)==0:
				var nearest={}
				for j in game.world.polar_cells:
					if j not in game.p.seen:continue
					var pt=globe.screen(j,.72)
					if pt.x<0. or pt.x>1440. or pt.y<60. or pt.y>760.:continue
					var pole=game.world.tiles[j].p.y>0.
					if not nearest.has(pole) or pt.distance_squared_to(Vector2(720,405))<nearest[pole].distance_squared_to(Vector2(720,405)):nearest[pole]=pt
				for pole in nearest:tag(nearest[pole],"✦  "+("Aurora Borealis" if pole else "Aurora Australis"),Color("b0f7df"),14)
			elif i in game.p.seen:tag(globe.screen(i,.9),"✦  "+game.world.tiles[i].natural,Color("ffd27a"),14)
	for c in game.cities:
		if show.names and c.at in game.p.seen:tag(globe.screen(c.at,.62),"%s   ·   %d"%[c.name,c.pop],Color(game.CIVS[game.players[c.owner].civ][7]),16)
	for q in game.posts:
		if q.at in game.p.seen:tag(globe.screen(q.at,.5),q.label)
	var done={}
	for u in game.units:
		if not show.units:break
		if u.at in done or (u.owner!=game.active and u.at not in game.p.vision):continue
		done[u.at]=1
		var pos=globe.screen(u.at,globe.unit_badge(u))
		if game.city_at(u.at):pos.x+=42
		var col=Color(game.CIVS[game.players[u.owner].civ][7])
		draw_circle(pos,16,ui.INK)
		draw_arc(pos,15,-PI/2,TAU*u.hp*.01-PI/2,30,col,2.4,true)
		var k="Hunter" if u.kind in game.CIVIL else "Military"
		if k in ui.icons:draw_texture_rect(ui.icons[k],Rect2(pos-Vector2(10,10),Vector2(20,20)),false,ui.PALE)
		if u.at==idx:draw_colored_polygon([pos+Vector2(-5,19),pos+Vector2(5,19),pos+Vector2(0,26)],ui.PALE)
	if hovered in game.p.seen and last_mouse.y<645 and last_mouse.y>140 and last_mouse.x>338 and last_mouse.x<1210 and globe.lens!=3:
		var t=game.world.tiles[hovered]
		var caption=t.kind+("   ·   "+t.bio if t.bio!=t.kind else "")
		if t.river>=0:caption+="   ·   "+("Navigable river" if t.get("navigable",false) else "River")
		if t.get("floodplain",false):caption+="   ·   Floodplain"
		if t.get("canyon",false):caption+="   ·   Canyon"
		if t.get("falls",false):caption+="   ·   Falls"
		if t.kind=="Volcano":caption+="   ·   "+["Dormant","Active","Erupting"][game.world.vent_state(hovered,game.turn)]
		for k in game.Planet.sources(t):caption+="   ·   "+k
		if t.has("natural_id") and show.wonders:caption+="   ·   "+t.natural
		var offset=Vector2(0,40)
		if previewing:
			if hovered in game.world.tiles[mover.at].adj:caption+="   ·   %d MP"%game.move_cost(mover,mover.at,hovered)
			var res=game.shown_res(t)
			if res and not t.cooldown and globe.range_now<14:caption+="   ·   "+res
			var delta=globe.screen(hovered,.08)-globe.screen(mover.at,.08)
			offset=Vector2(0,44 if delta.y>=0 else -44)
		tag(last_mouse+offset,caption,ui.TEXT,14)
	if path:draw_route(path)
	for id in price_boxes():
		var rect=boxes[id]
		var info=land_marks[id]
		var hover=rect.has_point(last_mouse)
		var tint=ui.GOLD if info[1] else ui.SEA
		if info[0]>game.p.stock.Gold:tint=Color("ef967e")
		draw_rect(rect,Color("224854") if hover else ui.INK)
		draw_rect(rect,tint,false,2. if hover or info[1] else 1.)
		draw_string(ui.BODY,rect.position+Vector2(0,19),"%d g"%info[0],HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,15,tint)
		if info[1]:tag(rect.get_center()-Vector2(0,28),"Next ~%dt"%info[1],ui.GOLD,13)

var boxes={}
func price_boxes():
	boxes.clear()
	for id in land_marks:
		var pt=globe.screen(id,.06)
		if pt.x<390 or pt.y<142 or pt.x>1405 or pt.y>778:continue
		var box=Rect2(pt-Vector2(28,14),Vector2(56,28))
		if boxes.values().any(func(a):return a.intersects(box)):continue
		boxes[id]=box
	return boxes.keys()

func price_at(pos):
	for id in price_boxes():
		if boxes[id].has_point(pos):return id
	return -1

var impact=-1
var impact_time=0
func battle(i):
	impact=i
	impact_time=Time.get_ticks_msec()

func effects():
	if impact!=-1:
		var elapsed_s=(Time.get_ticks_msec()-impact_time)*.001
		if elapsed_s>.65:impact=-1
		else:
			var at=globe.screen(impact,.2)
			for j in 17:
				var v=Vector2.from_angle(j*2.4)
				var p=at+v*elapsed_s*(72+17*(j%4))
				draw_line(p,p+v*11,Color(1,.58,.14,1.-elapsed_s/.65),3.5)
	if globe.night>.1:
		for c in game.cities:
			if c.at not in game.p.seen:continue
			var at=globe.screen(c.at,.16)
			for j in 5:
				draw_circle(at,5+j*4,Color(1,.63,.11,.13*globe.night))
	var flash=flash_owner==game.active and Time.get_ticks_msec()<flash_until
	if globe.lens in [1,8] or flash:
		for lane in game.p.get("lanes",[]):
			if globe.lens in [1,8] or lane.partner==flash_partner:trade_arrow(lane)
	supply_arrow()

## The selected unit's supply route, drawn from its settlement in red.
var supply_key=[]
var supply_line=[]
func supply_arrow():
	if not mover or mover not in game.units or mover.supply==-1:return
	var key=[mover.uid,mover.at,mover.supply,game.turn]
	if key!=supply_key:
		supply_key=key
		supply_line=game.supply_path(mover)
	if supply_line.size()>1:
		var idle=game.world.tiles[mover.at].owner==mover.owner
		if not idle:flow_arrow(supply_line,Color(1.,.2,.16),Color(.2,.01,.01,.8))

## The selected unit's route: its stored orders, or a preview to the tile under the mouse.
func movement_path():
	var path=mover.get("path",[])
	if hovered>=0 and hovered!=mover.at and hovered in game.p.seen:
		var key=[mover.uid,mover.at,hovered,game.turn]
		if key!=route_key:
			route_key=key
			preview=game.find_path(mover,hovered)
		if preview:return preview
	return path

func draw_route(path):
	var turns=game.path_turns(mover,path)
	var prev=globe.screen(mover.at,.08)
	for k in path.size():
		var pt=globe.screen(path[k],.08)
		if pt.x>-900 and prev.x>-900:
			draw_line(prev,pt,ui.INK,5.,true)
			draw_line(prev,pt,Color("f4d698"),3.,true)
		prev=pt
	for k in path.size():
		var pt=globe.screen(path[k],.08)
		if pt.x<-900:continue
		var last=k==path.size()-1 or turns[k+1]!=turns[k]
		if last:
			draw_circle(pt,11,ui.INK)
			draw_arc(pt,11,0,TAU,24,Color("f4d698"),2.,true)
			var txt=str(turns[k])
			var w=ui.BODY.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
			draw_string(ui.BODY,pt+Vector2(-w/2.,5),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("f4d698"))
		else:draw_circle(pt,4,Color("f4d698"))

func flash_trade(id):
	flash_owner=game.active
	flash_partner=id
	flash_until=Time.get_ticks_msec()+9000

func trade_arrow(lane):
	flow_arrow(lane.path,Color("9d93ad") if lane.raided else Color(1.,.84,.08),Color(.15,.08,.01,.76))

func flow_arrow(path,color,dark):
	var clock=Time.get_ticks_msec()*.001
	var pulse=.5+.5*sin(clock*5.)
	color=color.lightened(.16*pulse)
	color.a=.84+.16*pulse
	var a=globe.screen(path[0],.14)
	for k in range(1,path.size()):
		var b=globe.screen(path[k],.14)
		if a.x>-900 and b.x>-900 and a.distance_to(b)>2.:
			var dir=a.direction_to(b)
			draw_line(a,b,dark,9.5+2.*pulse,true)
			draw_line(a,b,color,4.6+1.8*pulse,true)
			var head=a.lerp(b,.12+.84*fposmod(clock*1.26,1.))
			var span=clampf(a.distance_to(b)*.42,6.,18.)
			var back=head-dir*span
			var wing=dir.orthogonal()*span*.58
			draw_colored_polygon([head,back+wing,back-wing],color)
		a=b
