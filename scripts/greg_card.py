#!/usr/bin/env python3
"""greg_card.py REAL_DIR ENG_DIR ID... — the engine against Greg Cutshaw playing the same tabs (scripts/tab.sh renders ENG_DIR/<id>.wav from
his tab, in time with REAL_DIR/<id>.wav). One line per measure: Greg, engine, difference. Use the tabs he plays as written (see tab.sh).
  spectrum   1/3-octave long-term balance, 140 Hz-11 kHz: rms and worst band of engine - Greg (dB, each normalised to its total)
  pre-pick   level 20 ms before each of his picks relative to the pick's peak (dB): how far the last notes were muted or decayed
  mute       level 60-120 ms after a sharp mute (>= 10 dB in 40 ms) relative to before, per band (dB): how deep and how dark
  decay      dB/s per band over held stretches with no pick and no mute (his decay slower here than in his ring-outs)
  ring-out   dB/s per band over his last notes, let ring until near his noise floor: how the strings themselves decay
  vibrato    FM of the strongest 0.6-3 kHz partial on held stretches, cents rms (drift > ~1 s removed)
  wobble     2-6 kHz level wobble on held stretches, dB std after a 150 ms smoothing (beating, chorus)"""
import sys, numpy as np, soundfile as sf
from scipy.signal import stft, welch
from scipy.ndimage import uniform_filter1d

def mono(p, n=None):
    x, sr = sf.read(p); x = x.mean(1) if x.ndim > 1 else x
    return (x[:n] if n else x), sr

def bands_db(x, sr, nper, hop, bands):
    f, _, Z = stft(x, sr, nperseg=nper, noverlap=nper - hop); P = np.abs(Z) ** 2
    return f, P, {b: 10 * np.log10(P[(f >= lo) & (f < hi)].sum(0) + 1e-12) for b, (lo, hi) in bands.items()}

def held(tot, hop, minlen):
    """frames of held stretches: no rise (pick) and no fall (mute), loud"""
    rise = tot - np.concatenate([np.full(4, tot[0]), tot[:-4]]); fall = np.concatenate([tot[8:], np.full(8, tot[-1])]) - tot
    ok = (rise < 2) & (fall > -5) & (tot > np.percentile(tot, 95) - 25); segs, s = [], None
    for i, q in enumerate(np.append(ok, False)):
        if q and s is None: s = i
        if not q and s is not None:
            if (i - s) * hop >= minlen: segs.append((s + int(0.15 / hop), i - 2))
            s = None
    return segs

def measures(x, sr, ref=None):
    """ref: Greg's (onsets, held stretches) so the engine is measured at the same moments"""
    m = {}
    third = 1000 * 2 ** (np.arange(-9, 11) / 3)
    f, p = welch(x, sr, nperseg=8192); s = np.array([10 * np.log10(p[(f >= c * 2 ** -(1 / 6)) & (f < c * 2 ** (1 / 6))].mean() + 1e-20) for c in third])
    m['_spec'] = s - 10 * np.log10((10 ** (s / 10)).sum())
    B = {'all': (20, 20000), '0.2-0.8k': (200, 800), '0.8-2k': (800, 2000), '2-6k': (2000, 6000)}
    _, _, E = bands_db(x, sr, 512, 256, B); hop = 256 / sr; tot = E['all']
    if ref is None:
        rise = tot - np.concatenate([np.full(8, tot[0]), tot[:-8]]); c = np.where((rise > 6) & (tot > np.percentile(tot, 97) - 30))[0]; on = []
        for i in c:
            if not on or i - on[-1] > int(0.3 / hop): on.append(i)
    else: on = ref[0]
    m['pre-pick'] = [tot[o - 4] - tot[o:o + 10].max() for o in on if 20 < o < len(tot) - 20]
    i, a8 = 10, int(0.04 / hop)
    while i < len(tot) - 30:
        pre = tot[i - 4:i].mean()
        if pre > np.percentile(tot, 90) - 15 and pre - tot[i + a8] >= 10:
            for b, v in E.items(): m.setdefault('mute ' + b, []).append(v[i + int(0.06 / hop):i + int(0.12 / hop)].mean() - v[i - 4:i].mean())
            i += int(0.2 / hop)
        else: i += 1
    D = {'0.2-0.5k': (200, 500), '1-2k': (1000, 2000), '2-4k': (2000, 4000), '4-8k': (4000, 8000), 'wob': (2000, 6000)}
    f2, P2, E2 = bands_db(x, sr, 1024, 480, D); hop2 = 480 / sr
    segs = held(E2['0.2-0.5k'] * 0 + 10 * np.log10(P2.sum(0) + 1e-12), hop2, 0.7) if ref is None else ref[1]
    for b in ('0.2-0.5k', '1-2k', '2-4k', '4-8k'):
        L = E2[b]; m['decay ' + b] = [np.polyfit(np.arange(e - a) * hop2, L[a:e], 1)[0] for a, e in segs if e <= len(L) and e - a > 10 and L[a] > np.percentile(L, 80) - 20]
    R = {'0.1-0.5k': (100, 500), '0.5-1k': (500, 1000), '1-2k': (1000, 2000), '2-4k': (2000, 4000)}
    _, _, E3 = bands_db(x, sr, 1920, 960, R); hop3 = 960 / sr; L3 = 10 * np.log10(sum(10 ** (v / 10) for v in E3.values()))
    if ref is None:
        a = int(on[-1] * hop / hop3 + 0.4 / hop3) if on else len(L3); e = a
        while e < len(L3) - 5 and L3[e:e + 5].mean() > np.percentile(L3, 3) + 8: e += 1
        ring = (a, e) if (e - a) * hop3 >= 1.0 else None
    else: ring = ref[2]
    for b in R:
        if ring: m['ring-out ' + b] = [np.polyfit(np.arange(ring[1] - ring[0]) * hop3, E3[b][ring[0]:ring[1]], 1)[0]]
    m['wobble'] = [np.std((E2['wob'][a:e] - uniform_filter1d(E2['wob'][a:e], 15))[8:-8]) for a, e in segs if e <= len(tot) * 0 + len(E2['wob']) and e - a > 30]
    f3, _, Z3 = stft(x, sr, nperseg=8192, noverlap=8192 - 480); A = np.abs(Z3); band = (f3 > 600) & (f3 < 3000); fb = f3[band]; vib = []
    for a, e in segs:
        seg = A[band][:, a:e]
        if seg.shape[1] < int(0.6 / hop2): continue
        k0 = int(np.argmax(seg.mean(1))); fr = []
        for j in range(seg.shape[1]):
            lo = max(1, k0 - 6); i0 = lo + int(np.argmax(seg[lo:k0 + 7, j]))
            if 0 < i0 < len(fb) - 1:
                y0, y1, y2 = np.log(seg[i0 - 1:i0 + 2, j] + 1e-12); fr.append(fb[i0] + 0.5 * (y0 - y2) / (y0 - 2 * y1 + y2 + 1e-12) * (fb[1] - fb[0]))
        c = 1200 * np.log2(np.array(fr) / np.median(fr)); c = c - np.convolve(c, np.ones(41) / 41, mode='same')
        if len(c) > 60: vib.append(np.sqrt(np.mean(c[20:-20] ** 2)))
    m['vibrato'] = vib
    return m, (on, segs, ring)

def main():
    rd, ed, ids = sys.argv[1], sys.argv[2], sys.argv[3:]
    R, E = {}, {}
    for t in ids:
        xr, sr = mono(f'{rd}/{t}.wav'); xe, _ = mono(f'{ed}/{t}.wav', len(xr)); xr = xr[:len(xe)]
        mr, ref = measures(xr, sr); me, _ = measures(xe, sr, ref)
        for k in mr:
            (R.setdefault(k, []).append(mr[k]) if k == '_spec' else R.setdefault(k, []).extend(mr[k]))
            (E.setdefault(k, []).append(me[k]) if k == '_spec' else E.setdefault(k, []).extend(me.get(k, [])))
    third = 1000 * 2 ** (np.arange(-9, 11) / 3); d = np.median(np.array(E['_spec']) - np.array(R['_spec']), 0); w = (third > 140) & (third < 11000)
    print(f"{'spectrum':16s} rms {np.sqrt(np.mean(d[w] ** 2)):.1f} dB, worst {d[w][np.argmax(np.abs(d[w]))]:+.1f} dB at {third[w][np.argmax(np.abs(d[w]))]:.0f} Hz")
    print(f"{'measure':16s} {'Greg':>7s} {'engine':>7s} {'diff':>6s}   (medians, {len(ids)} tabs)")
    for k in R:
        if k == '_spec' or not E.get(k): continue
        a, b = np.median(R[k]), np.median(E[k]); print(f"{k:16s} {a:7.1f} {b:7.1f} {b - a:+6.1f}   n={len(R[k])}/{len(E[k])}")

if __name__ == '__main__': main()
