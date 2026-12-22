extends Node

var motor = AudioStreamPlayer.new()
var music = AudioStreamPlayer.new()
var effects = []
var enabled = true
var tones = {}

func wave(freq, duration, timbre=0):
	var rate = 22050
	var frames = int(rate*duration)
	var data = PackedByteArray()
	data.resize(frames*2)
	for i in frames:
		var t = float(i)/rate
		var a = TAU*freq*t
		var v = sin(a)+0.32*sin(2*a)+0.13*sin(3*a)
		if timbre==0:
			v *= minf(t*200,1.0)*pow(1-t/duration,2.3)
		elif timbre==1:
			v = sin(a)+0.42*sin(a*3)+0.25*sin(a*5+sin(2*a))
		elif timbre==2:
			v = (sin(a)+sin(a*1.5)+0.5*sin(a*2.02))*minf(1,t*8)*pow(1-t/duration,1.2)
		data.encode_s16(2*i,int(9000*v))
	var clip = AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.data = data
	if timbre==1:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = frames
	return clip

func _ready():
	add_child(motor)
	add_child(music)
	if DisplayServer.get_name()=="headless": return
	motor.stream = wave(56,0.5,1)
	motor.volume_db = -65
	motor.play()
	for i in 6:
		var effect = AudioStreamPlayer.new()
		add_child(effect)
		effects.append(effect)
	var notes = [0,7,12,14,16,14,12,7, 9,12,16,19,16,14,12,9, 5,12,14,17,21,17,14,12, 7,11,14,19,14,11,7,2]
	var samples = PackedByteArray()
	for i in notes.size():
		var tone = notes[i]
		if not tones.has(tone):
			tones[tone] = wave(196*pow(2.0,tone/12.0),0.34)
		samples.append_array(tones[tone].data)
	var track = AudioStreamWAV.new()
	track.format = AudioStreamWAV.FORMAT_16_BITS
	track.mix_rate = 22050
	track.data = samples
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_end = int(samples.size()/2)
	music.stream = track
	music.volume_db = -18
	music.play()
	tones[-1] = wave(92,0.34)
	tones[-2] = wave(494,1.8,2)
	tones[-3] = wave(294,1.65,2)
	for id in [-4,-5,-6]: tones[id]=recording(id)

func recording(id):
	var clip = AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var frames = clip.mix_rate*3
	var pcm = PackedByteArray()
	pcm.resize(frames*2)
	var noise = RandomNumberGenerator.new()
	noise.seed=883
	for i in frames:
		var t = i/22050.0
		var v = 0.0
		# Whistle, sewing machine rhythm, and the restored station ident.
		if id==-4:
			var a=TAU*t*(305-2.0*t)
			v=(sin(a)+0.56*sin(a*1.25)+0.41*sin(1.5*a))*min(1.0,t*5)*min(1.0,(3.0-t)*1.8)
		elif id==-5:
			var u=fposmod(t,0.137)
			v=(sin(1314*u)+noise.randf_range(-1,1))*exp(-66*u)
			v+=0.33*sin(244*t)*sin(89*t)
		else:
			var a=TAU*t*[294,392,440,587,659,587,440,392,294][int(t*3)]
			v=(sin(a)+0.35*sin(2*a))*exp(-5*fposmod(t,1.0/3))
		pcm.encode_s16(2*i,int(9200*v))
	clip.data=pcm
	return clip

func cue(key):
	if not enabled or effects.is_empty(): return
	var e = effects.pop_front()
	effects.append(e)
	e.stream = tones[key]
	e.volume_db = -7
	e.play()

func mix(driving,speed):
	motor.volume_db = -23+abs(speed)*0.32 if enabled and driving else -70
	motor.pitch_scale = 0.84+abs(speed)*0.095
	music.volume_db = (-30 if driving else -18) if enabled else -75
