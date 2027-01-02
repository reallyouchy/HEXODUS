extends SceneTree
## Terrain materials, supply, disbanding, influence, governments and policies.
func _init():
 var S=load("res://src/simulation.gd")
 for depth in [4,5]:
  for world in ["earth","terra"]:
   var sim=S.new()
   sim.setup(78,0,1,1,{"map":{"depth":depth,"type":world,"tsl":true}})
   var w=sim.world
   assert(sim.p.stock.Stone==0)
   assert(not w.tiles.any(func(t):return t.res in ["Wood","Stone"]))
   for i in w.starts.size():
    for j in i:assert(i in sim.options.map.get("waits",[]) or j in sim.options.map.get("waits",[]) or w.near(w.starts[i],w.starts[j])>=2.4)
 var sim=S.new()
 sim.setup(78,0,1,1,{})
 var w=sim.world
 var u=sim.units[0]
 var home=u.at
 # Materials come from the terrain itself.
 var hill=w.patch(home,2).filter(func(i):return w.tiles[i].kind=="Hills")[0]
 var wood=w.patch(home,2).filter(func(i):return w.tiles[i].bio in w.WOODS)[0]
 sim.p.tech.append("Stone Tools")
 # Hunting and gathering only heals, by the food of the tile.
 for at in [hill,wood,home]:
  u.at=at
  u.mp=2
  u.hp=40
  var bite=10*sim.food_yield(w.tiles[at])
  assert((sim.harvest(u)=="")==(bite>0) and u.hp==mini(100,40+bite) and not u.has("pack") and sim.p.stock.Stone==0 and sim.p.stock.Wood==0)
 u.hp=100
 u.mp=2
 assert(sim.harvest(u)!="")
 # Supply is free at home and needs a route beyond it.
 for k in ["Hunting & Gathering","Fire","Language"]:sim.p.tech.append(k)
 u.at=home
 u.mp=2
 assert(sim.found(u)=="")
 var c=sim.towns(0)[0]
 # Goods a homeless band carried go into the first settlement there is.
 var wood_before=sim.p.stock.Wood
 var band=sim.spawn(0,"Hunter-gatherer",home)
 band.pack={"Wood":3}
 sim.tally(sim.p)
 assert(sim.p.stock.Wood==wood_before+3 and not band.has("pack"))
 for i in w.rings(home,5):
  if w.tiles[i].owner<0:band.at=i;break
 # Beyond home ground a band needs a supply line like any soldier.
 assert(not sim.supplied(band))
 sim.units.erase(band)
 # A guard digs in and asks for orders only once an enemy is in sight.
 var guard=sim.spawn(0,"Spearmen" if sim.UNITS.has("Spearmen") else "Stone warrior",home)
 sim.refresh_vision(sim.p)
 sim.beasts.clear()
 assert(sim.stand_guard(guard)=="" and guard.fortified and guard.guard)
 sim.wake_guards()
 assert(guard.guard and not guard.has("alert"))
 var foe=sim.spawn(1,"Stone warrior",w.tiles[home].adj[0])
 sim.p.war.append(1)
 sim.wake_guards()
 assert(not guard.has("guard") and guard.alert==sim.turn and guard.fortified)
 sim.p.war.erase(1)
 sim.units.erase(foe)
 sim.units.erase(guard)
 # Wonders feed whoever works them, and carry no buildings.
 var peak=w.tiles[home].duplicate(true)
 peak.kind="Mountains"
 peak.natural_id=39
 assert(sim.food_yield(peak)==w.NATURALS[39][4])
 # A chosen goal is studied in peace; a suggestion is not.
 sim.p.target="Pottery"
 sim.p.suggested=""
 assert(sim.studying(sim.p))
 sim.p.suggested="Pottery"
 assert(not sim.studying(sim.p))
 u=sim.spawn(0,"Scout",home)
 assert(sim.supplied(u) and sim.establish(u)!="")
 var far=-1
 for i in w.rings(home,5):
  u.at=i
  if w.tiles[i].owner<0 and sim.supply_path(u,home).size()==5:far=i;break
 u.at=far
 var whole=sim.power(u)
 u.larder=0
 assert(not sim.supplied(u) and sim.power(u)<whole)
 u.hp=90
 assert(sim.establish(u)=="" and not sim.supplied(u) and sim.supply_wait(u)==sim.supply_toil(u,sim.supply_path(u)) and sim.supply_wait(u)>=1)
 sim.turn+=sim.supply_wait(u)
 assert(sim.supplied(u))
 sim.stash(sim.p,"Wood",10)
 sim.pay_supply(u)
 assert(sim.p.stock.Wood==9 and u.supply==home)
 sim.stash(sim.p,"Wood",0)
 sim.pay_supply(u)
 # An unpaid route delivers nothing but stays. Out of range it is gone.
 assert(u.supply==home and not sim.supplied(u))
 sim.stash(sim.p,"Wood",5)
 sim.pay_supply(u)
 assert(sim.supplied(u))
 for i in w.tiles.size():
  if w.near(i,home)>9.:u.at=i;break
 sim.pay_supply(u)
 assert(u.supply==-1 and sim.establish(u)!="")
 # Disbanding removes units and camps and leaves nothing behind.
 var scout=sim.spawn(0,"Scout",home)
 scout.name="Pathfinder"
 assert(sim.unit_name(scout)=="Pathfinder" and sim.disband(scout)=="")
 u.kind="Hunter-gatherer"
 assert(sim.troops(0).size()==1 and sim.disband_camp(c)=="" and sim.towns(0).is_empty() and sim.troops(0).size()==2)
 # From the last camp a band sets out.
 sim.units.erase(sim.troops(0).filter(func(v):return v!=u)[0])
 assert(sim.disband(u)!="")
 u.kind="Hunter-gatherer"
 u.at=home
 u.mp=2
 assert(sim.found(u)=="")
 c=sim.towns(0)[0]
 c.pop=5
 assert(is_equal_approx(sim.influence(sim.p,true),5*(1+.1*sim.income(c)[4])))
 # Governments and policies come from discoveries.
 assert(sim.change_gov("Oligarchy")!="")
 sim.p.tech.append_array(["Government","Currency","Pottery","Metallurgy"])
 assert(sim.change_gov("Oligarchy")=="" and sim.policy_window())
 assert(sim.policy("Granaries")=="" and sim.policy("Apprentices")=="" and sim.policy("Apprentices")=="" and sim.policy("Poetry")!="")
 sim.turn+=1
 assert(sim.policy("Granaries")!="")
 sim.p.stock.Gold=500
 assert(sim.open_policies()=="" and sim.p.stock.Gold<500 and sim.strained(sim.p) and sim.policy("Granaries")=="")
 sim.p.tech.append("Laws")
 sim.discovered("Laws")
 assert(sim.p.gov_offer==["Democracy"] and sim.gov_is_free("Democracy") and sim.policy_window())
 assert(sim.change_gov("Democracy")=="" and not sim.turmoil(sim.p))
 var trust=c.loyalty
 assert(sim.change_gov("Oligarchy")=="" and sim.turmoil(sim.p) and c.loyalty<trust and sim.unrest(sim.p)>0.)
 # A long AI campaign on the small globe.
 sim=S.new()
 sim.setup(11,0,0,1,{"turn_limit":90})
 for i in 95:
  sim.ai()
  sim.next_turn()
  if sim.winner>=0:break
 assert(sim.winner>=0)
 print("ai turn %d   tech %s   towns %s   gov %s   influence %s"%[sim.turn,sim.players.map(func(f):return f.tech.size()),sim.players.map(func(f):return sim.towns(f.id).size()),sim.players.map(func(f):return f.gov+str(f.policies)),sim.players.map(func(f):return int(sim.influence(f)))])
 print("PASS • terrain materials, supply routes, disbanding, influence, governments and policies")
 quit()
