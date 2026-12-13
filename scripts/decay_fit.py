#!/usr/bin/env python3
# decay_fit.py measure <wav...> > meas.json   : per-partial decay (dB/s) of sustained notes
#              fit meas.json > fit.json       : fit the PedalSteel loop model to them (torch, GPU if present)
import sys, json, math, re
import numpy as np, soundfile as sf, torch

dev = 'cuda' if torch.cuda.is_available() else 'cpu'
PC = {'C':0,'C#':1,'D':2,'D#':3,'E':4,'F':5,'F#':6,'G':7,'G#':8,'A':9,'A#':10,'B':11}
NH = 16

def note_midi(name):
    m = re.search(r'([A-G]#?)(\d)', name)
    return 12 * (int(m.group(2)) + 1) + PC[m.group(1)]

def measure(path, midi=None):
    x, sr = sf.read(path, always_2d=True)
    x = torch.tensor(x.mean(1), dtype=torch.float32, device=dev)
    midi = midi if midi is not None else note_midi(path.split('/')[-1])
    nfft, hop = 16384, 1024
    S = torch.stft(x, nfft, hop, window=torch.hann_window(nfft, device=dev), return_complex=True).abs()  # bins x frames
    S = S.cpu().numpy(); t = np.arange(S.shape[1]) * hop / sr; df = sr / nfft
    early = S[:, (t > 0.2) & (t < 2.5)].mean(1)
    def peak(fc, cents):
        lo, hi = int(fc * 2 ** (-cents / 1200) / df), int(fc * 2 ** (cents / 1200) / df) + 1
        k = lo + int(np.argmax(early[lo:hi]))
        a, b, c = np.log(early[k - 1:k + 2] + 1e-12); d = 0.5 * (a - c) / (a - 2 * b + c)
        return (k + d) * df
    f0 = peak(440 * 2 ** ((midi - 69) / 12), 60)
    B, out = 0.0, []
    floor_db = 20 * np.log10(np.median(S[:, -20:], 0).mean() * 3 + 1e-12)   # rough broadband floor near the end
    for h in range(1, NH + 1):
        fh = peak(h * f0 * math.sqrt(1 + B * h * h), 25 if h > 1 else 5)
        if h >= 3: B = max(0.0, ((fh / (h * f0)) ** 2 - 1) / (h * h))
        k = int(round(fh / df)); env = 20 * np.log10(S[k - 2:k + 3].max(0) + 1e-12)
        fl = np.percentile(20 * np.log10(np.r_[S[k - 12:k - 5], S[k + 6:k + 13]] + 1e-12), 50, axis=0)  # local floor per frame
        ip = int(np.argmax(env[t < 3])); pk = env[ip]
        i0 = np.searchsorted(t, t[ip] + 0.3)
        ok = (env > fl + 12) & (env > pk - 50) & (t <= t[ip] + 25)
        i1 = i0
        while i1 < len(t) and ok[i1:i1 + 8].mean() > 0.5: i1 += 1
        if i1 - i0 < int(1.0 * sr / hop) or pk < np.median(fl) + 25: continue
        tt, ee = t[i0:i1], env[i0:i1]
        A = np.c_[tt, np.ones_like(tt)]; (slope, icpt), *_ = np.linalg.lstsq(A, ee, rcond=None)
        r2 = 1 - ((ee - A @ [slope, icpt]) ** 2).sum() / ((ee - ee.mean()) ** 2).sum()
        out.append(dict(h=h, f=round(fh, 2), rate=round(float(slope), 3), r2=round(float(r2), 3), win=[round(tt[0], 2), round(tt[-1], 2)], peak=round(float(pk), 1)))
    return dict(file=path.split('/')[-1], midi=midi, f0=round(f0, 3), B=B, partials=out)

SR = 48000.0
def model(f0, h, P):
    """dB/s per partial for the gen~ string at the default Tone/Sustain: frequency-independent loss
    R0 = 5 dB/s * (f0/fref)^p0, one-pole loop filter b = b440 * (f0/440)^pb, Catmull-Rom read loss."""
    lfref, p0, lb, pb, ls, ps, lc = (P[..., k:k + 1] for k in range(7))   # each [T,1] (or [1] for one set)
    b = torch.clamp(torch.exp(lb) * (f0 / 440) ** pb, 1e-4, 0.95)
    R0 = 5.0 * (f0 / torch.exp(lfref)) ** p0
    w0 = 2 * math.pi * f0 / SR; w = w0 * h
    Lf = 10 * torch.log10((1 - 2 * b * torch.cos(w) + b * b) / (1 - b) ** 2)
    # shelf: H = g + (1-g) * onepole(a), corner at c*f0: no loss at the fundamental, plateau above
    g = 10 ** (-torch.exp(ls) * (f0 / 440) ** ps / f0 / 20); a = torch.exp(-torch.exp(lc) * w0)
    den_r = 1 - a * torch.cos(w); den_i = a * torch.sin(w); dd = den_r ** 2 + den_i ** 2
    hr = g + (1 - g) * (1 - a) * den_r / dd; hi = -(1 - g) * (1 - a) * den_i / dd
    Lf = Lf - 10 * torch.log10(hr ** 2 + hi ** 2)
    look = SR / f0 - torch.atan2(b * torch.sin(w0), 1 - b * torch.cos(w0)) / w0
    fr = look - torch.floor(look)
    # Catmull-Rom magnitude at fraction fr (taps at -1,0,1,2)
    c = [0.5 * (-fr ** 3 + 2 * fr ** 2 - fr), 0.5 * (3 * fr ** 3 - 5 * fr ** 2 + 2), 0.5 * (-3 * fr ** 3 + 4 * fr ** 2 + fr), 0.5 * (fr ** 3 - fr ** 2)]
    re_ = sum(ck * torch.cos(w * (k - 1)) for k, ck in enumerate(c)); im = sum(ck * torch.sin(w * (k - 1)) for k, ck in enumerate(c))
    Li = -10 * torch.log10(re_ ** 2 + im ** 2)
    return -(R0 + f0 * (Lf + Li))

def fit(meas):
    rows = [(n['f0'], p['h'], p['rate']) for n in meas for p in n['partials'] if p['r2'] > 0.7]
    f0, h, r = (torch.tensor(c, dtype=torch.float64, device=dev) for c in zip(*rows))
    g = torch.Generator().manual_seed(0)
    T = 256   # random restarts, all fitted at once as one batch
    P0 = torch.tensor([math.log(300), 1.0, math.log(0.05), -1.0, math.log(3), 0.0, math.log(1.5)], dtype=torch.float64) + torch.randn(T, 7, generator=g, dtype=torch.float64)
    P = P0.to(dev).requires_grad_(True)
    opt = torch.optim.Adam([P], lr=0.03)
    hub = lambda e: torch.where(e.abs() < 0.3, 0.5 * e * e, 0.3 * (e.abs() - 0.15)).mean(-1)   # on log rate: relative error
    for it in range(4000):
        opt.zero_grad(); loss = hub(torch.log(torch.clamp(-model(f0, h, P), min=1e-3)) - torch.log(-r)); loss.sum().backward(); opt.step()
    P = P[torch.argmin(torch.nan_to_num(loss, nan=1e9))].detach(); pred = model(f0, h, P).cpu().numpy()
    old = (lambda f, hh: -(5.0 + f * 10 * np.log10((1 - 2 * 0.31 * np.cos(2 * np.pi * f * hh / SR) + 0.0961) / 0.4761)))(f0.cpu().numpy(), h.cpu().numpy())
    res = pred - r.cpu().numpy()
    return dict(device=dev, n=len(rows), fref=math.exp(P[0]), p0=P[1].item(), b440=math.exp(P[2]), pb=P[3].item(), shelf440=math.exp(P[4]), ps=P[5].item(), corner=math.exp(P[6]),
                rms_err=float(np.sqrt((res ** 2).mean())), med_abs_err=float(np.median(abs(res))),
                old_rms_err=float(np.sqrt(((old - r.cpu().numpy()) ** 2).mean())), med_rel_err=float(np.median(abs(res / r.cpu().numpy()))),
                h1=[(round(a, 1), c_, round(float(d), 2)) for a, b_, c_, d in zip(f0.tolist(), h.tolist(), r.tolist(), pred) if b_ == 1],
                rows=[dict(f0=round(a, 1), h=int(b_), real=c_, fit=round(float(d), 2), old=round(float(e), 2)) for a, b_, c_, d, e in zip(f0.tolist(), h.tolist(), r.tolist(), pred, old)])

if __name__ == '__main__':
    if sys.argv[1] == 'measure':
        print(json.dumps([measure(p) for p in sys.argv[2:]], indent=1, default=float))
    else:
        print(json.dumps(fit(json.load(open(sys.argv[2]))), indent=1))
