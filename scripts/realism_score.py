#!/usr/bin/env python3
"""realism_score.py REAL_DIR ENGINE_DIR [--json out.json]
Scores engine renders of the Wavelore mf notes against the real (DI) notes, same file names.
Per note: partial levels after the pick, brightness over time, per-partial decay, envelope wobble,
attack transient, inharmonicity and a multi-resolution log-spectrogram distance. Prints medians."""
import sys, glob, os, json, math, re
import numpy as np, soundfile as sf, librosa

SR = 48000; NH = 16
PC = {'C':0,'C#':1,'D':2,'D#':3,'E':4,'F':5,'F#':6,'G':7,'G#':8,'A':9,'A#':10,'B':11}

def load(p):
    x, sr = sf.read(p, always_2d=True); x = x.mean(1)
    if sr != SR: x = librosa.resample(x, orig_sr=sr, target_sr=SR)
    env = np.convolve(np.abs(x), np.ones(48) / 48, 'same')
    t0 = int(np.argmax(env > 0.1 * env.max()))            # onset: 10 % of peak envelope
    x = x[max(0, t0 - 48):]                               # keep 1 ms of lead-in
    return x / (np.sqrt(np.mean(x[int(0.1 * SR):int(0.5 * SR)] ** 2)) + 1e-12)   # equal loudness 0.1-0.5 s

def midi_of(name):
    m = re.search(r'([A-G]#?)(\d)', name); return 12 * (int(m.group(2)) + 1) + PC[m.group(1)]

def partials(x, midi):
    """f0, B, per-partial dB envelopes (NH x frames) and frame times."""
    nfft, hop = 8192, 256
    S = np.abs(librosa.stft(x, n_fft=nfft, hop_length=hop, window='hann', center=True))
    t = np.arange(S.shape[1]) * hop / SR; df = SR / nfft
    early = S[:, (t > 0.15) & (t < 1.5)].mean(1)
    def peak(fc, cents):
        lo, hi = int(fc * 2 ** (-cents / 1200) / df), int(fc * 2 ** (cents / 1200) / df) + 2
        k = lo + int(np.argmax(early[lo:hi])); a, b, c = np.log(early[k - 1:k + 2] + 1e-12)
        return (k + 0.5 * (a - c) / (a - 2 * b + c)) * df
    f0 = peak(440 * 2 ** ((midi - 69) / 12), 60); B = 0.0; E = []; F = []
    for h in range(1, NH + 1):
        fh = peak(h * f0 * math.sqrt(1 + B * h * h), 25 if h > 1 else 5)
        if h >= 4: B = max(0.0, ((fh / (h * f0)) ** 2 - 1) / (h * h))
        k = int(round(fh / df)); E.append(20 * np.log10(S[k - 2:k + 3].max(0) + 1e-9)); F.append(fh)
    floor = 20 * np.log10(np.median(S[int(0.5 * f0 / df):int(NH * f0 / df)], 0) + 1e-9)
    return f0, B, np.array(E), floor, t, np.array(F)

def mrstft(a, b, dur=3.0):
    n = int(dur * SR); a = np.pad(a, (0, max(0, n - len(a))))[:n]; b = np.pad(b, (0, max(0, n - len(b))))[:n]
    d = []
    for nfft in (256, 512, 1024, 2048, 4096):
        A = np.abs(librosa.stft(a, n_fft=nfft, hop_length=nfft // 4)); Bm = np.abs(librosa.stft(b, n_fft=nfft, hop_length=nfft // 4))
        d.append(np.mean(np.abs(np.log10(A + 1e-4) - np.log10(Bm + 1e-4))))
    return float(np.mean(d))

def feats(x, midi):
    f0, B, E, floor, t, F = partials(x, midi)
    ok = lambda h: E[h - 1] > floor + 12
    lv = np.array([np.median(E[h - 1][(t > 0.15) & (t < 0.4)]) for h in range(1, NH + 1)])
    lv -= lv[0]                                                        # partial levels re h1, 0.15-0.4 s
    rates, wob = [], []
    for h in range(1, NH + 1):
        m = (t > 0.3) & (t < 6) & ok(h)                                   # above the floor, after the pick
        if m.sum() < 40: rates.append(np.nan); wob.append(np.nan); continue
        p = np.polyfit(t[m], E[h - 1][m], 1); rates.append(p[0]); wob.append(np.std(E[h - 1][m] - np.polyval(p, t[m])))
    A = 10 ** (E / 20); hh = np.arange(1, NH + 1)[:, None]
    cent = lambda T: float(np.median(((A * hh).sum(0) / (A.sum(0) + 1e-12))[(t > T * 0.8) & (t < T * 1.25)]))
    brightness = {T: cent(T) for T in (0.03, 0.1, 0.3, 1.0, 3.0)}     # harmonic centroid, in harmonic numbers
    S = np.abs(librosa.stft(x[:int(0.4 * SR)], n_fft=512, hop_length=128)); fr = librosa.fft_frequencies(sr=SR, n_fft=512)
    hf = 10 * np.log10(S[fr > 5000, :int(0.03 * SR / 128)].sum() / (S[fr > 5000, int(0.15 * SR / 128):int(0.3 * SR / 128)].sum() + 1e-12) + 1e-12)
    env = np.convolve(x ** 2, np.ones(240) / 240, 'same'); pk = env[:int(0.2 * SR)].max()
    rise = (np.argmax(env > 0.9 * pk) - np.argmax(env > 0.1 * pk)) / SR * 1000
    return dict(f0=f0, B=B, levels=lv.tolist(), rates=rates, wobble=wob, brightness=brightness, hf_attack_db=float(hf), rise_ms=float(rise))

def main():
    real, eng = sys.argv[1], sys.argv[2]
    rows = []
    for p in sorted(glob.glob(os.path.join(eng, '*.wav'))):
        name = os.path.basename(p); rp = os.path.join(real, name)
        if not os.path.exists(rp): rp = os.path.join(real, name[:-4] + '-1.wav')
        if not os.path.exists(rp): continue
        midi = midi_of(name); xr, xe = load(rp), load(p)
        fr_, fe = feats(xr, midi), feats(xe, midi)
        rows.append(dict(note=name[:-4], real=fr_, eng=fe, mrstft=mrstft(xr, xe)))
    med = lambda v: float(np.nanmedian(v))
    bands = [(1, 1), (2, 4), (5, 8), (9, 12), (13, 16)]
    print(f"{len(rows)} notes   (engine - real; medians over notes)")
    print("partial level re h1 (dB, 0.15-0.4 s):  " + "  ".join(f"h{a}-{b}: real {med([np.mean(r['real']['levels'][a-1:b]) for r in rows]):+.1f} eng {med([np.mean(r['eng']['levels'][a-1:b]) for r in rows]):+.1f}" for a, b in bands[1:]))
    print("decay rate (dB/s):                      " + "  ".join(f"h{a}-{b}: real {med([np.nanmean(r['real']['rates'][a-1:b]) for r in rows]):+.1f} eng {med([np.nanmean(r['eng']['rates'][a-1:b]) for r in rows]):+.1f}" for a, b in bands))
    print("envelope wobble (dB rms about the fit): " + "  ".join(f"h{a}-{b}: real {med([np.nanmean(r['real']['wobble'][a-1:b]) for r in rows]):.1f} eng {med([np.nanmean(r['eng']['wobble'][a-1:b]) for r in rows]):.1f}" for a, b in bands))
    print("brightness (harmonic centroid):         " + "  ".join(f"{T:g}s: real {med([r['real']['brightness'][T] for r in rows]):.2f} eng {med([r['eng']['brightness'][T] for r in rows]):.2f}" for T in (0.03, 0.1, 0.3, 1.0, 3.0)))
    print(f"attack HF (>5 kHz, first 30 ms vs 0.15-0.3 s): real {med([r['real']['hf_attack_db'] for r in rows]):+.1f} dB  eng {med([r['eng']['hf_attack_db'] for r in rows]):+.1f} dB")
    print(f"attack rise 10-90 % (ms): real {med([r['real']['rise_ms'] for r in rows]):.1f}  eng {med([r['eng']['rise_ms'] for r in rows]):.1f}")
    print(f"inharmonicity B: real {med([r['real']['B'] for r in rows]):.1e}  eng {med([r['eng']['B'] for r in rows]):.1e}")
    print(f"MR-STFT log distance (lower is better): {med([r['mrstft'] for r in rows]):.4f}")
    if '--json' in sys.argv: json.dump(rows, open(sys.argv[sys.argv.index('--json') + 1], 'w'), default=float)

if __name__ == '__main__':
    main()
