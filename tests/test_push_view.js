"use strict";
const assert = require("assert");
const { stylesFor, needsSend, pedalLook, noteName, peaks } = require("../m4l/steel_push_view.js");

const W = [1, 1, 1, 1], A = [0, 0.5, 1, 1];
assert.deepStrictEqual(stylesFor("Play").EncodersVisualStyle, Array(8).fill("None"));
assert.deepStrictEqual(stylesFor("Sound").EncodersVisualStyle, Array(8).fill("Default"));   // native page
assert.deepStrictEqual(stylesFor(undefined).EncodersValueStyle, Array(8).fill("Normal"));
assert.deepStrictEqual(stylesFor("Sample").EncodersVisualStyle.slice(2, 4), ["Default", "None"]);
assert.strictEqual(needsSend(true, 0, -1), true);
assert.strictEqual(needsSend(true, 0, 0), false);    // our own request echoing back
assert.strictEqual(needsSend(false, 1, -1), false);
assert.strictEqual(needsSend(true, -1, -1), false);  // view_state without a bank yet
assert.strictEqual(pedalLook(1, 0, A)[1], A);        // used: outlined in track colour
assert.strictEqual(pedalLook(2, 0, A)[0], A);        // latched: solid
assert.strictEqual(pedalLook(2, 0, A)[1], null);
assert.deepStrictEqual(pedalLook(3, 0, A)[1], W);    // both: white edge
assert.deepStrictEqual(pedalLook(0, 1, A)[1], W);    // touched: white edge
assert.strictEqual(noteName(64), "E");
assert.strictEqual(noteName(63.6), "E");
assert.deepStrictEqual(peaks([0, 1, -1, 0.5], 2), [[0, 1], [-1, 0.5]]);
assert.strictEqual(peaks([0.2], 4).length, 4);
console.log("push view: all pass");
