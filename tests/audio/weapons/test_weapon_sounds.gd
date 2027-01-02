extends "res://tools/testing/test_case.gd"

const DIR := "res://game/audio/weapons/"
const NAMES := ["deck_cannon","distant_cannon","ball_on_wood","breach","pistol","cutlass","sinking"]

func sample() -> Node:
	var path := DIR+"play/weapon_sounds.tscn"
	check(ResourceLoader.exists(path),"soundboard exists")
	if not ResourceLoader.exists(path):
		return null
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	return scene

func test_every_cue_and_budget() -> void:
	var scene := sample()
	if not scene:
		return
	var bank := scene.get_node("WeaponSounds")
	var total := 0
	var maximum_mix := 0.0
	var fingerprints: Array[int] = []
	for cue: String in NAMES:
		check(bank.has_method(cue),cue+" function")
		var button := scene.find_child("play_"+cue,true,false) as Button
		check(button != null,cue+" button")
		button.pressed.emit()
		var player := bank.get_node(cue) as AudioStreamPlayer
		check(player.playing,cue+" button starts the right voice")
		var wav := player.stream as AudioStreamWAV
		var data := wav.data
		total += data.size()
		check(not fingerprints.has(hash(data)),cue+" is distinct")
		fingerprints.append(hash(data))
		var peak := 0
		for i: int in range(0,data.size(),2):
			peak = maxi(peak,absi(data.decode_s16(i)))
		var level := float(peak)/32768
		check(level > 0.1 and linear_to_db(level) <= -1.0,cue+" audible with headroom")
		maximum_mix += level*db_to_linear(player.volume_db)*player.max_polyphony
		equal(data.decode_s16(0),0,cue+" starts at zero")
		equal(data.decode_s16(data.size()-2),0,cue+" ends at zero")
	check(total < 2000000,"combined PCM bytes %d" % total)
	check(maximum_mix <= db_to_linear(-1.0),"worst case simultaneous mix")

# RMS of first differences divided by RMS signal, independent of playback gain.
func brightness(wav: AudioStreamWAV) -> float:
	var data := wav.data
	var power := 0.0
	var changes := 0.0
	for i: int in range(2,data.size(),2):
		var value := float(data.decode_s16(i))
		power += value*value
		changes += pow(value-data.decode_s16(i-2),2)
	return sqrt(changes/power)

func test_cannon_distance() -> void:
	var scene := sample()
	if not scene:
		return
	var local: AudioStreamPlayer = scene.get_node("WeaponSounds/deck_cannon")
	var far: AudioStreamPlayer = scene.get_node("WeaponSounds/distant_cannon")
	var close_clip := local.stream as AudioStreamWAV
	var far_clip := far.stream as AudioStreamWAV
	equal(close_clip.mix_rate,far_clip.mix_rate,"comparable sample rates")
	check(brightness(close_clip) > 3.0*brightness(far_clip),"deck crack distinct even at matched gain")
	check(far.volume_db < local.volume_db-5.0,"100 m report quieter")
	check(far_clip.get_length() > close_clip.get_length()+0.4,"longer distant echo")
	var data := far_clip.data
	var onset := 0
	while onset < data.size() and absi(data.decode_s16(onset)) < 100:
		onset += 2
	near(float(onset)/(2*far_clip.mix_rate),100.0/343.0,0.03,"100 m travel time")

func test_credits() -> void:
	var path := DIR+"credits.md"
	check(FileAccess.file_exists(path),"credits exist")
	if not FileAccess.file_exists(path):
		return
	var credits := FileAccess.get_file_as_string(path).to_lower()
	for cue: String in NAMES:
		check(credits.contains(cue.replace("_"," ")),cue+" documented")
