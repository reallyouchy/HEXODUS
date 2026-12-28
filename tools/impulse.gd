extends SceneTree
## Records what the hall of src/anthem.gd does to a single click, for tools/listen.py.
func _initialize(): call_deferred("run")
func run():
	preload("res://src/anthem.gd").hall()
	var grab = AudioEffectCapture.new()
	grab.buffer_length = 6.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Anthem"), grab, 1)
	var raw = PackedByteArray()
	raw.resize(400)
	raw.encode_s16(0, 16384)
	var click = AudioStreamWAV.new()
	click.format = AudioStreamWAV.FORMAT_16_BITS
	click.mix_rate = int(AudioServer.get_mix_rate())
	click.data = raw
	var p = AudioStreamPlayer.new()
	p.stream = click
	p.bus = "Anthem"
	root.add_child(p)
	await create_timer(0.3).timeout
	grab.clear_buffer()
	p.play()
	await create_timer(4.5).timeout
	var got = grab.get_buffer(grab.get_frames_available())
	var f = FileAccess.open("res://build/hall.f32", FileAccess.WRITE)
	f.store_buffer(got.to_byte_array())
	print("OK impulse ", got.size(), " at ", AudioServer.get_mix_rate())
	quit()
