#!/usr/bin/env python3
"""tab_parse.py WORDS.json OUT.json — turns the words of tab_words.py into event lists with the pitch each string should sound.
Greg Cutshaw's notation (seen on the E9 tabs):
  rows 1..10 are the strings (1 = the highest F#); a number is the fret, the letters after it the pedals/levers held for that note:
  A B C = pedals 1-3, E = the E-to-Eb knee lever, F = the E-to-F knee lever, D = the D-to-C# lever (our RKR);
  tokens in one column (same x) are picked together; a dash joins a pick to what happens to it next on the same string without a new pick:
  "2 - 2B" presses B while it rings, "2A- 2" releases A, "3 - 5" slides the bar (the whole bar moves, the other strings follow).
  "(1/2A)" is a half pedal and K, G, + other levers: not in our copedent, so those tabs are skipped. Timing is only the x order; audio gives the rest."""
import sys, json, re

OPEN = [66, 63, 68, 64, 59, 56, 54, 52, 50, 47]
# letter -> (our pedal, [(string index, semitones)]) : the brain's CHANGES (m4l/steel_brain.js)
LET = {'A': [(4, 2), (9, 2)], 'B': [(2, 1), (5, 1)], 'C': [(3, 2), (4, 2)], 'F': [(3, 1), (7, 1)], 'E': [(3, -1), (7, -1)], 'D': [(1, -1), (8, -1)]}
PED = {'A': 'A', 'B': 'B', 'C': 'C', 'F': 'LKL', 'E': 'LKR', 'D': 'RKR'}
TOK = re.compile(r'^([–-])?(\d{1,2})([A-Z]*)([–-])?$')
COLTOL = 3.2

def pitch(s, fret, P):
    return OPEN[s] + fret + sum(d for p in P for (i, d) in LET[p] if i == s)

def parse(d):
    if d.get('error') or not d['syst']: return dict(ok=False, reason='no tab found in the pdf')
    items, half, xmax = [], [], []    # half: (sys, x) of a half-pedal mark under the staff
    for si, sy in enumerate(d['syst']):
        half += [(si, b['x'] - sy['x_lab']) for b in sy.get('below', [])]
        rows = {}
        for t in sy['toks']: rows.setdefault(t['row'], []).append(t)
        for r, ts in rows.items():
            ts.sort(key=lambda t: t['x0']); cont = False
            for t in ts:
                x = (t['x0'] + t['x1']) / 2 - sy['x_lab']
                if re.fullmatch(r'[–-]', t['t']): cont = True; continue
                if re.fullmatch(r'[≈~∼]+|\.+|/+', t['t']): continue
                m = TOK.match(t['t'])
                if not m: return dict(ok=False, reason='unknown token ' + t['t'])
                pre, fret, let, post = m.groups()
                if any(c not in LET for c in let): return dict(ok=False, reason='lever/pedal letter ' + let)
                items.append(dict(sys=si, x=x, kind='move' if (cont or pre) else 'pick', s=r - 1, fret=int(fret), let=let))
                cont = bool(post)
    if not items: return dict(ok=False, reason='no notes')
    if half: return dict(ok=False, reason='half pedal')
    items.sort(key=lambda i: (i['sys'], i['x']))
    cols, cur = [], []
    for it in items:
        if cur and (it['sys'] != cur[0]['sys'] or it['x'] - cur[0]['x'] > COLTOL): cols.append(cur); cur = []
        cur.append(it)
    cols.append(cur)
    gaps = [b[0]['x'] - a[0]['x'] for a, b in zip(cols, cols[1:]) if b[0]['sys'] == a[0]['sys']]
    u = sorted(gaps)[len(gaps) // 2] if gaps else 16
    off = {}; o = 0                                         # columns sit on a time grid: x of a system plus the width of the ones before it
    for si in sorted(set(i['sys'] for i in items)):
        off[si] = o; o += max(i['x'] for i in items if i['sys'] == si) + u
    P, bar, last, ev, slants = set(), None, {}, [], 0       # last: string -> (fret, letters) of its latest pick/move
    for c in cols:
        picks = [i for i in c if i['kind'] == 'pick']; moves = [i for i in c if i['kind'] == 'move']
        if picks:
            for i in picks:                                         # a note says which pedals it has: affected ones without a letter are up
                for p, ch in LET.items():
                    if any(s == i['s'] for s, _ in ch) and p not in i['let']: P.discard(p)
            for i in picks: P |= set(i['let'])
            frets = [i['fret'] for i in picks if i['fret']] or [0]; f = max(set(frets), key=frets.count)   # fret 0 = an open string, whatever the bar does
            slant = sorted(set(frets)) != [f]
            if slant: slants += 1
            if bar is not None and bar != f: ev.append(dict(op='bar', f=f, implicit=True))
            bar = f
            ev.append(dict(op='pick', pos=off[c[0]['sys']] + c[0]['x'], P=sorted(P), notes=[dict(s=i['s'], fret=i['fret'], let=i['let'], midi=pitch(i['s'], i['fret'], P)) for i in picks], bar=f))
            for i in picks: last[i['s']] = (i['fret'], set(i['let']))
        for i in moves:
            s = i['s']; f0, l0 = last.get(s, (bar, set(P)))
            l1 = set(i['let'])
            for p in l1 - l0: P.add(p)
            for p in l0 - l1: P.discard(p)
            m = dict(op='move', pos=off[i['sys']] + i['x'], s=s, f0=f0, f1=i['fret'], on=sorted(l1 - l0), off=sorted(l0 - l1), P=sorted(P),
                     m0=pitch(s, f0, l0), m1=pitch(s, i['fret'], l1))
            if i['fret'] != f0: m['bar'] = i['fret']; bar = i['fret']
            last[s] = (i['fret'], l1); ev.append(m)
    return dict(ok=True, ev=ev, slants=slants, picks=sum(1 for e in ev if e['op'] == 'pick'), notes=sum(len(e['notes']) for e in ev if e['op'] == 'pick'))

def selftest():
    tok = lambda t, x, row: dict(t=t, x0=x, x1=x + 8, row=row)     # one system: string 5 "2" then "2 - 2A" (A pressed while it rings), string 4 "2F", one column apart
    d = dict(syst=[dict(x_lab=0, toks=[tok('2', 10, 5), tok('2F', 30, 4), tok('2', 50, 5), tok('–', 60, 5), tok('2A', 70, 5)])])
    r = parse(d); k = [e['op'] for e in r['ev']]
    assert k == ['pick', 'pick', 'pick', 'move'], k
    assert [n['midi'] for n in r['ev'][0]['notes']] == [61] and [n['midi'] for n in r['ev'][1]['notes']] == [67], r   # B3+2, E4+2+LKL (the F lever, E to F)
    assert (r['ev'][3]['m0'], r['ev'][3]['m1'], r['ev'][3]['on']) == (61, 63, ['A']), r['ev'][3]

def main():
    if sys.argv[1:] == ['--selftest']: return selftest()
    W = json.load(open(sys.argv[1])); out = {}
    for k, d in W.items():
        r = parse(d); r['title'] = d.get('title', ''); out[k] = r
    json.dump(out, open(sys.argv[2], 'w'))
    ok = [k for k, v in out.items() if v['ok']]
    why = {}
    for v in out.values():
        if not v['ok']: why[v['reason']] = why.get(v['reason'], 0) + 1
    print(len(out), 'tabs,', len(ok), 'parsed; skipped:', sorted(why.items(), key=lambda kv: -kv[1])[:12])

if __name__ == '__main__': main()
