# TODO: realism

Ordered by audible payoff per line of code. Judge each by ear from an on/off WAV pair of a
full-chord phrase rendered through the brain (`node tests/test_engine.js out.wav`), not from
single-string tests.

## Tone
- [ ] **Speaker.** After the `tanh` in `output_stage()` (`scripts/build_maxpat.py`) the signal is
  full-bandwidth. Steel amps are clean with 12–15" speakers: high-pass near 80 Hz, steep low-pass
  near 4–5 kHz, maybe a small 2–3 kHz peak. Two biquads. `output_stage()` is shared, so
  SampleSteel and InputSteel get it too; decide whether they should.

## Pitch
- [x] **Sweetened tuning.** Done as the Sweet switch: one cents table by pitch class above E, applied to each string's pre-bar note in `target()` (so pedals and the bar carry it), not per open string and per pedal. Original note: `OPEN` and `CHANGES` in `m4l/steel_brain.js` are whole semitones, so
  major thirds beat like a keyboard. Players tune thirds about 14 cents flat (G# strings, the
  A-pedal C#, and so on) for beatless triads. Add a cents table per open string and per pedal
  change inside `target()`; leave the solver's integer pitch matching alone. It will sound
  slightly flat against equal-tempered instruments, so make the amount one constant to tune by
  ear, like `CAB_DROP` (or a knob if that turns out to matter).
- [ ] **Eased glides.** The pitch ramp in the `STRING` template is linear in semitones and every
  string moves in lockstep, which reads as synth portamento. Ease the bar in and out (smoothstep),
  let pedals land against a stop (ease-out), and jitter each string's glide time about ±15% in
  `sendPitches()`. SampleSteel and InputSteel have their own ramps.
- [x] **Bar scoop.** Done in the Human switch: 1 fresh chord in 4 is picked a fret low and slid up 70 ms after the last string. Original note: Slide into some fresh chords from a fret or so below. The `pre` mechanism
  that does the pedal "cry" in `solve()` can do the same for the bar.
- [x] **Humanised vibrato.** Done in the Human switch (PedalSteel and SampleSteel): slow rate and depth drift, 0-300 ms onset delay. Original note: It is a fixed 5.5 Hz sine (`vibph`/`vibenv` in `gen_code()`). Add
  slow random drift in rate and depth, and vary the onset delay.

## Player
- [x] **Volume-pedal riding.** Done in the Human switch, in `output_stage()` (all three devices). Original note: Players pick with the pedal backed off and push it forward as the
  note dies: soft attack, flat sustain. Swell only fades in. A slow auto-gain (level follower with
  capped make-up gain) in the output stage would emulate it.
- [x] **Picking.** Done in the Human switch except the "slightly early" thumb (the thumb is only softer): velocity and timing jitter in `solve()`, and a re-pick damp in the `STRING` template. Original note: Every string gets the key velocity and exact Strum spacing (end of `solve()`).
  Add a darker, slightly early thumb on the low strings, small velocity and timing jitter, and a
  brief damp when a ringing string is picked again.

- [ ] **Continuous pedals and levers.** Pedals and knee levers are on/off (`pedal()` in
  `m4l/steel_brain.js`); the engine only passes through in-between pitches during a 50 ms glide.
  Let an expression pedal or MIDI CC set each pedal's travel (0-1). That gives the half A pedal
  (B to C, the augmented chord: E, E+, E6), slow "crying" bends, and the second stop of the
  string 2/9 lever (string 2 down to C#).
- [ ] **Block speed.** The damper (`d{i}`/`blk{i}` in the `STRING` template, `scripts/build_maxpat.py`)
  falls 60 dB in 150 ms at 300 Hz, up to 375 ms on low strings, fitted to Wavelore palm-damp samples.
  Pick and hand blocks may be faster. Measure how fast Greg Cutshaw's blocked notes fall in his
  single-note blocking tabs (t028, t090) and refit if his are quicker. This one matters live:
  every key-up uses this damper.

## String physics (costlier, do last)
- [ ] **Two polarizations per string.** Slow shimmer and two-stage decay on sustained notes.
  Doubles the delay lines and the CPU.
- [ ] **Wound versus plain strings.** All ten strings share one loss filter (`b`); strings 7–10
  should be duller and slightly inharmonic. An allpass for inharmonicity fights the ±1 cent
  tuning test.
- [ ] **Bar scrape.** Tried once and it turned into fuzz on chords and fast slides. Only worth
  retrying on the wound strings, band-limited, at a much lower level, checked with 3+ strings
  sounding.
