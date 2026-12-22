extends Node

## Online play over WebSockets, host-authoritative and turn-based.
## The host runs the campaign. When an online seat's turn comes, the host sends that player the
## whole game state; they play their turn on their own copy and send the state back, and the
## host finishes the turn and shares the result with everyone. Desktop builds can host; any
## build, the web one included, can join.
signal peers_changed
signal got_state(bytes, seat, yours)
signal returned_state(bytes, seat)
signal connected(ok)
signal seated(seat)
signal rejoined(seat)
signal chat(line)

const PORT = 47800
const BEACON = 47801
var beacon: PacketPeerUDP
var listener: PacketPeerUDP
var beacon_t = 0.0
var found = {}  # address -> [label, last seen msec]
var peer: WebSocketMultiplayerPeer
var hosting = false
var seats = {}  # peer id -> seat index (host side)
var my_seat = -1  # client side
var names = {}
var online = []  # host: the online seats of this game
var log = []

func host(port = PORT):
 close()
 peer = WebSocketMultiplayerPeer.new()
 peer.inbound_buffer_size = 16 << 20
 peer.outbound_buffer_size = 16 << 20
 peer.max_queued_packets = 4096
 var err = peer.create_server(port)
 if err != OK: return "Could not open port %d" % port
 multiplayer.multiplayer_peer = peer
 hosting = true
 if not multiplayer.peer_connected.is_connected(_joined):
  multiplayer.peer_connected.connect(_joined)
  multiplayer.peer_disconnected.connect(_left)
 return ""

func join(address, port = PORT):
 close()
 peer = WebSocketMultiplayerPeer.new()
 peer.inbound_buffer_size = 16 << 20
 peer.outbound_buffer_size = 16 << 20
 peer.max_queued_packets = 4096
 var url = address if address.begins_with("ws") else "ws://%s:%d" % [address, port]
 var err = peer.create_client(url)
 if err != OK: return "Could not reach " + url
 multiplayer.multiplayer_peer = peer
 hosting = false
 if not multiplayer.connected_to_server.is_connected(_up):
  multiplayer.connected_to_server.connect(_up)
  multiplayer.connection_failed.connect(_down)
 return ""

## LAN discovery: a hosting game announces itself; the join screen lists what it hears.
func _process(delta):
 if hosting and not OS.has_feature("web"):
  beacon_t -= delta
  if beacon_t <= 0.0:
   beacon_t = 1.0
   if beacon == null:
    beacon = PacketPeerUDP.new()
    beacon.set_broadcast_enabled(true)
    beacon.set_dest_address("255.255.255.255", BEACON)
   beacon.put_packet(("HEXODUS|%d seats open" % max(0, online.size() - seats.size())).to_utf8_buffer())
 if listener:
  while listener.get_available_packet_count() > 0:
   var text = listener.get_packet().get_string_from_utf8()
   if text.begins_with("HEXODUS|"): found[listener.get_packet_ip()] = [text.trim_prefix("HEXODUS|"), Time.get_ticks_msec()]

func listen():
 if OS.has_feature("web") or listener: return
 listener = PacketPeerUDP.new()
 if listener.bind(BEACON) != OK: listener = null

func stop_listening():
 if listener: listener.close()
 listener = null

func games():
 var now = Time.get_ticks_msec()
 var out = []
 for a in found:
  if now - found[a][1] < 4000: out.append([a, found[a][0]])
 return out

func close():
 if beacon: beacon.close()
 beacon = null
 if peer: peer.close()
 multiplayer.multiplayer_peer = null
 peer = null
 hosting = false
 seats.clear()
 my_seat = -1

func active():
 return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func _up(): connected.emit(true)
func _down(): connected.emit(false)

func _joined(id):
 if not hosting: return
 peers_changed.emit()
	# A player who dropped can come back: give the newcomer any online seat left without a player.
 for seat in online:
  if seat not in seats.values():
   seats[id] = seat
   _seat.rpc_id(id, seat)
   rejoined.emit(seat)
   say("A player rejoined seat %d" % (seat + 1))
   break

func _left(id):
 seats.erase(id)
 peers_changed.emit()

func peer_ids():
 return multiplayer.get_peers() if peer else []

## Host: give each online seat to a connected player, in the order they joined.
func assign(online_seats):
 online = online_seats.duplicate()
 seats.clear()
 var ids = peer_ids()
 for j in min(ids.size(), online_seats.size()):
  seats[ids[j]] = online_seats[j]
  _seat.rpc_id(ids[j], online_seats[j])
 return seats.size() == online_seats.size()

func peer_for(seat):
 for id in seats:
  if seats[id] == seat: return id
 return -1

## Host: share the state with everyone; the player whose seat is active gets to move.
func broadcast(bytes, active_seat):
 for id in peer_ids():
  _state.rpc_id(id, bytes, active_seat, seats.get(id, -1) == active_seat)

## Client: hand the state back after playing a turn.
func give_back(bytes):
 _returned.rpc_id(1, bytes, my_seat)

## Chat: clients send to the host, the host shares with everyone.
func say(text):
 if not peer: return
 if hosting:
  _line.rpc(text)
  _add(text)
 else: _speak.rpc_id(1, text)

@rpc("any_peer", "reliable")
func _speak(text):
 if not hosting: return
 var from = multiplayer.get_remote_sender_id()
 var line = "Seat %d   ·   %s" % [seats.get(from, -1) + 1, text.left(200)]
 _line.rpc(line)
 _add(line)

@rpc("authority", "reliable")
func _line(text):
 _add(text)

func _add(text):
 log.push_back(text)
 if log.size() > 30: log.pop_front()
 chat.emit(text)

@rpc("authority", "reliable")
func _seat(seat):
 my_seat = seat
 seated.emit(seat)

@rpc("authority", "reliable")
func _state(bytes, seat, yours):
 got_state.emit(bytes, seat, yours)

@rpc("any_peer", "reliable")
func _returned(bytes, seat):
 if not hosting: return
 var from = multiplayer.get_remote_sender_id()
 if seats.get(from, -1) != seat: return
 returned_state.emit(bytes, seat)

func local_addresses():
 var out = []
 for a in IP.get_local_addresses():
  if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254"): out.append(a)
 return out
