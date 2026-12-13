#!/usr/bin/env python3
"""phrase_score.py REAL_DIR ENGINE_DIR [--json out.json] [--ab DIR]
Scores engine renders of whole phrases (scripts/render_phrase.js) against the real excerpts they were transcribed from
(scripts/transcribe_phrase.py), same file names. Both sides are loudness matched (RMS) and time aligned (onset envelope).
  ltas   long-term spectrum in 1/3-octave bands, engine - real (dB): the amp / speaker / pickup voicing
  mrstft multi-resolution log-STFT distance (as realism_score.py, on unit-RMS signals; the real's hiss and hum dominate it);
  bmap   1/3-octave band x 50 ms level map: mean |dB| difference (clamped 40 dB below the real's peak) and per-band correlation over time
         (mrstft and bmap are about as good as two unrelated real excerpts when the notes differ; chroma says whether they do)
  chroma mean frame cosine of chroma: low means the notes differ (transcription / voicing), not the timbre
  dynamics  loudness contour (100 ms) correlation, range (p95-p5, dB), crest (peak-RMS, dB), and for every real onset the rise in dB
  flux, centroid   spectral flux (log spectrum, positive) and spectral centroid
The reference block compares real excerpts of the same song (stationary metrics only: LTAS, range, crest, flux, centroid, rise)
and of different songs (the time-aligned metrics' chance level). Real stems are mono, so stereo width can't be compared.
--ab DIR also writes <id>_real.wav / <id>_eng.wav, loudness matched and aligned, to listen to."""
import sys, glob, os, json
import numpy as np, soundfile as sf, librosa
from realism_score import mrstft

SR = 48000
TRIM = 0.4                                                     # s dropped from the start of both before scoring
CENTERS = [1000 * 2 ** (k / 3) for k in range(-12, 12)]                    # 63 Hz ... 12.7 kHz
CENTERS = [c for c in CENTERS if c * 2 ** (1 / 6) < SR / 2]

def load(p):
    x, sr = sf.read(p, always_2d=True); x = x.mean(1)
    return librosa.resample(x, orig_sr=sr, target_sr=SR) if sr != SR else x

def match(real, eng):
    """equal length, equal RMS, engine shifted to line up with the real onsets; returns the lag in ms too"""
    n = min(len(real), len(eng)); real, eng = real[:n], eng[:n]
    g = 1 / np.sqrt(np.mean(real ** 2)); real = real * g                    # unit RMS (also what mrstft's floor assumes)
    eng = eng * (1 / (np.sqrt(np.mean(eng ** 2)) + 1e-12))
    hop = 480
    a, b = (librosa.onset.onset_strength(y=y, sr=SR, hop_length=hop, n_fft=2048) for y in (real, eng))
    a, b = a - a.mean(), b - b.mean(); lags = range(-25, 26)
    best = max(lags, key=lambda l: np.sum(a[max(0, l):len(a) + min(0, l)] * b[max(0, -l):len(b) + min(0, -l)]))   # engine early by best frames
    s = -best * hop                                          # engine late by s samples: pull it forward
    eng = np.concatenate([eng[s:], np.zeros(s)]) if s >= 0 else np.concatenate([np.zeros(-s), eng[:s]])
    t = int(TRIM * SR)                                       # the real starts inside a ringing note, the engine from silence
    return real[t:], eng[t:], s / SR * 1000

def bands(x, nfft, hop):
    """power per 1/3-octave band per frame"""
    P = np.abs(librosa.stft(x, n_fft=nfft, hop_length=hop)) ** 2; f = librosa.fft_frequencies(sr=SR, n_fft=nfft)
    return np.array([P[(f >= c * 2 ** (-1 / 6)) & (f < c * 2 ** (1 / 6))].sum(0) for c in CENTERS])

def ltas(x):
    B = bands(x, 8192, 2048)
    return 10 * np.log10(B.mean(1) + 1e-14), 10 * np.log10(np.percentile(B, 10, axis=1) + 1e-14)

def contour(x, win, hop):
    r = librosa.feature.rms(y=x, frame_length=win, hop_length=hop)[0]
    return 20 * np.log10(r + 1e-6)

def chroma(x):
    c = librosa.feature.chroma_stft(y=x, sr=SR, n_fft=4096, hop_length=1024)
    return c / (np.linalg.norm(c, axis=0) + 1e-9)

def onset_times(x):
    return librosa.onset.onset_detect(y=x, sr=SR, hop_length=480, units='time', backtrack=False)

def rises(x, times):
    c = contour(x, 960, 480); out = []             # 10 ms hop
    for t in times:
        i = int(round(t / 0.01)); lo = max(0, i - 10); pre, post = c[lo:max(lo + 1, i - 2)], c[i:i + 7]
        out.append(post.max() - np.median(pre) if len(post) else np.nan)
    return np.array(out)

def stationary(x, onsets):
    """metrics that don't need the two signals to be the same music"""
    c = contour(x, 4800, 2400); c = c[c > c.max() - 60]
    S = np.abs(librosa.stft(x, n_fft=2048, hop_length=512)); L = np.log10(S + 1e-5)
    act = S.sum(0) > np.percentile(S.sum(0), 20)
    lt, floor = ltas(x)
    return dict(ltas=lt, floor=floor, range=float(np.percentile(c, 95) - np.percentile(c, 5)),
                crest=float(20 * np.log10(np.abs(x).max() / (np.sqrt(np.mean(x ** 2)) + 1e-12))),
                flux=float(np.mean(np.maximum(0, np.diff(L, axis=1))[:, act[1:]])),
                centroid=float(np.mean(librosa.feature.spectral_centroid(y=x, sr=SR, n_fft=2048, hop_length=512)[0][act])),
                rise=float(np.nanmean(rises(x, onsets))))

def bandmap(a, b, top=40):
    """band-by-time level map (50 ms): mean |dB difference| with everything clamped 'top' dB below the real's loudest (the real's
    hiss and hum, which the engine lacks, drown mrstft), and the per-band correlation over time, 150 Hz-5 kHz"""
    A, B = (10 * np.log10(bands(y, 4096, 2400) + 1e-14) for y in (a, b)); lo = A.max() - top
    k = [i for i, c in enumerate(CENTERS) if 150 < c < 5000]
    return float(np.mean(np.abs(np.maximum(A, lo) - np.maximum(B, lo)))), float(np.mean([np.corrcoef(A[i], B[i])[0, 1] for i in k]))

def timed(real, eng):
    """time-aligned metrics"""
    m, (bm, bmr) = mrstft(real, eng, dur=len(real) / SR), bandmap(real, eng)
    a, b = chroma(real), chroma(eng); w = np.linalg.norm(librosa.feature.chroma_stft(y=real, sr=SR, n_fft=4096, hop_length=1024), axis=0)
    chroma_cos = float(np.sum(w * np.sum(a * b, 0)) / np.sum(w))
    ca, cb = contour(real, 4800, 2400), contour(eng, 4800, 2400); k = ca > ca.max() - 60
    return dict(mrstft=m, bmap=bm, bmap_r=bmr, chroma=chroma_cos, contour_r=float(np.corrcoef(ca[k], cb[k])[0, 1]))

def score(real, eng, ab=None):
    real, eng, lag = match(real, eng)
    if ab:                                                  # listening pair: same loudness, aligned, mono
        g = 0.9 / max(np.abs(real).max(), np.abs(eng).max()); sf.write(ab + '_real.wav', real * g, SR, subtype='PCM_16'); sf.write(ab + '_eng.wav', eng * g, SR, subtype='PCM_16')
    ons = onset_times(real); rr, re = rises(real, ons), rises(eng, ons); ok = ~np.isnan(rr) & ~np.isnan(re)
    sr, se = stationary(real, ons), stationary(eng, ons)
    d = dict(lag_ms=lag, onsets=int(len(ons)), real=sr, eng=se, ltas_diff=(se['ltas'] - sr['ltas']), rise_r=float(np.corrcoef(rr[ok], re[ok])[0, 1]) if ok.sum() > 2 else np.nan)
    d.update(timed(real, eng))
    return d

def fmt_bands(v): return ' '.join(f"{x:+.0f}" for x in v)

def main():
    real_dir, eng_dir = sys.argv[1], sys.argv[2]
    ab = sys.argv[sys.argv.index('--ab') + 1] if '--ab' in sys.argv else None
    if ab: os.makedirs(ab, exist_ok=True)
    reals = {os.path.basename(p)[:-4]: load(p) for p in sorted(glob.glob(os.path.join(real_dir, '*.wav')))}
    rows = {}
    for p in sorted(glob.glob(os.path.join(eng_dir, '*.wav'))):
        k = os.path.basename(p)[:-4]
        if k in reals: rows[k] = score(reals[k], load(p), os.path.join(ab, k) if ab else None)
    med = lambda v: float(np.nanmedian(v))
    print("1/3-octave bands (Hz): " + ' '.join(f"{c:.0f}" for c in CENTERS))
    print("\nengine - real, per excerpt (loudness matched, aligned):")
    print(f"{'excerpt':<11}{'lag ms':>7}{'mrstft':>8}{'bmap':>6}{'bm r':>6}{'chroma':>8}{'ctr r':>7}{'rise r':>7}{'range d':>8}{'crest d':>8}{'rise d':>7}{'flux %':>7}{'cent %':>7}")
    for k, r in rows.items():
        print(f"{k:<11}{r['lag_ms']:>7.0f}{r['mrstft']:>8.3f}{r['bmap']:>6.1f}{r['bmap_r']:>6.2f}{r['chroma']:>8.2f}{r['contour_r']:>7.2f}{r['rise_r']:>7.2f}"
              f"{r['eng']['range'] - r['real']['range']:>+8.1f}{r['eng']['crest'] - r['real']['crest']:>+8.1f}{r['eng']['rise'] - r['real']['rise']:>+7.1f}"
              f"{100 * (r['eng']['flux'] / r['real']['flux'] - 1):>+7.0f}{100 * (r['eng']['centroid'] / r['real']['centroid'] - 1):>+7.0f}")
    print("\nLTAS engine - real (dB per band):")
    for k, r in rows.items(): print(f"{k:<11}{fmt_bands(r['ltas_diff'])}")
    mb = np.median([r['ltas_diff'] for r in rows.values()], 0)
    print(f"{'median':<11}{fmt_bands(mb)}")
    print(f"{'real floor':<11}{fmt_bands(np.median([r['real']['floor'] - r['real']['ltas'] for r in rows.values()], 0))}   (real 10th-percentile frame re its mean: near 0 = steady noise/hum, not notes)")
    print("\nreal values (median): range %.1f dB  crest %.1f dB  rise %.1f dB  centroid %.0f Hz" % tuple(med([r['real'][m] for r in rows.values()]) for m in ('range', 'crest', 'rise', 'centroid')))
    print("engine (median):      range %.1f dB  crest %.1f dB  rise %.1f dB  centroid %.0f Hz" % tuple(med([r['eng'][m] for r in rows.values()]) for m in ('range', 'crest', 'rise', 'centroid')))
    print("medians: mrstft %.3f  bmap %.1f  bmap r %.2f  chroma %.2f  contour r %.2f  rise r %.2f" % tuple(med([r[m] for r in rows.values()]) for m in ('mrstft', 'bmap', 'bmap_r', 'chroma', 'contour_r', 'rise_r')))

    # Reference: real vs real. Same song = how much two real excerpts differ on the stationary metrics; any pair = chance for the timed ones.
    ref = dict(same=[], chance=[])
    ids = list(reals); pairs = [(a, b) for i, a in enumerate(ids) for b in ids[i + 1:]]
    if '--refpairs' in sys.argv:                                  # many excerpts: score only an even sample of the pairs
        cap = int(sys.argv[sys.argv.index('--refpairs') + 1]); pairs = pairs[::max(1, len(pairs) // cap)]
    for a, b in pairs:
        ra, rb, _ = match(reals[a], reals[b]); ons = onset_times(ra)
        sa, sb = stationary(ra, ons), stationary(rb, onset_times(rb))
        same = a.split('_')[0] == b.split('_')[0]
        if same: ref['same'].append(dict(pair=[a, b], ltas_rms=float(np.sqrt(np.mean((sb['ltas'] - sa['ltas']) ** 2))), ltas_diff=(sb['ltas'] - sa['ltas']),
                                         range=sb['range'] - sa['range'], crest=sb['crest'] - sa['crest'], rise=sb['rise'] - sa['rise'],
                                         flux=100 * (sb['flux'] / sa['flux'] - 1), centroid=100 * (sb['centroid'] / sa['centroid'] - 1)))
        else: ref['chance'].append(dict(pair=[a, b], **timed(ra, rb)))
    if ref['same']:
        print("\nreference, real vs real of the same song (the natural spread of the stationary metrics):")
        for r in ref['same']:
            print(f"  {r['pair'][0]}/{r['pair'][1]:<10} ltas rms {r['ltas_rms']:.1f} dB  range {r['range']:+.1f}  crest {r['crest']:+.1f}  rise {r['rise']:+.1f}  flux {r['flux']:+.0f}%  centroid {r['centroid']:+.0f}%")
            print(f"      ltas {fmt_bands(r['ltas_diff'])}")
        print(f"  median ltas rms {med([r['ltas_rms'] for r in ref['same']]):.1f} dB, engine vs real: {med([np.sqrt(np.mean(r['ltas_diff'] ** 2)) for r in rows.values()]):.1f} dB")
    if ref['chance']:
        print("reference, two unrelated real excerpts (chance level of the timed metrics): mrstft %.3f  bmap %.1f  bmap r %.2f  chroma %.2f  contour r %.2f" % tuple(med([r[m] for r in ref['chance']]) for m in ('mrstft', 'bmap', 'bmap_r', 'chroma', 'contour_r')))
    if '--json' in sys.argv: json.dump(dict(rows=rows, ref=ref), open(sys.argv[sys.argv.index('--json') + 1], 'w'), default=lambda o: o.tolist() if hasattr(o, 'tolist') else float(o))

if __name__ == '__main__':
    main()
