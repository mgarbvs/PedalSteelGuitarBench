#!/usr/bin/env python3
"""Render the Push 3 screen pages (Play, Pedals, Sample) to a PNG: python3 scripts/render_push_view.py docs/pushview.png

Runs m4l/steel_push_view.js itself, in Max (needs Max.app): a scratch patch feeds it the messages the brain sends,
the script draws with Max's own mgraphics into its jit.matrix, and the patch exports that matrix. Only our own drawing
area is shown: on the Push, its parameter names and values sit on top (y 25-55), and the Sample page's first three
columns are Push's own dials. The Push swaps red and blue, so we do too (the script writes colours as B,G,R).
Fonts are whatever Max finds, not Ableton Sans.
"""
import json, shutil, subprocess, sys, tempfile, time
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(sys.argv[1]).resolve()
TOP, BOT = 23, 141                  # rows the device paints (the rest belongs to the Push)
OPEN = [66, 63, 68, 64, 59, 56, 54, 52, 50, 47]
BAR = 5
pitches = [n + BAR for n in OPEN]
pedal_pitches = pitches[:]          # pedal A (strings 5, 10 up 2) and LKL (strings 4, 8 up 1) down and in use
for s, d in ((4, 2), (9, 2), (3, 1), (7, 1)):
    pedal_pitches[s] += d

tmp = Path(tempfile.mkdtemp(prefix="pushview-"))
shutil.copy(ROOT / "m4l/steel_push_view.js", tmp)
shutil.copy(ROOT / "docs/sample.wav", tmp)

boxes, lines = [], []
def add(**b):
    b["id"] = f"obj-{len(boxes) + 1}"; b["patching_rect"] = [40 + 10 * len(boxes), 40 + 8 * len(boxes), 200, 22]
    boxes.append({"box": b}); return b["id"]
def obj(text, ins, outs, otypes, **kw): return add(maxclass="newobj", text=text, numinlets=ins, numoutlets=outs, outlettype=otypes, **kw)
def msg(text): return add(maxclass="message", text=text, numinlets=2, numoutlets=1, outlettype=[""])
def cord(a, b, ao=0): lines.append({"patchline": {"source": [a, ao], "destination": [b, 0]}})

js = obj("js steel_push_view.js Play Sound Pedals Sample", 1, 4, ["", "", "", ""])
mtx = obj("jit.matrix pvmtx 4 char 960 160", 1, 2, ["jit_matrix", ""]); cord(js, mtx)
dic = obj("dict pvd", 2, 4, ["dictionary", "", "", ""])
obj("buffer~ smp sample.wav", 1, 2, ["float", "bang"])
lb = obj("loadbang", 1, 1, ["bang"])
d0 = obj("delay 100", 2, 1, ["bang"]); cord(lb, d0)
for name, v in (("lstart", 12), ("lend", 78), ("loop_menu", 1)):   # the Sample page reads these by scripting name
    n = add(maxclass="flonum", varname=name, numinlets=1, numoutlets=2, outlettype=["", "bang"]); m = msg(f"set {v}")
    cord(d0, m); cord(m, n)
draw = ", ".join(["draw"] * 40)   # the bar and glow ease toward their targets a step per draw
pages = [("play", 0, ["pitches " + " ".join(map(str, pitches)), f"bar {BAR}", "pluck 3 0.8", "pluck 5 0.7", "pluck 7 0.6", "pluck 8 0.8"], 600),
         ("pedals", 2, ["pitches " + " ".join(map(str, pedal_pitches)), f"bar {BAR}", "pedals 3 0 0 3 0 0 0"], 900),
         ("sample", 3, ["smpbuf smp"], 1200)]
for name, bank, setup, ms in pages:
    dl = obj(f"delay {ms}", 2, 1, ["bang"]); cord(lb, dl)
    t = obj("t b b b", 1, 3, ["bang", "bang", "bang"]); cord(dl, t)
    md = msg(f"clear, replace BankIndex {bank}, replace EncodersTouched 0 0 0 0 0 0 0 0")   # clear: named dicts outlive the patch
    mj = msg(", ".join(["view_state dictionary pvd", *setup, draw]))
    me = msg(f"exportimage {tmp}/{name}.png png")
    cord(t, md, 2); cord(md, dic); cord(t, mj, 1); cord(mj, js); cord(t, me, 0); cord(me, mtx)
tp = obj("thispatcher", 1, 2, ["", ""]); wc = msg("wclose"); cl = obj("delay 2500", 2, 1, ["bang"])   # closes its own window
cord(lb, cl); cord(cl, wc); cord(wc, tp)
patch = tmp / "pushview.maxpat"
patch.write_text(json.dumps({"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 0, "revision": 0},
                                         "classnamespace": "box", "rect": [60, 60, 900, 600], "boxes": boxes, "lines": lines}}))

subprocess.run(["open", "-g", "-a", "Max", str(patch)], check=True)
want = [tmp / f"{n}.png" for n, *_ in pages]
for _ in range(60):
    if all(p.exists() for p in want): break
    time.sleep(0.5)
else:
    sys.exit(f"Max did not export {[p.name for p in want if not p.exists()]} into {tmp}")

shots = []
for p in want:
    im = Image.open(p).convert("RGBA")
    flat = Image.new("RGBA", im.size, "black"); flat.alpha_composite(im)   # the Push paints black under us
    r, g, b, _ = flat.split()
    shots.append(Image.merge("RGB", (b, g, r)).crop((0, TOP, im.width, BOT)))
gap = 8
out = Image.new("RGB", (shots[0].width, sum(s.height for s in shots) + gap * (len(shots) - 1)), (40, 40, 40))
y = 0
for s in shots:
    out.paste(s, (0, y)); y += s.height + gap
out.save(OUT)
