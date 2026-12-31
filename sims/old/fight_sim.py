"""Pirate Skies fight simulation, version 2. Uses the GDD's starting values and keeps raw counts.
Run: python3 fight_sim.py [fights per row]. Writes fight_runs.json beside this file.

Model: point ships in open air, no wind, no cover. Range is the straight-line distance from gun to target and is a hard cutoff.
Shots arc under gravity with no drag; ship velocity is not added to the shot. Boarding, ramming, handheld guns and grappling are left out.
"""
import math, random, sys, json, os
from multiprocessing import Pool
P = dict(speed=12., turn=8., climb=2., descend=4., boost=7., can=4., cans=3, load=3., drop=14., acc=7., muzzle=65., grav=10., up=10., down=85., yaw=55.,
         rng=120., reload=5., hit0=.65, hit1=.35, hull=4., breach=2., pump=8., patch=5., walk=2., flee_at=65., escape=60., limit=900.)
SHAKE = ('speed', 'turn', 'climb', 'boost', 'drop', 'yaw', 'rng', 'reload', 'hit0', 'breach', 'pump', 'patch', 'walk')
DT = .5
wrap = lambda a: (a + 180) % 360 - 180

class S:
    def __init__(s, x, y, z, h, crew, P):
        s.x, s.y, s.z, s.h = x, y, z, h; s.pr = 0.; s.holes = 0; s.vz = 0.; s.turn = 0.; s.want = 0.; s.crew = [['helm', 0.] for _ in range(crew)]
        s.reload = 0.; s.patch = 0.; s.cans = P['cans']; s.burn = 0.; s.flee = False; s.oneway = 0.; s.angle = False

def geom(a, b):
    dx, dy = b.x - a.x, b.y - a.y
    return math.hypot(dx, dy), wrap(math.degrees(math.atan2(dy, dx)) - a.h), a.z - b.z
def bears(a, b, P):
    d, brg, dz = geom(a, b)
    if math.hypot(d, dz) > P['rng'] or abs(abs(brg) - 90) > P['yaw']: return False
    d = max(d, .5); k = P['grav'] * d * d / (2 * P['muzzle'] ** 2)
    for o in (-P['hull'], 0, P['hull']):
        disc = d * d - 4 * k * (k - dz - o)
        if disc >= 0 and -P['down'] <= math.degrees(math.atan((d - math.sqrt(disc)) / (2 * k))) <= P['up']: return True
    return False
def jobs(s, sol):
    fix = 'patch' if s.holes and s.pr < 60 or not s.pr else 'pump'      # GDD advice: patch at low pressure, pump first when high
    if not s.holes and s.pr <= 0: fix = 'helm'
    if len(s.crew) == 1:
        if s.flee: return [fix if s.holes or s.pr > 40 else 'helm']
        return [fix if s.holes >= 2 or s.pr > 45 else 'gun' if sol else fix if s.holes else 'helm']
    return ['helm', fix if s.holes or s.pr > 40 else 'gun' if sol else 'helm']
def step(s, o, P, R, log, i):
    d, brg, dz = geom(s, o); sol = bears(s, o, P); act = set()
    for c, w in zip(s.crew, jobs(s, sol)):
        if c[0] != w: c[0] = w; c[1] = P['walk']; s.patch = 0 if w == 'patch' else s.patch
        c[1] = max(0, c[1] - DT)
        if not c[1]: act.add(w)
    if s.pr > P['flee_at']: s.flee = True
    if 'helm' in act:
        if s.flee: t = wrap(brg + 180)
        elif dz > -12:
            ideal = max(35, dz * .8); side = 90 if brg > 0 else -90; t = brg - side * (1 if d < ideal * 2 else max(0, 3 - d / ideal))
        else: t = brg                                                      # lower ship heads under the keel
        s.turn = max(-1, min(1, wrap(t) / 15)) * P['turn']
        s.want = 0. if s.flee else P['climb'] if dz < 30 else -P['descend'] if dz > 70 else 0.
        if s.want > 0 and dz < 8 and s.burn <= 0 and s.cans > 0 and d < 250: s.cans -= 1; s.burn = P['can']
    goal = s.want
    if s.flee and dz < 40: goal = -P['drop'] if s.fall < 6 else 0.        # drop until the keel is hot, then level off
    elif s.burn > 0: goal = P['boost']
    s.fall = s.fall + DT if goal == -P['drop'] else s.fall
    s.burn -= DT; s.vz += max(-P['acc'] * DT, min(P['acc'] * DT, goal - s.vz))
    s.h = wrap(s.h + s.turn * DT); s.x += P['speed'] * DT * math.cos(math.radians(s.h)); s.y += P['speed'] * DT * math.sin(math.radians(s.h)); s.z += s.vz * DT
    s.reload -= DT
    if sol:
        s.angle = True; log['last'] = log['t']
        if not bears(o, s, P): s.oneway += DT
        if 'gun' in act and s.reload <= 0:
            s.reload = P['reload']; log['shots'] += 1
            if R.random() < P['hit0'] + (P['hit1'] - P['hit0']) * math.hypot(d, dz) / P['rng']: o.holes += 1
    if 'patch' in act and s.holes:
        s.patch += DT
        if s.patch >= P['patch']: s.patch = 0; s.holes -= 1
    if 'pump' in act: s.pr = max(0, s.pr - P['pump'] * DT)
    s.pr += s.holes * P['breach'] * DT
def fight(R, gap, crew, P):
    a = S(0, 0, 500 + gap, R.uniform(-180, 180), crew, P); g = R.uniform(0, 6.283)
    b = S(200 * math.cos(g), 200 * math.sin(g), 500, R.uniform(-180, 180), crew, P); a.fall = b.fall = 0.
    log = dict(t=0., last=None, shots=0); apart = 0.; out = None
    while out is None and log['t'] < P['limit']:
        two = [(a, b, 0), (b, a, 1)]; R.shuffle(two)
        for s, o, i in two: step(s, o, P, R, log, i)
        log['t'] += DT; A, B = a.pr >= 100, b.pr >= 100
        apart = apart + DT if math.dist((a.x, a.y, a.z), (b.x, b.y, b.z)) > P['rng'] else 0.
        if A and B: out = 'both sunk'
        elif B: out = 'higher sinks lower'
        elif A: out = 'lower sinks higher'
        elif apart >= P['escape'] and log['shots'] and (a.flee or b.flee): out = 'lower escapes' if b.flee else 'higher escapes'
    if out is None: out = 'timeout, still shooting' if log['last'] is not None and log['t'] - log['last'] < 60 else 'timeout, no firing angle'
    return out, log['t'], a.oneway, b.oneway, b.angle
def row(j):
    name, n, gap, crew, over = j; R = random.Random('v2 ' + name); c = {}; T = [0, 0, 0, 0]
    for _ in range(n):
        q = dict(P, **over)
        for k in SHAKE: q[k] *= R.uniform(.85, 1.15)
        r = fight(R, gap, crew, q); c[r[0]] = c.get(r[0], 0) + 1
        for i in range(4): T[i] += r[i + 1]
    return dict(run='v2 ' + name, fights=n, gap=gap, crew=crew, changed=over, counts=c, minutes=round(T[0] / n / 60, 1), oneway_high_s=round(T[1] / n), oneway_low_s=round(T[2] / n), lower_got_a_shot=T[3])

def ram_survival(pre, holes0, new, crew, walk=2., dt=.05):
    """Can the crew save the ship after a hot ram? Tries every pump-first time. No more hits arrive."""
    def go(pump1):
        p = pre + 60.; h = holes0 + new; t = 0.
        if p >= 100: return False
        if crew == 2:                                                      # one pumps, one patches
            left = walk + 5.
            while h:
                p += h * 2 * dt - (8 * dt if t >= walk else 0); p = max(p, 0); t += dt; left -= dt
                if p >= 100: return False
                if left <= 0: h -= 1; left = 5.
            return True
        plan = [('w', walk), ('pump', pump1), ('w', walk if pump1 else 0)]
        while h:
            for k, d in plan:
                while d > 0:
                    p = max(0, p + h * 2 * dt - (8 * dt if k == 'pump' else 0)); d -= dt
                    if p >= 100: return False
            d = 5.
            while d > 0:
                p += h * 2 * dt; d -= dt
                if p >= 100: return False
            h -= 1; need = max(0., (p + (h * 2) * (5 + 2 * walk) - 96) / max(.1, 8 - 2 * h)) if h else 0
            plan = [('w', walk), ('pump', need), ('w', walk)] if need else []
        return True
    return any(go(x / 2) for x in range(0, 80))

def ram_dodge(R, react, n=4000):
    """Drop 70 m from directly overhead (7 m/s2 up to 14 m/s, about 6 s). The ship below holds course, then turns after `react` s. Hit = centres within 12 m."""
    hit = 0
    for _ in range(n):
        ex, ey = R.gauss(0, 5), R.gauss(0, 5); x = y = hd = t = 0.; z = v = 0.; side = R.choice((-1, 1))
        while z < 70:
            v = min(P['drop'], v + P['acc'] * .05); z += v * .05
            if react is not None and t >= react: hd += side * P['turn'] * .05
            x += P['speed'] * .05 * math.cos(math.radians(hd)); y += P['speed'] * .05 * math.sin(math.radians(hd)); t += .05
        hit += math.hypot(x - P['speed'] * t + ex, y + ey) < 12
    return hit

if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 1000; J = []
    for crew in (1, 2):
        for r in (120., 350.):
            for g in (0, 20, 50): J.append((f'crew {crew}, range {r:.0f}, gap {g}', n, g, crew, dict(rng=r)))
    with Pool() as p: out = p.map(row, J, chunksize=1)
    for o in out: print(o['run'], o['counts'], '| min', o['minutes'], '| one-way fire s high/low', o['oneway_high_s'], o['oneway_low_s'], '| lower got a shot', o['lower_got_a_shot'])
    ram = {f'{new} breaches, crew {c}, {h} open, pressure {pr}': ram_survival(pr, h, new, c) for new in (3, 2) for c in (1, 2) for h in (0, 1) for pr in (0, 20, 30)}
    for k, v in ram.items(): print('saved' if v else 'SUNK ', k)
    dodge = {str(r): ram_dodge(random.Random(f'v2 dodge {r}'), r) for r in (None, 4, 3, 2, 1)}; print('hits out of 4000 by reaction time', dodge)
    json.dump(dict(ram_hits_of_4000=dodge, values=P, varied_15_percent=SHAKE, rows=out, ram=ram), open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fight_runs.json'), 'w'), indent=1)
