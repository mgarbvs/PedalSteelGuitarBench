#!/usr/bin/env python3
"""transcribe_phrase.py EXCERPTS.json FULL_DIR OUT_DIR
Cuts each excerpt (scripts/phrase_excerpts.json) out of the real stem in FULL_DIR (found by base name), writes
OUT_DIR/<id>.wav (48 kHz mono, the real side of phrase_score.py) and OUT_DIR/<id>.json (basic-pitch notes for
render_phrase.js). Needs basic-pitch with the ONNX model (mbox: ~/bpenv). Notes: {on, off, midi, vel, bend}; bend is the
per-frame pitch bend in semitones, one frame every BEND_DT s (renders ignore it so far). The audio is not for the repo."""
import sys, os, json
import numpy as np, soundfile as sf, librosa
from basic_pitch.inference import predict, Model
from basic_pitch import ICASSP_2022_MODEL_PATH

SR = 48000
BEND_DT = 256 / 22050
LO, HI = 45, 88                     # E9 steel range with a bar up to fret 22; basic-pitch finds ghosts outside it
MIN_NOTE_MS = 80

def main():
    ex = json.load(open(sys.argv[1]))['excerpts']; full, out = sys.argv[2], sys.argv[3]
    os.makedirs(out, exist_ok=True)
    model = Model(os.path.dirname(ICASSP_2022_MODEL_PATH) + '/nmp.onnx')
    for e in ex:
        x, sr = sf.read(os.path.join(full, os.path.basename(e['file'])))
        x = x[int(e['start'] * sr):int(e['end'] * sr)]
        if x.ndim > 1: x = x.mean(1)
        x = librosa.resample(x, orig_sr=sr, target_sr=SR); dur = len(x) / SR
        sf.write(os.path.join(out, e['id'] + '.wav'), x, SR, subtype='FLOAT')
        _, _, ev = predict(os.path.join(out, e['id'] + '.wav'), model, minimum_note_length=MIN_NOTE_MS,
                           minimum_frequency=librosa.midi_to_hz(LO), maximum_frequency=librosa.midi_to_hz(HI))
        notes = [dict(on=float(a), off=float(min(b, dur)), midi=int(m), amp=float(v), bend=[round(z / 3, 2) for z in (pb or [])])
                 for a, b, m, v, pb in ev]
        # basic-pitch hears a steel's octave and twelfth as notes: drop a quieter note 12 or 19 semitones above an overlapping one
        def ghost(n):
            return any(o is not n and o['amp'] > n['amp'] and n['midi'] - o['midi'] in (12, 19) and min(o['off'], n['off']) - max(o['on'], n['on']) > 0.5 * (n['off'] - n['on']) for o in notes)
        kept = [n for n in notes if not ghost(n)]
        for n in kept: n['vel'] = int(np.clip(round(127 * n['amp']), 20, 127))
        kept.sort(key=lambda n: (n['on'], n['midi']))
        json.dump(dict(id=e['id'], dur=dur, dt=BEND_DT, notes=kept), open(os.path.join(out, e['id'] + '.json'), 'w'))
        print(f"{e['id']}: {dur:.1f} s, {len(kept)} notes ({len(notes) - len(kept)} ghosts dropped), midi {min(n['midi'] for n in kept)}-{max(n['midi'] for n in kept)}")

if __name__ == '__main__':
    main()
