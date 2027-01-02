extends "res://tools/testing/test_case.gd"

func test_duels_and_navigation() -> void:
	var report := CaptainTrials.run()
	print("Captain trials ",report)
	check(report.wins>=130,"at least 130 wins from 200 level starts")
	equal(report.crashes,0,"100 minutes clear")
	check(report.us<200,"decision budget")

func test_escape() -> void:
	var pilot := SkyCaptain.new(1)
	var own := CaptainTrials.state()
	var foe := CaptainTrials.state()
	var helm := CaptainTrials.input()
	own.position = Vector3.UP*50
	own.pressure = 80
	foe.position = own.position+Vector3.RIGHT*150
	pilot.decide(own,foe,helm,Vector3.BACK,61)
	check(not pilot.escaped,"no escape before combat")
	pilot.engaged = true
	pilot.decide(own,foe,helm,Vector3.BACK,59)
	check(pilot.running and not pilot.escaped,"one second short")
	foe.position.x = 80
	pilot.decide(own,foe,helm,Vector3.BACK,1)
	foe.position.x = 150
	pilot.decide(own,foe,helm,Vector3.BACK,1)
	check(not pilot.escaped,"contact resets escape")
	pilot.decide(own,foe,helm,Vector3.BACK,59)
	check(pilot.escaped,"minute clear")
	equal(own.position,Vector3.UP*50,"never moves own hull")
