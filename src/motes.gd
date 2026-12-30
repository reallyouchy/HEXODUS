extends RefCounted
## Sprays of particles that show nothing until their first grain is thrown.
##
## A fresh CPUParticles3D is drawn at once, all of it, from memory on the graphics card that nobody has written yet. Some
## cards hand out clean memory. Others hand out what was there before, and then grains as wide as the screen, black bars
## and sheets of green or yellow stand in the picture until the spray begins. So that memory is wiped here.
## Call it once `amount` is set.
static func still(p):
 var blank = PackedFloat32Array()
 blank.resize(p.amount * 20)
 RenderingServer.multimesh_set_buffer(p.get_base(), blank)
 return p
