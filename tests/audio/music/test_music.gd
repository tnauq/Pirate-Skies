extends "res://tools/testing/test_case.gd"

const DIR := "res://game/audio/music/"
const ORDER := ["surface","troposphere","mesosphere","space","fight","sinking"]

func test_six_loops() -> void:
	var total := 0
	var frames := 0
	var rate := 0
	var prints: Array[int] = []
	var text := FileAccess.get_file_as_string(DIR+"credits.md").to_lower()
	for track: String in ORDER:
		var path := DIR+track+".wav"
		check(text.contains(track),track+" credits")
		check(ResourceLoader.exists(path),track+" audio")
		if not ResourceLoader.exists(path):
			continue
		var clip := load(path) as AudioStreamWAV
		var pcm := clip.data
		check(not clip.stereo and clip.format == AudioStreamWAV.FORMAT_16_BITS,"mono PCM")
		if frames == 0:
			frames = pcm.size()/2
			rate = clip.mix_rate
		equal(pcm.size(),frames*2,"aligned bar length")
		equal(clip.mix_rate,rate,"common rate")
		check(not prints.has(hash(pcm)),track+" distinct arrangement")
		prints.append(hash(pcm))
		total += pcm.size()+44
		var edge := absi(pcm.decode_s16(0)-pcm.decode_s16(pcm.size()-2))
		check(edge < 1000,track+" small wrap step %d" % edge)
		var before := pcm.decode_s16(pcm.size()-2)-pcm.decode_s16(pcm.size()-4)
		var after := pcm.decode_s16(2)-pcm.decode_s16(0)
		check(absi(before-after)<1200,track+" slope continuous")
	check(total > 0 and total < 8000000,"music bytes %d" % total)

func test_mixer_keeps_time_through_every_transition() -> void:
	var path := DIR+"mixer.gd"
	check(ResourceLoader.exists(path),"shared clock")
	if not ResourceLoader.exists(path):
		return
	var mix: RefCounted = (load(path) as GDScript).new()
	var expected := 0
	for mode: String in ["voyage","fight","sinking","voyage"]:
		mix.call("set_mode",mode)
		for i: int in 41:
			mix.call("set_height",mix.TOP*i/40.0)
			var block: PackedVector2Array = mix.call("render",mix.RATE/10)
			var power := 0.0
			for frame: Vector2 in block:
				power += frame.x*frame.x
			check(power/block.size()>0.00005,"no silent tenth at %s %d" % [mode,i])
			expected = (expected+block.size())%mix.frames
			equal(mix.cursor,expected,"no restart on transition")
			near(mix.weights.reduce(func(a: float,b: float) -> float: return a+b,0.0),1.0,0.0001,"unity sum")
		var channel := 3 if mode == "voyage" else ORDER.find(mode)
		mix.call("render",mix.RATE)
		expected = (expected+mix.RATE)%mix.frames
		check(mix.weights[channel]>0.98,"arrived at "+mode)

func test_sample_controls() -> void:
	var path := DIR+"play/music.tscn"
	check(ResourceLoader.exists(path),"music sample")
	if not ResourceLoader.exists(path):
		return
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	var slider := scene.find_child("Height") as HSlider
	slider.value = slider.max_value
	var player: AudioStreamPlayer = scene.get_node("Music")
	check(player.playing,"playing")
	equal(player.mixer.target[3],1.0,"slider requests space")
	scene.find_child("Fight").pressed.emit()
	equal(player.mixer.target[4],1.0,"fight button")
	scene.find_child("Sinking").pressed.emit()
	equal(player.mixer.target[5],1.0,"sinking button")
	scene.find_child("Voyage").pressed.emit()
	equal(player.mixer.target[3],1.0,"resume at current height")
	player.stop()

func test_adjacent_arrangements_share_the_phrase() -> void:
	var previous := PackedByteArray()
	for index: int in 4:
		var path: String = DIR+ORDER[index]+".wav"
		check(ResourceLoader.exists(path),path)
		if not ResourceLoader.exists(path):
			return
		var wav := load(path) as AudioStreamWAV
		var pcm := wav.data
		var bar := pcm.size()/16
		if index > 0:
			for start: int in range(0,pcm.size(),bar):
				var product := 0.0
				var left := 0.0
				var right := 0.0
				for i: int in range(start,start+bar,8):
					var a := float(previous.decode_s16(i))
					var b := float(pcm.decode_s16(i))
					product += a*b
					left += a*a
					right += b*b
				check(product > 0.15*sqrt(left*right),"aligned bar %d into %s" % [start/bar,ORDER[index]])
		previous = pcm
