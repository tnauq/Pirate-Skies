extends "res://tools/testing/test_case.gd"

func test_read_at_sixty_metres() -> void:
	var script := load("res://game/rope/line.gd") as GDScript
	check(script != null,"line effect exists")
	if not script:
		return
	var fx: Variant = script.new()
	var a := Vector3(-18,0,-60)
	var b := Vector3(18,0,-60)
	fx.track(a,b,42.0)
	var slack: AABB = fx.cable.mesh.get_aabb()
	fx.track(a,b,36.0)
	var tight: AABB = fx.cable.mesh.get_aabb()
	var pixels := 390.0/(120.0*tan(deg_to_rad(30.0)))
	check(slack.size.x >= 36 and tight.size.x >= 36,"both reach the anchor")
	check((tight.position.y-slack.position.y)*pixels > 30,"visible sag on phone")
	check(tight.size.y*pixels >= 1 and tight.size.y*pixels < 4,"readable straight line")
	fx.launch(a,b,36.0,true)
	fx.advance(0.06)
	check(fx.tip.position.x > a.x and fx.tip.position.x < b.x,"hook travels")
	fx.advance(0.4)
	check(fx.tip.position.is_equal_approx(b) and fx.burst.visible,"sparks on contact")
	fx.sever()
	check(fx.fray.visible and not fx.cable.visible,"cut breaks line")
	fx.advance(1.0)
	check(not fx.fray.visible and not fx.tip.visible,"cut clears")
	fx.free()

func test_knock_against_wind_and_gun() -> void:
	var script := load("res://game/rope/sounds.gd") as GDScript
	check(script != null,"crew sound exists")
	if not script:
		return
	var knock: AudioStreamWAV = script.clip("knock")
	var pcm := knock.data
	var gain: float = script.LEVEL.knock
	# Even coherent wind and deck gun peaks are bounded by their two
	# channel gains (0.063 + 0.15). Require two distinct loud attacks.
	for start: float in [0.0,0.16]:
		var loud := 0
		for i: int in range(roundi(start*knock.mix_rate),roundi((start+0.06)*knock.mix_rate)):
			if absf(pcm.decode_s16(i*2)*gain/32768.0) > 0.213:
				loud += 1
		check(loud > 40,"knock clears both sounds at %.2f s" % start)
