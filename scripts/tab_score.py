#!/usr/bin/env python3
"""tab_score.py REAL_DIR ENGINE_DIR OPS_DIR [--json out.json] — note-level comparison of an engine render of a tab (scripts/render_tab.js) with the
recording it came from; the picks, moves and blocks are the same performance (ops from scripts/tab_align.py), so every difference is the sound:
  attack   spectrum of the new energy in the first 80 ms of each pick (1/3-octave bands re the total), engine - real, median over picks
  decay    dB per second of the level over 0.3-1.5 s after picks nothing touches for 1.6 s (low = lowest note under 60, high = the rest), engine - real
  chord    level drop over 0.15-1.2 s after the same picks with 3+ strings (how well a chord rings), engine - real
  bend     duration of the pedal/lever and bar moves the tab lists, measured on both with the same ridge tracker (tab_align.track_move), median ratio engine / real
  tail     level 0.25-1.0 s after the last pick relative to its attack, engine - real
  block    after a palm block (blockall) with nothing picked for 0.45 s: the level 0.12-0.32 s later re the level before, in both (the room, the reverb)."""
import sys, os, glob, json
import numpy as np, soundfile as sf, librosa
from phrase_score import load, bands, CENTERS, SR
import tab_align as TA

def level_db(x, t0, t1):
    a, b = int(t0 * SR), int(t1 * SR)
    return 10 * np.log10(np.mean(x[max(0, a):max(a + 1, b)] ** 2) + 1e-12)

def attack(x, t, B):
    f = lambda a, b: B[:, int(a * 200):max(int(a * 200) + 1, int(b * 200))].mean(1)       # B: bands at 5 ms
    new = np.maximum(f(t, t + 0.08) - f(t - 0.08, t - 0.01), 1e-14)
    return np.maximum(10 * np.log10(new / new.sum()), -40)                 # -40 dB: a band with no new energy

def main():
    rd, ed, od = sys.argv[1:4]; out = {}; allm = {k: [] for k in ('attack', 'decay_low', 'decay_high', 'chord', 'tail')}; bends = []
    for p in sorted(glob.glob(os.path.join(ed, '*.wav'))):
        k = os.path.basename(p)[:-4]
        if not os.path.exists(os.path.join(rd, k + '.wav')) or not os.path.exists(os.path.join(od, k + '.json')): continue
        real, eng = load(os.path.join(rd, k + '.wav')), load(p); n = min(len(real), len(eng)); real, eng = real[:n], eng[:n]
        eng *= np.sqrt(np.mean(real ** 2) / (np.mean(eng ** 2) + 1e-12))          # loudness matched over the whole recording
        d = json.load(open(os.path.join(od, k + '.json'))); ops = d['ops']
        plucks = sorted(o['t'] for o in ops if o['op'] == 'pluck'); starts = []         # a column = plucks within 40 ms
        for t in plucks:
            if not starts or t - starts[-1] > 0.04: starts.append(t)
        touch = sorted(o['t'] for o in ops if o['op'] in ('pedal', 'bar', 'block', 'blockall') or o['op'] == 'pluck')
        Br, Be = bands(real, 1024, 240), bands(eng, 1024, 240); r = {}
        att = [attack(eng, t, Be) - attack(real, t, Br) for t in starts if t > 0.1 and t < n / SR - 0.1]
        if att: r['attack'] = np.median(att, 0)
        dl, dh, ch = [], [], []
        for t in starts:
            if t + 1.7 > n / SR or any(t + 0.05 < u < t + 1.6 for u in touch): continue
            low = min([o['s'] for o in ops if o['op'] == 'pluck' and abs(o['t'] - t) < 0.04], default=0)
            sl = lambda x: np.polyfit([0.3 + 0.1 * i for i in range(13)], [level_db(x, t + 0.3 + 0.1 * i, t + 0.4 + 0.1 * i) for i in range(13)], 1)[0]
            (dl if low >= 6 else dh).append(sl(eng) - sl(real))
            if sum(1 for o in ops if o['op'] == 'pluck' and abs(o['t'] - t) < 0.04) >= 3:
                ch.append((level_db(eng, t + 1.1, t + 1.2) - level_db(eng, t + 0.15, t + 0.25)) - (level_db(real, t + 1.1, t + 1.2) - level_db(real, t + 0.15, t + 0.25)))
        r['decay_low'], r['decay_high'], r['chord'] = (float(np.median(v)) if v else np.nan for v in (dl, dh, ch))
        if plucks and plucks[-1] + 1.1 < n / SR:
            t = plucks[-1]; r['tail'] = (level_db(eng, t + 0.25, t + 1.0) - level_db(eng, t, t + 0.08)) - (level_db(real, t + 0.25, t + 1.0) - level_db(real, t, t + 0.08))
        for o in ops:                                                  # after a palm block only the room is left: the level 0.12-0.32 s later re the level before
            if o['op'] == 'blockall' and o['t'] > 0.2 and o['t'] + 0.5 < n / SR and not any(o['t'] < u < o['t'] + 0.45 for u in plucks):
                for nm, x in (('block_real', real), ('block_eng', eng)): allm.setdefault(nm, []).append(level_db(x, o['t'] + 0.12, o['t'] + 0.32) - level_db(x, o['t'] - 0.10, o['t'] - 0.02))
        mv = []
        if d['moves']:
            Fr, Fe = TA.Feat(real), TA.Feat(eng); ev = d['ev']
            for i, t, ms, a, b, m0, m1 in d['moves']:
                rr, re = TA.track_move(Fr, a, b, m0, m1), TA.track_move(Fe, a, b, m0, m1)
                if rr and re: mv.append((rr[1] * 1000, re[1] * 1000, (re[0] - rr[0]) * 1000))
        r['bends'] = mv; bends += mv
        for m in allm:
            if m in r and not (np.ndim(r[m]) == 0 and np.isnan(r[m])): allm[m].append(r[m])
        out[k] = r
        print(f"{k:<6}picks {len(starts):>3}  decay low {r['decay_low']:+5.1f} high {r['decay_high']:+5.1f} dB/s  chord {r['chord']:+5.1f} dB  tail {r.get('tail', np.nan):+5.1f} dB  bends {len(mv)}", flush=True)
    med = lambda v: float(np.nanmedian(v)) if len(v) else float('nan')
    print("\nattack spectrum, engine - real (dB re the total, median over tabs), bands " + ' '.join(f"{c:.0f}" for c in CENTERS))
    print(' '.join(f"{x:+.0f}" for x in np.median(allm['attack'], 0)))
    print("decay engine - real (dB/s): low strings %+.1f  high strings %+.1f; chord ring (0.15-1.2 s drop) %+.1f dB; tail after the last pick %+.1f dB" % tuple(med(allm[m]) for m in ('decay_low', 'decay_high', 'chord', 'tail')))
    if 'block_real' in allm: print("after a palm block (%d): level 0.12-0.32 s later, re before: real %.1f dB  engine %.1f dB" % (len(allm['block_real']), med(allm['block_real']), med(allm['block_eng'])))
    if bends: print("bends measured on both: %d, duration real %.0f ms  engine %.0f ms (median), engine starts %+.0f ms vs real" % (len(bends), med([b[0] for b in bends]), med([b[1] for b in bends]), med([b[2] for b in bends])))
    if '--json' in sys.argv: json.dump(dict(tabs=out, bends=bends), open(sys.argv[sys.argv.index('--json') + 1], 'w'), default=lambda o: o.tolist() if hasattr(o, 'tolist') else float(o))

if __name__ == '__main__': main()
