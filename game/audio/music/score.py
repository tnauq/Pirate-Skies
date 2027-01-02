"""Render the original score for Copperwind. Run with Python 3 and NumPy."""
from pathlib import Path
import wave
import numpy as np

RATE = 16000
PULSE = RATE // 5  # 6/8, dotted quarter = 100
N = 16 * 6 * PULSE
NAMES = ['surface', 'troposphere', 'mesosphere', 'space', 'fight', 'sinking']
# MIDI pitches, duration in eighths. A rising fourth calls, a falling third answers.
TUNE = [
    [(69,1),(74,2),(77,2),(76,1)], [(74,3),(69,2),(65,1)],
    [(67,2),(71,1),(74,2),(72,1)], [(69,4),(67,1),(64,1)],
    [(65,1),(69,2),(72,2),(74,1)], [(76,3),(72,2),(67,1)],
    [(71,2),(69,1),(67,2),(64,1)], [(69,4),(0,1),(69,1)],
    [(74,2),(77,1),(81,2),(79,1)], [(77,3),(76,1),(74,2)],
    [(79,2),(76,1),(72,2),(69,1)], [(71,4),(74,1),(79,1)],
    [(77,2),(74,1),(69,2),(65,1)], [(67,1),(71,2),(74,2),(76,1)],
    [(76,2),(72,1),(69,1),(67,1),(64,1)], [(62,5),(0,1)]
]
CHORDS = {
    'd': (38,57,62,65), 'f': (41,57,60,65), 'g': (43,55,59,62),
    'a': (45,57,60,64), 'c': (36,55,60,64)
}
CHANGES = 'ddgafcgadfcgdgad'


def add(out, pulse, samples):
    start = round(pulse*PULSE) % N
    count = min(len(samples), N-start)
    out[start:start+count] += samples[:count]
    out[:len(samples)-count] += samples[count:]


def note(out, pulse, pitch, span, gain, voice):
    if pitch == 0:
        return
    duration = span*PULSE/RATE
    attack, release, decay, partials = {
        'reed': (.035,.12,1.0,[1,.23,.33,.05,.11]),
        'flute': (.045,.15,.8,[1,.12,.06]),
        'pluck': (.004,.15,6.5,[1,.47,.22,.17,.09,.06]),
        'bell': (.009,.55,3.2,[1,.28,.02,.21,.015,.06]),
        'bow': (.11,.24,.45,[1,.49,.27,.16,.11,.075,.04]),
        'bass': (.012,.09,2.0,[1,.51,.15,.07]),
        'horn': (.052,.13,1.1,[1,.67,.39,.28,.09,.05])
    }[voice]
    t = np.arange(round((duration+release)*RATE))/RATE
    env = np.sin(np.minimum(1,t/attack)*np.pi/2)**2
    env *= np.cos(np.clip((t-duration)/release,0,1)*np.pi/2)**2
    env *= np.exp(-decay*t)
    phase = 2*np.pi*t*440*2**((pitch-69)/12)
    if voice in ('reed','flute','bow','horn'):
        phase += .23*np.sin(2*np.pi*5.2*t)*np.minimum(1,t*4)
    tone = sum(vol*np.sin((i+1)*phase) for i,vol in enumerate(partials))
    add(out,pulse,gain*env*tone)


def drum(out, pos, gain, high, rng):
    t = np.arange(RATE//3)/RATE
    grain = rng.standard_normal(t.size)
    if high:
        tone = .4*(grain-np.roll(grain,1))*np.exp(-42*t)+np.sin(2*np.pi*325*t)*np.exp(-35*t)
    else:
        tone = np.sin(2*np.pi*71*t-6*np.exp(-42*t))*np.exp(-13*t)
        tone += .21*grain*np.exp(-66*t)
    add(out,pos,gain*tone*np.minimum(t/.002,1)*np.minimum((t[-1]-t)/.015,1))


def arrange(name):
    out = np.zeros(N)
    rng = np.random.default_rng(68)
    lead, shift = {'surface':('horn',-12),'troposphere':('pluck',0),
                   'mesosphere':('reed',0),'space':('bell',12),
                   'fight':('horn',0),'sinking':('bow',-12)}[name]
    for bar, phrase in enumerate(TUNE):
        base = bar*6
        chord = CHORDS[CHANGES[bar]]
        assert sum(n for _,n in phrase)==6
        at = base
        for pitch, span in phrase:
            note(out,at,pitch,span*.87,.19,'flute')
            if pitch:
                note(out,at,pitch+shift,span*.86,.39 if name!='space' else .29,lead)
            at += span
        note(out,base,chord[0],5.8,.27,'bass')
        for n in chord[1:]:
            note(out,base,n,5.7,.082,'bow')
        if name == 'surface':
            for beat in (0,3,4.5):
                drum(out,base+beat,.34,False,rng)
                note(out,base+beat,chord[0]+12,1,.25,'pluck')
        elif name == 'troposphere':
            for beat in (0,2,3.5,5):
                drum(out,base+beat,.18,beat!=0,rng)
            for beat in (1,4):
                note(out,base+beat,chord[2],1,.27,'bell')
        elif name == 'mesosphere':
            for beat, idx in enumerate([0,2,3,1,2,3]):
                note(out,base+beat,chord[idx],.87,.23,'pluck')
            drum(out,base+3,.15,False,rng)
        elif name == 'space':
            for idx in (1,2,3):
                note(out,base+(idx-1)*.35,chord[idx]+12,4.1,.115,'flute')
        elif name == 'fight':
            for beat in range(6):
                drum(out,base+beat,.39 if beat%3==0 else .17,beat%3!=0,rng)
                note(out,base+beat,chord[0]+12,.6,.27,'bow')
            drum(out,base+5.5,.13,True,rng)
        else:
            for idx in (3,2,1):
                note(out,base+(3-idx)*1.6,chord[idx]-12,2.4,.24,'bow')
            if bar%2==0:
                note(out,base,chord[1],5,.38,'bell')
    # Circular reflections preserve the decay across the loop point.
    wet = .29 if name in ('space','sinking') else .105
    out += wet*np.roll(out,round(.3*RATE))+wet*.6*np.roll(out,round(.61*RATE))
    out = np.tanh(out*1.4)
    return out*(.168/np.sqrt(np.mean(out**2)))


if __name__ == '__main__':
    tracks = np.array([arrange(name) for name in NAMES])
    assert np.max(abs(tracks)) < .90
    for name, track in zip(NAMES, tracks):
        pcm = np.round(track*32767).astype('<i2')
        print(name, len(pcm), max(abs(pcm)), int(pcm[0])-int(pcm[-1]),
              int(pcm[1])-int(pcm[0])-int(pcm[-1])+int(pcm[-2]))
        with wave.open(str(Path(__file__).with_name(name+'.wav')),'wb') as f:
            f.setparams((1,2,RATE,N,'NONE','not compressed'))
            f.writeframes(pcm.tobytes())
