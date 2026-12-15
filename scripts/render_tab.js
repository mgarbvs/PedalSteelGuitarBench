// render_tab.js <maxpat> <steel_brain.js> <ops.json> <out.wav> — plays a tab performance (scripts/tab_align.py: timed picks, pedal and bar moves, blocks) exactly:
// the brain in Strings mode (B.pluck, B.pedal, B.bar) with the device's default knobs, and the gen~ engine, sample-accurate, to a stereo float WAV.
// ops: [{t, op: pluck (s 0-based, vel) | pedal (name, on, ms) | bar (f, ms) | pin (s, fret) | unpin (s) | block (s) | blockall | vol (db)}], dur.
// vol moves the volume pedal (scripts/tab_pedal.py: his swells into held notes).
// ms is how long the move takes: it replaces the brain's glide time in what the brain sends to the engine (the first moves, before any
// pick, are instant). pin holds one string at a fret while the bar moves (an open string, a slant) until it is unpinned.
// REVERB=n, VIB=n override those two knobs (the default is the device's); SET=name=v,name=v sets engine Params after the defaults (SET=amp=0,tone=100).
var fs = require("fs"), path = require("path");
var G = require(path.join(__dirname, "../tests/gen_shim.js"));

var pat = process.argv[2], brainPath = path.resolve(process.argv[3]), tab = JSON.parse(fs.readFileSync(process.argv[4], "utf8"));
var e = new G.Engine(G.loadCode(pat)), clock = 0, tasks = [], glide = null, pinned = {}, blocks = 0, B;   // clock in samples
var seed = 12345; Math.random = function () { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
global.outlet = function (o, name, v) {
    if (o !== 0) return;
    var m = /^([gp])(\d)$/.exec(name);
    if (m && m[1] === "g" && glide !== null && v > 0) v = glide;
    if (m && m[1] === "p" && pinned[m[2]] !== undefined) v = v - B.S.bar - B.S.bendFrets + pinned[m[2]];
    e.set(name, v);
};
global.post = function () {};
global.Task = function (fn, ctx) {
    this.schedule = function (ms) { this.due = clock + Math.round(ms * G.SR / 1000); if (tasks.indexOf(this) < 0) tasks.push(this); };
    this.run = function () { tasks.splice(tasks.indexOf(this), 1); fn.call(ctx); };
};
B = require(brainPath);
B.reset(); B.S.now = function () { return clock / G.SR * 1000; };

// Every knob at its device default (as scripts/render_phrase.js).
var boxes = JSON.parse(fs.readFileSync(pat, "utf8")).patcher.boxes;
B.init();
boxes.forEach(function (b) {
    b = b.box;
    if (b.maxclass !== "live.dial") return;
    var v = b.saved_attribute_attributes.valueof.parameter_initial[0];
    if (b.varname === "reverb" && process.env.REVERB !== undefined) v = +process.env.REVERB;
    if (b.varname === "vibrato" && process.env.VIB !== undefined) v = +process.env.VIB;
    if (typeof B[b.varname] === "function") B[b.varname](v);
    if (b.varname in e.st) e.set(b.varname, v);
    if (b.varname === "sustain") B.ring(v);
});
(process.env.SET || "").split(",").forEach(function (kv) { if (kv) e.set(kv.split("=")[0], +kv.split("=")[1]); });
B.mode(1);

var total = Math.round((tab.dur + 1) * G.SR), L = new Float32Array(total), R = new Float32Array(total), picked = false;
function runTo(t) {
    t = Math.min(t, total);
    if (t <= clock) return;
    var r = e.run((t - clock) / G.SR);
    L.set(r[0], clock); R.set(r[1], clock); clock = t;
}
function snap(s) {   // the string jumps to its pitch before it is picked
    var v = B.target(s);
    if (pinned[s] !== undefined) v = v - B.S.bar - B.S.bendFrets + pinned[s];
    e.set("g" + s, 0); e.set("p" + s, v);
}
function pitchStrings() { for (var s = 0; s < 10; s++) if (pinned[s] !== undefined) snap(s); }
function apply(o) {
    var wasPicked = picked;
    if (o.op === "pluck") { snap(o.s); B.pluck(o.s + 1, o.vel); picked = true; }
    else if (o.op === "pedal") { glide = wasPicked ? o.ms : 0; B.pedal(o.name, o.on); glide = null; }
    else if (o.op === "bar") { glide = wasPicked ? o.ms : 0; B.bar(o.f); glide = null; }
    else if (o.op === "pin") pinned[o.s] = o.fret;
    else if (o.op === "unpin") delete pinned[o.s];
    else if (o.op === "block") e.set("d" + o.s, 1);
    else if (o.op === "unblock") e.set("d" + o.s, 0);   // a touch: the damper comes off after block.ms
    else if (o.op === "blockall") e.set("blockall", ++blocks);
    else if (o.op === "vol") e.set("volpedal", Math.pow(10, o.db / 20));
}
tab.ops.filter(function (o) { return o.op === "block" && o.ms; }).forEach(function (o) { tab.ops.push({t: o.t + o.ms / 1000, op: "unblock", s: o.s}); });
var ev = tab.ops.map(function (o) { return [Math.round(o.t * G.SR), o]; });
ev.sort(function (a, b) { return a[0] - b[0]; });
for (;;) {
    var due = null;
    tasks.forEach(function (k) { if (!due || k.due < due.due) due = k; });
    var t = ev.length ? ev[0][0] : Infinity;
    if (due && due.due <= t) { runTo(due.due); due.run(); }
    else if (ev.length && t < total) { runTo(t); apply(ev.shift()[1]); }
    else break;
}
runTo(total);

var b = Buffer.alloc(44 + total * 8);
b.write("RIFF", 0); b.writeUInt32LE(36 + total * 8, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(3, 20); b.writeUInt16LE(2, 22);
b.writeUInt32LE(G.SR, 24); b.writeUInt32LE(G.SR * 8, 28); b.writeUInt16LE(8, 32); b.writeUInt16LE(32, 34); b.write("data", 36); b.writeUInt32LE(total * 8, 40);
for (var i = 0; i < total; i++) { b.writeFloatLE(L[i], 44 + 8 * i); b.writeFloatLE(R[i], 48 + 8 * i); }
fs.writeFileSync(process.argv[5], b);
