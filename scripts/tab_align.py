#!/usr/bin/env python3
"""tab_align.py PARSED.json WAV_DIR OUT.json — finds each tab column in the recording of that tab and checks the tab against it.
Every column of the tab has expected pitches (tab_parse.py) and a position x on the tab's time grid; the audio has a pitch salience
(harmonic sum of the STFT, per semitone).  A dynamic programme over onset candidates places the columns in order where their pitches rise
(columns may be missing).  A string is confirmed when its pitch rises there (or, for a repeated note, still rings) and no semitone neighbour
out-peaks it, a column when 60 % of its strings are, a tab (pass) when PASS of its columns are and it has MINCOLS.  Then it measures pick
strength, blocks, and the time and duration of every pedal / bar move, and writes the ops for scripts/render_tab.js to OUT.json_ops/<id>.json.
Usage: tab_align.py PARSED.json WAV_DIR OUT.json [ids]; NULL=1 aligns each tab with the wrong recording (the chance level of the pass test)."""
import sys, json, os
import numpy as np, librosa, soundfile as sf

SR = 48000; HOP = 480; NFFT = 4096
MIDI0, MIDI1 = 38, 98
HW = [0.5, 1, 1, 0.7]                    # partial weights of the salience
MINGAP = 4                               # frames between two columns
MISS = 4.0                               # cost of a column the audio doesn't show
ONSET = 6.0                              # weight of the broadband onset strength next to the pitch evidence
MINCOLS = 8                              # fewer columns are too few to tell a tab from chance
PASS = 0.85                              # share of columns that must be confirmed

def load(p):
    y, sr = sf.read(p, always_2d=True); y = y.mean(1)
    return librosa.resample(y, orig_sr=sr, target_sr=SR) if sr != SR else y

class Feat:
    def __init__(s, y):
        s.y = y; X = np.abs(librosa.stft(y, n_fft=NFFT, hop_length=HOP)); s.X = X; s.T = X.shape[1]
        s.tune = librosa.estimate_tuning(y=y, sr=SR, n_fft=NFFT)              # semitones, -0.5..0.5
        s.H = np.array([s.sal(m) for m in range(MIDI0, MIDI1)])               # dB, (pitch, frame)
        s.floor = np.percentile(s.H, 20)
    def sal(s, m):
        a = 0
        for h, w in enumerate(HW, 1):
            b = int(round(librosa.midi_to_hz(m + s.tune) * h / (SR / NFFT)))
            if b + 2 > s.X.shape[0]: continue
            a = a + w * s.X[b - 1:b + 2].max(0)
        return 20 * np.log10(a + 1e-5)
    def h(s, m): return s.H[min(max(m, MIDI0), MIDI1 - 1) - MIDI0]

def rise_levels(F, m, c):
    """pitch m: mean salience just after frame(s) c minus just before, and the level after"""
    h = F.h(m); T = F.T; cs = np.concatenate([[0], np.cumsum(h)])
    mean = lambda a, b: (cs[np.clip(b, 1, T)] - cs[np.clip(a, 0, T - 1)]) / np.maximum(1, np.clip(b, 1, T) - np.clip(a, 0, T - 1))
    c = np.asarray(c); post = mean(c + 5, c + 26); pre = np.where(c > 6, mean(c - 25, c - 5), F.floor)
    return np.clip(post - pre, -6, 24), post

def dense(F, cols):
    fr = np.arange(F.T)
    return np.array([np.mean([rise_levels(F, m, fr)[0] for m in c['exp']], 0) for c in cols])

def candidates(F):
    env = np.maximum(0, F.H[:, 6:] - F.H[:, :-6]).sum(0); env = np.concatenate([np.zeros(3), env, np.zeros(3)])[:F.T].astype(np.float64)
    pk = librosa.util.peak_pick(env, pre_max=3, post_max=3, pre_avg=12, post_avg=12, delta=float(0.02 * env.std()), wait=2)
    return np.array(pk), env

def dp(EV, cands):
    """monotone placement of the columns on onset candidates (skipping up to 2 columns at a time costs MISS each)"""
    K, N = EV.shape[0], len(cands); G = np.full((K, N), -1e9); back = np.full((K, N, 2), -1, dtype=np.int32)
    prev = np.searchsorted(cands, cands - MINGAP, side='right') - 1                # last candidate at least MINGAP frames earlier
    for k in range(K):
        e = EV[k][cands]
        if k <= 3: G[k] = e - MISS * k                                              # the tab starts here; earlier columns missing
        for s in range(3):
            kp = k - 1 - s
            if kp < 0: break
            cm = np.maximum.accumulate(G[kp]); am = np.maximum.accumulate(np.where(G[kp] == cm, np.arange(N), 0))
            j = np.where(prev >= 0, am[np.maximum(prev, 0)], -1); v = np.where(prev >= 0, cm[np.maximum(prev, 0)], -1e9) - MISS * s + e
            upd = v > G[k]; G[k][upd] = v[upd]; back[k][upd, 0] = kp; back[k][upd, 1] = j[upd]
    end = max(range(max(0, K - 3), K), key=lambda k: G[k].max() - MISS * (K - 1 - k)); i = int(G[end].argmax())
    out = [None] * K; k = end
    while k >= 0:
        out[k] = int(cands[i]); kp, j = back[k][i]
        if kp < 0: break
        k, i = int(kp), int(j)
    return out

def confirm(F, c, expect_all, ringing):
    """per string: its pitch rises here (or still rings, if it was just picked) and no semitone neighbour out-peaks it"""
    fr = np.array([c['frame']]); res = []
    for m in c['exp']:
        r, lev = (v[0] for v in rise_levels(F, m, fr)); ok_n = True
        for d in (-1, 1):
            if m + d in expect_all: continue
            rn, ln = (v[0] for v in rise_levels(F, m + d, fr))
            if rn > r - 1.5 and ln > lev - 3: ok_n = False
        res.append(bool(ok_n and (r > 3 or (m in ringing and lev - F.floor > 22))))   # a repeated note needs no rise while it still rings
    return res

def run(F, ev):
    cols = [dict(exp=sorted(set(n['midi'] for n in e['notes'])), pos=e['pos']) for e in ev if e['op'] == 'pick']
    pos = np.array([c['pos'] for c in cols]); EV = dense(F, cols); EV = EV - np.median(EV, axis=1, keepdims=True)
    cands, env = candidates(F)
    EV = EV + ONSET * np.clip((env - np.median(env)) / (np.percentile(env, 95) - np.median(env) + 1e-9), 0, 1.5)[None, :]   # a pick is also a new onset
    fr = dp(EV, cands)
    a = [(p, f) for p, f in zip(pos, fr) if f is not None]
    b = float(np.median([(f2 - f1) / (p2 - p1) for (p1, f1), (p2, f2) in zip(a, a[1:]) if p2 > p1] or [0])) / 100
    conf, placed = [], []
    for c, f in zip(cols, fr):
        if f is None: conf.append(0.0); continue
        ringing = set(m for g, e in placed if f - g < 400 for m in e); placed.append((f, c['exp']))
        c['frame'] = f; c['cs'] = confirm(F, c, set(c['exp']), ringing); conf.append(float(np.mean(c['cs'])))
    return cols, fr, conf, b

OPEN = [66, 63, 68, 64, 59, 56, 54, 52, 50, 47]
LET = {'A': [(4, 2), (9, 2)], 'B': [(2, 1), (5, 1)], 'C': [(3, 2), (4, 2)], 'F': [(3, 1), (7, 1)], 'E': [(3, -1), (7, -1)], 'D': [(1, -1), (8, -1)]}
PED = {'A': 'A', 'B': 'B', 'C': 'C', 'F': 'LKL', 'E': 'LKR', 'D': 'RKR'}
LEAD = 0.08       # s: pedals and the bar are set this long before a pick that needs them
PEDAL_MS = 60     # a pedal or lever move that the tab doesn't time (tune: the brain's default is 50)
BLOCK_DB = 9      # a ringing string that falls this far within ~100 ms of another pick was blocked
STRUM_MS = 3      # per-string spacing inside a column, low string first

def onset_time(F, frame):
    """refine a 10 ms candidate to the pick transient: the peak of the 1 ms broadband flux (smoothed over 5 ms) within +-50 ms, less 2 ms"""
    if not hasattr(F, 'S'):
        F.S = np.log10(np.abs(librosa.stft(F.y, n_fft=512, hop_length=48))[2:120] + 1e-4)
        F.flux = np.maximum(0, np.diff(F.S, axis=1)).sum(0)
    a, b = max(0, frame * 10 - 50), min(len(F.flux), frame * 10 + 50); w = np.convolve(F.flux[a:b], np.ones(5) / 5, mode='same')
    return (a + int(np.argmax(w)) - 2) / 1000.0

def pitch_now(s, bar, pin, P):
    return OPEN[s] + (pin[s] if s in pin else bar) + sum(d for p in P for (i, d) in LET[p] if i == s)

def track_move(F, a, b, m0, m1):
    """a pedal move or bar slide of one string from pitch m0 to m1 between times a and b (s): returns (start, duration) in s, or None when the
    pitch doesn't travel there.  Ridge of one partial (>= 500 Hz) in a band around the two pitches, power-weighted centroid in semitones;
    progress = (pitch - m0) / (m1 - m0); start where it leaves 10 %, duration from 10 % to 90 % scaled to the whole move."""
    if not hasattr(F, 'M'):
        F.M = np.abs(librosa.stft(F.y, n_fft=4096, hop_length=240)); F.Mf = librosa.fft_frequencies(sr=SR, n_fft=4096)
    f0 = librosa.midi_to_hz(m0 + F.tune); h = max(1, int(np.ceil(500 / f0)))
    lo, hi = min(m0, m1) - 0.8, max(m0, m1) + 0.8
    sel = (F.Mf >= h * librosa.midi_to_hz(lo + F.tune)) & (F.Mf <= h * librosa.midi_to_hz(hi + F.tune))
    if sel.sum() < 2: return None
    i0, i1 = int(a * SR / 240), int(min(b, F.T * HOP / SR) * SR / 240)
    if i1 - i0 < 6: return None
    P = F.M[sel][:, i0:i1] ** 2; st = 12 * np.log2(F.Mf[sel] / h / 440) + 69 - F.tune
    pw = P.sum(0); c = (st[:, None] * P).sum(0) / (pw + 1e-12); ok = pw > 0.05 * pw.max()
    p = (c - m0) / (m1 - m0)
    p = np.array([np.median(p[max(0, i - 2):i + 3]) for i in range(len(p))])
    if not (ok.sum() > 6 and np.median(p[ok][:max(3, len(p) // 6)]) < 0.3 and np.median(p[ok][-max(3, len(p) // 6):]) > 0.7): return None
    up = lambda x: next((i for i in range(len(p)) if ok[i] and p[i] > x), None)
    i10, i90 = up(0.1), up(0.9)
    if i10 is None or i90 is None or i90 < i10: return None
    d = (i90 - i10) * 240 / SR / 0.8
    return a + (i10 - 0.1 * (i90 - i10) / 0.8) * 240 / SR, d

def make_ops(F, ev, frames):
    """tab events + their aligned frames -> timed commands for scripts/render_tab.js"""
    picks = [i for i, e in enumerate(ev) if e['op'] == 'pick']; tp = {}
    for i, f in zip(picks, frames):
        if f is not None: tp[i] = onset_time(F, f)
    known = sorted(tp); ops = []; bar, P, pin, pos_t = 0, set(), {}, {}
    def when(i):                                   # time of any event: its own, or interpolated on x between the placed picks around it
        if i in tp: return tp[i]
        lo = max([j for j in known if j < i], default=None); hi = min([j for j in known if j > i], default=None)
        if lo is None or hi is None: return None
        a, b = ev[lo], ev[hi]; x = ev[i].get('pos', a['pos'])
        return tp[lo] + (tp[hi] - tp[lo]) * ((x - a['pos']) / ((b['pos'] - a['pos']) or 1))
    measured = []
    levs, ringing = [], {}                         # ringing: string -> frame it was picked at
    for i in picks:
        if i in tp: levs += [float(F.h(n['midi'])[frames[picks.index(i)] + 5:frames[picks.index(i)] + 26].mean()) for n in ev[i]['notes']]
    ref = float(np.median(levs)) if levs else 0.0
    for i, e in enumerate(ev):
        t = when(i)
        if t is None: continue
        if e['op'] == 'pick':
            fr = frames[picks.index(i)]
            if fr is None: fr = int(round(t * 100))      # a column the audio doesn't show is still played, where its x puts it
            want = set(e['P']); old = (bar, set(P), dict(pin)); mine = set(n['s'] for n in e['notes'])
            for p in sorted(want - P):  ops.append(dict(t=round(t - LEAD, 4), op='pedal', name=PED[p], on=1, ms=PEDAL_MS))
            for p in sorted(P - want):  ops.append(dict(t=round(t - LEAD, 4), op='pedal', name=PED[p], on=0, ms=PEDAL_MS))
            if e['bar'] != bar: ops.append(dict(t=round(t - LEAD, 4), op='bar', f=e['bar'], ms=min(150, 35 + 6 * abs(e['bar'] - bar))))
            bar, P = e['bar'], want
            for n in e['notes']:
                if n['fret'] != bar: pin[n['s']] = n['fret']
                else: pin.pop(n['s'], None)
                if n['s'] in pin: ops.append(dict(t=round(t - 0.002, 4), op='pin', s=n['s'], fret=n['fret']))
                else: ops.append(dict(t=round(t - 0.002, 4), op='unpin', s=n['s']))
            blocked, alive = [], [s for s, g in ringing.items() if s not in mine and fr - g < 300]
            exp = set(n['midi'] for n in e['notes'])
            for s in alive:                        # a string that was ringing and is gone a moment after this pick was blocked
                m0, m1 = pitch_now(s, old[0], old[2], old[1]), pitch_now(s, bar, pin, P)
                if any(m0 + d in exp or m0 - d in exp for d in (0, 12, 19)): continue
                pre = F.h(m0)[max(0, fr - 12):fr - 3].mean(); post = min(F.h(m)[fr + 8:fr + 16].mean() for m in {m0, m1})
                if pre - F.floor > 15 and pre - post > BLOCK_DB: blocked.append(s)
            # blocked strings go quiet before the bar/pedals move for this pick, or they would audibly slide first
            tb = t - (LEAD + 0.005 if (old[0], old[1]) != (bar, P) else 0.005)
            if len(blocked) >= 3 and len(blocked) >= 0.7 * len(alive): ops.append(dict(t=round(tb, 4), op='blockall')); ringing = {}
            else:
                for s in blocked: ops.append(dict(t=round(tb, 4), op='block', s=s)); ringing.pop(s)
            for n in e['notes']: ringing[n['s']] = fr
            order = sorted(e['notes'], key=lambda n: -n['s'])
            for j, n in enumerate(order):
                lev = float(F.h(n['midi'])[fr + 5:fr + 26].mean())
                ops.append(dict(t=round(t + j * STRUM_MS / 1000, 4), op='pluck', s=n['s'], vel=round(float(np.clip(0.7 * 10 ** ((lev - ref) / 20), 0.1, 1.0)), 3)))
        elif e['op'] == 'move':
            nxt = min([tp[j] for j in known if j > i], default=t + 1.5); prv = max([tp[j] for j in known if j < i], default=t - 1.0)
            r = track_move(F, prv + 0.06, nxt, e['m0'], e['m1']) if e['m0'] != e['m1'] else None
            if r: t, ms = r[0], float(np.clip(r[1] * 1000, 20, 600)); measured.append((i, round(r[0], 3), round(ms), round(prv + 0.06, 3), round(nxt, 3), e['m0'], e['m1']))
            else: ms = PEDAL_MS if 'bar' not in e else 150
            for p in e.get('on', []):  ops.append(dict(t=round(t, 4), op='pedal', name=PED[p], on=1, ms=round(ms)))
            for p in e.get('off', []): ops.append(dict(t=round(t, 4), op='pedal', name=PED[p], on=0, ms=round(ms)))
            if 'bar' in e: ops.append(dict(t=round(t, 4), op='bar', f=e['bar'], ms=round(ms))); bar = e['bar']
            P = set(e['P'])
    ops.sort(key=lambda o: o['t'])
    return ops, measured

def main():
    P = json.load(open(sys.argv[1])); wd = sys.argv[2]; out = {}
    ids = [k for k, v in P.items() if v['ok'] and os.path.exists(os.path.join(wd, k + '.wav'))]
    nullmap = {k: ids[(i + 7) % len(ids)] for i, k in enumerate(ids)} if os.environ.get('NULL') else None   # NULL=1: every tab against the wrong recording, the chance level of the pass test
    for k, v in P.items():
        if not v['ok'] or not os.path.exists(os.path.join(wd, k + '.wav')) or (sys.argv[4:] and k not in sys.argv[4:]): continue
        F = Feat(load(os.path.join(wd, (nullmap.get(k, k) if nullmap else k) + '.wav'))); cols, fr, conf, b = run(F, v['ev'])
        os.makedirs(sys.argv[3] + '_ops', exist_ok=True); ops, moves = make_ops(F, v['ev'], fr)
        json.dump(dict(dur=F.T * HOP / SR, ops=ops, moves=moves, ev=v['ev']), open(os.path.join(sys.argv[3] + '_ops', k + '.json'), 'w'))
        out[k] = dict(frames=fr, conf=conf, cs=[c.get('cs') for c in cols], exp=[c['exp'] for c in cols], tune=float(F.tune), dur=F.T * HOP / SR, b=b,
                      share=float(np.mean(np.array(conf) >= 0.6)))
        out[k]['passed'] = bool(out[k]['share'] >= PASS and len(cols) >= MINCOLS)
        print(k, 'cols', len(cols), 'confirmed %.0f%%' % (100 * out[k]['share']), 'b %.4f s/pt' % b, 'dur %.0f' % out[k]['dur'], 'PASS' if out[k]['passed'] else '', flush=True)
    json.dump(out, open(sys.argv[3], 'w'))

if __name__ == '__main__': main()
