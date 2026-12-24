extends RefCounted
## The rulers' halls are most of the game's weight. On the web they stay out of index.pck and lie beside it in
## halls/<ruler>.pck, so that no file is too large for itch.io and nobody waits for rulers they never meet.
static var asked = {}

static func here(key): return ResourceLoader.exists("res://art/court/%s.glb" % key)

static func bring(host, key):
 if not OS.has_feature("web"): return false
 if asked.has(key):
  # Someone else has sent for it already.
  while asked[key] == 0 and is_instance_valid(host): await host.get_tree().process_frame
  if here(key): return true
 asked[key] = 0
 var url = str(JavaScriptBridge.eval("new URL('halls/%s.pck', document.baseURI).href" % key, true))
 for go in 3:
  var ask = HTTPRequest.new()
  host.add_child(ask)
  ask.accept_gzip = false
  if ask.request(url) == OK:
   var got = await ask.request_completed
   ask.queue_free()
   if got[0] == HTTPRequest.RESULT_SUCCESS and got[1] == 200:
    var path = "/tmp/hall_%s.pck" % key
    var f = FileAccess.open(path, FileAccess.WRITE)
    if f:
     f.store_buffer(got[3])
     f.close()
     if ProjectSettings.load_resource_pack(path, false) and here(key):
      asked[key] = 1
      return true
  else: ask.queue_free()
  await host.get_tree().create_timer(0.6 * (go + 1)).timeout
 asked[key] = -1
 return false
