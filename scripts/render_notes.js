// render_notes.js <maxpat> <outdir> — plucks each Wavelore mf note on its string, 10 s dry (reverb, vibrato and amp voicing off: the real notes are DI), mono float WAV
var fs = require("fs"), path = require("path");
var G = require(path.join(__dirname, "../tests/gen_shim.js"));
var code = G.loadCode(process.argv[2]), out = process.argv[3];
var PC = {C:0,"C#":1,D:2,"D#":3,E:4,F:5,"F#":6,G:7,"G#":8,A:9,"A#":10,B:11};
["Str4-mf-A4","Str4-mf-C5","Str4-mf-E4","Str4-mf-F#4","Str5-mf-B3","Str5-mf-C#4","Str5-mf-E4","Str5-mf-G4",
 "Str6-mf-A#3","Str6-mf-C#4","Str6-mf-G#3","Str8-mf-A3","Str8-mf-C4","Str8-mf-E3","Str8-mf-F#3"].forEach(function (n, idx) {
    var m = n.match(/Str(\d+)-mf-([A-G]#?)(\d)/), s = +m[1] - 1, midi = 12 * (+m[3] + 1) + PC[m[2]];
    var e = new G.Engine(code, 1 + (idx + 1) * 123456789 % 2147483646);   // a different pick per note, as in the recordings
    e.set("reverb", 0); e.set("vib", 0); e.set("amp", 0); e.set("p" + s, midi); e.set("d" + s, 0); e.set("v" + s, 0.8); e.set("k" + s, e.st["k" + s] + 1);
    var x = e.run(10)[0], b = Buffer.alloc(44 + x.length * 4);
    b.write("RIFF", 0); b.writeUInt32LE(36 + x.length * 4, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(3, 20); b.writeUInt16LE(1, 22);
    b.writeUInt32LE(G.SR, 24); b.writeUInt32LE(G.SR * 4, 28); b.writeUInt16LE(4, 32); b.writeUInt16LE(32, 34); b.write("data", 36); b.writeUInt32LE(x.length * 4, 40);
    for (var i = 0; i < x.length; i++) b.writeFloatLE(x[i], 44 + 4 * i);
    fs.writeFileSync(path.join(out, n + ".wav"), b);
});
