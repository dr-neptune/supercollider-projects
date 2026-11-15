// Full form built from the accepted footwork/dub kit and D4 syllable cells.
// All durations below are quarter-note beats; positions are source seconds.
(
var directory = thisProcess.nowExecutingPath.dirname;
var events = List.new, source, cells, beatPerSecond = 156 / 60;
var drums = [\kick, \snare, \hat, \ghost];
var add, drum, chop, motif, cell, passage, chopCell, motifAnswer;

(directory.dirname +/+ "footwork-dub/rhythm.scd").load;
source = ~swtRhythm;
cells = [24, 32, 40, 56, 64, 72, 80].collect { |start|
    source.select { |event|
        drums.includes(event[\kind]) and: {
            (event[\beat] >= start) and: { event[\beat] < (start + 8) }
        }
    }.collect { |event|
        var copy = event.copy;
        copy[\beat] = event[\beat] - start;
        copy[\duration] = event[\duration] * beatPerSecond;
        copy
    }
};
add = { |event|
    if((event[\beat] >= 0) and: { event[\beat] < 696 }) { events.add(event) };
};
drum = { |kind, beat, amp, seconds = 0.22, pan = 0, wet = 0.12|
    add.((kind: kind, beat: beat, duration: seconds * beatPerSecond,
        amp: amp, pan: pan, wet: wet, rate: 1));
};
chop = { |beat, position = 2.5, seconds = 0.115, amp = 0.46,
        pan = -0.12, wet = 0.4, semitones = 0|
    var duration = seconds * beatPerSecond;
    var covered = ~swxVocalWindows.any { |window|
        (beat < (window[1] + 2)) and: { (beat + duration) > (window[0] - 2) }
    };
    // Check the whole chop, not just its onset, against the buffered phrase.
    if(covered.not) {
        add.((kind: \chop, beat: beat, duration: duration, position: position,
            amp: amp, pan: pan, wet: wet, rate: semitones.midiratio, sample: 0));
    };
};
motif = { |beat, position = 0.12, seconds = 0.52, amp = 0.18,
        pan = -0.2, wet = 0.3|
    add.((kind: \motif, beat: beat, duration: seconds * beatPerSecond,
        position: position, amp: amp, pan: pan, wet: wet, rate: 1, sample: 5));
};

// Cells remain recognisable but second-bar subtraction and occasional final
// anticipations distinguish the phrases. The kick's 0, .75, 1.5 cell survives.
cell = { |firstBar, index = 0, gain = 1, variant = 0|
    cells[index].do { |original|
        var event = original.copy, kind = event[\kind], local = event[\beat];
        var keep = true;
        if((variant == 1) and: {
            (kind == \hat) and: { (local > 4) and: { local < 6 } }
        }) { keep = false };
        if((variant == 2) and: {
            (kind == \ghost) or: { (kind == \snare) and: { event[\amp] < 0.18 } }
        }) { keep = false };
        if((variant == 3) and: {
            (local >= 6.7) and: { kind != \snare }
        }) { keep = false };
        if(keep) {
            event[\beat] = (firstBar * 4) + local;
            event[\amp] = event[\amp] * gain;
            event[\wet] = event[\wet] + if(variant == 3) { 0.08 } { 0 };
            // Alternating stereo placement moves the dust, never the low end.
            if((firstBar % 4 == 2) and: { kind != \kick }) {
                event[\pan] = event[\pan] * -1;
            };
            add.(event);
        };
    };
};
passage = { |firstBar, sequence, gain = 1|
    sequence.do { |index, i|
        cell.(firstBar + (i * 2), index, gain, i % 4);
    };
};
chopCell = { |firstBar, turn = 0, gain = 1|
    var base = firstBar * 4;
    chop.(base, 2.5, 0.115, 0.54 * gain, -0.12, 0.33);
    chop.(base + 0.75, 2.5, 0.085, 0.42 * gain, 0.16, 0.29);
    chop.(base + 1.5, 6.2, 0.16, 0.51 * gain, -0.08, 0.39);
    if(turn % 2 == 0) {
        chop.(base + 2 + (2/3), 6.2, 0.23, 0.45 * gain, 0.23, 0.61, 7);
    } {
        chop.(base + 3 + (1/3), 6.2, 0.10, 0.42 * gain, 0.25, 0.49, 7);
        chop.(base + 3 + (2/3), 6.2, 0.07, 0.35 * gain, -0.24, 0.44, 7);
    };
};
motifAnswer = { |firstBar, turn = 0, amp = 0.18|
    var base = firstBar * 4;
    motif.(base, 0.12, 0.38, amp, -0.24, 0.26);
    motif.(base + 3.5, 1.67, 0.54, amp * 0.94, 0.2, 0.34);
    motif.(base + 5 + if(turn % 2 == 0) { 1/3 } { 0.5 },
        2.81, 0.72, amp, -0.12, 0.44);
};

// FIRST LIGHT, 0–16: the actual wet A–E–D opening, then widely spaced answers.
// No kit enters beneath the complete opening vocal.
motif.(0, 0, 6.5, 0.21, 0, 0.12);
motif.(14, 2.81, 1.15, 0.16, 0.18, 0.45);
motif.(48, 1.67, 1.2, 0.16, -0.18, 0.48);
chop.(63, 6.2, 0.28, 0.36, -0.18, 0.72);

// FOOTSTEPS, 16–40: introduce the syllable before the kit. The first four
// bars gather individual attacks; twenty bars progressively disclose the cells.
chopCell.(16, 0);
chopCell.(17, 1);
drum.(\hat, 66.5, 0.058, 0.045, 0.26, 0.09);
drum.(\hat, 67.5, 0.075, 0.08, 0.18, 0.13);
drum.(\kick, 72, 0.34, 0.24, 0, 0.04);
drum.(\kick, 73.5, 0.30, 0.21, 0, 0.03);
drum.(\snare, 74, 0.18, 0.27, -0.06, 0.28);
drum.(\hat, 78.5, 0.067, 0.07, 0.2, 0.13);
passage.(20, [0, 1, 3, 0, 4, 1, 5, 0, 2, 6], 0.98);
[20, 24, 28, 34, 38].do { |bar, i| chopCell.(bar, i) };
[22, 30, 36].do { |bar, i| motifAnswer.(bar, i, 0.17) };
// One changing phrase-end answer, rather than a repeated full-bar roll.
drum.(\ghost, 151 + (1/3), 0.032, 0.065, 0.18, 0.34);
chop.(159, 6.2, 0.24, 0.44, 0.14, 0.87);

// ECHO CROSSING, 40–48: eight empty quarter notes at the centre of each
// two-bar echo span; absolutely no kit onset between bars 42 and 46.
drum.(\kick, 160, 0.32, 0.24, 0, 0.05);
drum.(\snare, 162, 0.19, 0.31, -0.06, 0.78);
drum.(\hat, 165.5, 0.059, 0.13, 0.2, 0.62);
motif.(167, 2.81, 1.2, 0.2, 0.22, 0.82);
motif.(176, 1.67, 1.4, 0.16, -0.2, 0.58);
chop.(181.5, 6.2, 0.32, 0.39, -0.22, 0.82, 7);
drum.(\snare, 186, 0.16, 0.28, -0.08, 0.52);
drum.(\kick, 188, 0.32, 0.22, 0, 0.04);
drum.(\kick, 189.5, 0.30, 0.21, 0, 0.03);
drum.(\hat, 190 + (2/3), 0.069, 0.08, 0.23, 0.2);

// OPEN STREET, 48–72: broad intact-phrase cells first; the 3/4-beat motif
// steps forward after the sung phrase, and each four-bar answer changes shape.
passage.(48, [3, 4, 5, 6, 0, 1, 3, 0, 5, 2, 1, 6]);
[48, 56, 60, 64, 68].do { |bar, i| chopCell.(bar, i) };
[50, 58, 66].do { |bar, i| motifAnswer.(bar, i, 0.19) };
motif.(280.5, 2.81, 1.1, 0.2, 0.2, 0.62);
drum.(\snare, 286 + (1/3), 0.16, 0.17, 0.12, 0.62);

// HIGH WINDOWS, 72–88: the first eight bars have no drums. In the second
// half, a soft snare every two bars and three half-pulse kicks imply motion.
motif.(288, 0.12, 1.2, 0.16, -0.18, 0.52);
motif.(297, 1.67, 0.9, 0.15, 0.2, 0.62);
motif.(315, 2.81, 1.7, 0.15, -0.08, 0.62);
[322, 330, 338, 346].do { |beat|
    drum.(\snare, beat, 0.15, 0.3, -0.05, 0.56);
};
[320, 332, 344].do { |beat| drum.(\kick, beat, 0.30, 0.23, 0, 0.04) };
[327.5, 343 + (1/3)].do { |beat|
    drum.(\ghost, beat, 0.03, 0.09, 0.2, 0.34);
};
chop.(335.5, 6.2, 0.22, 0.36, 0.21, 0.69, 7);
motif.(349, 1.67, 0.8, 0.18, 0.18, 0.58);

// THROUGH THE SQUARE, 88–112: start with the displaced answer, then reveal
// the original accent cell. The final four bars subtract hats into Still air.
passage.(88, [1, 0, 2, 4, 3, 5, 1, 0, 2, 5, 4, 6]);
[88, 92, 96, 106, 110].do { |bar, i| chopCell.(bar, i) };
[90, 98, 104].do { |bar, i| motifAnswer.(bar, i + 1, 0.19) };
chop.(439.5, 6.2, 0.18, 0.36, 0.15, 0.65, 12);
drum.(\ghost, 443 + (2/3), 0.033, 0.07, -0.18, 0.5);
motif.(445, 2.81, 1.15, 0.18, -0.2, 0.74);

// STILL AIR, 112–128: release the kit into the full vocal. No drum onsets
// whatsoever at bars 116–124. The return assembles from just five attacks.
drum.(\kick, 448, 0.32, 0.24, 0, 0.04);
drum.(\snare, 450, 0.16, 0.3, -0.08, 0.68);
drum.(\hat, 455.5, 0.057, 0.13, 0.22, 0.53);
motif.(452, 1.67, 1.5, 0.17, 0.18, 0.62);
motif.(479, 2.81, 1.2, 0.14, -0.22, 0.58);
motif.(490, 0.12, 1.1, 0.16, 0.2, 0.46);
drum.(\kick, 496, 0.30, 0.23, 0, 0.04);
drum.(\snare, 502, 0.16, 0.28, -0.06, 0.5);
drum.(\kick, 504, 0.32, 0.22, 0, 0.04);
drum.(\kick, 505.5, 0.30, 0.21, 0, 0.03);
drum.(\hat, 510 + (1/3), 0.07, 0.08, 0.23, 0.28);
chop.(509 + (2/3), 6.2, 0.22, 0.4, -0.18, 0.65, 7);

// HOMEWARD, 128–152: most developed cross-bar conversation, using the same
// kit velocities. Density comes from answering voices, never a sixteenth wall.
passage.(128, [0, 2, 1, 5, 0, 4, 2, 3, 1, 5, 0, 6]);
[128, 132, 136, 138, 146, 150].do { |bar, i| chopCell.(bar, i) };
[130, 134, 142, 148].do { |bar, i| motifAnswer.(bar, i, 0.20) };
drum.(\ghost, 535 + (1/3), 0.034, 0.07, 0.17, 0.28);
drum.(\snare, 551 + (2/3), 0.17, 0.18, 0.13, 0.35);
drum.(\hat, 591 + (1/3), 0.078, 0.09, -0.2, 0.24);
motif.(605, 2.81, 1.5, 0.20, 0.16, 0.66);

// LIGHT EVERYWHERE, 152–164: a clear sung statement. Long gaps between
// half-time drums leave the final major harmony and complete vocal in front.
cell.(152, 3, 0.9, 2);
cell.(154, 6, 0.88, 3);
[624, 632, 640, 648].do { |beat|
    drum.(\kick, beat, 0.32, 0.23, 0, 0.04);
    drum.(\snare, beat + 2, 0.17, 0.29, -0.06, 0.36);
};
[628.75, 644.75].do { |beat| drum.(\kick, beat, 0.30, 0.21, 0, 0.03) };
[627.5, 635.5, 651.5].do { |beat|
    drum.(\hat, beat, 0.065, 0.10, 0.22, 0.22);
};
motif.(617, 1.67, 1.2, 0.15, 0.18, 0.42);
motif.(643, 2.81, 1.1, 0.16, -0.18, 0.54);

// DOOR AJAR, 164–176: thin to three kicks, two snares, one hat and the wet
// melody. The final attack is at bar 173.25, leaving room for the release.
drum.(\kick, 656, 0.32, 0.23, 0, 0.04);
drum.(\snare, 658, 0.17, 0.31, -0.08, 0.54);
drum.(\hat, 663.5, 0.057, 0.13, 0.2, 0.42);
drum.(\kick, 664, 0.30, 0.22, 0, 0.04);
drum.(\snare, 666, 0.15, 0.31, 0.08, 0.76);
drum.(\kick, 672, 0.30, 0.23, 0, 0.04);
motif.(660, 0.12, 1.2, 0.17, -0.18, 0.48);
motif.(680, 1.67, 1.2, 0.15, 0.2, 0.64);
motif.(693, 2.81, 1.9, 0.16, -0.12, 0.82);

~swxRhythmEvents = events.asArray.sort { |a, b| a[\beat] < b[\beat] };
)
