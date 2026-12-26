extends SceneTree
## What an order costs must be known by the age that opens it, and nothing may be over before it begins.
var faults = 0
func fault(text):
 faults += 1
 print("  ", text)
func _init():
 var sim = load("res://src/simulation.gd").new()
 var L = sim.lore
 var past = {}
 for k in L.order:
  past[k] = {k: true}
  for n in L.nodes[k].needs: past[k].merge(past[n])
 var tech = {}
 for t in [sim.UNITS, sim.BUILD, sim.RURAL]: for k in t: tech[k] = t[k][0]
 for k in tech:
  if not L.nodes.has(tech[k]): continue
  for m in sim.bill(k):
   var need = {"Bronze": "Bronze", "Steel": "Steel", "Components": "Rocketry"}.get(m, sim.REVEAL.get(m, ""))
   if need and L.nodes[need].age > L.nodes[tech[k]].age: fault("%s (%s, %d) costs %s (%s, %d)" % [k, tech[k], L.nodes[tech[k]].age, m, need, L.nodes[need].age])
 for k in sim.UNITS:
  if not L.nodes.has(tech[k]): continue
  var by = sim.successor(k)
  if by[0] and past[tech[k]].has(by[0]) and L.nodes.has(tech[k]): fault("%s (%s) is over before it begins (%s)" % [k, tech[k], by[0]])
 for k in sim.BUILD: if sim.OBSOLETE.has(k) and past.get(tech[k], {}).has(sim.OBSOLETE[k][0]): fault(k + " is over before it begins")
 assert(tech["Lumber mill"] != "Construction" and L.nodes[tech["Lumber mill"]].age >= 3)
 print("UNLOCKS %d faults" % faults)
 quit(int(faults > 0))
