// steel_push_view.js — Push 3 screen for the steel devices, in Live 13's own flat style
// (after Ableton's Looplet): black canvas, grey line art, the track colour for what's
// active, white for what you're touching. Push's own names and values stay on top.
//
// Wiring (build_maxpat.py): live.thisdevice -> bang (Live API is not ready at loadbang);
// outlet 0 -> live.push; 1 -> Push id for live.observer + live.object right inlets;
// 2 -> observer left inlet; 3 -> live.object. The observer's "dictionary <name>" arrives
// as "view_state dictionary <name>". The brain's neck messages (pitches, bar, pedals,
// pluck, release, mode) come in too. Arguments: the Push bank names, in order.
//
// Push rules (measured, see NAMMaxInstrument_CombinedOnly/docs/push-debugging.md):
// the Push adds our light to its background and ignores alpha, so paint y 23..141 opaque
// black first; names/values sit at y 25-55, so graphics live in y 58..140; one 120 px
// column per encoder; fixed colours arrive with red and blue swapped (write them B,G,R).

inlets = 1;
outlets = 4;

var W = 960, H = 160, TOP = 23, BOT = 141, COL = 120, Y0 = 58;
var OPEN = [66, 63, 68, 64, 59, 56, 54, 52, 50, 47];
var NOTE = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
var PEDALS = [   // name, raised/lowered note, strings (1 = highest)
    ["A", "B→C#", "5 · 10"], ["B", "G#→A", "3 · 6"], ["C", "E→F#  B→C#", "4 · 5"],
    ["LKL", "E→F", "4 · 8"], ["LKR", "E→D#", "4 · 8"], ["RKL", "F#→G", "1 · 7"],
    ["RKR", "D#→D  D→C#", "2 · 9"]];
// Looplet's greys (#5B5B5B, #797979, #A5A5A5, lane 0.12/0.27). Greys survive the R/B swap.
var WHITE = [1, 1, 1, 1], LIGHT = [0.65, 0.65, 0.65, 1], MID = [0.475, 0.475, 0.475, 1];
var DIM = [0.27, 0.27, 0.27, 1], LANE = [0.12, 0.12, 0.12, 1], BLACK = [0, 0, 0, 1];
var ACCENT = [0, 0.68, 1, 1];   // orange (B,G,R); used until TrackColor arrives
var FONT = "Ableton Sans Medium", BOLD = "Ableton Sans Bold";

// Per-bank encoder styles: "D" = Push's dial and value, "C" = our picture owns the column
// (no dial, small value, as on Looplet's custom pages). Banks not listed stay native.
var LAYOUT = { Play: "CCCCCCCC", Pedals: "CCCCCCCC", Sample: "DDDCCCCC" };

function stylesFor(name) {
    var l = LAYOUT[name] || "DDDDDDDD", vis = [], val = [];
    for (var i = 0; i < 8; i++) {
        vis.push(l[i] === "D" ? "Default" : "None");
        val.push(l[i] === "D" ? "Normal" : "Small");
    }
    return { EncodersVisualStyle: vis, EncodersValueStyle: val };
}

// Observing view_state fires on every request (even no-ops), so only send when this
// device is viewed and this bank's styles haven't been sent yet.
function needsSend(active, bank, sentBank) { return active && bank >= 0 && bank !== sentBank; }

// Pedal state from the brain: bit 0 = this chord uses it, bit 1 = latched by you.
// -> [fill, outline] for the pedal shape; null = none.
function pedalLook(state, touched, accent) {
    var used = state & 1, latched = state & 2;
    return [latched ? accent : LANE, touched ? WHITE : latched && used ? WHITE : used ? accent : latched ? null : DIM];
}

function noteName(p) { return NOTE[((Math.round(p) % 12) + 12) % 12]; }

// Min/max per column of a mono sample array: Looplet's hi|lo waveform.
function peaks(samples, n) {
    var out = [], len = samples.length;
    for (var c = 0; c < n; c++) {
        var a = Math.floor(c * len / n), b = Math.max(a + 1, Math.floor((c + 1) * len / n)), lo = 0, hi = 0;
        for (var i = a; i < b && i < len; i++) { lo = Math.min(lo, samples[i]); hi = Math.max(hi, samples[i]); }
        out.push([lo, hi]);
    }
    return out;
}

// ─── state ───────────────────────────────────────────────────────────────────
var BANKS = typeof jsarguments !== "undefined" ? jsarguments.slice(1) : [];
var push = null, thisId = 0, started = false;
var active = false, bank = -1, sentBank = -1, touched = [0, 0, 0, 0, 0, 0, 0, 0];
var accent = ACCENT, tick = null, outMatrix = null;
var pitch = OPEN.slice(0), barTarget = 0, barNow = 0, pedalState = [0, 0, 0, 0, 0, 0, 0];
var glow = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], glowDecay = [0.985, 0.985, 0.985, 0.985, 0.985, 0.985, 0.985, 0.985, 0.985, 0.985];
var wave = null, maxPeak = 0;
var P = this.patcher;

// live.thisdevice bang: the Live API is usable from here on.
function bang() {
    if (started) return;
    started = true;
    thisId = parseInt(new LiveAPI("this_device").id, 10);
    var app = new LiveAPI(onSurfaces, "live_app");
    app.property = "control_surfaces";
}

// Callback args: ["control_surfaces", "id", 1, "id", 2, ...]; pick the Push.
function onSurfaces(args) {
    var id = 0;
    for (var i = 1; i + 1 < args.length; i += 2) {
        if (args[i + 1] && /^Push/.test(new LiveAPI("id " + args[i + 1]).type)) id = args[i + 1];
    }
    setActive(false);
    outlet(1, "id", id);
    outlet(2, "property", "view_state");
    push = id ? new LiveAPI(onViewDevice, "id " + id) : null;
    if (push) push.property = "view_device";
}

// Callback args: ["view_device", "id", N]
function onViewDevice(args) { setActive(parseInt(args[2], 10) === thisId); }

function setActive(on) {
    if (on === active) return;
    active = on;
    sentBank = -1;
    if (!on) { if (tick) tick.cancel(); return; }
    if (!tick) { tick = new Task(draw); tick.interval = 33; }   // ~30 fps while viewed
    tick.repeat();
    sync();
}

// "view_state dictionary <name>" from live.observer; anything else (<empty>) ignored.
function view_state(kind, name) {
    if (kind !== "dictionary") return;
    var d = new Dict(name);
    bank = d.get("BankIndex");
    var t = d.get("EncodersTouched");
    if (t && t.length === 8) touched = t;
    var r = d.get("TrackColor::red");
    accent = typeof r === "number" ? [r / 255, d.get("TrackColor::green") / 255, d.get("TrackColor::blue") / 255, 1] : ACCENT;
    sync();
}

function sync() {
    if (!needsSend(active, bank, sentBank)) return;
    sentBank = bank;
    var d = new Dict("steel_push_req");
    d.parse(JSON.stringify(stylesFor(BANKS[bank])));   // one dict, all keys (only the latest request applies)
    outlet(3, "call", "request_view_state_change", "dictionary", d.name);
}

// ─── data from the brain (same messages as steel_neck.js) ────────────────────
function pitches() { for (var i = 0; i < 10 && i < arguments.length; i++) pitch[i] = arguments[i]; }
function bar(f) { barTarget = f; }
function pedals() { for (var i = 0; i < 7; i++) pedalState[i] = arguments[i] | 0; }
function pluck(s, vel) { glow[s - 1] = Math.max(glow[s - 1], 0.35 + 0.65 * vel); glowDecay[s - 1] = 0.985; }
function release(s) { glowDecay[s - 1] = 0.8; }
function mode() {}
// "smpbuf <buffer name>" each time SampleSteel's sample finishes loading.
function smpbuf(name) {
    var b = new Buffer(name), len = b.framecount();
    wave = len > 0 ? peaks(b.peek(1, 0, len), 288) : null;
    maxPeak = 0;
    if (wave) for (var i = 0; i < wave.length; i++) maxPeak = Math.max(maxPeak, -wave[i][0], wave[i][1]);
}

function val(name) { var b = P.getnamed(name); return b ? Number(b.getvalueof()) : 0; }

// ─── drawing helpers ─────────────────────────────────────────────────────────
function dim(c, k) { return [c[0], c[1], c[2], c[3] * k]; }
function fill(g, c, x, y, w, h, r) {
    g.set_source_rgba(c);
    if (r) g.rectangle_rounded(x, y, w, h, r, r); else g.rectangle(x, y, w, h);
    g.fill();
}
function stroke(g, c, x, y, w, h, r, lw) {
    g.set_source_rgba(c); g.set_line_width(lw || 1);
    g.rectangle_rounded(x, y, w, h, r, r); g.stroke();
}
function text(g, s, x, y, size, c, font, align) {   // align: 0 left, 0.5 centre, 1 right
    g.select_font_face(font || FONT); g.set_font_size(size); g.set_source_rgba(c);
    g.move_to(x - (align ? g.text_measure(s)[0] * align : 0), y); g.show_text(s);
}

// ─── pages ───────────────────────────────────────────────────────────────────
// Play: the neck across the whole screen. Strings light in the track colour as they
// ring; the bar is chrome grey, white while its encoder is touched.
var NX0 = 24, NX1 = 944, NFRETS = 24, SY0 = 66, SY1 = 132;
function fretX(f) { return NX0 + (NX1 - NX0) * f / NFRETS; }
function drawPlay(g) {
    var i, mid = (SY0 + SY1) / 2;
    for (var f = 1; f <= NFRETS; f++) fill(g, LANE, Math.round(fretX(f)), SY0 - 4, 1, SY1 - SY0 + 8, 0);
    var dots = [3, 5, 7, 9, 15, 17, 19, 21];
    g.set_source_rgba(DIM);
    for (i = 0; i < dots.length; i++) { g.ellipse(fretX(dots[i] - 0.5) - 2.5, mid - 2.5, 5, 5); g.fill(); }
    for (i = 0; i < 2; i++) for (var k = -1; k <= 1; k += 2) { g.ellipse(fretX(12 * (i + 1) - 0.5) - 2.5, mid + k * 10 - 2.5, 5, 5); g.fill(); }
    fill(g, MID, NX0 - 2, SY0 - 5, 2, SY1 - SY0 + 10, 0);   // nut
    for (var s = 0; s < 10; s++) {
        var y = Math.round(SY0 + (SY1 - SY0) * s / 9), lw = s < 6 ? 1 : 2;
        fill(g, DIM, NX0, y - lw / 2, NX1 - NX0, lw, 0);
        if (glow[s] > 0.01) fill(g, dim(accent, glow[s]), NX0, y - lw / 2 - 0.5, NX1 - NX0, lw + 1, 0);
    }
    var bx = fretX(barNow), hot = touched[0];
    fill(g, BLACK, bx - 6, SY0 - 8, 12, SY1 - SY0 + 16, 3);
    fill(g, hot ? WHITE : LIGHT, bx - 4, SY0 - 7, 8, SY1 - SY0 + 14, 3);
    fill(g, hot ? LIGHT : MID, bx + 1, SY0 - 6, 2, SY1 - SY0 + 12, 1);   // shading: a rod, not a slab
}

// Pedals: one pedal or knee lever per encoder, under its own name and Off/On value.
// Outlined = this chord uses it, solid = latched by you, solid + white edge = both.
function drawPedals(g) {
    for (var i = 0; i < 7; i++) {
        var cx = i * COL + COL / 2, lever = i > 2, w = lever ? 76 : 44, h = lever ? 22 : 40;
        var x = cx - w / 2, y = lever ? 72 : 63, look = pedalLook(pedalState[i], touched[i], accent);
        var on = pedalState[i] & 3;
        if (lever) fill(g, DIM, cx - 1, y + h, 2, 10, 0);   // the lever arm
        fill(g, look[0], x, y, w, h, 4);
        if (look[1]) stroke(g, look[1], x + 0.75, y + 0.75, w - 1.5, h - 1.5, 4, 1.5);
        if (!lever) for (var r = 0; r < 4; r++) fill(g, (pedalState[i] & 2) ? dim(BLACK, 0.35) : DIM, x + 8, y + 9 + r * 7, w - 16, 2, 1);   // tread
        text(g, PEDALS[i][1], cx, 118, 11, on ? (pedalState[i] & 2 ? WHITE : accent) : MID, BOLD, 0.5);
        text(g, "strings " + PEDALS[i][2], cx, 133, 9, on ? LIGHT : DIM, FONT, 0.5);
    }
    // 8th column: what the ten strings sound right now, changed ones in the track colour.
    fill(g, LANE, 7 * COL + 8, Y0 + 2, 1, BOT - Y0 - 6, 0);
    for (var s = 0; s < 10; s++) {
        var changed = Math.round(pitch[s]) !== OPEN[s] + Math.round(barTarget);
        var tx = 7 * COL + 30 + (s % 2) * 50, ty = 72 + Math.floor(s / 2) * 14;
        text(g, String(s + 1), tx - 4, ty, 8, DIM, FONT, 1);
        text(g, noteName(pitch[s]), tx, ty, 11, changed ? accent : LIGHT, BOLD);
    }
}

// Sample (SampleSteel): Looplet's waveform under Start/End, the loop section lit.
function drawSample(g) {
    var x0 = 3 * COL + 8, ww = W - 8 - x0, y = 66, h = 64;
    var a = val("lstart") / 100, b = val("lend") / 100, loop = val("loop_menu") > 0;
    var lo = Math.min(a, b), hi = Math.max(a, b);
    if (!wave) { text(g, "Drop a sample on the device", x0 + ww / 2, y + h / 2 + 4, 12, MID, FONT, 0.5); return; }
    var cw = ww / wave.length, k = maxPeak > 0 ? 1 / maxPeak : 1;
    for (var i = 0; i < wave.length; i++) {
        var t = (i + 0.5) / wave.length, inLoop = t >= lo && t <= hi;
        var c = inLoop ? (touched[3] || touched[4] ? WHITE : loop ? accent : LIGHT) : MID;
        var top = y + h / 2 - wave[i][1] * k * h / 2, bot = y + h / 2 - wave[i][0] * k * h / 2;
        fill(g, c, x0 + i * cw, top, Math.max(1, cw - 0.5), Math.max(1, bot - top), 0);
    }
    fill(g, LANE, x0, y + h + 4, ww, 3, 0);   // Looplet's lane under the waveform
    fill(g, touched[3] || touched[4] ? WHITE : loop ? accent : LIGHT, x0 + lo * ww, y + h + 4, Math.max(2, (hi - lo) * ww), 3, 0);
    for (var e = 0; e < 2; e++) fill(g, touched[3 + e] ? WHITE : MID, x0 + (e ? b : a) * ww - 0.5, y - 2, 1, h + 4, 0);
}

function draw() {
    barNow += Math.abs(barTarget - barNow) > 0.001 ? (barTarget - barNow) * 0.35 : barTarget - barNow;
    for (var i = 0; i < 10; i++) glow[i] = glow[i] > 0.01 ? glow[i] * glowDecay[i] : 0;
    var g = new MGraphics(W, H);
    if (!outMatrix) outMatrix = new JitterMatrix(4, "char", W, H);
    fill(g, BLACK, 0, TOP, W, BOT - TOP, 0);   // opaque black: alpha blends here, not on the Push
    var name = BANKS[bank];
    if (name === "Play") drawPlay(g);
    else if (name === "Pedals") drawPedals(g);
    else if (name === "Sample") drawSample(g);
    new Image(g).tonamedmatrix(outMatrix.name);
    outlet(0, "jit_matrix", outMatrix.name);
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = { stylesFor: stylesFor, needsSend: needsSend, pedalLook: pedalLook, noteName: noteName, peaks: peaks };
}
