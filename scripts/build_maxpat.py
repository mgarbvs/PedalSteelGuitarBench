#!/usr/bin/env python3
"""build_maxpat.py — emit m4l/PedalSteel.maxpat (source of truth; never hand-edit the output).

    midiin → midiparse → steel_brain.js ─┬─► gen~ (10 waveguide strings + reverb) → plugout~
                                         └─► steel_neck.js (jsui neck + pedal board)
    steel_neck.js mouse → brain (pluck / pedal) or → Bar dial (drag)
    live.dials → brain (playing feel) or → gen~ (sound)
"""
import json
import os
import sys

OPEN = [66, 63, 68, 64, 59, 56, 54, 52, 50, 47]      # E9, strings 1..10
DETUNE_CENTS = [1.5, -1, 0.5, -1.5, 1, -0.5, 1.5, -1, 0.5, -1.5]
PICKUP_FRAC = 1 / 14     # pickup distance from the bridge as a fraction of the open string (about 1.7" of 24"); tune by ear
PICKUP_GAIN = 0.81       # make-up gain after the comb: keeps levels where they were without the pickup
PICKUP_RES_HZ = 1300     # coil + cable resonance, fitted to the partial levels of dry Wavelore DI notes
PICKUP_RES_Q = 2.21      # (scripts/score.sh; median partial-level error 10.0 -> 4.6 dB)
PICK_FRAC = 0.2          # where the right hand picks: distance from the bridge as a fraction of the open string (about 4.8" of 24"); tune by ear
PICK_NOISE = 0.1         # pick scratch: noise mixed into the pluck, so no two picks are identical
PICK_GAIN = 0.32         # pick level: keeps overall levels where they were with the old noise pick
# String loss at the default Tone/Sustain, fitted to the per-partial decays of dry Wavelore steel notes
# (scripts/decay_fit.py, then refit per note relative to h1 and checked with scripts/score.sh: every partial
# band within ~1 dB/s of the real notes, h9-12 -22.7 vs -23.2 dB/s). Three parts:
LOSS_FREF, LOSS_P0 = 421.4, 0.793      # flat loss: Sustain's 60 dB time holds at FREF Hz, lower notes ring longer
LOSS_B440, LOSS_PB = 0.01605, -2.259   # one-pole loop filter coefficient at 440 Hz, scaled by (f/440)^PB
SHELF_DB440, SHELF_P = 26.0, 0.049     # shelf: extra dB/s above CORNER x f0 (none at the fundamental), scaled by (f/440)^P
# With Sustain 15 s these match the notes Greg Cutshaw lets ring out at the end of his tabs, band by band (scripts/greg_card.py
# ring-out: 0.1-4 kHz within ~1.5 dB/s). His held notes inside a phrase decay slower: don't fit the string to those.
SHELF_CORNER = 10.0
# Second polarization: a parallel waveguide per string, detuned by a fraction of a cent, so partials beat
# slowly like real strings (dry Wavelore notes: 2-4 dB envelope wobble on partials 3-12, ~0.3-0.9 c apart).
POL2_CENTS = 0.3                       # detune of the second plane (alternating sign, varied per string)
POL2_MIX = 0.5                         # its amplitude relative to the first (both swept with scripts/score.sh)
POL2_PICK = 1.35                       # the second plane's pick point relative to the first: it fills the first's
                                       # pick-position nulls and scatters the beat phases, as in the real notes
POL2_SPREAD = [1, -0.8, 1.2, -1, 0.9, -1.1, 1, -0.9, 1.1, -1.2]
# String stiffness: partial n sits at n f0 sqrt(1 + B n^2). B follows B_OPEN * (f / f_open)^B_EXP as the bar/pedals shorten the string.
# B_OPEN is measured from real notes for strings 4, 5, 6, 8 (E4, B3, G#3, E3 open); strings 1-3 are scaled from string 4 by gauge
# (.013/.015/.017") and 7, 9, 10 from string 8 by B f^2 = const: estimates. B_EXP: the real notes, read with one partial-fit estimator for
# real and engine alike, grow with the bar slower than the f^2 of an ideal clamped string: ~1.3 on plain strings, ~1 on the wound one.
B_OPEN = [2.1e-5, 3.9e-5, 2.8e-5, 3.2e-5, 6.5e-5, 19.8e-5, 4.0e-5, 5.1e-5, 6.4e-5, 9.1e-5]
B_EXP = [1.3, 1.3, 1.3, 1.3, 1.3, 1.3, 1, 1, 1, 1]
# Two first-order allpasses (a + z^-1) / (1 + a z^-1) per loop. Their DC delay tk = (1 + (DISP_Q0 + DISP_Q1 f/sr) * B (sr/f)^3)^(1/3),
# a = (1 - tk) / (1 + tk): fitted on mbox so partials 1-8 land within 3 cents for f 110-1100 Hz, B 1e-5..6e-4, sr 44.1/48 k.
DISP_Q0 = 0.1
DISP_Q1 = 1.6
# Human switch (Param human; every one of these does nothing at 0): tune by ear
REPICK_S, REPICK_DB = 0.008, -20       # re-picking a ringing string: the pick touches it first, so it is damped this much over this long
VIB_DRIFT, VIB_DEPTH_DRIFT = 0.1, 0.2  # vibrato rate and depth wander about +-10 % / +-20 % (slow lowpassed noise)
VIB_ONSET_S = 0.3                      # random delay (0 to this) after a pick before the vibrato starts to fade in
RIDE_TARGET = 0.25                     # volume-pedal riding: level the player steers toward (amp input, peak)
RIDE_DEPTH = 0.5                       # how much of the level difference the player corrects (1 = full compressor, in dB terms)
RIDE_MAX_DB = 8                        # make-up gain cap as the notes die
RIDE_RELEASE_S = 1.5                   # the player backs off at once on a pick (before it sounds), pushes forward slowly
# Amp and speaker voicing (after the pickup): the DI-fitted strings through a steel amp's mid-scooped tone stack and a speaker
# that rolls off the top, fitted to real recorded steel with scripts/phrase.sh (1/3-octave spectrum, engine - real). (kind, Hz, Q, dB)
# Refit 2026-12-14 to Greg Cutshaw's recordings of his own tabs (scripts/tab.sh, 15 well-aligned tabs, 140 Hz-11 kHz within 1.7 dB rms):
# far brighter than the Cambridge stems the first fit used, and the user's ears agreed. AMP_GAIN_DB keeps the level where it was.
AMP_EQ = [("peak", 208, 0.68, 8.2), ("peak", 658, 0.63, -17.5), ("peak", 3677, 0.84, 24.3), ("lp", 11519, 2.0, 0)]
AMP_GAIN_DB = 0.3
DEVICE_W = 740

# Bar vibrato: 3.9 Hz sine, up to +-0.3 semitone, restarts at zero on each pick and fades in over 0.7 s (median of 152 real
# vibratos). With human: lowpassed random targets (new one every 0.8 s, tau 0.4 s) drift its rate and depth, and the
# fade-in starts up to VIB_ONSET_S late. Shared with SampleSteel.
VIB_DECL = ["History vtr(0);", "History vtd(0);", "History vr(0);", "History vd(0);", "History vcnt(0);"]
VIB_BODY = [
    "vcnt = vcnt - 1;",
    "if (human > 0 && vcnt <= 0) { vtr = noise(); vtd = noise(); vcnt = 0.8 * sr; }",
    "vr = vr + 2.5 / sr * (vtr - vr); vd = vd + 2.5 / sr * (vtd - vd);",
    f"vibph = wrap(vibph + 3.9 * (1 + {VIB_DRIFT} * human * vr) / sr, 0, 1);",          # median of 152 vibratos in real steel recordings (default depth matched too)
    "vibenv = min(1, vibenv + 1 / (0.7 * sr));",
    f"vibamt = sin(vibph * twopi) * vib * 0.3 * max(0, vibenv) * (1 + {VIB_DEPTH_DRIFT} * human * vd);",   # bar vibrato, up to ±0.3 semitone
]
# Conditions always compare (go > 0, not bare go): Live 13's Max 9.2.1 skips if-blocks on a bare variable, and the devices go silent.
VIB_PICK = f"if (plucked > 0) {{ vibenv = 0; if (human > 0) {{ vibenv = -{VIB_ONSET_S / 0.7:.4f} * (0.5 + 0.5 * noise()); }} }}"   # negative = waiting to start

# ── Gen~ engine ─────────────────────────────────────────────────────────────
# One Karplus-Strong waveguide per string: a delay line whose length follows a
# gliding pitch (so the bar and pedals bend ringing strings), a one-pole loss
# filter, a noise-burst pick, and a per-note "volume pedal" swell envelope.

# MPE per string: x = pressure level, t = slide brightness (tilt around ~1 kHz; 0.5 = flat), smoothed ~10 ms.
EXPR = """xs{i} = xs{i} + 0.002 * (x{i} - xs{i}); ts{i} = ts{i} + 0.002 * (t{i} - ts{i});
tl{i} = tl{i} + 0.15 * (s - tl{i});
s = (tl{i} + (s - tl{i}) * exp2(ts{i} * 3 - 1.5)) * xs{i};"""


def expr_decl(i):
    return [f"Param x{i}(1);", f"Param t{i}(0.5);", f"History xs{i}(1);", f"History ts{i}(0.5);", f"History tl{i}(0);"]


STRING = """
// string {i}
if (p{i} != last{i}) {{ n = max(1, g{i} * sr / 1000); st{i} = cur{i}; tot{i} = n; left{i} = n; last{i} = p{i}; }}
// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)
if (left{i} > 0) {{ left{i} = left{i} - 1; cur{i} = st{i} + (last{i} - st{i}) * (0.5 * (1 - left{i} / tot{i}) + 0.25 * (1 - cos(pi * (1 - left{i} / tot{i})))); }}
// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a
// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:
// without it a steady/near-DC component would recirculate through a near-lossless string forever
// and rail the delay line (verified by ear/measurement, not just caution).
othersum = (symsum - lasts{i}) * 0.1111;
symlp{i} = symlp{i} + 0.3 * (othersum - symlp{i});
symhp{i} = symhp{i} + 0.01 * (symlp{i} - symhp{i});
coup{i} = symlp{i} - symhp{i};
f = mtof(cur{i} + vibamt + {detune});
per = sr / f;
omega = twopi * f / sr;
// a damp (d 0→1) blocks the string for 0.4 s, then it's open again to ring along sympathetically
if (d{i} != lastd{i}) {{ lastd{i} = d{i}; blk{i} = d{i} > 0 ? 0.4 * sr : 0; if (d{i} > 0) {{ live{i} = 0; }} }}
if (blkall > 0 && d{i} > 0) {{ blk{i} = 0.4 * sr; live{i} = 0; }}
blk{i} = max(0, blk{i} - 1);
b = min(0.6, {lb440} * pow(f / 440, {lpb}) * tb);
shg = dbtoa(-{sdb} * pow(f / 440, {sp}) / f); sha = exp(-{sc} * omega);    // shelf gain above the corner, corner pole
dr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;
hr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning
ib = {bk} * sr * sr * sr * pow(f, {be});                     // stiffness allpass coefficient for this pitch
tk = pow(1 + ({q0} + {q1} * f / sr) * ib, 1 / 3);
ak = (1 - tk) / (1 + tk);
look = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega
    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);
if (k{i} != lastk{i}) {{ lastk{i} = k{i}; wait{i} = w{i} * sr / 1000; }}
go = 0;
if (wait{i} >= 0) {{
    wait{i} = wait{i} - 1;
    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts
    if (wait{i} < 0) {{ if (human > 0 && live{i} > 0) {{ hold{i} = {rps} * sr; }} else {{ go = 1; }} }}
}}
if (hold{i} > 0) {{ hold{i} = hold{i} - 1; if (hold{i} <= 0) {{ go = 1; }} }}
if (go > 0) {{ burst{i} = per; vel{i} = v{i}; pol{i} = noise() < 0 ? -1 : 1; env{i} = swelling > 0 ? 0 : 1; plucked = 1; live{i} = sustain * sr / 2000; }}   // live: picked less than half the 60 dB time ago (about -30 dB)
live{i} = max(0, live{i} - 1);
x = 0;
pkr = clamp({pkd} * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)
pkn = pkr * per;                            // samples of the period spent on the "high" level
pkx = 0; pkx2 = 0;
pkr2 = clamp(pkr * {p2pick}, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point
if (burst{i} > 0) {{
    pkx = ((pol{i} * (burst{i} <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + {pknoise} * noise()) * vel{i} * {pkgain};
    pkx2 = ((pol{i} * (burst{i} <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + {pknoise} * noise()) * vel{i} * {pkgain};
    burst{i} = burst{i} - 1;
}}
exlp{i} = exlp{i} + pickc * vel{i} * (pkx - exlp{i});
x = exlp{i};
exlp2{i} = exlp2{i} + pickc * vel{i} * (pkx2 - exlp2{i});
y = dl{i}.read(look + 1, interp="cubic");                 // + 1: gen~'s cubic read is one sample short (measured in Max)
yd = dl{i}.read(look + 1 + {pud} * sr, interp="cubic");
look2 = min(8190, look * {p2r});                          // second polarization, a fraction of a cent away
y2 = dl2{i}.read(look2 + 1, interp="cubic");
yd2 = dl2{i}.read(look2 + 1 + {pud} * sr, interp="cubic");
lp{i} = (1 - b) * y + b * lp{i};
sh{i} = (1 - sha) * lp{i} + sha * sh{i};
u = shg * lp{i} + (1 - shg) * sh{i};
yl = ak * u + az{i}a; az{i}a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials
u = ak * yl + az{i}b; az{i}b = yl - ak * u;
// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)
gl = exp(-6.9078 * per / (blk{i} > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow({fref} / f, {p0})));
if (hold{i} > 0) {{ gl = gl * exp({rpk} / f); }}      // {rpk} = REPICK_DB over REPICK_S, per pass of the loop
dl{i}.write(clamp((u + (blk{i} > 0 ? 0 : coup{i} * 0.008)) * gl + x, -4, 4));
lp2{i} = (1 - b) * y2 + b * lp2{i};
sh2{i} = (1 - sha) * lp2{i} + sha * sh2{i};
u2 = shg * lp2{i} + (1 - shg) * sh2{i};
yl = ak * u2 + az2{i}a; az2{i}a = u2 - ak * yl;
u2 = ak * yl + az2{i}b; az2{i}b = yl - ak * u2;
dl2{i}.write(clamp(u2 * gl + {p2mix} * exlp2{i}, -4, 4));
env{i} = swelling > 0 ? min(1, env{i} + swinc) : 1;
sy = y * env{i} * env{i} * xs{i};                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)
s = (y - yd + y2 - yd2) * {pugain} * env{i} * env{i};      // what the pickup hears (both planes)
{expr}
L = L + s * {gl};
R = R + s * {gr};
lasts{i} = sy;
symacc = symacc + sy;
"""

# Pedal board hover/click zones: transparent live.text toggles laid over the pedals that
# steel_neck.js draws (same geometry as its pedalRects() at 470×158, plus the jsui's 4px offset).
PEDALS = [
    ("A", 38, 30, "Raises strings 5 and 10 from B to C#. Pressed together with B, it turns the open E "
                  "chord into A: the classic pedal steel sound."),
    ("B", 72, 30, "Raises strings 3 and 6 from G# to A. Pressed together with A, it turns the open E "
                  "chord into A: the classic pedal steel sound."),
    ("C", 106, 30, "Raises string 4 from E to F# and string 5 from B to C#. Pressed with B, it turns the "
                   "E chord into F# minor."),
    ("LKL", 150, 36, "Left knee lever, pushed left: raises both E strings (4 and 8) a half step to F."),
    ("LKR", 190, 36, "Left knee lever, pushed right: lowers both E strings (4 and 8) a half step to D#."),
    ("RKL", 230, 36, "Right knee lever, pushed left: raises both F# strings (1 and 7) a half step to G."),
    ("RKR", 270, 36, "Right knee lever, pushed right: lowers string 2 from D# to D and string 9 from D to C#. "
                     "Good for bluesy 7th-chord sounds."),
]
PEDAL_HOW = (" Click to hold it down, click again to let go. In Chords mode the pedals also press "
             "themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).")
CLEAR = [0.0, 0.0, 0.0, 0.0]

STEREO_SPREAD = 23

# Spring reverb: a short feedback loop (bulk delay, slightly modulated + band-limited)
# followed by a short allpass chain (dispersion -> the spring's metallic "boing/drip").
# L/R are decorrelated with different bulk-delay lengths, LFO rates and allpass offsets.
SPRING_BASE_MS = {"l": 34.0, "r": 45.0}    # loop bulk delay per side (ms) -> tune the "boing" length
SPRING_MOD_MS = 1.2                        # slow modulation depth on the bulk delay, avoids metallic buildup
SPRING_MOD_HZ = {"l": 0.13, "r": 0.19}     # decorrelated modulation rates
SPRING_FB = 0.85                           # loop feedback: ~2 s to -60 dB, like a long Twin-style tank; must stay < 1
SPRING_AP = [71, 97, 127, 157, 191, 223]   # allpass dispersion chain, samples @ 44100
SPRING_AP_G = 0.6                          # allpass coefficient (dispersion amount)


def gen_code():
    import math
    decl = [
        "Param vib(0.3);", "Param sustain(15000);", "Param tone(60);", "Param swell(0);",
        "Param blockall(0);", "History lastba(0);", "History vibph(0);", "History vibenv(0);",
    ] + VIB_DECL
    for i, o in enumerate(OPEN):
        decl += [
            f"Param p{i}({o});", f"Param g{i}(0);", f"Param k{i}(0);", f"Param v{i}(0.8);",
            f"Param w{i}(0);", f"Param d{i}(1);",
            f"Delay dl{i}(8192);", f"Delay dl2{i}(8192);", f"History lp2{i}(0);", f"History sh2{i}(0);",
            f"History cur{i}({o});", f"History last{i}({o});", f"History st{i}({o});", f"History tot{i}(1);", f"History left{i}(0);",
            f"History lastk{i}(0);", f"History wait{i}(-1);", f"History burst{i}(0);", f"History pol{i}(1);", f"History vel{i}(0);",
            f"History env{i}(1);", f"History lp{i}(0);", f"History exlp{i}(0);", f"History lastd{i}(1);", f"History blk{i}(0);",
            f"History lasts{i}(0);", f"History symlp{i}(0);", f"History symhp{i}(0);", f"History sh{i}(0);", f"History exlp2{i}(0);",
            f"History live{i}(0);", f"History hold{i}(0);",
            f"History az{i}a(0);", f"History az{i}b(0);", f"History az2{i}a(0);", f"History az2{i}b(0);",
        ] + expr_decl(i)
    decl.append("Param amp(1);")        # amp/speaker voicing on (tests turn it off to measure the pickup)
    decl.append("History symsum(0);")   # sympathetic-resonance bus: raw sum of last sample's string outputs
    for ch in "lr":   # pickup coil resonance (biquad low-pass): past two inputs and outputs per channel
        decl += [f"History pux{ch}1(0);", f"History pux{ch}2(0);", f"History puy{ch}1(0);", f"History puy{ch}2(0);"]
    out_decl, out_body = output_stage()
    decl += out_decl

    body = [
        "sr = samplerate;",
        "n = 0; f = 0; per = 0; omega = 0; look = 0; x = 0; y = 0; yd = 0; s = 0; sy = 0; plucked = 0; L = 0; R = 0; pkr = 0; pkn = 0; pkx = 0; pkr2 = 0; pkn2 = 0; pkx2 = 0;"
        " symacc = 0; othersum = 0; look2 = 0; y2 = 0; yd2 = 0; gl = 0; tb = 0; b = 0; shg = 0; sha = 0; dr = 0; di = 0; dd = 0; hr = 0; hi = 0; u = 0; go = 0; ib = 0; tk = 0; ak = 0; yl = 0; u2 = 0;",
        "blkall = blockall != lastba; lastba = blockall;",   # palm block: the brain bumps it when the last key lifts
    ] + VIB_BODY + [
        "tb = exp2((60 - tone) / 15);",                         # loop filter scale: Tone 60 = the fit, higher = brighter
        "pickc = 0.15 + 0.008 * tone;",
        "swelling = swell > 1;",
        "swinc = 1 / max(1, swell * sr / 1000);",
    ]
    for i in range(10):
        theta = (0.5 + 0.3 * (4.5 - i) / 4.5) * math.pi / 2     # string 1 right, string 10 left
        f_open = 440 * 2 ** ((OPEN[i] - 69) / 12)
        body.append(STRING.format(i=i, expr=EXPR.format(i=i), detune=DETUNE_CENTS[i] / 100,
                                  pud=round(PICKUP_FRAC / f_open, 9),
                                  pkd=round(PICK_FRAC / f_open, 9), pknoise=PICK_NOISE, pkgain=PICK_GAIN,
                                  lb440=LOSS_B440, lpb=LOSS_PB, p2r=round(2 ** (POL2_CENTS * POL2_SPREAD[i] / 1200), 9),
                                  p2mix=POL2_MIX, p2pick=POL2_PICK, pugain=round(PICKUP_GAIN / math.sqrt(1 + POL2_MIX ** 2), 4), sdb=SHELF_DB440, sp=SHELF_P, sc=SHELF_CORNER, fref=LOSS_FREF, p0=LOSS_P0,
                                  bk=B_OPEN[i] / f_open ** B_EXP[i], be=B_EXP[i] - 3, q0=DISP_Q0, q1=DISP_Q1, rps=REPICK_S, rpk=round(math.log(10) * REPICK_DB / 20 / REPICK_S, 2),
                                  gl=round(math.cos(theta), 4), gr=round(math.sin(theta), 4)))
    body += [
        VIB_PICK,
        "symsum = symacc;",   # sympathetic bus: this sample's total, ready for next sample's "other strings" sum
    ]
    # pickup coil resonance: RBJ low-pass biquad on L and R (this device only, not in output_stage)
    body += [
        f"puom = twopi * {PICKUP_RES_HZ} / sr;",
        f"pual = sin(puom) / (2 * {PICKUP_RES_Q});",
        "puc = cos(puom);",
        "pub0 = (1 - puc) / 2; pub1 = 1 - puc;",
        "pua0 = 1 + pual; pua1 = -2 * puc; pua2 = 1 - pual;",
    ]
    for ch in "lr":
        X = ch.upper()
        body += [
            f"pux{ch}0 = {X};",
            f"puy{ch}0 = (pub0 * pux{ch}0 + pub1 * pux{ch}1 + pub0 * pux{ch}2 - pua1 * puy{ch}1 - pua2 * puy{ch}2) / pua0;",
            f"pux{ch}2 = pux{ch}1; pux{ch}1 = pux{ch}0; puy{ch}2 = puy{ch}1; puy{ch}1 = puy{ch}0; {X} = puy{ch}0;",
        ]
    for j, (kind, hz, q, db) in enumerate(AMP_EQ):   # RBJ biquads, both channels
        decl += [f"History aq{j}{ch}{k}(0);" for ch in "lr" for k in ("x1", "x2", "y1", "y2")]
        body += [f"aqw = twopi * {hz} / sr; aqa = sin(aqw) / (2 * {q}); aqc = cos(aqw); aqg = pow(10, {db} / 40);"]
        body += ["aqb0 = aqg * aqa + 1; aqb1 = -2 * aqc; aqb2 = 1 - aqg * aqa; aqa0 = 1 + aqa / aqg; aqa1 = -2 * aqc; aqa2 = 1 - aqa / aqg;"
                 if kind == "peak" else
                 "aqb0 = (1 - aqc) / 2; aqb1 = 1 - aqc; aqb2 = aqb0; aqa0 = 1 + aqa; aqa1 = -2 * aqc; aqa2 = 1 - aqa;"]
        for ch in "lr":
            X, h = ch.upper(), f"aq{j}{ch}"
            body += [f"aqy = (aqb0 * {X} + aqb1 * {h}x1 + aqb2 * {h}x2 - aqa1 * {h}y1 - aqa2 * {h}y2) / aqa0;",
                     f"{h}x2 = {h}x1; {h}x1 = {X}; {h}y2 = {h}y1; {h}y1 = aqy; {X} = {X} + amp * (aqy - {X});"]   # amp 0: DI (tests)
    body += [f"{ch.upper()} = {ch.upper()} * (1 + amp * {round(10 ** (AMP_GAIN_DB / 20) - 1, 4)});" for ch in "lr"]
    body += out_body
    return "\n".join(decl) + "\n" + "\n".join(body) + "\n"


def output_stage():
    """Amp, spring reverb and output limiter: turns the voices' L/R sums into out1/out2 (shared by every engine)."""
    decl = [
        "Param reverb(30);", "Param volume(0);", "Param volpedal(1);", "Param human(0);",
        "History volsm(1);", "History revsm(0.3);", "History rdenv(0);",
        "History dcxl(0);", "History dcyl(0);", "History dcxr(0);", "History dcyr(0);",
    ]
    for side in "lr":
        decl += [f"Delay rvd{side}(8192);", f"History rvlfo{side}(0);",
                 f"History rvlp{side}(0);", f"History rvhp{side}(0);"]
        for j in range(len(SPRING_AP)):
            decl.append(f"Delay rva{side}{j}(8192);")
    body = [
        # human: the player rides the volume pedal. A level follower (fast attack, slow release) steers the gain toward
        # RIDE_TARGET: down on loud picks, up (capped) as the notes die. Unity at human 0.
        "rdin = max(abs(L), abs(R)) * 0.7;",
        f"rdenv = rdenv + (rdin > rdenv ? 1 : 1 / ({RIDE_RELEASE_S} * samplerate)) * (rdin - rdenv);",
        f"rdg = 1 + human * (clamp(pow({RIDE_TARGET} / max(rdenv, 0.001), {RIDE_DEPTH}), 0.3, {round(10 ** (RIDE_MAX_DB / 20), 3)}) - 1);",
        "L = L * rdg; R = R * rdg;",
        "dryl = tanh(L * 0.7);",           # a clean amp that only breaks up on big strums
        "dryr = tanh(R * 0.7);",
        "rin = (dryl + dryr) * 0.04;",
        "revsm = revsm + 0.001 * (reverb * 0.01 - revsm);",
    ]
    for side, off in (("l", 0), ("r", STEREO_SPREAD)):
        body += [
            f"rvlfo{side} = wrap(rvlfo{side} + {SPRING_MOD_HZ[side]} / sr, 0, 1);",
            f"rvlen{side} = ({SPRING_BASE_MS[side]} + {SPRING_MOD_MS} * sin(rvlfo{side} * twopi)) * sr / 1000;",
            f"rvloopy{side} = rvd{side}.read(rvlen{side}, interp=\"cubic\");",
            f"rvlp{side} = rvloopy{side} * 0.45 + rvlp{side} * 0.55;",     # lowpass -> keeps loop under ~4-5 kHz
            f"rvhp{side} = rvhp{side} + 0.013 * (rvlp{side} - rvhp{side});",
            f"rvband{side} = rvlp{side} - rvhp{side};",                    # highpass -> loses below ~100 Hz
        ]
        apnode = f"rvband{side}"
        for j, ln in enumerate(SPRING_AP):
            outnode = f"rvap{side}{j}"
            body += [
                f"rvy{side}{j} = rva{side}{j}.read({ln + off} * sr / 44100);",
                # true (unity-gain) Schroeder allpass: v[n]=x+g*bufout, y=bufout-g*v[n] (NOT bufout-x,
                # which is the common "freeverb" shortcut but has gain (1+g) per stage -> unstable in a loop)
                f"rvv{side}{j} = {apnode} + rvy{side}{j} * {SPRING_AP_G};",
                f"rva{side}{j}.write(rvv{side}{j});",
                f"{outnode} = rvy{side}{j} - {SPRING_AP_G} * rvv{side}{j};",
            ]
            apnode = outnode
        body += [
            f"rvd{side}.write(clamp(rin + {apnode} * {SPRING_FB}, -4, 4));",
            f"wet{side} = {apnode};",
        ]
    body += [
        "volsm = volsm + 0.001 * (dbtoa(volume) * volpedal - volsm);",
        "outl = (dryl + wetl * revsm) * volsm;",
        "outr = (dryr + wetr * revsm) * volsm;",
        "dcyl = outl - dcxl + 0.995 * dcyl; dcxl = outl;",   # DC blocker
        "dcyr = outr - dcxr + 0.995 * dcyr; dcxr = outr;",
        "out1 = tanh(dcyl);",              # soft limit, never a hard digital clip
        "out2 = tanh(dcyr);",
    ]
    return decl, body


# ── Patcher helpers ─────────────────────────────────────────────────────────

boxes, lines = [], []


def add(**kw):
    boxes.append({"box": kw})
    return kw["id"]


def obj(bid, text, x, y, ins=1, outs=1, outtype=None, w=None, **kw):
    return add(id=bid, maxclass="newobj", text=text, numinlets=ins, numoutlets=outs,
               outlettype=outtype if outtype is not None else [""] * outs,
               patching_rect=[x, y, w or max(40, 7 * len(text)), 22], **kw)


def wire(src, dst, outlet=0, inlet=0):
    lines.append({"patchline": {"source": [src, outlet], "destination": [dst, inlet]}})


def pres(rect):
    return dict(presentation=1, presentation_rect=rect)


def comment(bid, text, rect, size=10, bold=False, color=None):
    kw = dict(fontname="Ableton Sans Bold" if bold else "Ableton Sans Medium", fontsize=size)
    if color:
        kw["textcolor"] = color
    return add(id=bid, maxclass="comment", text=text, numinlets=1, numoutlets=0,
               patching_rect=[rect[0] + 900, rect[1] + 500, rect[2], rect[3]], **pres(rect), **kw)


def panel(bid, rect):  # background=1: always drawn behind controls (else earlier boxes draw on top)
    return add(id=bid, maxclass="panel", numinlets=1, numoutlets=0, bgcolor=[0.14, 0.14, 0.14, 1.0],
               rounded=4, background=1, patching_rect=[rect[0] + 900, rect[1] + 500, rect[2], rect[3]], **pres(rect))


def dial(bid, longname, short, rect, lo, hi, init, unitstyle, info, exponent=1.0):
    valueof = {
        "parameter_longname": longname, "parameter_shortname": short, "parameter_type": 0,
        "parameter_mmin": float(lo), "parameter_mmax": float(hi),
        "parameter_initial_enable": 1, "parameter_initial": [float(init)],
        "parameter_unitstyle": unitstyle,
    }
    if exponent != 1.0:
        valueof["parameter_exponent"] = exponent
    return add(id=bid, maxclass="live.dial", varname=bid, numinlets=1, numoutlets=2,
               outlettype=["", "float"], parameter_enable=1, annotation_name=longname, annotation=info,
               patching_rect=[rect[0] + 900, rect[1] + 500, rect[2], rect[3]], **pres(rect),
               saved_attribute_attributes={"valueof": valueof})


def push_toggle(bid):
    """Push shows a live.text toggle as val1/val2; only live.menu surfaces Off/On. So the visible
    toggle becomes a stored-only "<name> UI" parameter and a hidden live.menu takes over its longname
    (automation, Push). Wire consumers and the load bang from the returned menu id."""
    box = next(b["box"] for b in boxes if b["box"]["id"] == bid)
    v = box["saved_attribute_attributes"]["valueof"]
    mid = bid + "_menu"
    x, y = box["patching_rect"][:2]
    add(id=mid, maxclass="live.menu", varname=mid, hidden=1, numinlets=1, numoutlets=3,
        outlettype=["", "", "float"], parameter_enable=1, patching_rect=[x, y + 60, 60, 20],
        saved_attribute_attributes={"valueof": dict(v)})
    v["parameter_longname"] += " UI"
    v["parameter_invisible"] = 1
    obj(f"set_{bid}", "prepend set", x, y + 90)
    wire(bid, mid)                 # click → parameter
    wire(mid, f"set_{bid}")        # parameter (Push, automation, load) → display, without output
    wire(f"set_{bid}", bid)
    return mid


def param_banks(banks):
    """Baked Push banks: (name, [box ids]) → the patcher's "parameters" registry. Banks longer than
    8 continue on "<name> 2"."""
    params = {b["box"]["id"]: b["box"]["saved_attribute_attributes"]["valueof"] for b in boxes
              if b["box"].get("parameter_enable")}
    reg = {bid: [v["parameter_longname"], v["parameter_shortname"], 0] for bid, v in params.items()}
    reg["parameterbanks"] = {}
    for name, ids in banks:
        for k in range(0, len(ids), 8):
            names = [params[i]["parameter_longname"] for i in ids[k:k + 8]]
            n = len(reg["parameterbanks"])
            reg["parameterbanks"][str(n)] = {"index": n, "name": name + (f" {k // 8 + 1}" if k else ""),
                                             "parameters": names + ["-"] * (8 - len(names)), "buttons": ["-"] * 8}
    reg["inherited_shortname"] = 1
    return reg


# ── Build ───────────────────────────────────────────────────────────────────

SOUND = [
    ("swell", "Swell", "Swell", 0, 2000, 0, 2, "swell",
     "Volume-pedal swell on every note: 0 = normal pick attack, higher = notes fade in.", 2.0),
    ("sustain", "Sustain", "Sustain", 2000, 30000, 15000, 2, "sustain",   # 15 s: Greg Cutshaw's ring-outs (scripts/greg_card.py)
     "How long a held string rings.", 1.0),
    ("tone", "Tone", "Tone", 0, 100, 60, 5, "tone",
     "Dark and mellow to bright and glassy.", 1.0),
    ("reverb", "Reverb", "Reverb", 0, 100, 30, 5, "reverb",
     "Amp-style room reverb.", 1.0),
    ("volume", "Volume", "Vol", -40, 6, 0, 4, "volume",
     "Output level. An expression pedal (CC 11) works as the steel's volume pedal.", 1.0),
]


def build(code=None, sound=None, width=DEVICE_W, engine_text="gen~", extra=None, extra_bank=None,
          description="Pedal steel guitar: play chords, get steel.", engine_ins=0, amxdtype=1768515945):
    """extra(): adds device-specific boxes and returns the ids to bang on load. Its visible parameters
    get their own Push bank named extra_bank, or join the Sound bank when that's None.
    engine_ins: gen~ audio inlets (in 1..n). amxdtype: 'iiii' instrument (default) or 'aaaa' audio effect."""
    code = code or gen_code()
    sound = sound or SOUND
    # MIDI in → brain
    obj("thisdev", "live.thisdevice", 20, 20, ins=1, outs=3, outtype=["bang", "int", "int"])
    obj("midiin", "midiin", 20, 60)
    obj("midiparse", "midiparse @hires 1", 20, 90, ins=1, outs=8, outtype=["", "", "", "int", "int", "int", "int", ""])
    obj("pre_note", "prepend note", 20, 130)
    obj("pre_cc", "prepend cc", 130, 130)
    obj("pre_bend", "prepend bend", 240, 130)
    obj("brain", "js steel_brain.js", 20, 220, ins=1, outs=2, w=160)
    wire("midiin", "midiparse")
    wire("midiparse", "pre_note", 0)
    wire("midiparse", "pre_cc", 2)
    wire("midiparse", "pre_bend", 5)
    obj("pre_touch", "prepend touch", 350, 130)    # channel pressure (MPE)
    obj("pre_chan", "prepend chan", 460, 130)      # fires before each message: the brain's MPE channel
    wire("midiparse", "pre_touch", 4)
    wire("midiparse", "pre_chan", 6)
    wire("pre_touch", "brain")
    wire("pre_chan", "brain")
    for p in ("pre_note", "pre_cc", "pre_bend"):
        wire(p, "brain")

    # Engine
    gen_patcher = {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
        "classnamespace": "dsp.gen", "rect": [100.0, 100.0, 700.0, 700.0],
        "boxes": [
            {"box": {"id": "code", "maxclass": "codebox", "code": code, "fontface": 0,
                     "fontname": "<Monospaced>", "fontsize": 12.0, "numinlets": engine_ins, "numoutlets": 2,
                     "outlettype": ["", ""], "patching_rect": [20.0, 20.0, 640.0, 560.0]}},
            {"box": {"id": "out1", "maxclass": "newobj", "text": "out 1", "numinlets": 1, "numoutlets": 0,
                     "patching_rect": [20.0, 600.0, 40.0, 22.0]}},
            {"box": {"id": "out2", "maxclass": "newobj", "text": "out 2", "numinlets": 1, "numoutlets": 0,
                     "patching_rect": [620.0, 600.0, 40.0, 22.0]}},
        ],
        "lines": [
            {"patchline": {"source": ["code", 0], "destination": ["out1", 0]}},
            {"patchline": {"source": ["code", 1], "destination": ["out2", 0]}},
        ],
    }
    for i in range(engine_ins):
        gen_patcher["boxes"].append({"box": {"id": f"in{i + 1}", "maxclass": "newobj", "text": f"in {i + 1}",
                                             "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                                             "patching_rect": [20.0 + 60 * i, 0.0, 40.0, 22.0]}})
        gen_patcher["lines"].append({"patchline": {"source": [f"in{i + 1}", 0], "destination": ["code", i]}})
    obj("engine", engine_text, 20, 300, ins=max(1, engine_ins), outs=2, outtype=["signal", "signal"], w=160, patcher=gen_patcher)
    obj("plugout", "plugout~", 20, 360, ins=2, outs=0, outtype=[])
    wire("brain", "engine", 0)
    wire("engine", "plugout", 0, 0)
    wire("engine", "plugout", 1, 1)

    # Pedal/lever buttons: added before the neck so they sit on top of it (earlier = frontmost).
    for name, x, w, info in PEDALS:
        bid = "ped_" + name
        add(id=bid, maxclass="live.text", varname=bid, numinlets=1, numoutlets=2, outlettype=["", ""],
            parameter_enable=1, mode=1, text="", texton="", annotation_name=f"{name} " +
            ("Pedal" if len(name) == 1 else "Knee Lever"), annotation=info + PEDAL_HOW,
            bgcolor=CLEAR, bgoncolor=CLEAR, activebgcolor=CLEAR, activebgoncolor=CLEAR,
            bordercolor=CLEAR, focusbordercolor=CLEAR, textcolor=CLEAR, activetextcolor=CLEAR,
            activetextoncolor=CLEAR, textoncolor=CLEAR,
            patching_rect=[x + 900, 700, w, 20], **pres([x + 4, 118, w, 20]),
            saved_attribute_attributes={"valueof": {
                "parameter_longname": f"Pedal {name}", "parameter_shortname": name, "parameter_type": 2,
                "parameter_enum": ["Off", "On"], "parameter_mmax": 1,
                "parameter_initial_enable": 1, "parameter_initial": [0]}})
        obj(f"pre_{bid}", f"prepend pedal {name}", x + 900, 740)
        wire(push_toggle(bid), f"pre_{bid}")
        wire(f"pre_{bid}", "brain")

    # Neck display (the big clickable steel)
    add(id="neck", maxclass="jsui", filename="steel_neck.js", varname="neck", numinlets=1, numoutlets=1,
        outlettype=[""], border=0, parameter_enable=0, annotation_name="Pedal Steel",
        annotation="The steel: strings light up as they ring, the chrome bar shows where the "
                   "slide is, and the pedals/levers light when they bend a string. Click a string "
                   "to pick it, drag across the neck to slide the bar, click a pedal or lever to engage it.",
        patching_rect=[300, 220, 470, 158], **pres([4, 4, 470, 158]))
    wire("brain", "neck", 1)
    obj("neck_route", "route bar", 300, 400, ins=2, outs=2)
    wire("neck", "neck_route")
    wire("neck_route", "brain", 1)            # pluck / pedal messages

    # PLAY card
    panel("play_card", [480, 4, 256, 76])
    comment("play_lbl", "PLAY", [486, 6, 60, 18], size=11, bold=True)
    add(id="mode", maxclass="live.tab", varname="mode", numinlets=1, numoutlets=3,
        outlettype=["", "", "float"], parameter_enable=1, num_lines_patching=1, num_lines_presentation=1, annotation_name="Mode",
        annotation="Chords: play anything on your keyboard and it is voiced like a steel player "
                   "would, with automatic bar slides and pedal bends. Strings: play the real "
                   "instrument — white keys C3–E4 pick strings, C2–B2 hold pedals and levers.",
        patching_rect=[480 + 900, 504, 104, 18], **pres([580, 7, 104, 17]),
        saved_attribute_attributes={"valueof": {
            "parameter_longname": "Mode", "parameter_shortname": "Mode", "parameter_type": 2,
            "parameter_enum": ["Chords", "Strings"], "parameter_mmax": 1,
            "parameter_initial_enable": 1, "parameter_initial": [0]}})
    obj("pre_mode", "prepend mode", 480, 20)
    wire("mode", "pre_mode")
    wire("pre_mode", "brain")
    add(id="mpe", maxclass="live.text", varname="mpe", numinlets=1, numoutlets=2, outlettype=["", ""],
        parameter_enable=1, mode=1, text="MPE", texton="MPE", annotation_name="MPE",
        annotation="On: each note's own pitch bend, pressure and slide (Push 3, Seaboard, Linnstrument…) "
                   "bend, swell and brighten just its string. Off: every MIDI channel plays like an "
                   "ordinary keyboard, and pitch bend moves the bar.",
        patching_rect=[640 + 900, 504, 42, 18], **pres([688, 7, 42, 17]),
        saved_attribute_attributes={"valueof": {
            "parameter_longname": "MPE", "parameter_shortname": "MPE", "parameter_type": 2,
            "parameter_enum": ["Off", "On"], "parameter_mmax": 1,
            "parameter_initial_enable": 1, "parameter_initial": [1]}})
    obj("pre_mpe", "prepend mpe", 640, 20)
    wire(push_toggle("mpe"), "pre_mpe")
    wire("pre_mpe", "brain")

    for bid, name, x, info in (
            ("sweet", "Sweet", 636, "Off: equal-tempered E9, every pitch exact. On: sweetened tuning, the way steel players tune "
             "for beatless chords: thirds a little flat, the minor third a little sharp. The bar, pedals and levers "
             "all keep it, so it follows every chord."),
            ("human", "Human", 686, "Off: a perfect picker. On: a human player. Picking varies a little in level and timing "
             "(thumb strings softer), some chords are scooped up into pitch from a fret below, the vibrato wanders in speed and "
             "depth and starts a moment after the pick, a re-picked string is touched first, and the volume pedal rides: "
             "backed off on loud picks, pushed forward as notes die.")):
        add(id=bid, maxclass="live.text", varname=bid, numinlets=1, numoutlets=2, outlettype=["", ""],
            parameter_enable=1, mode=1, text=name, texton=name, annotation_name=name, annotation=info,
            patching_rect=[x + 900, 540, 46, 18], **pres([x, 89, 46, 17]),
            saved_attribute_attributes={"valueof": {
                "parameter_longname": name, "parameter_shortname": name, "parameter_type": 2,
                "parameter_enum": ["Off", "On"], "parameter_mmax": 1,
                "parameter_initial_enable": 1, "parameter_initial": [0]}})
        obj(f"pre_{bid}", f"prepend {bid}", x + 900, 570)
        wire(push_toggle(bid), f"pre_{bid}")
        wire(f"pre_{bid}", "brain")
    wire("pre_human", "engine")

    play = [
        ("bar", "Bar", "Bar", 0, 22, 0, 1, "bar",
         "Where the steel bar sits, in frets. Turn it while strings ring to slide. "
         "In Chords mode the bar also moves by itself to fit each chord.", 1.0),
        ("slide", "Slide", "Slide", 20, 1000, 180, 2, "slide",
         "How long bar slides and pedal bends take when you change chords legato.", 2.0),
        ("strum", "Strum", "Strum", 0, 80, 12, 2, "strum",
         "Time between strings when a chord is picked. 0 = all at once.", 1.0),
        ("bendin", "Bend In", "BendIn", 0, 100, 40, 5, "bendin",
         "How often chords are picked unpedaled and then bent up into place — the classic "
         "pedal steel cry. Higher also makes the player reach for pedals more.", 1.0),
        ("vibrato", "Vibrato", "Vib", 0, 100, 30, 5, "vibrato",   # 30: Greg Cutshaw's depth (4.5 c rms on held notes)
         "Bar vibrato that fades in on held notes. The mod wheel adds more.", 1.0),
    ]
    for i, (bid, ln, sn, lo, hi, init, us, msg, info, ex) in enumerate(play):
        dial(bid, ln, sn, [484 + i * 50, 28, 46, 48], lo, hi, init, us, info, ex)
        obj(f"pre_{bid}", f"prepend {msg}", 600 + i * 110, 60)
        wire(bid, f"pre_{bid}")
        wire(f"pre_{bid}", "brain")
    wire("neck_route", "bar", 0)             # dragging on the neck turns the Bar knob

    # SOUND card
    panel("sound_card", [480, 84, 256, 78])
    comment("sound_lbl", "SOUND", [486, 86, 60, 18], size=11, bold=True)
    for i, (bid, ln, sn, lo, hi, init, us, msg, info, ex) in enumerate(sound):
        dial(bid, ln, sn, [484 + i * 50, 108, 46, 48], lo, hi, init, us, info, ex)
        obj(f"pre_{bid}", f"prepend {msg}", 600 + i * 110, 100)
        wire(bid, f"pre_{bid}")
        wire(f"pre_{bid}", "engine")
    obj("pre_ring", "prepend ring", 600, 140)   # the brain re-picks sliding strings only once they've faded
    wire("sustain", "pre_ring")
    wire("pre_ring", "brain")
    extra_bids = extra() if extra else []

    # On load: push every control's value, then let the brain draw the neck.
    obj("load_trig", "t b b", 20, 180, ins=1, outs=2, outtype=["bang", "bang"])
    add(id="msg_init", maxclass="message", text="init", numinlets=2, numoutlets=1, outlettype=[""],
        patching_rect=[20, 200, 40, 22])
    add(id="msg_bang", maxclass="message", text="bang", numinlets=2, numoutlets=1, outlettype=[""],
        patching_rect=[80, 200, 40, 22])
    wire("thisdev", "load_trig")
    wire("load_trig", "msg_init", 0)          # right-to-left: controls first, then init
    wire("load_trig", "msg_bang", 1)
    wire("msg_init", "brain")
    pedal_ids = ["ped_" + p[0] + "_menu" for p in PEDALS]
    for bid in ["mode", "mpe_menu", "sweet_menu", "human_menu"] + pedal_ids + [p[0] for p in play + sound] + extra_bids:
        wire("msg_bang", bid)

    # Push: one encoder page each for playing, sound and the pedals (latch them from the encoders).
    extra_params = [b for b in extra_bids if any(x["box"]["id"] == b and x["box"].get("parameter_enable") and
                    not x["box"]["saved_attribute_attributes"]["valueof"].get("parameter_invisible") for x in boxes)]
    banks = [("Play", [p[0] for p in play] + ["mode", "mpe_menu", "sweet_menu"]),
             ("Sound", [p[0] for p in sound] + ([] if extra_bank else extra_params) + ["human_menu"]),
             ("Pedals", pedal_ids)] + ([(extra_bank, extra_params)] if extra_bank else [])
    params = param_banks(banks)

    # Push 3 screen (steel_push_view.js): the neck, pedal board and sample drawn under the
    # encoders. Its arguments are the bank names, so it knows which page Push is showing.
    names = [b["name"].replace(" ", "_") for _, b in sorted(params["parameterbanks"].items(), key=lambda kv: int(kv[0]))]
    obj("push_view", "js steel_push_view.js " + " ".join(names), 1200, 20, ins=1, outs=4, w=260)
    obj("push_live", "live.push", 1200, 120, outs=0, outtype=[])
    obj("push_obs", "live.observer", 1260, 60, ins=2, outs=2)
    obj("push_obj", "live.object", 1400, 60, ins=2, outs=1)
    obj("pre_push_state", "prepend view_state", 1260, 90)
    wire("push_view", "push_live", 0)
    wire("push_view", "push_obs", 1, 1)
    wire("push_view", "push_obs", 2)
    wire("push_view", "push_obj", 1, 1)       # live.object needs the Push id too
    wire("push_view", "push_obj", 3)
    wire("push_obs", "pre_push_state")
    wire("pre_push_state", "push_view")
    wire("thisdev", "push_view")              # bang: Live API ready (not at loadbang)
    wire("brain", "push_view", 1)             # same messages the neck gets

    patcher = {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
        "classnamespace": "box",
        "rect": [80.0, 80.0, 1700.0, 900.0],
        "openrect": [0.0, 0.0, float(width), 169.0],
        "openinpresentation": 1,
        "devicewidth": float(width),
        "default_fontname": "Ableton Sans Medium",
        "default_fontsize": 10.0,
        "gridsize": [8.0, 8.0],
        "editing_bgcolor": [0.32, 0.29, 0.25, 1.0],
        "description": description,
        "boxes": boxes,
        "lines": lines,
        "parameters": params,
        "dependency_cache": [],
        "autosave": 0,
        # Max's project system needs this block (without it: "a project without a name is like a
        # day without sunshine. fatal."). Copied from a Max-saved device; amxdtype 'iiii' = instrument.
        "project": {
            "version": 1, "creationdate": 3871731238, "modificationdate": 3871731238,
            "viewrect": [0.0, 0.0, 300.0, 500.0], "autoorganize": 1, "hideprojectwindow": 1,
            "showdependencies": 1, "autolocalize": 0, "contents": {"patchers": {}}, "layout": {},
            "searchpath": {}, "detailsvisible": 0, "amxdtype": amxdtype, "readonly": 0,
            "devpathtype": 0, "devpath": ".", "sortmode": 0, "viewmode": 0, "includepackages": 0,
        },
    }
    return {"patcher": patcher}


if __name__ == "__main__":
    here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, "m4l", "PedalSteel.maxpat")
    with open(out, "w") as f:
        json.dump(build(), f, indent="\t")
    print(f"Wrote {out}")
