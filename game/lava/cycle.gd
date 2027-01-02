extends RefCounted
## Physics frames, so calling burst repeatedly cannot advance the clock.
const MIN_WARNING := 2.0
const DURATION := 1.45
var deadline := -1
var finish := -1

func warn(now: int, seconds: float, rate: int) -> void:
	if finish >= 0:
		return
	deadline = maxi(deadline, now + ceili(maxf(MIN_WARNING, seconds) * rate))

func advance(now: int, rate: int) -> bool:
	if finish >= 0 and now >= finish:
		finish = -1
	if deadline < 0 or now < deadline:
		return false
	deadline = -1
	finish = now + ceili(DURATION * rate)
	return true
