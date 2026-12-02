extends Node
## Sonido (autoload "Sound"): efectos con variaciones y músicas en bucle con
## fundido. Los WAV se generan con tools/make_audio.py.

const DIR := "res://assets/audio/"
var vol := {"master": 0.8, "music": 0.7, "sfx": 0.8}
var _cache := {}
var _pool: Array[AudioStreamPlayer] = []
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _music_name := ""


## Buses de audio: Música, Efectos, Voces y Ambiente (volúmenes en Opciones)
func ensure_buses() -> void:
	for b in ["Music", "SFX", "Voice", "Ambience"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	for i in 14:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music_a = AudioStreamPlayer.new(); _music_a.bus = "Music"; add_child(_music_a)
	_music_b = AudioStreamPlayer.new(); _music_b.bus = "Music"; add_child(_music_b)


## Sonido de ambiente (viento, árboles...) por el bus de Ambiente
func ambience(stream: AudioStream, volume := 1.0, pitch := 1.0) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.bus = "Ambience"
	p.stream = stream
	p.volume_db = linear_to_db(maxf(volume, 0.0001))
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _stream(name: String) -> AudioStream:
	if _cache.has(name):
		return _cache[name]
	var path := DIR + name + ".wav"
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	_cache[name] = s
	return s


## Efecto. Algunos tienen variantes (_0, _1...) que se eligen al azar.
func sfx(name: String, volume := 1.0, pitch := 1.0) -> void:
	var s := _stream(name)
	if s == null:
		for n in [4, 3]:
			var pick := "%s_%d" % [name, randi() % n]
			s = _stream(pick)
			if s:
				break
	if s == null:
		return
	for p in _pool:
		if not p.playing:
			p.stream = s
			p.bus = "Voice" if name.begins_with("blip") else "SFX"
			p.volume_db = linear_to_db(maxf(0.0001, volume))
			p.pitch_scale = pitch
			p.play()
			return


## Voz de "pitido" de cada personaje (como en los JRPG)
func blip(pitch_index: int) -> void:
	var s := _stream("blip_%d" % clampi(pitch_index, 0, 4))
	if s:
		sfx("blip_%d" % clampi(pitch_index, 0, 4), 0.6, randf_range(0.96, 1.04))


func play(name: String, fade := 1.5) -> void:
	if name == _music_name:
		return
	_music_name = name
	var s := _stream("music_" + name)
	var old := _music_a
	_music_a = _music_b
	_music_b = old
	if old.playing:
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -60.0, fade)
		tw.tween_callback(old.stop)
	if s == null:
		return
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	_music_a.stream = s
	_music_a.volume_db = -60.0
	_music_a.play()
	var t2 := create_tween()
	t2.tween_property(_music_a, "volume_db", 0.0, fade)


func stop(fade := 1.2) -> void:
	_music_name = ""
	for p in [_music_a, _music_b]:
		if p.playing:
			var tw := create_tween()
			tw.tween_property(p, "volume_db", -60.0, fade)
			tw.tween_callback(p.stop)
