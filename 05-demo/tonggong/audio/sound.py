"""Shared offline acoustics for 归安. Run python3 -B compose.py, weather.py and foley.py.
Requires numpy, scipy and soundfile (Vorbis support). All sources are synthesized here.
"""
from pathlib import Path
import numpy as np
from scipy import signal
import soundfile as sf

RATE = 32000
ROOT = Path(__file__).parent
TAU = np.pi * 2
rng = np.random.default_rng(122018)


def clock(sec):
    return np.arange(round(sec * RATE)) / RATE


def band(x, low, high, order=2):
    sos = signal.butter(order, [low, high], 'bandpass', fs=RATE, output='sos')
    return signal.sosfilt(sos, x, axis=0)


def power(x):
    return np.sqrt(np.mean(x ** 2) + 1e-18)


def noise(t, low, high):
    x = band(rng.normal(size=len(t)), low, high)
    return x / power(x)


def sway(t, rate):
    knots = np.arange(-1, int(t[-1]*rate) + 3) / rate
    return np.interp(t, knots, rng.uniform(-1, 1, len(knots)))


def stereo(sec):
    return np.zeros((round(RATE * sec), 2), dtype='float32')


def place(out, start, x, gain=1, pan=0):
    i = round(start * RATE)
    y = out[i:i+len(x)]
    if x.ndim == 1:
        y[:, 0] += x[:len(y)] * (gain * np.sqrt(1-pan))
        y[:, 1] += x[:len(y)] * (gain * np.sqrt(1+pan))
    else:
        y += x[:len(y)] * gain


def room(x, rt=1.6, wet=.38, pan=0):
    """First wall returns plus diffuse stereo decay, with shorter upper partials."""
    mono = x if x.ndim == 1 else x.mean(axis=1)
    out = stereo((len(mono) / RATE) + rt)
    place(out, 0, x, 1, pan)
    t = clock(rt)
    for side in range(2):
        fade = np.clip((t - .027) / .061, 0, 1)
        ir = noise(t, 74, 2250) * np.exp(-7 * t / rt)
        ir += noise(t, 600, 5800) * np.exp(-13*t/rt) * .61
        ir *= fade * (1 - np.exp(-t * 48))
        ir *= .79 / np.linalg.norm(ir)
        for offset, amp in [(.015,.32), (.028,-.34), (.042,.28), (.068,.22), (.094,-.18)]:
            ir[int((offset+rng.uniform(-.004,.004))*RATE)] += amp
        wet_tail = signal.oaconvolve(mono.astype('float32'), ir.astype('float32'))
        out[:len(wet_tail), side] += wet * wet_tail
    return out


def mixloop(x, sec, overlap=.9):
    """Fold the preroll onto the end at equal power, retaining sample continuity."""
    size, fade = round(sec*RATE), round(overlap*RATE)
    angle = np.linspace(0, np.pi/2, fade)[:, None]
    y = x[fade:size+fade].copy()
    y[-fade:] = x[size:size+fade]*np.cos(angle) + x[:fade]*np.sin(angle)
    return y


def save(name, x, peak, rms=None):
    if rms is not None:
        x = band(np.concatenate((x[-4096:], x)), 39, 13000)[4096:].astype('float32')
    else:
        x = band(x, 39, 13000).astype('float32')
    gain = 10**(peak/20) / np.abs(x).max()
    if rms is not None:
        gain = min(gain, 10**(rms/20) / power(x))
    x *= gain
    if rms is None:
        x[-640:] *= np.linspace(1,0,640)[:,None]
        sf.write(ROOT / (name+'.wav'), x, RATE, subtype='PCM_16')
    else:
        # Bounded writes avoid overflowing libsndfile's Vorbis encoder on long takes.
        target = ROOT / (name+'.ogg')
        temp = target.with_suffix('.ogg.tmp')
        with sf.SoundFile(temp, 'w', RATE, 2, format='OGG', subtype='VORBIS',
                          compression_level=.55) as dst:
            for pos in range(0, len(x), 8192):
                dst.write(x[pos:pos+8192])
        temp.replace(target)
    print(f'{name:8s} {len(x)/RATE:6.2f}s peak {20*np.log10(np.abs(x).max()):5.1f} '
          f'rms {20*np.log10(power(x)):5.1f} dB', flush=True)


def water(f, intensity=1):
    t = clock(.16)
    splash = noise(t, 650, 6100) * np.exp(-t * 165)
    rise = f * (t + t*t * 3.1)
    bubble = np.sin(TAU*rise) * np.exp(-t * 81) * (1-np.exp(-t*420))
    body = np.sin(TAU * .44 * rise) * np.exp(-t * 110)
    return splash*.19 + intensity*bubble + .38*body


def bird(notes, key=1):
    out = stereo(notes[-1][0]+notes[-1][1]+.1)
    for start, dur, f1, f2, f3 in notes:
        t = clock(dur)
        w = t/dur
        freq = f1*(1-w)**2 + 2*f2*(1-w)*w + f3*w*w
        freq += 32*np.sin(TAU*34*t) + sway(t,120)*18
        phase = TAU*np.cumsum(freq)*key/RATE
        chirp = np.sin(phase) + .16*np.sin(2*phase) + .06*noise(t,1850,5300)
        place(out,start,chirp*np.sin(np.pi*w)**.8,rng.uniform(.56,1))
    return out[:,0]


CALLS = [
    [(0,.16,1510,2700,2250),(.23,.09,1960,3100,2360),(.36,.24,2630,1590,1830)],
    [(0,.105,2630,1330,2170),(.19,.28,2160,3020,1280)],
    [(0,.07,1820,3000,2670),(.115,.07,2010,3100,2500),(.21,.135,2390,2130,1520)],
]
