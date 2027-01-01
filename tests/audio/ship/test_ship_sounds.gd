extends "res://tools/testing/test_case.gd"

const DIR := "res://game/audio/ship/"
const NAMES := ["wind","creak","wheel","lever","sail_ropes","footsteps","hand_pump",
	"patching","boiler","boost","hush","whistle","alarm","vent"]
const BANDS := {"alarm":Vector2(340,540),"whistle":Vector2(910,1190),"vent":Vector2(1850,2450)}

func sample() -> Node:
	var path := DIR+"play/ship_sounds.tscn"
	check(ResourceLoader.exists(path),"ship sounds sample")
	if not ResourceLoader.exists(path):
		return null
	var node := (load(path) as PackedScene).instantiate()
	add_child(node)
	return node

func test_bank_buttons_levels_and_loops() -> void:
	var scene := sample()
	if not scene:
		return
	var bank: Node = scene.get_node("ShipSounds")
	var total := 0
	var worst := 0.0
	var signatures: Array[int] = []
	for cue: String in NAMES:
		check(bank.has_method(cue),cue+" method")
		var button := scene.get_node("Center/Panel/Grid").find_child(cue,false,false) as Button
		check(button != null,cue+" button")
		button.pressed.emit()
		var player := bank.get_node(cue) as AudioStreamPlayer
		check(player.playing,cue+" starts")
		var wav := player.stream as AudioStreamWAV
		var data := wav.data
		total += data.size()
		check(not signatures.has(hash(data)),cue+" distinct PCM")
		signatures.append(hash(data))
		var peak := 0
		for i: int in range(0,data.size(),2):
			peak = maxi(peak,absi(data.decode_s16(i)))
		var amplitude := peak/32768.0
		check(amplitude > 0.05 and linear_to_db(amplitude) <= -1.0,cue+" peak")
		worst += amplitude*db_to_linear(player.volume_db)
		if cue in ["wind","boiler","alarm","vent"]:
			equal(wav.loop_mode,AudioStreamWAV.LOOP_FORWARD,cue+" loop")
		if wav.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			equal(wav.loop_begin,0,"loop starts at zero")
			equal(wav.loop_end*2,data.size(),"loop ends at last frame")
			for offset: int in [0,2,4,6]:
				check(absi(data.decode_s16(offset)) < 100 and absi(data.decode_s16(data.size()-2-offset)) < 100,cue+" soft seam")
	check(total < 3000000,"PCM budget")
	check(worst <= db_to_linear(-1.0),"all voices summed")

func test_warning_pitches_and_credits() -> void:
	var scene := sample()
	if not scene:
		return
	var credits := FileAccess.get_file_as_string(DIR+"credits.md").to_lower()
	for cue: String in NAMES:
		check(credits.contains(cue.replace("_"," ")),cue+" credited")
	for cue: String in BANDS:
		var wav: AudioStreamWAV = scene.get_node("ShipSounds/"+cue).stream
		var data := wav.data
		var rate := wav.mix_rate
		var window := rate/20
		var sounded := 0
		for start: int in range(0,data.size()/2-window,window):
			var crossings := 0
			var peak := 0
			for i: int in range(start+1,start+window):
				var value := data.decode_s16(2*i)
				peak = maxi(peak,absi(value))
				if value > 0 and data.decode_s16(2*i-2) <= 0:
					crossings += 1
			if peak > 3000:
				sounded += 1
				var hz := crossings*rate/float(window)
				var band: Vector2 = BANDS[cue]
				check(hz >= band.x and hz <= band.y,"%s at %.0f Hz" % [cue,hz])
		check(sounded >= 5,cue+" sustained")

func test_drop_and_wind() -> void:
	var scene := sample()
	if not scene:
		return
	var bank: Node = scene.get_node("ShipSounds")
	bank.call("wind",2.0)
	var wind: AudioStreamPlayer = bank.get_node("wind")
	var slow := wind.volume_db
	bank.call("wind",Tune.number("ship.cruise"))
	check(wind.volume_db > slow,"wind responds to speed")
	bank.call("boiler")
	bank.call("drop",true,200.0)
	check(bank.get_node("vent").playing and bank.get_node("hush").playing,"immediate vent and hush")
	check(not bank.get_node("boiler").playing,"power cut")
	var whistle: AudioStreamPlayer = bank.get_node("whistle")
	var alarm: AudioStreamPlayer = bank.get_node("alarm")
	check(not whistle.playing and not alarm.playing,"no early warning")
	bank.call("drop",true,Tune.number("boiler.whistle_gap"))
	check(whistle.playing and not alarm.playing,"whistle boundary")
	bank.call("drop",true,Tune.number("boiler.alarm_gap"))
	check(alarm.playing and not whistle.playing,"urgent replaces whistle")
	bank.call("drop",false,10.0)
	check(not alarm.playing and not bank.get_node("vent").playing,"drop ended")
