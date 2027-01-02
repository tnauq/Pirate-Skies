extends RefCounted
## Castle-local XZ walk. The clapper transfers to deck coordinates at the wheel.
const HELM := Vector2(-13,8)
const BELL := Vector2(-5,-8)
const START := Vector3(-13,0,3)
const BERTH := Vector3(-45,20,-144)
const WALK := 4.2
const MAX_HP := 3
const WATCH_HP := 2
const RELOAD := 0.7
const RANGE := 15.0
const COVER := Rect2(-2,-7,1,14)
var walls: Array[Rect2] = [COVER]
var guard := SailorBrain.new([Vector2(4,-4),Vector2(4,4)])
var hands := Hands.new()
var board := JobBoard.new()
var contract: Job
var player := HELM
var cargo := BELL
var path: Array[Vector2] = []
var ship := START
var steering := false
var docked := false
var seen := false
var hp := MAX_HP
var enemy_hp := WATCH_HP
var cooldown := 0.0
var gold := 0
var attack := ""

func _init() -> void:
	for job: Job in board.jobs_in("mesosphere"):
		if job.cargo == "bell clapper":
			contract = job
			break

func idle() -> bool:
	return hp > 0 and gold == 0 and not steering and path.is_empty()

func cross_yard(exposed: bool) -> void:
	if not idle() or player != HELM or cargo != BELL or hands.held != "":
		return
	if exposed:
		path.assign([Vector2(4,8),Vector2(4,-8),BELL])
	else:
		path.assign([Vector2(-5,8),BELL])

func go_back() -> void:
	if idle() and player == BELL and hands.held == "treasure":
		path.assign([Vector2(-5,8),HELM])

func take() -> bool:
	if not idle() or player != cargo or not hands.take("treasure"):
		return false
	board.take(contract,"captain")
	return true

func drop() -> bool:
	if not idle() or hands.held != "treasure":
		return false
	cargo = player
	hands.put_down()
	return true

func wheel() -> bool:
	if not idle() or docked or player != HELM or cargo != HELM or not hands.use("wheel"):
		return false
	steering = true
	return true

func sell() -> int:
	if not docked or not idle() or hands.held != "treasure":
		return 0
	var receipt := board.deliver(contract,JobBoard.CITY)
	if receipt.paid:
		hands.put_down()
		gold = receipt.gold
	return gold

func shoot() -> bool:
	if hp <= 0 or enemy_hp <= 0 or cooldown > 0 or hands.held != "" or steering or docked:
		return false
	if player.distance_to(guard.pos) > RANGE or not SailorBrain.clear(player,guard.pos,walls):
		return false
	cooldown = RELOAD
	enemy_hp -= 1
	guard.alert = enemy_hp > 0
	seen = true
	return true

func step(dt: float) -> void:
	attack = ""
	if hp <= 0 or docked:
		return
	if steering:
		var xz := Vector2(ship.x,ship.z).move_toward(Vector2(BERTH.x,BERTH.z),dt*Tune.number("ship.cruise"))
		ship = Vector3(xz.x,move_toward(ship.y,BERTH.y,dt*Tune.number("ship.climb")),xz.y)
		docked = ship == BERTH
		steering = not docked
		return
	cooldown = maxf(0,cooldown-dt)
	if enemy_hp > 0:
		attack = guard.step(player,walls,dt)
		seen = seen or guard.alert
		if attack != "":
			hp -= 1
		if guard.alert:
			return
	if not path.is_empty():
		player = player.move_toward(path[0],WALK*dt)
		if player == path[0]:
			path.pop_front()
