#!/usr/bin/env python3
"""tab_words.py PDF_DIR OUT.json — extracts, from each of Greg Cutshaw's tab PDFs, the tab systems (ten string rows) with every word in them
(text, x, row) plus the chord names above and the title; the input of tab_parse.py. Run on mbox (~/steelenv has pdfplumber)."""
import sys, glob, os, json, re, pdfplumber

def systems(page):
    ws = page.extract_words(keep_blank_chars=False, use_text_flow=False, x_tolerance=1.5)
    # Greg draws the "then" dash between two tokens of a row as a short vector line, not a character
    ws += [dict(text='–', x0=min(l['x0'], l['x1']), x1=max(l['x0'], l['x1']), top=l['top'] - 3, bottom=l['top'] + 3) for l in page.lines if 2 < abs(l['x1'] - l['x0']) < 12 and abs(l['bottom'] - l['top']) < 1]
    labs = [w for w in ws if re.fullmatch(r'10|[1-9]', w['text'])]
    out, used = [], set()
    for w in sorted(labs, key=lambda w: (w['top'], w['x0'])):
        if w['text'] != '1' or id(w) in used: continue
        rows, ok = [w], True
        for k in range(2, 11):
            nxt = [v for v in labs if v['text'] == str(k) and abs(v['x0'] - w['x0']) < 8 and 4 < v['top'] - rows[-1]['top'] < 24]
            if not nxt: ok = False; break
            rows.append(nxt[0])
        if not ok: continue
        for r in rows: used.add(id(r))
        out.append(rows)
    res = []
    for si, rows in enumerate(out):
        yc = [(r['top'] + r['bottom']) / 2 for r in rows]; gap = (yc[-1] - yc[0]) / 9
        x_lab = max(r['x1'] for r in rows); top, bot = yc[0] - gap * 0.6, yc[-1] + gap * 0.6
        prev_bot = res[-1]['bot'] if res else 0
        toks, chords, below = [], [], []
        for w in ws:
            if w['x0'] <= x_lab + 1: continue
            c = (w['top'] + w['bottom']) / 2
            if top <= c <= bot and not (w['text'] == '–' and abs(c - yc[0] - round((c - yc[0]) / gap) * gap) > 0.3 * gap):
                toks.append(dict(t=w['text'], x0=round(w['x0'], 1), x1=round(w['x1'], 1), row=int(round((c - yc[0]) / gap)) + 1))
            elif max(prev_bot, top - 5 * gap) <= c < top: chords.append(dict(t=w['text'], x0=round(w['x0'], 1)))
            elif bot < c <= bot + 2.2 * gap and re.fullmatch(r'\d/\d[A-Z]', w['text']): below.append(dict(t=w['text'], x=round((w['x0'] + w['x1']) / 2, 1)))   # half-pedal marks under the staff
        res.append(dict(top=top, bot=bot, toks=toks, chords=chords, below=below, x_lab=x_lab))
    return res

def main():
    d, out = sys.argv[1], sys.argv[2]
    r = {}
    for p in sorted(glob.glob(os.path.join(d, '*.pdf'))):
        k = os.path.basename(p)[:-4]
        try:
            with pdfplumber.open(p) as pdf:
                first = pdf.pages[0].extract_text() or ''
                r[k] = dict(title=first.split('\n')[0][:120], syst=[s for pg in pdf.pages for s in systems(pg)], pages=len(pdf.pages))
        except Exception as e: r[k] = dict(error=str(e))
    json.dump(r, open(out, 'w'))
    print(len(r), 'pdfs,', sum(len(v.get('syst', [])) for v in r.values()), 'systems,', sum(1 for v in r.values() if not v.get('syst')), 'without a tab')

if __name__ == '__main__': main()
