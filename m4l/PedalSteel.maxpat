{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 0,
			"revision": 0,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			80.0,
			80.0,
			1700.0,
			900.0
		],
		"openrect": [
			0.0,
			0.0,
			740.0,
			169.0
		],
		"openinpresentation": 1,
		"devicewidth": 740.0,
		"default_fontname": "Ableton Sans Medium",
		"default_fontsize": 10.0,
		"gridsize": [
			8.0,
			8.0
		],
		"editing_bgcolor": [
			0.32,
			0.29,
			0.25,
			1.0
		],
		"description": "Pedal steel guitar: play chords, get steel.",
		"boxes": [
			{
				"box": {
					"id": "thisdev",
					"maxclass": "newobj",
					"text": "live.thisdevice",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"int",
						"int"
					],
					"patching_rect": [
						20,
						20,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "midiin",
					"maxclass": "newobj",
					"text": "midiin",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						60,
						42,
						22
					]
				}
			},
			{
				"box": {
					"id": "midiparse",
					"maxclass": "newobj",
					"text": "midiparse @hires 1",
					"numinlets": 1,
					"numoutlets": 8,
					"outlettype": [
						"",
						"",
						"",
						"int",
						"int",
						"int",
						"int",
						""
					],
					"patching_rect": [
						20,
						90,
						126,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_note",
					"maxclass": "newobj",
					"text": "prepend note",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						130,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_cc",
					"maxclass": "newobj",
					"text": "prepend cc",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130,
						130,
						70,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_bend",
					"maxclass": "newobj",
					"text": "prepend bend",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						240,
						130,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "brain",
					"maxclass": "newobj",
					"text": "js steel_brain.js",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						20,
						220,
						160,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_touch",
					"maxclass": "newobj",
					"text": "prepend touch",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						350,
						130,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_chan",
					"maxclass": "newobj",
					"text": "prepend chan",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						460,
						130,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "engine",
					"maxclass": "newobj",
					"text": "gen~",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"signal",
						"signal"
					],
					"patching_rect": [
						20,
						300,
						160,
						22
					],
					"patcher": {
						"fileversion": 1,
						"appversion": {
							"major": 9,
							"minor": 0,
							"revision": 0,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "dsp.gen",
						"rect": [
							100.0,
							100.0,
							700.0,
							700.0
						],
						"boxes": [
							{
								"box": {
									"id": "code",
									"maxclass": "codebox",
									"code": "Param vib(0.3);\nParam sustain(15000);\nParam tone(60);\nParam swell(0);\nParam blockall(0);\nHistory lastba(0);\nHistory vibph(0);\nHistory vibenv(0);\nHistory vtr(0);\nHistory vtd(0);\nHistory vr(0);\nHistory vd(0);\nHistory vcnt(0);\nParam p0(66);\nParam g0(0);\nParam k0(0);\nParam v0(0.8);\nParam w0(0);\nParam d0(1);\nDelay dl0(8192);\nDelay dl20(8192);\nHistory lp20(0);\nHistory sh20(0);\nHistory cur0(66);\nHistory last0(66);\nHistory st0(66);\nHistory tot0(1);\nHistory left0(0);\nHistory lastk0(0);\nHistory wait0(-1);\nHistory burst0(0);\nHistory pol0(1);\nHistory vel0(0);\nHistory env0(1);\nHistory lp0(0);\nHistory exlp0(0);\nHistory lastd0(1);\nHistory blk0(0);\nHistory lasts0(0);\nHistory symlp0(0);\nHistory symhp0(0);\nHistory sh0(0);\nHistory exlp20(0);\nHistory live0(0);\nHistory hold0(0);\nHistory az0a(0);\nHistory az0b(0);\nHistory az20a(0);\nHistory az20b(0);\nParam x0(1);\nParam t0(0.5);\nHistory xs0(1);\nHistory ts0(0.5);\nHistory tl0(0);\nParam p1(63);\nParam g1(0);\nParam k1(0);\nParam v1(0.8);\nParam w1(0);\nParam d1(1);\nDelay dl1(8192);\nDelay dl21(8192);\nHistory lp21(0);\nHistory sh21(0);\nHistory cur1(63);\nHistory last1(63);\nHistory st1(63);\nHistory tot1(1);\nHistory left1(0);\nHistory lastk1(0);\nHistory wait1(-1);\nHistory burst1(0);\nHistory pol1(1);\nHistory vel1(0);\nHistory env1(1);\nHistory lp1(0);\nHistory exlp1(0);\nHistory lastd1(1);\nHistory blk1(0);\nHistory lasts1(0);\nHistory symlp1(0);\nHistory symhp1(0);\nHistory sh1(0);\nHistory exlp21(0);\nHistory live1(0);\nHistory hold1(0);\nHistory az1a(0);\nHistory az1b(0);\nHistory az21a(0);\nHistory az21b(0);\nParam x1(1);\nParam t1(0.5);\nHistory xs1(1);\nHistory ts1(0.5);\nHistory tl1(0);\nParam p2(68);\nParam g2(0);\nParam k2(0);\nParam v2(0.8);\nParam w2(0);\nParam d2(1);\nDelay dl2(8192);\nDelay dl22(8192);\nHistory lp22(0);\nHistory sh22(0);\nHistory cur2(68);\nHistory last2(68);\nHistory st2(68);\nHistory tot2(1);\nHistory left2(0);\nHistory lastk2(0);\nHistory wait2(-1);\nHistory burst2(0);\nHistory pol2(1);\nHistory vel2(0);\nHistory env2(1);\nHistory lp2(0);\nHistory exlp2(0);\nHistory lastd2(1);\nHistory blk2(0);\nHistory lasts2(0);\nHistory symlp2(0);\nHistory symhp2(0);\nHistory sh2(0);\nHistory exlp22(0);\nHistory live2(0);\nHistory hold2(0);\nHistory az2a(0);\nHistory az2b(0);\nHistory az22a(0);\nHistory az22b(0);\nParam x2(1);\nParam t2(0.5);\nHistory xs2(1);\nHistory ts2(0.5);\nHistory tl2(0);\nParam p3(64);\nParam g3(0);\nParam k3(0);\nParam v3(0.8);\nParam w3(0);\nParam d3(1);\nDelay dl3(8192);\nDelay dl23(8192);\nHistory lp23(0);\nHistory sh23(0);\nHistory cur3(64);\nHistory last3(64);\nHistory st3(64);\nHistory tot3(1);\nHistory left3(0);\nHistory lastk3(0);\nHistory wait3(-1);\nHistory burst3(0);\nHistory pol3(1);\nHistory vel3(0);\nHistory env3(1);\nHistory lp3(0);\nHistory exlp3(0);\nHistory lastd3(1);\nHistory blk3(0);\nHistory lasts3(0);\nHistory symlp3(0);\nHistory symhp3(0);\nHistory sh3(0);\nHistory exlp23(0);\nHistory live3(0);\nHistory hold3(0);\nHistory az3a(0);\nHistory az3b(0);\nHistory az23a(0);\nHistory az23b(0);\nParam x3(1);\nParam t3(0.5);\nHistory xs3(1);\nHistory ts3(0.5);\nHistory tl3(0);\nParam p4(59);\nParam g4(0);\nParam k4(0);\nParam v4(0.8);\nParam w4(0);\nParam d4(1);\nDelay dl4(8192);\nDelay dl24(8192);\nHistory lp24(0);\nHistory sh24(0);\nHistory cur4(59);\nHistory last4(59);\nHistory st4(59);\nHistory tot4(1);\nHistory left4(0);\nHistory lastk4(0);\nHistory wait4(-1);\nHistory burst4(0);\nHistory pol4(1);\nHistory vel4(0);\nHistory env4(1);\nHistory lp4(0);\nHistory exlp4(0);\nHistory lastd4(1);\nHistory blk4(0);\nHistory lasts4(0);\nHistory symlp4(0);\nHistory symhp4(0);\nHistory sh4(0);\nHistory exlp24(0);\nHistory live4(0);\nHistory hold4(0);\nHistory az4a(0);\nHistory az4b(0);\nHistory az24a(0);\nHistory az24b(0);\nParam x4(1);\nParam t4(0.5);\nHistory xs4(1);\nHistory ts4(0.5);\nHistory tl4(0);\nParam p5(56);\nParam g5(0);\nParam k5(0);\nParam v5(0.8);\nParam w5(0);\nParam d5(1);\nDelay dl5(8192);\nDelay dl25(8192);\nHistory lp25(0);\nHistory sh25(0);\nHistory cur5(56);\nHistory last5(56);\nHistory st5(56);\nHistory tot5(1);\nHistory left5(0);\nHistory lastk5(0);\nHistory wait5(-1);\nHistory burst5(0);\nHistory pol5(1);\nHistory vel5(0);\nHistory env5(1);\nHistory lp5(0);\nHistory exlp5(0);\nHistory lastd5(1);\nHistory blk5(0);\nHistory lasts5(0);\nHistory symlp5(0);\nHistory symhp5(0);\nHistory sh5(0);\nHistory exlp25(0);\nHistory live5(0);\nHistory hold5(0);\nHistory az5a(0);\nHistory az5b(0);\nHistory az25a(0);\nHistory az25b(0);\nParam x5(1);\nParam t5(0.5);\nHistory xs5(1);\nHistory ts5(0.5);\nHistory tl5(0);\nParam p6(54);\nParam g6(0);\nParam k6(0);\nParam v6(0.8);\nParam w6(0);\nParam d6(1);\nDelay dl6(8192);\nDelay dl26(8192);\nHistory lp26(0);\nHistory sh26(0);\nHistory cur6(54);\nHistory last6(54);\nHistory st6(54);\nHistory tot6(1);\nHistory left6(0);\nHistory lastk6(0);\nHistory wait6(-1);\nHistory burst6(0);\nHistory pol6(1);\nHistory vel6(0);\nHistory env6(1);\nHistory lp6(0);\nHistory exlp6(0);\nHistory lastd6(1);\nHistory blk6(0);\nHistory lasts6(0);\nHistory symlp6(0);\nHistory symhp6(0);\nHistory sh6(0);\nHistory exlp26(0);\nHistory live6(0);\nHistory hold6(0);\nHistory az6a(0);\nHistory az6b(0);\nHistory az26a(0);\nHistory az26b(0);\nParam x6(1);\nParam t6(0.5);\nHistory xs6(1);\nHistory ts6(0.5);\nHistory tl6(0);\nParam p7(52);\nParam g7(0);\nParam k7(0);\nParam v7(0.8);\nParam w7(0);\nParam d7(1);\nDelay dl7(8192);\nDelay dl27(8192);\nHistory lp27(0);\nHistory sh27(0);\nHistory cur7(52);\nHistory last7(52);\nHistory st7(52);\nHistory tot7(1);\nHistory left7(0);\nHistory lastk7(0);\nHistory wait7(-1);\nHistory burst7(0);\nHistory pol7(1);\nHistory vel7(0);\nHistory env7(1);\nHistory lp7(0);\nHistory exlp7(0);\nHistory lastd7(1);\nHistory blk7(0);\nHistory lasts7(0);\nHistory symlp7(0);\nHistory symhp7(0);\nHistory sh7(0);\nHistory exlp27(0);\nHistory live7(0);\nHistory hold7(0);\nHistory az7a(0);\nHistory az7b(0);\nHistory az27a(0);\nHistory az27b(0);\nParam x7(1);\nParam t7(0.5);\nHistory xs7(1);\nHistory ts7(0.5);\nHistory tl7(0);\nParam p8(50);\nParam g8(0);\nParam k8(0);\nParam v8(0.8);\nParam w8(0);\nParam d8(1);\nDelay dl8(8192);\nDelay dl28(8192);\nHistory lp28(0);\nHistory sh28(0);\nHistory cur8(50);\nHistory last8(50);\nHistory st8(50);\nHistory tot8(1);\nHistory left8(0);\nHistory lastk8(0);\nHistory wait8(-1);\nHistory burst8(0);\nHistory pol8(1);\nHistory vel8(0);\nHistory env8(1);\nHistory lp8(0);\nHistory exlp8(0);\nHistory lastd8(1);\nHistory blk8(0);\nHistory lasts8(0);\nHistory symlp8(0);\nHistory symhp8(0);\nHistory sh8(0);\nHistory exlp28(0);\nHistory live8(0);\nHistory hold8(0);\nHistory az8a(0);\nHistory az8b(0);\nHistory az28a(0);\nHistory az28b(0);\nParam x8(1);\nParam t8(0.5);\nHistory xs8(1);\nHistory ts8(0.5);\nHistory tl8(0);\nParam p9(47);\nParam g9(0);\nParam k9(0);\nParam v9(0.8);\nParam w9(0);\nParam d9(1);\nDelay dl9(8192);\nDelay dl29(8192);\nHistory lp29(0);\nHistory sh29(0);\nHistory cur9(47);\nHistory last9(47);\nHistory st9(47);\nHistory tot9(1);\nHistory left9(0);\nHistory lastk9(0);\nHistory wait9(-1);\nHistory burst9(0);\nHistory pol9(1);\nHistory vel9(0);\nHistory env9(1);\nHistory lp9(0);\nHistory exlp9(0);\nHistory lastd9(1);\nHistory blk9(0);\nHistory lasts9(0);\nHistory symlp9(0);\nHistory symhp9(0);\nHistory sh9(0);\nHistory exlp29(0);\nHistory live9(0);\nHistory hold9(0);\nHistory az9a(0);\nHistory az9b(0);\nHistory az29a(0);\nHistory az29b(0);\nParam x9(1);\nParam t9(0.5);\nHistory xs9(1);\nHistory ts9(0.5);\nHistory tl9(0);\nParam amp(1);\nHistory symsum(0);\nHistory puxl1(0);\nHistory puxl2(0);\nHistory puyl1(0);\nHistory puyl2(0);\nHistory puxr1(0);\nHistory puxr2(0);\nHistory puyr1(0);\nHistory puyr2(0);\nParam reverb(30);\nParam volume(0);\nParam volpedal(1);\nParam human(0);\nHistory volsm(1);\nHistory revsm(0.3);\nHistory rdenv(0);\nHistory dcxl(0);\nHistory dcyl(0);\nHistory dcxr(0);\nHistory dcyr(0);\nDelay rvdl(8192);\nHistory rvlfol(0);\nHistory rvlpl(0);\nHistory rvhpl(0);\nDelay rval0(8192);\nDelay rval1(8192);\nDelay rval2(8192);\nDelay rval3(8192);\nDelay rval4(8192);\nDelay rval5(8192);\nDelay rvdr(8192);\nHistory rvlfor(0);\nHistory rvlpr(0);\nHistory rvhpr(0);\nDelay rvar0(8192);\nDelay rvar1(8192);\nDelay rvar2(8192);\nDelay rvar3(8192);\nDelay rvar4(8192);\nDelay rvar5(8192);\nHistory aq0lx1(0);\nHistory aq0lx2(0);\nHistory aq0ly1(0);\nHistory aq0ly2(0);\nHistory aq0rx1(0);\nHistory aq0rx2(0);\nHistory aq0ry1(0);\nHistory aq0ry2(0);\nHistory aq1lx1(0);\nHistory aq1lx2(0);\nHistory aq1ly1(0);\nHistory aq1ly2(0);\nHistory aq1rx1(0);\nHistory aq1rx2(0);\nHistory aq1ry1(0);\nHistory aq1ry2(0);\nHistory aq2lx1(0);\nHistory aq2lx2(0);\nHistory aq2ly1(0);\nHistory aq2ly2(0);\nHistory aq2rx1(0);\nHistory aq2rx2(0);\nHistory aq2ry1(0);\nHistory aq2ry2(0);\nHistory aq3lx1(0);\nHistory aq3lx2(0);\nHistory aq3ly1(0);\nHistory aq3ly2(0);\nHistory aq3rx1(0);\nHistory aq3rx2(0);\nHistory aq3ry1(0);\nHistory aq3ry2(0);\nsr = samplerate;\nn = 0; f = 0; per = 0; omega = 0; look = 0; x = 0; y = 0; yd = 0; s = 0; sy = 0; plucked = 0; L = 0; R = 0; pkr = 0; pkn = 0; pkx = 0; pkr2 = 0; pkn2 = 0; pkx2 = 0; symacc = 0; othersum = 0; look2 = 0; y2 = 0; yd2 = 0; gl = 0; tb = 0; b = 0; shg = 0; sha = 0; dr = 0; di = 0; dd = 0; hr = 0; hi = 0; u = 0; go = 0; ib = 0; tk = 0; ak = 0; yl = 0; u2 = 0;\nblkall = blockall != lastba; lastba = blockall;\nvcnt = vcnt - 1;\nif (human > 0 && vcnt <= 0) { vtr = noise(); vtd = noise(); vcnt = 0.8 * sr; }\nvr = vr + 2.5 / sr * (vtr - vr); vd = vd + 2.5 / sr * (vtd - vd);\nvibph = wrap(vibph + 3.9 * (1 + 0.1 * human * vr) / sr, 0, 1);\nvibenv = min(1, vibenv + 1 / (0.7 * sr));\nvibamt = sin(vibph * twopi) * vib * 0.3 * max(0, vibenv) * (1 + 0.2 * human * vd);\ntb = exp2((60 - tone) / 15);\npickc = 0.15 + 0.008 * tone;\nswelling = swell > 1;\nswinc = 1 / max(1, swell * sr / 1000);\n\n// string 0\nif (p0 != last0) { n = max(1, g0 * sr / 1000); st0 = cur0; tot0 = n; left0 = n; last0 = p0; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left0 > 0) { left0 = left0 - 1; cur0 = st0 + (last0 - st0) * (0.5 * (1 - left0 / tot0) + 0.25 * (1 - cos(pi * (1 - left0 / tot0)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts0) * 0.1111;\nsymlp0 = symlp0 + 0.3 * (othersum - symlp0);\nsymhp0 = symhp0 + 0.01 * (symlp0 - symhp0);\ncoup0 = symlp0 - symhp0;\nf = mtof(cur0 + vibamt + 0.015);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d0 != lastd0) { lastd0 = d0; blk0 = d0 > 0 ? 0.4 * sr : 0; if (d0 > 0) { live0 = 0; } }\nif (blkall > 0 && d0 > 0) { blk0 = 0.4 * sr; live0 = 0; }\nblk0 = max(0, blk0 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 9.628653623593873e-09 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k0 != lastk0) { lastk0 = k0; wait0 = w0 * sr / 1000; }\ngo = 0;\nif (wait0 >= 0) {\n    wait0 = wait0 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait0 < 0) { if (human > 0 && live0 > 0) { hold0 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold0 > 0) { hold0 = hold0 - 1; if (hold0 <= 0) { go = 1; } }\nif (go > 0) { burst0 = per; vel0 = v0; pol0 = noise() < 0 ? -1 : 1; env0 = swelling > 0 ? 0 : 1; plucked = 1; live0 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive0 = max(0, live0 - 1);\nx = 0;\npkr = clamp(0.000540549 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst0 > 0) {\n    pkx = ((pol0 * (burst0 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel0 * 0.32;\n    pkx2 = ((pol0 * (burst0 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel0 * 0.32;\n    burst0 = burst0 - 1;\n}\nexlp0 = exlp0 + pickc * vel0 * (pkx - exlp0);\nx = exlp0;\nexlp20 = exlp20 + pickc * vel0 * (pkx2 - exlp20);\ny = dl0.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl0.read(look + 1 + 0.000193053 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 1.000173302);                          // second polarization, a fraction of a cent away\ny2 = dl20.read(look2 + 1, interp=\"cubic\");\nyd2 = dl20.read(look2 + 1 + 0.000193053 * sr, interp=\"cubic\");\nlp0 = (1 - b) * y + b * lp0;\nsh0 = (1 - sha) * lp0 + sha * sh0;\nu = shg * lp0 + (1 - shg) * sh0;\nyl = ak * u + az0a; az0a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az0b; az0b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk0 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold0 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl0.write(clamp((u + (blk0 > 0 ? 0 : coup0 * 0.008)) * gl + x, -4, 4));\nlp20 = (1 - b) * y2 + b * lp20;\nsh20 = (1 - sha) * lp20 + sha * sh20;\nu2 = shg * lp20 + (1 - shg) * sh20;\nyl = ak * u2 + az20a; az20a = u2 - ak * yl;\nu2 = ak * yl + az20b; az20b = yl - ak * u2;\ndl20.write(clamp(u2 * gl + 0.5 * exlp20, -4, 4));\nenv0 = swelling > 0 ? min(1, env0 + swinc) : 1;\nsy = y * env0 * env0 * xs0;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env0 * env0;      // what the pickup hears (both planes)\nxs0 = xs0 + 0.002 * (x0 - xs0); ts0 = ts0 + 0.002 * (t0 - ts0);\ntl0 = tl0 + 0.15 * (s - tl0);\ns = (tl0 + (s - tl0) * exp2(ts0 * 3 - 1.5)) * xs0;\nL = L + s * 0.309;\nR = R + s * 0.9511;\nlasts0 = sy;\nsymacc = symacc + sy;\n\n\n// string 1\nif (p1 != last1) { n = max(1, g1 * sr / 1000); st1 = cur1; tot1 = n; left1 = n; last1 = p1; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left1 > 0) { left1 = left1 - 1; cur1 = st1 + (last1 - st1) * (0.5 * (1 - left1 / tot1) + 0.25 * (1 - cos(pi * (1 - left1 / tot1)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts1) * 0.1111;\nsymlp1 = symlp1 + 0.3 * (othersum - symlp1);\nsymhp1 = symhp1 + 0.01 * (symlp1 - symhp1);\ncoup1 = symlp1 - symhp1;\nf = mtof(cur1 + vibamt + -0.01);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d1 != lastd1) { lastd1 = d1; blk1 = d1 > 0 ? 0.4 * sr : 0; if (d1 > 0) { live1 = 0; } }\nif (blkall > 0 && d1 > 0) { blk1 = 0.4 * sr; live1 = 0; }\nblk1 = max(0, blk1 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 2.2399876545624302e-08 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k1 != lastk1) { lastk1 = k1; wait1 = w1 * sr / 1000; }\ngo = 0;\nif (wait1 >= 0) {\n    wait1 = wait1 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait1 < 0) { if (human > 0 && live1 > 0) { hold1 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold1 > 0) { hold1 = hold1 - 1; if (hold1 <= 0) { go = 1; } }\nif (go > 0) { burst1 = per; vel1 = v1; pol1 = noise() < 0 ? -1 : 1; env1 = swelling > 0 ? 0 : 1; plucked = 1; live1 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive1 = max(0, live1 - 1);\nx = 0;\npkr = clamp(0.000642824 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst1 > 0) {\n    pkx = ((pol1 * (burst1 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel1 * 0.32;\n    pkx2 = ((pol1 * (burst1 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel1 * 0.32;\n    burst1 = burst1 - 1;\n}\nexlp1 = exlp1 + pickc * vel1 * (pkx - exlp1);\nx = exlp1;\nexlp21 = exlp21 + pickc * vel1 * (pkx2 - exlp21);\ny = dl1.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl1.read(look + 1 + 0.00022958 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 0.99986138);                          // second polarization, a fraction of a cent away\ny2 = dl21.read(look2 + 1, interp=\"cubic\");\nyd2 = dl21.read(look2 + 1 + 0.00022958 * sr, interp=\"cubic\");\nlp1 = (1 - b) * y + b * lp1;\nsh1 = (1 - sha) * lp1 + sha * sh1;\nu = shg * lp1 + (1 - shg) * sh1;\nyl = ak * u + az1a; az1a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az1b; az1b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk1 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold1 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl1.write(clamp((u + (blk1 > 0 ? 0 : coup1 * 0.008)) * gl + x, -4, 4));\nlp21 = (1 - b) * y2 + b * lp21;\nsh21 = (1 - sha) * lp21 + sha * sh21;\nu2 = shg * lp21 + (1 - shg) * sh21;\nyl = ak * u2 + az21a; az21a = u2 - ak * yl;\nu2 = ak * yl + az21b; az21b = yl - ak * u2;\ndl21.write(clamp(u2 * gl + 0.5 * exlp21, -4, 4));\nenv1 = swelling > 0 ? min(1, env1 + swinc) : 1;\nsy = y * env1 * env1 * xs1;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env1 * env1;      // what the pickup hears (both planes)\nxs1 = xs1 + 0.002 * (x1 - xs1); ts1 = ts1 + 0.002 * (t1 - ts1);\ntl1 = tl1 + 0.15 * (s - tl1);\ns = (tl1 + (s - tl1) * exp2(ts1 * 3 - 1.5)) * xs1;\nL = L + s * 0.4067;\nR = R + s * 0.9135;\nlasts1 = sy;\nsymacc = symacc + sy;\n\n\n// string 2\nif (p2 != last2) { n = max(1, g2 * sr / 1000); st2 = cur2; tot2 = n; left2 = n; last2 = p2; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left2 > 0) { left2 = left2 - 1; cur2 = st2 + (last2 - st2) * (0.5 * (1 - left2 / tot2) + 0.25 * (1 - cos(pi * (1 - left2 / tot2)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts2) * 0.1111;\nsymlp2 = symlp2 + 0.3 * (othersum - symlp2);\nsymhp2 = symhp2 + 0.01 * (symlp2 - symhp2);\ncoup2 = symlp2 - symhp2;\nf = mtof(cur2 + vibamt + 0.005);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d2 != lastd2) { lastd2 = d2; blk2 = d2 > 0 ? 0.4 * sr : 0; if (d2 > 0) { live2 = 0; } }\nif (blkall > 0 && d2 > 0) { blk2 = 0.4 * sr; live2 = 0; }\nblk2 = max(0, blk2 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 1.1047935619348714e-08 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k2 != lastk2) { lastk2 = k2; wait2 = w2 * sr / 1000; }\ngo = 0;\nif (wait2 >= 0) {\n    wait2 = wait2 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait2 < 0) { if (human > 0 && live2 > 0) { hold2 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold2 > 0) { hold2 = hold2 - 1; if (hold2 <= 0) { go = 1; } }\nif (go > 0) { burst2 = per; vel2 = v2; pol2 = noise() < 0 ? -1 : 1; env2 = swelling > 0 ? 0 : 1; plucked = 1; live2 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive2 = max(0, live2 - 1);\nx = 0;\npkr = clamp(0.000481574 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst2 > 0) {\n    pkx = ((pol2 * (burst2 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel2 * 0.32;\n    pkx2 = ((pol2 * (burst2 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel2 * 0.32;\n    burst2 = burst2 - 1;\n}\nexlp2 = exlp2 + pickc * vel2 * (pkx - exlp2);\nx = exlp2;\nexlp22 = exlp22 + pickc * vel2 * (pkx2 - exlp22);\ny = dl2.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl2.read(look + 1 + 0.000171991 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 1.000207966);                          // second polarization, a fraction of a cent away\ny2 = dl22.read(look2 + 1, interp=\"cubic\");\nyd2 = dl22.read(look2 + 1 + 0.000171991 * sr, interp=\"cubic\");\nlp2 = (1 - b) * y + b * lp2;\nsh2 = (1 - sha) * lp2 + sha * sh2;\nu = shg * lp2 + (1 - shg) * sh2;\nyl = ak * u + az2a; az2a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az2b; az2b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk2 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold2 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl2.write(clamp((u + (blk2 > 0 ? 0 : coup2 * 0.008)) * gl + x, -4, 4));\nlp22 = (1 - b) * y2 + b * lp22;\nsh22 = (1 - sha) * lp22 + sha * sh22;\nu2 = shg * lp22 + (1 - shg) * sh22;\nyl = ak * u2 + az22a; az22a = u2 - ak * yl;\nu2 = ak * yl + az22b; az22b = yl - ak * u2;\ndl22.write(clamp(u2 * gl + 0.5 * exlp22, -4, 4));\nenv2 = swelling > 0 ? min(1, env2 + swinc) : 1;\nsy = y * env2 * env2 * xs2;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env2 * env2;      // what the pickup hears (both planes)\nxs2 = xs2 + 0.002 * (x2 - xs2); ts2 = ts2 + 0.002 * (t2 - ts2);\ntl2 = tl2 + 0.15 * (s - tl2);\ns = (tl2 + (s - tl2) * exp2(ts2 * 3 - 1.5)) * xs2;\nL = L + s * 0.5;\nR = R + s * 0.866;\nlasts2 = sy;\nsymacc = symacc + sy;\n\n\n// string 3\nif (p3 != last3) { n = max(1, g3 * sr / 1000); st3 = cur3; tot3 = n; left3 = n; last3 = p3; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left3 > 0) { left3 = left3 - 1; cur3 = st3 + (last3 - st3) * (0.5 * (1 - left3 / tot3) + 0.25 * (1 - cos(pi * (1 - left3 / tot3)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts3) * 0.1111;\nsymlp3 = symlp3 + 0.3 * (othersum - symlp3);\nsymhp3 = symhp3 + 0.01 * (symlp3 - symhp3);\ncoup3 = symlp3 - symhp3;\nf = mtof(cur3 + vibamt + -0.015);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d3 != lastd3) { lastd3 = d3; blk3 = d3 > 0 ? 0.4 * sr : 0; if (d3 > 0) { live3 = 0; } }\nif (blkall > 0 && d3 > 0) { blk3 = 0.4 * sr; live3 = 0; }\nblk3 = max(0, blk3 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 1.70498048786939e-08 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k3 != lastk3) { lastk3 = k3; wait3 = w3 * sr / 1000; }\ngo = 0;\nif (wait3 >= 0) {\n    wait3 = wait3 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait3 < 0) { if (human > 0 && live3 > 0) { hold3 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold3 > 0) { hold3 = hold3 - 1; if (hold3 <= 0) { go = 1; } }\nif (go > 0) { burst3 = per; vel3 = v3; pol3 = noise() < 0 ? -1 : 1; env3 = swelling > 0 ? 0 : 1; plucked = 1; live3 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive3 = max(0, live3 - 1);\nx = 0;\npkr = clamp(0.000606745 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst3 > 0) {\n    pkx = ((pol3 * (burst3 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel3 * 0.32;\n    pkx2 = ((pol3 * (burst3 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel3 * 0.32;\n    burst3 = burst3 - 1;\n}\nexlp3 = exlp3 + pickc * vel3 * (pkx - exlp3);\nx = exlp3;\nexlp23 = exlp23 + pickc * vel3 * (pkx2 - exlp23);\ny = dl3.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl3.read(look + 1 + 0.000216695 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 0.999826728);                          // second polarization, a fraction of a cent away\ny2 = dl23.read(look2 + 1, interp=\"cubic\");\nyd2 = dl23.read(look2 + 1 + 0.000216695 * sr, interp=\"cubic\");\nlp3 = (1 - b) * y + b * lp3;\nsh3 = (1 - sha) * lp3 + sha * sh3;\nu = shg * lp3 + (1 - shg) * sh3;\nyl = ak * u + az3a; az3a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az3b; az3b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk3 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold3 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl3.write(clamp((u + (blk3 > 0 ? 0 : coup3 * 0.008)) * gl + x, -4, 4));\nlp23 = (1 - b) * y2 + b * lp23;\nsh23 = (1 - sha) * lp23 + sha * sh23;\nu2 = shg * lp23 + (1 - shg) * sh23;\nyl = ak * u2 + az23a; az23a = u2 - ak * yl;\nu2 = ak * yl + az23b; az23b = yl - ak * u2;\ndl23.write(clamp(u2 * gl + 0.5 * exlp23, -4, 4));\nenv3 = swelling > 0 ? min(1, env3 + swinc) : 1;\nsy = y * env3 * env3 * xs3;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env3 * env3;      // what the pickup hears (both planes)\nxs3 = xs3 + 0.002 * (x3 - xs3); ts3 = ts3 + 0.002 * (t3 - ts3);\ntl3 = tl3 + 0.15 * (s - tl3);\ns = (tl3 + (s - tl3) * exp2(ts3 * 3 - 1.5)) * xs3;\nL = L + s * 0.5878;\nR = R + s * 0.809;\nlasts3 = sy;\nsymacc = symacc + sy;\n\n\n// string 4\nif (p4 != last4) { n = max(1, g4 * sr / 1000); st4 = cur4; tot4 = n; left4 = n; last4 = p4; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left4 > 0) { left4 = left4 - 1; cur4 = st4 + (last4 - st4) * (0.5 * (1 - left4 / tot4) + 0.25 * (1 - cos(pi * (1 - left4 / tot4)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts4) * 0.1111;\nsymlp4 = symlp4 + 0.3 * (othersum - symlp4);\nsymhp4 = symhp4 + 0.01 * (symlp4 - symhp4);\ncoup4 = symlp4 - symhp4;\nf = mtof(cur4 + vibamt + 0.01);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d4 != lastd4) { lastd4 = d4; blk4 = d4 > 0 ? 0.4 * sr : 0; if (d4 > 0) { live4 = 0; } }\nif (blkall > 0 && d4 > 0) { blk4 = 0.4 * sr; live4 = 0; }\nblk4 = max(0, blk4 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 5.0412786812596466e-08 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k4 != lastk4) { lastk4 = k4; wait4 = w4 * sr / 1000; }\ngo = 0;\nif (wait4 >= 0) {\n    wait4 = wait4 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait4 < 0) { if (human > 0 && live4 > 0) { hold4 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold4 > 0) { hold4 = hold4 - 1; if (hold4 <= 0) { go = 1; } }\nif (go > 0) { burst4 = per; vel4 = v4; pol4 = noise() < 0 ? -1 : 1; env4 = swelling > 0 ? 0 : 1; plucked = 1; live4 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive4 = max(0, live4 - 1);\nx = 0;\npkr = clamp(0.000809908 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst4 > 0) {\n    pkx = ((pol4 * (burst4 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel4 * 0.32;\n    pkx2 = ((pol4 * (burst4 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel4 * 0.32;\n    burst4 = burst4 - 1;\n}\nexlp4 = exlp4 + pickc * vel4 * (pkx - exlp4);\nx = exlp4;\nexlp24 = exlp24 + pickc * vel4 * (pkx2 - exlp24);\ny = dl4.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl4.read(look + 1 + 0.000289253 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 1.00015597);                          // second polarization, a fraction of a cent away\ny2 = dl24.read(look2 + 1, interp=\"cubic\");\nyd2 = dl24.read(look2 + 1 + 0.000289253 * sr, interp=\"cubic\");\nlp4 = (1 - b) * y + b * lp4;\nsh4 = (1 - sha) * lp4 + sha * sh4;\nu = shg * lp4 + (1 - shg) * sh4;\nyl = ak * u + az4a; az4a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az4b; az4b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk4 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold4 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl4.write(clamp((u + (blk4 > 0 ? 0 : coup4 * 0.008)) * gl + x, -4, 4));\nlp24 = (1 - b) * y2 + b * lp24;\nsh24 = (1 - sha) * lp24 + sha * sh24;\nu2 = shg * lp24 + (1 - shg) * sh24;\nyl = ak * u2 + az24a; az24a = u2 - ak * yl;\nu2 = ak * yl + az24b; az24b = yl - ak * u2;\ndl24.write(clamp(u2 * gl + 0.5 * exlp24, -4, 4));\nenv4 = swelling > 0 ? min(1, env4 + swinc) : 1;\nsy = y * env4 * env4 * xs4;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env4 * env4;      // what the pickup hears (both planes)\nxs4 = xs4 + 0.002 * (x4 - xs4); ts4 = ts4 + 0.002 * (t4 - ts4);\ntl4 = tl4 + 0.15 * (s - tl4);\ns = (tl4 + (s - tl4) * exp2(ts4 * 3 - 1.5)) * xs4;\nL = L + s * 0.6691;\nR = R + s * 0.7431;\nlasts4 = sy;\nsymacc = symacc + sy;\n\n\n// string 5\nif (p5 != last5) { n = max(1, g5 * sr / 1000); st5 = cur5; tot5 = n; left5 = n; last5 = p5; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left5 > 0) { left5 = left5 - 1; cur5 = st5 + (last5 - st5) * (0.5 * (1 - left5 / tot5) + 0.25 * (1 - cos(pi * (1 - left5 / tot5)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts5) * 0.1111;\nsymlp5 = symlp5 + 0.3 * (othersum - symlp5);\nsymhp5 = symhp5 + 0.01 * (symlp5 - symhp5);\ncoup5 = symlp5 - symhp5;\nf = mtof(cur5 + vibamt + -0.005);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d5 != lastd5) { lastd5 = d5; blk5 = d5 > 0 ? 0.4 * sr : 0; if (d5 > 0) { live5 = 0; } }\nif (blkall > 0 && d5 > 0) { blk5 = 0.4 * sr; live5 = 0; }\nblk5 = max(0, blk5 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 1.9236554535125602e-07 * sr * sr * sr * pow(f, -1.7);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k5 != lastk5) { lastk5 = k5; wait5 = w5 * sr / 1000; }\ngo = 0;\nif (wait5 >= 0) {\n    wait5 = wait5 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait5 < 0) { if (human > 0 && live5 > 0) { hold5 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold5 > 0) { hold5 = hold5 - 1; if (hold5 <= 0) { go = 1; } }\nif (go > 0) { burst5 = per; vel5 = v5; pol5 = noise() < 0 ? -1 : 1; env5 = swelling > 0 ? 0 : 1; plucked = 1; live5 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive5 = max(0, live5 - 1);\nx = 0;\npkr = clamp(0.000963148 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst5 > 0) {\n    pkx = ((pol5 * (burst5 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel5 * 0.32;\n    pkx2 = ((pol5 * (burst5 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel5 * 0.32;\n    burst5 = burst5 - 1;\n}\nexlp5 = exlp5 + pickc * vel5 * (pkx - exlp5);\nx = exlp5;\nexlp25 = exlp25 + pickc * vel5 * (pkx2 - exlp25);\ny = dl5.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl5.read(look + 1 + 0.000343982 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 0.999809403);                          // second polarization, a fraction of a cent away\ny2 = dl25.read(look2 + 1, interp=\"cubic\");\nyd2 = dl25.read(look2 + 1 + 0.000343982 * sr, interp=\"cubic\");\nlp5 = (1 - b) * y + b * lp5;\nsh5 = (1 - sha) * lp5 + sha * sh5;\nu = shg * lp5 + (1 - shg) * sh5;\nyl = ak * u + az5a; az5a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az5b; az5b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk5 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold5 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl5.write(clamp((u + (blk5 > 0 ? 0 : coup5 * 0.008)) * gl + x, -4, 4));\nlp25 = (1 - b) * y2 + b * lp25;\nsh25 = (1 - sha) * lp25 + sha * sh25;\nu2 = shg * lp25 + (1 - shg) * sh25;\nyl = ak * u2 + az25a; az25a = u2 - ak * yl;\nu2 = ak * yl + az25b; az25b = yl - ak * u2;\ndl25.write(clamp(u2 * gl + 0.5 * exlp25, -4, 4));\nenv5 = swelling > 0 ? min(1, env5 + swinc) : 1;\nsy = y * env5 * env5 * xs5;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env5 * env5;      // what the pickup hears (both planes)\nxs5 = xs5 + 0.002 * (x5 - xs5); ts5 = ts5 + 0.002 * (t5 - ts5);\ntl5 = tl5 + 0.15 * (s - tl5);\ns = (tl5 + (s - tl5) * exp2(ts5 * 3 - 1.5)) * xs5;\nL = L + s * 0.7431;\nR = R + s * 0.6691;\nlasts5 = sy;\nsymacc = symacc + sy;\n\n\n// string 6\nif (p6 != last6) { n = max(1, g6 * sr / 1000); st6 = cur6; tot6 = n; left6 = n; last6 = p6; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left6 > 0) { left6 = left6 - 1; cur6 = st6 + (last6 - st6) * (0.5 * (1 - left6 / tot6) + 0.25 * (1 - cos(pi * (1 - left6 / tot6)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts6) * 0.1111;\nsymlp6 = symlp6 + 0.3 * (othersum - symlp6);\nsymhp6 = symhp6 + 0.01 * (symlp6 - symhp6);\ncoup6 = symlp6 - symhp6;\nf = mtof(cur6 + vibamt + 0.015);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d6 != lastd6) { lastd6 = d6; blk6 = d6 > 0 ? 0.4 * sr : 0; if (d6 > 0) { live6 = 0; } }\nif (blkall > 0 && d6 > 0) { blk6 = 0.4 * sr; live6 = 0; }\nblk6 = max(0, blk6 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 2.1621947545504022e-07 * sr * sr * sr * pow(f, -2);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k6 != lastk6) { lastk6 = k6; wait6 = w6 * sr / 1000; }\ngo = 0;\nif (wait6 >= 0) {\n    wait6 = wait6 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait6 < 0) { if (human > 0 && live6 > 0) { hold6 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold6 > 0) { hold6 = hold6 - 1; if (hold6 <= 0) { go = 1; } }\nif (go > 0) { burst6 = per; vel6 = v6; pol6 = noise() < 0 ? -1 : 1; env6 = swelling > 0 ? 0 : 1; plucked = 1; live6 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive6 = max(0, live6 - 1);\nx = 0;\npkr = clamp(0.001081097 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst6 > 0) {\n    pkx = ((pol6 * (burst6 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel6 * 0.32;\n    pkx2 = ((pol6 * (burst6 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel6 * 0.32;\n    burst6 = burst6 - 1;\n}\nexlp6 = exlp6 + pickc * vel6 * (pkx - exlp6);\nx = exlp6;\nexlp26 = exlp26 + pickc * vel6 * (pkx2 - exlp26);\ny = dl6.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl6.read(look + 1 + 0.000386106 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 1.000173302);                          // second polarization, a fraction of a cent away\ny2 = dl26.read(look2 + 1, interp=\"cubic\");\nyd2 = dl26.read(look2 + 1 + 0.000386106 * sr, interp=\"cubic\");\nlp6 = (1 - b) * y + b * lp6;\nsh6 = (1 - sha) * lp6 + sha * sh6;\nu = shg * lp6 + (1 - shg) * sh6;\nyl = ak * u + az6a; az6a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az6b; az6b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk6 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold6 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl6.write(clamp((u + (blk6 > 0 ? 0 : coup6 * 0.008)) * gl + x, -4, 4));\nlp26 = (1 - b) * y2 + b * lp26;\nsh26 = (1 - sha) * lp26 + sha * sh26;\nu2 = shg * lp26 + (1 - shg) * sh26;\nyl = ak * u2 + az26a; az26a = u2 - ak * yl;\nu2 = ak * yl + az26b; az26b = yl - ak * u2;\ndl26.write(clamp(u2 * gl + 0.5 * exlp26, -4, 4));\nenv6 = swelling > 0 ? min(1, env6 + swinc) : 1;\nsy = y * env6 * env6 * xs6;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env6 * env6;      // what the pickup hears (both planes)\nxs6 = xs6 + 0.002 * (x6 - xs6); ts6 = ts6 + 0.002 * (t6 - ts6);\ntl6 = tl6 + 0.15 * (s - tl6);\ns = (tl6 + (s - tl6) * exp2(ts6 * 3 - 1.5)) * xs6;\nL = L + s * 0.809;\nR = R + s * 0.5878;\nlasts6 = sy;\nsymacc = symacc + sy;\n\n\n// string 7\nif (p7 != last7) { n = max(1, g7 * sr / 1000); st7 = cur7; tot7 = n; left7 = n; last7 = p7; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left7 > 0) { left7 = left7 - 1; cur7 = st7 + (last7 - st7) * (0.5 * (1 - left7 / tot7) + 0.25 * (1 - cos(pi * (1 - left7 / tot7)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts7) * 0.1111;\nsymlp7 = symlp7 + 0.3 * (othersum - symlp7);\nsymhp7 = symhp7 + 0.01 * (symlp7 - symhp7);\ncoup7 = symlp7 - symhp7;\nf = mtof(cur7 + vibamt + -0.01);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d7 != lastd7) { lastd7 = d7; blk7 = d7 > 0 ? 0.4 * sr : 0; if (d7 > 0) { live7 = 0; } }\nif (blkall > 0 && d7 > 0) { blk7 = 0.4 * sr; live7 = 0; }\nblk7 = max(0, blk7 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 3.0944014801214434e-07 * sr * sr * sr * pow(f, -2);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k7 != lastk7) { lastk7 = k7; wait7 = w7 * sr / 1000; }\ngo = 0;\nif (wait7 >= 0) {\n    wait7 = wait7 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait7 < 0) { if (human > 0 && live7 > 0) { hold7 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold7 > 0) { hold7 = hold7 - 1; if (hold7 <= 0) { go = 1; } }\nif (go > 0) { burst7 = per; vel7 = v7; pol7 = noise() < 0 ? -1 : 1; env7 = swelling > 0 ? 0 : 1; plucked = 1; live7 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive7 = max(0, live7 - 1);\nx = 0;\npkr = clamp(0.001213491 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst7 > 0) {\n    pkx = ((pol7 * (burst7 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel7 * 0.32;\n    pkx2 = ((pol7 * (burst7 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel7 * 0.32;\n    burst7 = burst7 - 1;\n}\nexlp7 = exlp7 + pickc * vel7 * (pkx - exlp7);\nx = exlp7;\nexlp27 = exlp27 + pickc * vel7 * (pkx2 - exlp27);\ny = dl7.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl7.read(look + 1 + 0.00043339 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 0.999844054);                          // second polarization, a fraction of a cent away\ny2 = dl27.read(look2 + 1, interp=\"cubic\");\nyd2 = dl27.read(look2 + 1 + 0.00043339 * sr, interp=\"cubic\");\nlp7 = (1 - b) * y + b * lp7;\nsh7 = (1 - sha) * lp7 + sha * sh7;\nu = shg * lp7 + (1 - shg) * sh7;\nyl = ak * u + az7a; az7a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az7b; az7b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk7 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold7 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl7.write(clamp((u + (blk7 > 0 ? 0 : coup7 * 0.008)) * gl + x, -4, 4));\nlp27 = (1 - b) * y2 + b * lp27;\nsh27 = (1 - sha) * lp27 + sha * sh27;\nu2 = shg * lp27 + (1 - shg) * sh27;\nyl = ak * u2 + az27a; az27a = u2 - ak * yl;\nu2 = ak * yl + az27b; az27b = yl - ak * u2;\ndl27.write(clamp(u2 * gl + 0.5 * exlp27, -4, 4));\nenv7 = swelling > 0 ? min(1, env7 + swinc) : 1;\nsy = y * env7 * env7 * xs7;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env7 * env7;      // what the pickup hears (both planes)\nxs7 = xs7 + 0.002 * (x7 - xs7); ts7 = ts7 + 0.002 * (t7 - ts7);\ntl7 = tl7 + 0.15 * (s - tl7);\ns = (tl7 + (s - tl7) * exp2(ts7 * 3 - 1.5)) * xs7;\nL = L + s * 0.866;\nR = R + s * 0.5;\nlasts7 = sy;\nsymacc = symacc + sy;\n\n\n// string 8\nif (p8 != last8) { n = max(1, g8 * sr / 1000); st8 = cur8; tot8 = n; left8 = n; last8 = p8; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left8 > 0) { left8 = left8 - 1; cur8 = st8 + (last8 - st8) * (0.5 * (1 - left8 / tot8) + 0.25 * (1 - cos(pi * (1 - left8 / tot8)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts8) * 0.1111;\nsymlp8 = symlp8 + 0.3 * (othersum - symlp8);\nsymhp8 = symhp8 + 0.01 * (symlp8 - symhp8);\ncoup8 = symlp8 - symhp8;\nf = mtof(cur8 + vibamt + 0.005);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d8 != lastd8) { lastd8 = d8; blk8 = d8 > 0 ? 0.4 * sr : 0; if (d8 > 0) { live8 = 0; } }\nif (blkall > 0 && d8 > 0) { blk8 = 0.4 * sr; live8 = 0; }\nblk8 = max(0, blk8 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 4.3587114963685277e-07 * sr * sr * sr * pow(f, -2);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k8 != lastk8) { lastk8 = k8; wait8 = w8 * sr / 1000; }\ngo = 0;\nif (wait8 >= 0) {\n    wait8 = wait8 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait8 < 0) { if (human > 0 && live8 > 0) { hold8 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold8 > 0) { hold8 = hold8 - 1; if (hold8 <= 0) { go = 1; } }\nif (go > 0) { burst8 = per; vel8 = v8; pol8 = noise() < 0 ? -1 : 1; env8 = swelling > 0 ? 0 : 1; plucked = 1; live8 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive8 = max(0, live8 - 1);\nx = 0;\npkr = clamp(0.001362097 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst8 > 0) {\n    pkx = ((pol8 * (burst8 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel8 * 0.32;\n    pkx2 = ((pol8 * (burst8 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel8 * 0.32;\n    burst8 = burst8 - 1;\n}\nexlp8 = exlp8 + pickc * vel8 * (pkx - exlp8);\nx = exlp8;\nexlp28 = exlp28 + pickc * vel8 * (pkx2 - exlp28);\ny = dl8.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl8.read(look + 1 + 0.000486463 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 1.000190634);                          // second polarization, a fraction of a cent away\ny2 = dl28.read(look2 + 1, interp=\"cubic\");\nyd2 = dl28.read(look2 + 1 + 0.000486463 * sr, interp=\"cubic\");\nlp8 = (1 - b) * y + b * lp8;\nsh8 = (1 - sha) * lp8 + sha * sh8;\nu = shg * lp8 + (1 - shg) * sh8;\nyl = ak * u + az8a; az8a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az8b; az8b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk8 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold8 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl8.write(clamp((u + (blk8 > 0 ? 0 : coup8 * 0.008)) * gl + x, -4, 4));\nlp28 = (1 - b) * y2 + b * lp28;\nsh28 = (1 - sha) * lp28 + sha * sh28;\nu2 = shg * lp28 + (1 - shg) * sh28;\nyl = ak * u2 + az28a; az28a = u2 - ak * yl;\nu2 = ak * yl + az28b; az28b = yl - ak * u2;\ndl28.write(clamp(u2 * gl + 0.5 * exlp28, -4, 4));\nenv8 = swelling > 0 ? min(1, env8 + swinc) : 1;\nsy = y * env8 * env8 * xs8;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env8 * env8;      // what the pickup hears (both planes)\nxs8 = xs8 + 0.002 * (x8 - xs8); ts8 = ts8 + 0.002 * (t8 - ts8);\ntl8 = tl8 + 0.15 * (s - tl8);\ns = (tl8 + (s - tl8) * exp2(ts8 * 3 - 1.5)) * xs8;\nL = L + s * 0.9135;\nR = R + s * 0.4067;\nlasts8 = sy;\nsymacc = symacc + sy;\n\n\n// string 9\nif (p9 != last9) { n = max(1, g9 * sr / 1000); st9 = cur9; tot9 = n; left9 = n; last9 = p9; }\n// pedal/bar glide: half linear, half raised cosine, so the rod starts and stops smoothly (recordings can't resolve the shape)\nif (left9 > 0) { left9 = left9 - 1; cur9 = st9 + (last9 - st9) * (0.5 * (1 - left9 / tot9) + 0.25 * (1 - cos(pi * (1 - left9 / tot9)))); }\n// sympathetic resonance: the AVERAGE of every OTHER string's previous sample (never itself, so a\n// lone ringing string can't detune/feed itself), lowpassed then DC-blocked. DC-blocking is essential:\n// without it a steady/near-DC component would recirculate through a near-lossless string forever\n// and rail the delay line (verified by ear/measurement, not just caution).\nothersum = (symsum - lasts9) * 0.1111;\nsymlp9 = symlp9 + 0.3 * (othersum - symlp9);\nsymhp9 = symhp9 + 0.01 * (symlp9 - symhp9);\ncoup9 = symlp9 - symhp9;\nf = mtof(cur9 + vibamt + -0.015);\nper = sr / f;\nomega = twopi * f / sr;\n// a damp (d 0\u21921) blocks the string for 0.4 s, then it's open again to ring along sympathetically\nif (d9 != lastd9) { lastd9 = d9; blk9 = d9 > 0 ? 0.4 * sr : 0; if (d9 > 0) { live9 = 0; } }\nif (blkall > 0 && d9 > 0) { blk9 = 0.4 * sr; live9 = 0; }\nblk9 = max(0, blk9 - 1);\nb = min(0.6, 0.01605 * pow(f / 440, -2.259) * tb);\nshg = dbtoa(-26.0 * pow(f / 440, 0.049) / f); sha = exp(-10.0 * omega);    // shelf gain above the corner, corner pole\ndr = 1 - sha * cos(omega); di = sha * sin(omega); dd = dr * dr + di * di;\nhr = shg + (1 - shg) * (1 - sha) * dr / dd; hi = -(1 - shg) * (1 - sha) * di / dd;   // shelf response at f, for tuning\nib = 7.370162122797352e-07 * sr * sr * sr * pow(f, -2);                     // stiffness allpass coefficient for this pitch\ntk = pow(1 + (0.1 + 1.6 * f / sr) * ib, 1 / 3);\nak = (1 - tk) / (1 + tk);\nlook = clamp(per - atan2(b * sin(omega), 1 - b * cos(omega)) / omega + atan2(hi, hr) / omega\n    - 2 * (atan2(sin(omega), ak + cos(omega)) + atan2(-ak * sin(omega), 1 + ak * cos(omega))) / omega, 2, 8190);\nif (k9 != lastk9) { lastk9 = k9; wait9 = w9 * sr / 1000; }\ngo = 0;\nif (wait9 >= 0) {\n    wait9 = wait9 - 1;\n    // human: re-picking a ringing string touches it first (heavy loss for a few ms), then the new burst starts\n    if (wait9 < 0) { if (human > 0 && live9 > 0) { hold9 = 0.008 * sr; } else { go = 1; } }\n}\nif (hold9 > 0) { hold9 = hold9 - 1; if (hold9 <= 0) { go = 1; } }\nif (go > 0) { burst9 = per; vel9 = v9; pol9 = noise() < 0 ? -1 : 1; env9 = swelling > 0 ? 0 : 1; plucked = 1; live9 = sustain * sr / 2000; }   // live: picked less than half the 60 dB time ago (about -30 dB)\nlive9 = max(0, live9 - 1);\nx = 0;\npkr = clamp(0.001619816 * sr / per, 0.1, 0.5);    // the pick point as a fraction of the sounding string (never past the middle)\npkn = pkr * per;                            // samples of the period spent on the \"high\" level\npkx = 0; pkx2 = 0;\npkr2 = clamp(pkr * 1.35, 0.05, 0.5); pkn2 = pkr2 * per;   // second plane's pick point\nif (burst9 > 0) {\n    pkx = ((pol9 * (burst9 <= pkn ? 1 : -pkn / (per - pkn))) * (1 - pkr) / sin(twopi * 0.5 * pkr) + 0.1 * noise()) * vel9 * 0.32;\n    pkx2 = ((pol9 * (burst9 <= pkn2 ? 1 : -pkn2 / (per - pkn2))) * (1 - pkr2) / sin(twopi * 0.5 * pkr2) + 0.1 * noise()) * vel9 * 0.32;\n    burst9 = burst9 - 1;\n}\nexlp9 = exlp9 + pickc * vel9 * (pkx - exlp9);\nx = exlp9;\nexlp29 = exlp29 + pickc * vel9 * (pkx2 - exlp29);\ny = dl9.read(look + 1, interp=\"cubic\");                 // + 1: gen~'s cubic read is one sample short (measured in Max)\nyd = dl9.read(look + 1 + 0.000578506 * sr, interp=\"cubic\");\nlook2 = min(8190, look * 0.999792077);                          // second polarization, a fraction of a cent away\ny2 = dl29.read(look2 + 1, interp=\"cubic\");\nyd2 = dl29.read(look2 + 1 + 0.000578506 * sr, interp=\"cubic\");\nlp9 = (1 - b) * y + b * lp9;\nsh9 = (1 - sha) * lp9 + sha * sh9;\nu = shg * lp9 + (1 - shg) * sh9;\nyl = ak * u + az9a; az9a = u - ak * yl;              // stiffness: the allpass pair sharpens the upper partials\nu = ak * yl + az9b; az9b = yl - ak * u;\n// a palm damp falls 60 dB in 150 ms at 300 Hz, slower on low strings, at most 375 ms (Wavelore palm-damp samples)\ngl = exp(-6.9078 * per / (blk9 > 0 ? 150 * min(2.5, pow(300 / f, 1.5)) * sr / 1000 : sustain * sr / 1000 * pow(421.4 / f, 0.793)));\nif (hold9 > 0) { gl = gl * exp(-287.82 / f); }      // -287.82 = REPICK_DB over REPICK_S, per pass of the loop\ndl9.write(clamp((u + (blk9 > 0 ? 0 : coup9 * 0.008)) * gl + x, -4, 4));\nlp29 = (1 - b) * y2 + b * lp29;\nsh29 = (1 - sha) * lp29 + sha * sh29;\nu2 = shg * lp29 + (1 - shg) * sh29;\nyl = ak * u2 + az29a; az29a = u2 - ak * yl;\nu2 = ak * yl + az29b; az29b = yl - ak * u2;\ndl29.write(clamp(u2 * gl + 0.5 * exlp29, -4, 4));\nenv9 = swelling > 0 ? min(1, env9 + swinc) : 1;\nsy = y * env9 * env9 * xs9;                     // the string itself: feeds the sympathetic bus (strings couple at the bridge, before the pickup)\ns = (y - yd + y2 - yd2) * 0.7245 * env9 * env9;      // what the pickup hears (both planes)\nxs9 = xs9 + 0.002 * (x9 - xs9); ts9 = ts9 + 0.002 * (t9 - ts9);\ntl9 = tl9 + 0.15 * (s - tl9);\ns = (tl9 + (s - tl9) * exp2(ts9 * 3 - 1.5)) * xs9;\nL = L + s * 0.9511;\nR = R + s * 0.309;\nlasts9 = sy;\nsymacc = symacc + sy;\n\nif (plucked > 0) { vibenv = 0; if (human > 0) { vibenv = -0.4286 * (0.5 + 0.5 * noise()); } }\nsymsum = symacc;\npuom = twopi * 1300 / sr;\npual = sin(puom) / (2 * 2.21);\npuc = cos(puom);\npub0 = (1 - puc) / 2; pub1 = 1 - puc;\npua0 = 1 + pual; pua1 = -2 * puc; pua2 = 1 - pual;\npuxl0 = L;\npuyl0 = (pub0 * puxl0 + pub1 * puxl1 + pub0 * puxl2 - pua1 * puyl1 - pua2 * puyl2) / pua0;\npuxl2 = puxl1; puxl1 = puxl0; puyl2 = puyl1; puyl1 = puyl0; L = puyl0;\npuxr0 = R;\npuyr0 = (pub0 * puxr0 + pub1 * puxr1 + pub0 * puxr2 - pua1 * puyr1 - pua2 * puyr2) / pua0;\npuxr2 = puxr1; puxr1 = puxr0; puyr2 = puyr1; puyr1 = puyr0; R = puyr0;\naqw = twopi * 208 / sr; aqa = sin(aqw) / (2 * 0.68); aqc = cos(aqw); aqg = pow(10, 8.2 / 40);\naqb0 = aqg * aqa + 1; aqb1 = -2 * aqc; aqb2 = 1 - aqg * aqa; aqa0 = 1 + aqa / aqg; aqa1 = -2 * aqc; aqa2 = 1 - aqa / aqg;\naqy = (aqb0 * L + aqb1 * aq0lx1 + aqb2 * aq0lx2 - aqa1 * aq0ly1 - aqa2 * aq0ly2) / aqa0;\naq0lx2 = aq0lx1; aq0lx1 = L; aq0ly2 = aq0ly1; aq0ly1 = aqy; L = L + amp * (aqy - L);\naqy = (aqb0 * R + aqb1 * aq0rx1 + aqb2 * aq0rx2 - aqa1 * aq0ry1 - aqa2 * aq0ry2) / aqa0;\naq0rx2 = aq0rx1; aq0rx1 = R; aq0ry2 = aq0ry1; aq0ry1 = aqy; R = R + amp * (aqy - R);\naqw = twopi * 658 / sr; aqa = sin(aqw) / (2 * 0.63); aqc = cos(aqw); aqg = pow(10, -17.5 / 40);\naqb0 = aqg * aqa + 1; aqb1 = -2 * aqc; aqb2 = 1 - aqg * aqa; aqa0 = 1 + aqa / aqg; aqa1 = -2 * aqc; aqa2 = 1 - aqa / aqg;\naqy = (aqb0 * L + aqb1 * aq1lx1 + aqb2 * aq1lx2 - aqa1 * aq1ly1 - aqa2 * aq1ly2) / aqa0;\naq1lx2 = aq1lx1; aq1lx1 = L; aq1ly2 = aq1ly1; aq1ly1 = aqy; L = L + amp * (aqy - L);\naqy = (aqb0 * R + aqb1 * aq1rx1 + aqb2 * aq1rx2 - aqa1 * aq1ry1 - aqa2 * aq1ry2) / aqa0;\naq1rx2 = aq1rx1; aq1rx1 = R; aq1ry2 = aq1ry1; aq1ry1 = aqy; R = R + amp * (aqy - R);\naqw = twopi * 3677 / sr; aqa = sin(aqw) / (2 * 0.84); aqc = cos(aqw); aqg = pow(10, 24.3 / 40);\naqb0 = aqg * aqa + 1; aqb1 = -2 * aqc; aqb2 = 1 - aqg * aqa; aqa0 = 1 + aqa / aqg; aqa1 = -2 * aqc; aqa2 = 1 - aqa / aqg;\naqy = (aqb0 * L + aqb1 * aq2lx1 + aqb2 * aq2lx2 - aqa1 * aq2ly1 - aqa2 * aq2ly2) / aqa0;\naq2lx2 = aq2lx1; aq2lx1 = L; aq2ly2 = aq2ly1; aq2ly1 = aqy; L = L + amp * (aqy - L);\naqy = (aqb0 * R + aqb1 * aq2rx1 + aqb2 * aq2rx2 - aqa1 * aq2ry1 - aqa2 * aq2ry2) / aqa0;\naq2rx2 = aq2rx1; aq2rx1 = R; aq2ry2 = aq2ry1; aq2ry1 = aqy; R = R + amp * (aqy - R);\naqw = twopi * 11519 / sr; aqa = sin(aqw) / (2 * 2.0); aqc = cos(aqw); aqg = pow(10, 0 / 40);\naqb0 = (1 - aqc) / 2; aqb1 = 1 - aqc; aqb2 = aqb0; aqa0 = 1 + aqa; aqa1 = -2 * aqc; aqa2 = 1 - aqa;\naqy = (aqb0 * L + aqb1 * aq3lx1 + aqb2 * aq3lx2 - aqa1 * aq3ly1 - aqa2 * aq3ly2) / aqa0;\naq3lx2 = aq3lx1; aq3lx1 = L; aq3ly2 = aq3ly1; aq3ly1 = aqy; L = L + amp * (aqy - L);\naqy = (aqb0 * R + aqb1 * aq3rx1 + aqb2 * aq3rx2 - aqa1 * aq3ry1 - aqa2 * aq3ry2) / aqa0;\naq3rx2 = aq3rx1; aq3rx1 = R; aq3ry2 = aq3ry1; aq3ry1 = aqy; R = R + amp * (aqy - R);\nL = L * (1 + amp * 0.0351);\nR = R * (1 + amp * 0.0351);\nrdin = max(abs(L), abs(R)) * 0.7;\nrdenv = rdenv + (rdin > rdenv ? 1 : 1 / (1.5 * samplerate)) * (rdin - rdenv);\nrdg = 1 + human * (clamp(pow(0.25 / max(rdenv, 0.001), 0.5), 0.3, 2.512) - 1);\nL = L * rdg; R = R * rdg;\ndryl = tanh(L * 0.7);\ndryr = tanh(R * 0.7);\nrin = (dryl + dryr) * 0.04;\nrevsm = revsm + 0.001 * (reverb * 0.01 - revsm);\nrvlfol = wrap(rvlfol + 0.13 / sr, 0, 1);\nrvlenl = (34.0 + 1.2 * sin(rvlfol * twopi)) * sr / 1000;\nrvloopyl = rvdl.read(rvlenl, interp=\"cubic\");\nrvlpl = rvloopyl * 0.45 + rvlpl * 0.55;\nrvhpl = rvhpl + 0.013 * (rvlpl - rvhpl);\nrvbandl = rvlpl - rvhpl;\nrvyl0 = rval0.read(71 * sr / 44100);\nrvvl0 = rvbandl + rvyl0 * 0.6;\nrval0.write(rvvl0);\nrvapl0 = rvyl0 - 0.6 * rvvl0;\nrvyl1 = rval1.read(97 * sr / 44100);\nrvvl1 = rvapl0 + rvyl1 * 0.6;\nrval1.write(rvvl1);\nrvapl1 = rvyl1 - 0.6 * rvvl1;\nrvyl2 = rval2.read(127 * sr / 44100);\nrvvl2 = rvapl1 + rvyl2 * 0.6;\nrval2.write(rvvl2);\nrvapl2 = rvyl2 - 0.6 * rvvl2;\nrvyl3 = rval3.read(157 * sr / 44100);\nrvvl3 = rvapl2 + rvyl3 * 0.6;\nrval3.write(rvvl3);\nrvapl3 = rvyl3 - 0.6 * rvvl3;\nrvyl4 = rval4.read(191 * sr / 44100);\nrvvl4 = rvapl3 + rvyl4 * 0.6;\nrval4.write(rvvl4);\nrvapl4 = rvyl4 - 0.6 * rvvl4;\nrvyl5 = rval5.read(223 * sr / 44100);\nrvvl5 = rvapl4 + rvyl5 * 0.6;\nrval5.write(rvvl5);\nrvapl5 = rvyl5 - 0.6 * rvvl5;\nrvdl.write(clamp(rin + rvapl5 * 0.85, -4, 4));\nwetl = rvapl5;\nrvlfor = wrap(rvlfor + 0.19 / sr, 0, 1);\nrvlenr = (45.0 + 1.2 * sin(rvlfor * twopi)) * sr / 1000;\nrvloopyr = rvdr.read(rvlenr, interp=\"cubic\");\nrvlpr = rvloopyr * 0.45 + rvlpr * 0.55;\nrvhpr = rvhpr + 0.013 * (rvlpr - rvhpr);\nrvbandr = rvlpr - rvhpr;\nrvyr0 = rvar0.read(94 * sr / 44100);\nrvvr0 = rvbandr + rvyr0 * 0.6;\nrvar0.write(rvvr0);\nrvapr0 = rvyr0 - 0.6 * rvvr0;\nrvyr1 = rvar1.read(120 * sr / 44100);\nrvvr1 = rvapr0 + rvyr1 * 0.6;\nrvar1.write(rvvr1);\nrvapr1 = rvyr1 - 0.6 * rvvr1;\nrvyr2 = rvar2.read(150 * sr / 44100);\nrvvr2 = rvapr1 + rvyr2 * 0.6;\nrvar2.write(rvvr2);\nrvapr2 = rvyr2 - 0.6 * rvvr2;\nrvyr3 = rvar3.read(180 * sr / 44100);\nrvvr3 = rvapr2 + rvyr3 * 0.6;\nrvar3.write(rvvr3);\nrvapr3 = rvyr3 - 0.6 * rvvr3;\nrvyr4 = rvar4.read(214 * sr / 44100);\nrvvr4 = rvapr3 + rvyr4 * 0.6;\nrvar4.write(rvvr4);\nrvapr4 = rvyr4 - 0.6 * rvvr4;\nrvyr5 = rvar5.read(246 * sr / 44100);\nrvvr5 = rvapr4 + rvyr5 * 0.6;\nrvar5.write(rvvr5);\nrvapr5 = rvyr5 - 0.6 * rvvr5;\nrvdr.write(clamp(rin + rvapr5 * 0.85, -4, 4));\nwetr = rvapr5;\nvolsm = volsm + 0.001 * (dbtoa(volume) * volpedal - volsm);\noutl = (dryl + wetl * revsm) * volsm;\noutr = (dryr + wetr * revsm) * volsm;\ndcyl = outl - dcxl + 0.995 * dcyl; dcxl = outl;\ndcyr = outr - dcxr + 0.995 * dcyr; dcxr = outr;\nout1 = tanh(dcyl);\nout2 = tanh(dcyr);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 0,
									"numoutlets": 2,
									"outlettype": [
										"",
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										640.0,
										560.0
									]
								}
							},
							{
								"box": {
									"id": "out1",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										600.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "out2",
									"maxclass": "newobj",
									"text": "out 2",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										620.0,
										600.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"code",
										0
									],
									"destination": [
										"out1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"code",
										1
									],
									"destination": [
										"out2",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "plugout",
					"maxclass": "newobj",
					"text": "plugout~",
					"numinlets": 2,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						20,
						360,
						56,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_A",
					"maxclass": "live.text",
					"varname": "ped_A",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "A Pedal",
					"annotation": "Raises strings 5 and 10 from B to C#. Pressed together with B, it turns the open E chord into A: the classic pedal steel sound. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						938,
						700,
						30,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						42,
						118,
						30,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal A UI",
							"parameter_shortname": "A",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_A",
					"maxclass": "newobj",
					"text": "prepend pedal A",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						938,
						740,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_A_menu",
					"maxclass": "live.menu",
					"varname": "ped_A_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						938,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal A",
							"parameter_shortname": "A",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_A",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						938,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_B",
					"maxclass": "live.text",
					"varname": "ped_B",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "B Pedal",
					"annotation": "Raises strings 3 and 6 from G# to A. Pressed together with A, it turns the open E chord into A: the classic pedal steel sound. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						972,
						700,
						30,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						76,
						118,
						30,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal B UI",
							"parameter_shortname": "B",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_B",
					"maxclass": "newobj",
					"text": "prepend pedal B",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						972,
						740,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_B_menu",
					"maxclass": "live.menu",
					"varname": "ped_B_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						972,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal B",
							"parameter_shortname": "B",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_B",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						972,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_C",
					"maxclass": "live.text",
					"varname": "ped_C",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "C Pedal",
					"annotation": "Raises string 4 from E to F# and string 5 from B to C#. Pressed with B, it turns the E chord into F# minor. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						1006,
						700,
						30,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						110,
						118,
						30,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal C UI",
							"parameter_shortname": "C",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_C",
					"maxclass": "newobj",
					"text": "prepend pedal C",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1006,
						740,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_C_menu",
					"maxclass": "live.menu",
					"varname": "ped_C_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1006,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal C",
							"parameter_shortname": "C",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_C",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1006,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_LKL",
					"maxclass": "live.text",
					"varname": "ped_LKL",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "LKL Knee Lever",
					"annotation": "Left knee lever, pushed left: raises both E strings (4 and 8) a half step to F. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						1050,
						700,
						36,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						154,
						118,
						36,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal LKL UI",
							"parameter_shortname": "LKL",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_LKL",
					"maxclass": "newobj",
					"text": "prepend pedal LKL",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1050,
						740,
						119,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_LKL_menu",
					"maxclass": "live.menu",
					"varname": "ped_LKL_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1050,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal LKL",
							"parameter_shortname": "LKL",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_LKL",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1050,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_LKR",
					"maxclass": "live.text",
					"varname": "ped_LKR",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "LKR Knee Lever",
					"annotation": "Left knee lever, pushed right: lowers both E strings (4 and 8) a half step to D#. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						1090,
						700,
						36,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						194,
						118,
						36,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal LKR UI",
							"parameter_shortname": "LKR",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_LKR",
					"maxclass": "newobj",
					"text": "prepend pedal LKR",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090,
						740,
						119,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_LKR_menu",
					"maxclass": "live.menu",
					"varname": "ped_LKR_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1090,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal LKR",
							"parameter_shortname": "LKR",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_LKR",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_RKL",
					"maxclass": "live.text",
					"varname": "ped_RKL",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "RKL Knee Lever",
					"annotation": "Right knee lever, pushed left: raises both F# strings (1 and 7) a half step to G. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						1130,
						700,
						36,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						234,
						118,
						36,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal RKL UI",
							"parameter_shortname": "RKL",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_RKL",
					"maxclass": "newobj",
					"text": "prepend pedal RKL",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1130,
						740,
						119,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_RKL_menu",
					"maxclass": "live.menu",
					"varname": "ped_RKL_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1130,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal RKL",
							"parameter_shortname": "RKL",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_RKL",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1130,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_RKR",
					"maxclass": "live.text",
					"varname": "ped_RKR",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "",
					"texton": "",
					"annotation_name": "RKR Knee Lever",
					"annotation": "Right knee lever, pushed right: lowers string 2 from D# to D and string 9 from D to C#. Good for bluesy 7th-chord sounds. Click to hold it down, click again to let go. In Chords mode the pedals also press themselves when a chord needs them (outlined = pressed for this chord, solid = latched by you, solid with a white border = latched and this chord uses it).",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activebgoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"focusbordercolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"textoncolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"patching_rect": [
						1170,
						700,
						36,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						274,
						118,
						36,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal RKR UI",
							"parameter_shortname": "RKR",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_ped_RKR",
					"maxclass": "newobj",
					"text": "prepend pedal RKR",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1170,
						740,
						119,
						22
					]
				}
			},
			{
				"box": {
					"id": "ped_RKR_menu",
					"maxclass": "live.menu",
					"varname": "ped_RKR_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1170,
						760,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Pedal RKR",
							"parameter_shortname": "RKR",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_ped_RKR",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1170,
						790,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "neck",
					"maxclass": "jsui",
					"filename": "steel_neck.js",
					"varname": "neck",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"border": 0,
					"parameter_enable": 0,
					"annotation_name": "Pedal Steel",
					"annotation": "The steel: strings light up as they ring, the chrome bar shows where the slide is, and the pedals/levers light when they bend a string. Click a string to pick it, drag across the neck to slide the bar, click a pedal or lever to engage it.",
					"patching_rect": [
						300,
						220,
						470,
						158
					],
					"presentation": 1,
					"presentation_rect": [
						4,
						4,
						470,
						158
					]
				}
			},
			{
				"box": {
					"id": "neck_route",
					"maxclass": "newobj",
					"text": "route bar",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						300,
						400,
						63,
						22
					]
				}
			},
			{
				"box": {
					"id": "play_card",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"bgcolor": [
						0.14,
						0.14,
						0.14,
						1.0
					],
					"rounded": 4,
					"background": 1,
					"patching_rect": [
						1380,
						504,
						256,
						76
					],
					"presentation": 1,
					"presentation_rect": [
						480,
						4,
						256,
						76
					]
				}
			},
			{
				"box": {
					"id": "play_lbl",
					"maxclass": "comment",
					"text": "PLAY",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1386,
						506,
						60,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						486,
						6,
						60,
						18
					],
					"fontname": "Ableton Sans Bold",
					"fontsize": 11
				}
			},
			{
				"box": {
					"id": "mode",
					"maxclass": "live.tab",
					"varname": "mode",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"num_lines_patching": 1,
					"num_lines_presentation": 1,
					"annotation_name": "Mode",
					"annotation": "Chords: play anything on your keyboard and it is voiced like a steel player would, with automatic bar slides and pedal bends. Strings: play the real instrument \u2014 white keys C3\u2013E4 pick strings, C2\u2013B2 hold pedals and levers.",
					"patching_rect": [
						1380,
						504,
						104,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						580,
						7,
						104,
						17
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Mode",
							"parameter_shortname": "Mode",
							"parameter_type": 2,
							"parameter_enum": [
								"Chords",
								"Strings"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_mode",
					"maxclass": "newobj",
					"text": "prepend mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						480,
						20,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "mpe",
					"maxclass": "live.text",
					"varname": "mpe",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "MPE",
					"texton": "MPE",
					"annotation_name": "MPE",
					"annotation": "On: each note's own pitch bend, pressure and slide (Push 3, Seaboard, Linnstrument\u2026) bend, swell and brighten just its string. Off: every MIDI channel plays like an ordinary keyboard, and pitch bend moves the bar.",
					"patching_rect": [
						1540,
						504,
						42,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						688,
						7,
						42,
						17
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "MPE UI",
							"parameter_shortname": "MPE",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								1
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_mpe",
					"maxclass": "newobj",
					"text": "prepend mpe",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640,
						20,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "mpe_menu",
					"maxclass": "live.menu",
					"varname": "mpe_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1540,
						564,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "MPE",
							"parameter_shortname": "MPE",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								1
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_mpe",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1540,
						594,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "sweet",
					"maxclass": "live.text",
					"varname": "sweet",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "Sweet",
					"texton": "Sweet",
					"annotation_name": "Sweet",
					"annotation": "Off: equal-tempered E9, every pitch exact. On: sweetened tuning, the way steel players tune for beatless chords: thirds a little flat, the minor third a little sharp. The bar, pedals and levers all keep it, so it follows every chord.",
					"patching_rect": [
						1536,
						540,
						46,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						636,
						89,
						46,
						17
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Sweet UI",
							"parameter_shortname": "Sweet",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_sweet",
					"maxclass": "newobj",
					"text": "prepend sweet",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1536,
						570,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "sweet_menu",
					"maxclass": "live.menu",
					"varname": "sweet_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1536,
						600,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Sweet",
							"parameter_shortname": "Sweet",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_sweet",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1536,
						630,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "human",
					"maxclass": "live.text",
					"varname": "human",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "Human",
					"texton": "Human",
					"annotation_name": "Human",
					"annotation": "Off: a perfect picker. On: a human player. Picking varies a little in level and timing (thumb strings softer), some chords are scooped up into pitch from a fret below, the vibrato wanders in speed and depth and starts a moment after the pick, a re-picked string is touched first, and the volume pedal rides: backed off on loud picks, pushed forward as notes die.",
					"patching_rect": [
						1586,
						540,
						46,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						686,
						89,
						46,
						17
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Human UI",
							"parameter_shortname": "Human",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							],
							"parameter_invisible": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_human",
					"maxclass": "newobj",
					"text": "prepend human",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1586,
						570,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "human_menu",
					"maxclass": "live.menu",
					"varname": "human_menu",
					"hidden": 1,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1586,
						600,
						60,
						20
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Human",
							"parameter_shortname": "Human",
							"parameter_type": 2,
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_mmax": 1,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0
							]
						}
					}
				}
			},
			{
				"box": {
					"id": "set_human",
					"maxclass": "newobj",
					"text": "prepend set",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1586,
						630,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "bar",
					"maxclass": "live.dial",
					"varname": "bar",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Bar",
					"annotation": "Where the steel bar sits, in frets. Turn it while strings ring to slide. In Chords mode the bar also moves by itself to fit each chord.",
					"patching_rect": [
						1384,
						528,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						484,
						28,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Bar",
							"parameter_shortname": "Bar",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 22.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0.0
							],
							"parameter_unitstyle": 1
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_bar",
					"maxclass": "newobj",
					"text": "prepend bar",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600,
						60,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "slide",
					"maxclass": "live.dial",
					"varname": "slide",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Slide",
					"annotation": "How long bar slides and pedal bends take when you change chords legato.",
					"patching_rect": [
						1434,
						528,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						534,
						28,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Slide",
							"parameter_shortname": "Slide",
							"parameter_type": 0,
							"parameter_mmin": 20.0,
							"parameter_mmax": 1000.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								180.0
							],
							"parameter_unitstyle": 2,
							"parameter_exponent": 2.0
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_slide",
					"maxclass": "newobj",
					"text": "prepend slide",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						710,
						60,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "strum",
					"maxclass": "live.dial",
					"varname": "strum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Strum",
					"annotation": "Time between strings when a chord is picked. 0 = all at once.",
					"patching_rect": [
						1484,
						528,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						584,
						28,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Strum",
							"parameter_shortname": "Strum",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 80.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								12.0
							],
							"parameter_unitstyle": 2
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_strum",
					"maxclass": "newobj",
					"text": "prepend strum",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						820,
						60,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "bendin",
					"maxclass": "live.dial",
					"varname": "bendin",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Bend In",
					"annotation": "How often chords are picked unpedaled and then bent up into place \u2014 the classic pedal steel cry. Higher also makes the player reach for pedals more.",
					"patching_rect": [
						1534,
						528,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						634,
						28,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Bend In",
							"parameter_shortname": "BendIn",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 100.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								40.0
							],
							"parameter_unitstyle": 5
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_bendin",
					"maxclass": "newobj",
					"text": "prepend bendin",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						930,
						60,
						98,
						22
					]
				}
			},
			{
				"box": {
					"id": "vibrato",
					"maxclass": "live.dial",
					"varname": "vibrato",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Vibrato",
					"annotation": "Bar vibrato that fades in on held notes. The mod wheel adds more.",
					"patching_rect": [
						1584,
						528,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						684,
						28,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Vibrato",
							"parameter_shortname": "Vib",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 100.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								30.0
							],
							"parameter_unitstyle": 5
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_vibrato",
					"maxclass": "newobj",
					"text": "prepend vibrato",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1040,
						60,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "sound_card",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"bgcolor": [
						0.14,
						0.14,
						0.14,
						1.0
					],
					"rounded": 4,
					"background": 1,
					"patching_rect": [
						1380,
						584,
						256,
						78
					],
					"presentation": 1,
					"presentation_rect": [
						480,
						84,
						256,
						78
					]
				}
			},
			{
				"box": {
					"id": "sound_lbl",
					"maxclass": "comment",
					"text": "SOUND",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1386,
						586,
						60,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						486,
						86,
						60,
						18
					],
					"fontname": "Ableton Sans Bold",
					"fontsize": 11
				}
			},
			{
				"box": {
					"id": "swell",
					"maxclass": "live.dial",
					"varname": "swell",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Swell",
					"annotation": "Volume-pedal swell on every note: 0 = normal pick attack, higher = notes fade in.",
					"patching_rect": [
						1384,
						608,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						484,
						108,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Swell",
							"parameter_shortname": "Swell",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 2000.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0.0
							],
							"parameter_unitstyle": 2,
							"parameter_exponent": 2.0
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_swell",
					"maxclass": "newobj",
					"text": "prepend swell",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600,
						100,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "sustain",
					"maxclass": "live.dial",
					"varname": "sustain",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Sustain",
					"annotation": "How long a held string rings.",
					"patching_rect": [
						1434,
						608,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						534,
						108,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Sustain",
							"parameter_shortname": "Sustain",
							"parameter_type": 0,
							"parameter_mmin": 2000.0,
							"parameter_mmax": 30000.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								15000.0
							],
							"parameter_unitstyle": 2
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_sustain",
					"maxclass": "newobj",
					"text": "prepend sustain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						710,
						100,
						105,
						22
					]
				}
			},
			{
				"box": {
					"id": "tone",
					"maxclass": "live.dial",
					"varname": "tone",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Tone",
					"annotation": "Dark and mellow to bright and glassy.",
					"patching_rect": [
						1484,
						608,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						584,
						108,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Tone",
							"parameter_shortname": "Tone",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 100.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								60.0
							],
							"parameter_unitstyle": 5
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_tone",
					"maxclass": "newobj",
					"text": "prepend tone",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						820,
						100,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "reverb",
					"maxclass": "live.dial",
					"varname": "reverb",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Reverb",
					"annotation": "Amp-style room reverb.",
					"patching_rect": [
						1534,
						608,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						634,
						108,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Reverb",
							"parameter_shortname": "Reverb",
							"parameter_type": 0,
							"parameter_mmin": 0.0,
							"parameter_mmax": 100.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								30.0
							],
							"parameter_unitstyle": 5
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_reverb",
					"maxclass": "newobj",
					"text": "prepend reverb",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						930,
						100,
						98,
						22
					]
				}
			},
			{
				"box": {
					"id": "volume",
					"maxclass": "live.dial",
					"varname": "volume",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"annotation_name": "Volume",
					"annotation": "Output level. An expression pedal (CC 11) works as the steel's volume pedal.",
					"patching_rect": [
						1584,
						608,
						46,
						48
					],
					"presentation": 1,
					"presentation_rect": [
						684,
						108,
						46,
						48
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_longname": "Volume",
							"parameter_shortname": "Vol",
							"parameter_type": 0,
							"parameter_mmin": -40.0,
							"parameter_mmax": 6.0,
							"parameter_initial_enable": 1,
							"parameter_initial": [
								0.0
							],
							"parameter_unitstyle": 4
						}
					}
				}
			},
			{
				"box": {
					"id": "pre_volume",
					"maxclass": "newobj",
					"text": "prepend volume",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1040,
						100,
						98,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_ring",
					"maxclass": "newobj",
					"text": "prepend ring",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600,
						140,
						84,
						22
					]
				}
			},
			{
				"box": {
					"id": "load_trig",
					"maxclass": "newobj",
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					],
					"patching_rect": [
						20,
						180,
						40,
						22
					]
				}
			},
			{
				"box": {
					"id": "msg_init",
					"maxclass": "message",
					"text": "init",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						200,
						40,
						22
					]
				}
			},
			{
				"box": {
					"id": "msg_bang",
					"maxclass": "message",
					"text": "bang",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						80,
						200,
						40,
						22
					]
				}
			},
			{
				"box": {
					"id": "push_view",
					"maxclass": "newobj",
					"text": "js steel_push_view.js Play Sound Pedals",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						1200,
						20,
						260,
						22
					]
				}
			},
			{
				"box": {
					"id": "push_live",
					"maxclass": "newobj",
					"text": "live.push",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						1200,
						120,
						63,
						22
					]
				}
			},
			{
				"box": {
					"id": "push_obs",
					"maxclass": "newobj",
					"text": "live.observer",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1260,
						60,
						91,
						22
					]
				}
			},
			{
				"box": {
					"id": "push_obj",
					"maxclass": "newobj",
					"text": "live.object",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1400,
						60,
						77,
						22
					]
				}
			},
			{
				"box": {
					"id": "pre_push_state",
					"maxclass": "newobj",
					"text": "prepend view_state",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1260,
						90,
						126,
						22
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"midiin",
						0
					],
					"destination": [
						"midiparse",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"midiparse",
						0
					],
					"destination": [
						"pre_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"midiparse",
						2
					],
					"destination": [
						"pre_cc",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"midiparse",
						5
					],
					"destination": [
						"pre_bend",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"midiparse",
						4
					],
					"destination": [
						"pre_touch",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"midiparse",
						6
					],
					"destination": [
						"pre_chan",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_touch",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_chan",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_note",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_cc",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_bend",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"brain",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"engine",
						0
					],
					"destination": [
						"plugout",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"engine",
						1
					],
					"destination": [
						"plugout",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_A",
						0
					],
					"destination": [
						"ped_A_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_A_menu",
						0
					],
					"destination": [
						"set_ped_A",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_A",
						0
					],
					"destination": [
						"ped_A",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_A_menu",
						0
					],
					"destination": [
						"pre_ped_A",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_A",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_B",
						0
					],
					"destination": [
						"ped_B_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_B_menu",
						0
					],
					"destination": [
						"set_ped_B",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_B",
						0
					],
					"destination": [
						"ped_B",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_B_menu",
						0
					],
					"destination": [
						"pre_ped_B",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_B",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_C",
						0
					],
					"destination": [
						"ped_C_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_C_menu",
						0
					],
					"destination": [
						"set_ped_C",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_C",
						0
					],
					"destination": [
						"ped_C",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_C_menu",
						0
					],
					"destination": [
						"pre_ped_C",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_C",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKL",
						0
					],
					"destination": [
						"ped_LKL_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKL_menu",
						0
					],
					"destination": [
						"set_ped_LKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_LKL",
						0
					],
					"destination": [
						"ped_LKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKL_menu",
						0
					],
					"destination": [
						"pre_ped_LKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_LKL",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKR",
						0
					],
					"destination": [
						"ped_LKR_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKR_menu",
						0
					],
					"destination": [
						"set_ped_LKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_LKR",
						0
					],
					"destination": [
						"ped_LKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_LKR_menu",
						0
					],
					"destination": [
						"pre_ped_LKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_LKR",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKL",
						0
					],
					"destination": [
						"ped_RKL_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKL_menu",
						0
					],
					"destination": [
						"set_ped_RKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_RKL",
						0
					],
					"destination": [
						"ped_RKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKL_menu",
						0
					],
					"destination": [
						"pre_ped_RKL",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_RKL",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKR",
						0
					],
					"destination": [
						"ped_RKR_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKR_menu",
						0
					],
					"destination": [
						"set_ped_RKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_ped_RKR",
						0
					],
					"destination": [
						"ped_RKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ped_RKR_menu",
						0
					],
					"destination": [
						"pre_ped_RKR",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ped_RKR",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"brain",
						1
					],
					"destination": [
						"neck",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"neck",
						0
					],
					"destination": [
						"neck_route",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"neck_route",
						1
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mode",
						0
					],
					"destination": [
						"pre_mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_mode",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mpe",
						0
					],
					"destination": [
						"mpe_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mpe_menu",
						0
					],
					"destination": [
						"set_mpe",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_mpe",
						0
					],
					"destination": [
						"mpe",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mpe_menu",
						0
					],
					"destination": [
						"pre_mpe",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_mpe",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sweet",
						0
					],
					"destination": [
						"sweet_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sweet_menu",
						0
					],
					"destination": [
						"set_sweet",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_sweet",
						0
					],
					"destination": [
						"sweet",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sweet_menu",
						0
					],
					"destination": [
						"pre_sweet",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_sweet",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"human",
						0
					],
					"destination": [
						"human_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"human_menu",
						0
					],
					"destination": [
						"set_human",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"set_human",
						0
					],
					"destination": [
						"human",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"human_menu",
						0
					],
					"destination": [
						"pre_human",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_human",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_human",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bar",
						0
					],
					"destination": [
						"pre_bar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_bar",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"slide",
						0
					],
					"destination": [
						"pre_slide",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_slide",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"strum",
						0
					],
					"destination": [
						"pre_strum",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_strum",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bendin",
						0
					],
					"destination": [
						"pre_bendin",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_bendin",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vibrato",
						0
					],
					"destination": [
						"pre_vibrato",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_vibrato",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"neck_route",
						0
					],
					"destination": [
						"bar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"swell",
						0
					],
					"destination": [
						"pre_swell",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_swell",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sustain",
						0
					],
					"destination": [
						"pre_sustain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_sustain",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tone",
						0
					],
					"destination": [
						"pre_tone",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_tone",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"reverb",
						0
					],
					"destination": [
						"pre_reverb",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_reverb",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"volume",
						0
					],
					"destination": [
						"pre_volume",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_volume",
						0
					],
					"destination": [
						"engine",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sustain",
						0
					],
					"destination": [
						"pre_ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_ring",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"thisdev",
						0
					],
					"destination": [
						"load_trig",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"load_trig",
						0
					],
					"destination": [
						"msg_init",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"load_trig",
						1
					],
					"destination": [
						"msg_bang",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_init",
						0
					],
					"destination": [
						"brain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"mpe_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"sweet_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"human_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_A_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_B_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_C_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_LKL_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_LKR_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_RKL_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"ped_RKR_menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"bar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"slide",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"strum",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"bendin",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"vibrato",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"swell",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"sustain",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"tone",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"reverb",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"msg_bang",
						0
					],
					"destination": [
						"volume",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_view",
						0
					],
					"destination": [
						"push_live",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_view",
						1
					],
					"destination": [
						"push_obs",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_view",
						2
					],
					"destination": [
						"push_obs",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_view",
						1
					],
					"destination": [
						"push_obj",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_view",
						3
					],
					"destination": [
						"push_obj",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"push_obs",
						0
					],
					"destination": [
						"pre_push_state",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre_push_state",
						0
					],
					"destination": [
						"push_view",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"thisdev",
						0
					],
					"destination": [
						"push_view",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"brain",
						1
					],
					"destination": [
						"push_view",
						0
					]
				}
			}
		],
		"parameters": {
			"ped_A": [
				"Pedal A UI",
				"A",
				0
			],
			"ped_A_menu": [
				"Pedal A",
				"A",
				0
			],
			"ped_B": [
				"Pedal B UI",
				"B",
				0
			],
			"ped_B_menu": [
				"Pedal B",
				"B",
				0
			],
			"ped_C": [
				"Pedal C UI",
				"C",
				0
			],
			"ped_C_menu": [
				"Pedal C",
				"C",
				0
			],
			"ped_LKL": [
				"Pedal LKL UI",
				"LKL",
				0
			],
			"ped_LKL_menu": [
				"Pedal LKL",
				"LKL",
				0
			],
			"ped_LKR": [
				"Pedal LKR UI",
				"LKR",
				0
			],
			"ped_LKR_menu": [
				"Pedal LKR",
				"LKR",
				0
			],
			"ped_RKL": [
				"Pedal RKL UI",
				"RKL",
				0
			],
			"ped_RKL_menu": [
				"Pedal RKL",
				"RKL",
				0
			],
			"ped_RKR": [
				"Pedal RKR UI",
				"RKR",
				0
			],
			"ped_RKR_menu": [
				"Pedal RKR",
				"RKR",
				0
			],
			"mode": [
				"Mode",
				"Mode",
				0
			],
			"mpe": [
				"MPE UI",
				"MPE",
				0
			],
			"mpe_menu": [
				"MPE",
				"MPE",
				0
			],
			"sweet": [
				"Sweet UI",
				"Sweet",
				0
			],
			"sweet_menu": [
				"Sweet",
				"Sweet",
				0
			],
			"human": [
				"Human UI",
				"Human",
				0
			],
			"human_menu": [
				"Human",
				"Human",
				0
			],
			"bar": [
				"Bar",
				"Bar",
				0
			],
			"slide": [
				"Slide",
				"Slide",
				0
			],
			"strum": [
				"Strum",
				"Strum",
				0
			],
			"bendin": [
				"Bend In",
				"BendIn",
				0
			],
			"vibrato": [
				"Vibrato",
				"Vib",
				0
			],
			"swell": [
				"Swell",
				"Swell",
				0
			],
			"sustain": [
				"Sustain",
				"Sustain",
				0
			],
			"tone": [
				"Tone",
				"Tone",
				0
			],
			"reverb": [
				"Reverb",
				"Reverb",
				0
			],
			"volume": [
				"Volume",
				"Vol",
				0
			],
			"parameterbanks": {
				"0": {
					"index": 0,
					"name": "Play",
					"parameters": [
						"Bar",
						"Slide",
						"Strum",
						"Bend In",
						"Vibrato",
						"Mode",
						"MPE",
						"Sweet"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				},
				"1": {
					"index": 1,
					"name": "Sound",
					"parameters": [
						"Swell",
						"Sustain",
						"Tone",
						"Reverb",
						"Volume",
						"Human",
						"-",
						"-"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				},
				"2": {
					"index": 2,
					"name": "Pedals",
					"parameters": [
						"Pedal A",
						"Pedal B",
						"Pedal C",
						"Pedal LKL",
						"Pedal LKR",
						"Pedal RKL",
						"Pedal RKR",
						"-"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				}
			},
			"inherited_shortname": 1
		},
		"dependency_cache": [],
		"autosave": 0,
		"project": {
			"version": 1,
			"creationdate": 3871731238,
			"modificationdate": 3871731238,
			"viewrect": [
				0.0,
				0.0,
				300.0,
				500.0
			],
			"autoorganize": 1,
			"hideprojectwindow": 1,
			"showdependencies": 1,
			"autolocalize": 0,
			"contents": {
				"patchers": {}
			},
			"layout": {},
			"searchpath": {},
			"detailsvisible": 0,
			"amxdtype": 1768515945,
			"readonly": 0,
			"devpathtype": 0,
			"devpath": ".",
			"sortmode": 0,
			"viewmode": 0,
			"includepackages": 0
		}
	}
}