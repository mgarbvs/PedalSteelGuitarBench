// render_phrase.js <maxpat> <steel_brain.js> <notes.json> <out.wav> — plays a transcribed phrase (scripts/transcribe_phrase.py)
// through the brain (Chords mode, the device's default knobs) and the gen~ engine with sample-accurate event timing, stereo float WAV.
// The fake Task honours schedule(), so the chord window and the bend-in delay land where they do in Max.
var fs = require("fs"), path = require("path");
var G = require(path.join(__dirname, "../tests/gen_shim.js"));

var CHORD_MS = 50;      // onsets this close are one chord on a keyboard (the transcriber scatters a strum over frames); tune by ear
var HOLD_MS = process.env.HOLD_MS === undefined ? 400 : +process.env.HOLD_MS;   // keys stay down this long after the transcribed note ends (it ends where the ring fades, a player lifts later); 0 chops the phrase into gaps, 1500 smears it

var pat = process.argv[2], brainPath = path.resolve(process.argv[3]), ph = JSON.parse(fs.readFileSync(process.argv[4], "utf8"));
var e = new G.Engine(G.loadCode(pat)), clock = 0, tasks = [];   // clock in samples
var seed = 12345; Math.random = function () { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };   // the brain's Bend In dice
global.outlet = function (o) { if (o === 0) e.set(arguments[1], arguments[2]); };
global.post = function () {};
global.Task = function (fn, ctx) {
    this.schedule = function (ms) { this.due = clock + Math.round(ms * G.SR / 1000); if (tasks.indexOf(this) < 0) tasks.push(this); };
    this.run = function () { tasks.splice(tasks.indexOf(this), 1); fn.call(ctx); };
};
var B = require(brainPath);
B.reset(); B.S.now = function () { return clock / G.SR * 1000; };

// Every knob at its device default: live.dials in the patcher, to the brain when it has that function, to the engine when it has that Param.
var boxes = JSON.parse(fs.readFileSync(pat, "utf8")).patcher.boxes;
B.init();
boxes.forEach(function (b) {
    b = b.box;
    if (b.maxclass !== "live.dial") return;
    var v = b.saved_attribute_attributes.valueof.parameter_initial[0];
    if (typeof B[b.varname] === "function") B[b.varname](v);
    if (b.varname in e.st) e.set(b.varname, v);
    if (b.varname === "sustain") B.ring(v);
});

// Events: notes from the transcription, onsets snapped into chords.
var ev = [], last = -1e9, first = 0;
ph.notes.slice().sort(function (a, b) { return a.on - b.on; }).forEach(function (n) {
    if (n.on - first > CHORD_MS / 1000 || n.on < first) first = n.on;
    ev.push([Math.round(first * G.SR), 0, n.midi, n.vel], [Math.round(Math.max(first + 0.05, n.off + HOLD_MS / 1000) * G.SR), 1, n.midi, 0]);
});
// A player lets a chord ring while re-picking its strings, bends or slides into neighbouring notes, and blocks before a new
// grip or a new line note: the sustain pedal is held, and lifted for BLOCK_MS before a cluster that brings a pitch not
// ringing and not within 2 semitones of one (a single note), or any new pitch (2+ notes), unless a block was < ROLL_MS ago (a rolled chord).
var BLOCK_MS = 70, ROLL_MS = 300, ringing = [], cl = [], lastBlock = -1e9;
ev.forEach(function (x) { if (!x[1] && (!cl.length || x[0] !== cl[cl.length - 1].t)) cl.push({ t: x[0], ns: [] }); if (!x[1]) cl[cl.length - 1].ns.push(x[2]); });
cl.forEach(function (c, i) {
    var near = function (n, d) { return ringing.some(function (r) { return Math.abs(r - n) <= d; }); };
    var fresh = c.ns.filter(function (n) { return !near(n, c.ns.length >= 2 ? 0 : 2); });
    if (i && fresh.length && c.t - lastBlock > ROLL_MS * G.SR / 1000) {
        ringing = []; lastBlock = c.t;
        ev.push([c.t - Math.round(BLOCK_MS * G.SR / 1000), 2, 0, 0], [c.t - 1, 3, 0, 0]);
    }
    ringing = ringing.concat(c.ns);
});
B.cc(64, 127);
ev.sort(function (a, b) { return a[0] - b[0] || a[1] - b[1]; });   // at the same instant: notes on, then off

var total = Math.round(ph.dur * G.SR), L = new Float32Array(total), R = new Float32Array(total);
function runTo(t) {
    t = Math.min(t, total);
    if (t <= clock) return;
    var r = e.run((t - clock) / G.SR);
    L.set(r[0], clock); R.set(r[1], clock); clock = t;
}
for (;;) {
    var due = null;
    tasks.forEach(function (k) { if (!due || k.due < due.due) due = k; });
    var t = ev.length ? ev[0][0] : Infinity;
    if (due && due.due <= t) { runTo(due.due); due.run(); }
    else if (ev.length && t < total) { runTo(t); var x = ev.shift(); if (x[1] === 2) B.cc(64, 0); else if (x[1] === 3) B.cc(64, 127); else if (x[1]) B.noteoff(x[2]); else B.note(x[2], x[3]); }
    else break;
}
runTo(total);

var b = Buffer.alloc(44 + total * 8);
b.write("RIFF", 0); b.writeUInt32LE(36 + total * 8, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(3, 20); b.writeUInt16LE(2, 22);
b.writeUInt32LE(G.SR, 24); b.writeUInt32LE(G.SR * 8, 28); b.writeUInt16LE(8, 32); b.writeUInt16LE(32, 34); b.write("data", 36); b.writeUInt32LE(total * 8, 40);
for (var i = 0; i < total; i++) { b.writeFloatLE(L[i], 44 + 8 * i); b.writeFloatLE(R[i], 48 + 8 * i); }
fs.writeFileSync(process.argv[5], b);
