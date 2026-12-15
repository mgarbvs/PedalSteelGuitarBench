#!/usr/bin/env python3
"""tab_pedal.py REAL.wav ENG.wav OPS_IN.json OPS_OUT.json — Greg Cutshaw's volume pedal for scripts/render_tab.js. He swells into held
notes: between picks his level often rises (median +1 dB/s at 200-500 Hz; strings alone only decay), while the notes he lets ring out at
the end decay at the strings' own rate. Over each stretch between picks, the slope of his level less the engine's (a first render of the
same ops, ENG.wav) becomes a pedal ramp, flat in frequency, back to 0 dB at the next pick, whose level the pick velocity already carries."""
import sys, json, numpy as np, soundfile as sf
from scipy.signal import butter, sosfilt

UP_DB, DOWN_DB, MIN_S = 8.0, 4.0, 0.45   # pedal travel caps (dB), shortest stretch between picks (s)

def level(p):
    x, sr = sf.read(p); x = x.mean(1) if x.ndim > 1 else x
    x = sosfilt(butter(4, (200, 3000), 'bandpass', fs=sr, output='sos'), x); n = int(0.01 * sr); m = len(x) // n
    return 10 * np.log10((x[:m * n] ** 2).reshape(m, n).mean(1) + 1e-14)

def main():
    Lr, Le = level(sys.argv[1]), level(sys.argv[2]); d = json.load(open(sys.argv[3])); ops = [o for o in d['ops'] if o['op'] != 'vol']
    floor, picks, vol = np.percentile(Lr, 5), [], []
    for t in sorted(o['t'] for o in ops if o['op'] == 'pluck'):
        if not picks or t - picks[-1] > 0.03: picks.append(t)
    for p, q in zip(picks, picks[1:]):
        a, b = p + 0.12, q - 0.04
        k = np.arange(int(a * 100), min(int(b * 100), len(Lr), len(Le)))
        if q - p < MIN_S or len(k) < 20: continue
        k = k[(Lr[k] > floor + 15) & (Le[k] > Le[k].max() - 40)]; dl = Lr[k] - Le[k]
        k = k[np.abs(dl - np.median(dl)) < 6]                      # a mute that lands a little differently in the two
        if len(k) < 20: continue
        s = np.polyfit(k / 100, Lr[k] - Le[k], 1)[0]
        if abs(s) < 0.5: continue
        vol += [dict(t=round(t, 3), op='vol', db=round(float(np.clip(s * (t - a), -DOWN_DB, UP_DB)), 2)) for t in np.arange(a, b, 0.02)]
        vol.append(dict(t=round(q - 0.005, 3), op='vol', db=0))
    d['ops'] = sorted(ops + vol, key=lambda o: o['t']); json.dump(d, open(sys.argv[4], 'w'))

if __name__ == '__main__': main()
