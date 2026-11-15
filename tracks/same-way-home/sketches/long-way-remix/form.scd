// Same Way Home / Long Way remix
// Pure, deterministic score data. Beat and duration values are quarter-note beats.
// The singer's source clips are scheduled by score.scd in the spaces reserved here.
(
var events = List.new;
var add, line, pad, groove, harmonyAt;
var chords, harmonies, rhythms, hook, middle, lamp;

~swrBpm = 116;
~swrBars = 128;
~swrSections = [
    (first: 0, last: 8, name: "The lamp", wet: 0.24, echo: 0.12, padLevel: 0.65, width: 0.52),
    (first: 8, last: 24, name: "Same way home", wet: 0.15, echo: 0.14, padLevel: 0.72, width: 0.72),
    (first: 24, last: 32, name: "Side streets", wet: 0.10, echo: 0.28, padLevel: 0.38, width: 0.88),
    (first: 32, last: 40, name: "A room upstairs", wet: 0.26, echo: 0.08, padLevel: 0.55, width: 0.46),
    (first: 40, last: 56, name: "A different answer", wet: 0.17, echo: 0.20, padLevel: 0.66, width: 0.82),
    (first: 56, last: 64, name: "The turning", wet: 0.34, echo: 0.30, padLevel: 0.70, width: 0.86),
    (first: 64, last: 80, name: "Another way", wet: 0.30, echo: 0.14, padLevel: 0.64, width: 0.66),
    (first: 80, last: 88, name: "The way back", wet: 0.19, echo: 0.20, padLevel: 0.70, width: 0.78),
    (first: 88, last: 104, name: "The familiar light", wet: 0.20, echo: 0.22, padLevel: 0.86, width: 0.92),
    (first: 104, last: 112, name: "Take your time", wet: 0.24, echo: 0.30, padLevel: 0.88, width: 1.00),
    (first: 112, last: 120, name: "At the door", wet: 0.32, echo: 0.18, padLevel: 0.64, width: 0.74),
    (first: 120, last: 128, name: "The light stays on", wet: 0.40, echo: 0.10, padLevel: 0.56, width: 0.82)
];

add = { |kind, beat, duration, pitch = 60, amp = 0.1, pan = 0, options|
    var event = (kind: kind, beat: beat, duration: duration, pitch: pitch, amp: amp, pan: pan);
    if(options.notNil) { event.putAll(options) };
    events.add(event);
};

// Rows are offset, sounding MIDI pitch, held beats, and an optional dynamic multiplier.
line = { |kind, start, rows, amp = 0.15, pan = 0, transpose = 0, options|
    rows.do { |row|
        add.(kind, start + row[0], row[2], row[1] + transpose,
            amp * (row[3] ? 1), pan, options);
    };
};

chords = (
    dm: [50, 57, 60, 64],
    bb: [53, 57, 62, 65],
    gm: [53, 57, 62, 67],
    f: [53, 60, 64, 69],
    c: [52, 55, 62, 67],
    dopen: [50, 57, 62]
);

// Zero-based bar, length in bars, chord, and bass foundation.
// Longer G minor and D minor spans make room for the original first sung phrase.
harmonies = [
    [0,2,\dm,26], [2,2,\bb,34], [4,2,\gm,31], [6,2,\dm,26],
    [8,2,\dm,26], [10,2,\bb,34], [12,4,\gm,31], [16,4,\dm,26],
    [20,2,\bb,34], [22,1,\gm,31], [23,1,\dm,26],
    [24,2,\dm,26], [26,2,\bb,34], [28,2,\gm,31], [30,2,\dm,26],
    [32,2,\c,28], [34,2,\f,29], [36,2,\bb,34], [38,2,\dm,26],
    [40,2,\dm,26], [42,2,\bb,34], [44,2,\gm,31], [46,2,\dm,26],
    [48,2,\dm,26], [50,2,\bb,34], [52,2,\gm,31], [54,2,\dm,26],
    [56,2,\bb,34], [58,2,\gm,31], [60,2,\dm,26], [62,2,\dm,26],
    [64,2,\f,29], [66,2,\c,28], [68,2,\bb,34], [70,2,\dm,26],
    [72,2,\f,29], [74,2,\c,28], [76,2,\bb,34], [78,2,\dm,26],
    [80,2,\f,29], [82,2,\c,28], [84,2,\bb,34], [86,2,\dm,26],
    [88,2,\dm,26], [90,2,\bb,34], [92,2,\gm,31], [94,2,\dm,26],
    [96,2,\dm,26], [98,2,\bb,34], [100,2,\gm,31], [102,2,\dm,26],
    [104,2,\dm,26], [106,2,\bb,34], [108,2,\gm,31], [110,2,\dm,26],
    [112,2,\f,29], [114,2,\c,28], [116,2,\bb,34], [118,2,\dm,26],
    [120,2,\dopen,26], [122,6,\dopen,26]
];
harmonyAt = { |beat|
    harmonies.detect { |row| (beat >= (row[0] * 4)) and: { beat < ((row[0] + row[1]) * 4) } };
};

pad = { |beat, duration, pitches, amp = 0.035, attack = 1.6, release = 2.5|
    pitches.do { |pitch, index|
        add.(\pad, beat, duration, pitch, amp,
            index.linlin(0, pitches.size - 1, -0.32, 0.32),
            (attack: attack, release: release, wet: 0.75, cutoff: 2700));
    };
};

harmonies.do { |row|
    var bar = row[0], pitches = chords[row[2]], amplitude = 0.035;
    if(bar < 8) { amplitude = 0.029 };
    if(bar >= 24 and: { bar < 32 }) { amplitude = 0.024 };
    if(bar >= 64 and: { bar < 80 }) { amplitude = 0.031 };
    if(bar >= 88 and: { bar < 112 }) { amplitude = 0.043 };
    if(bar >= 112) { amplitude = 0.028 };
    // The hinge empties completely for the piano entrance at bar 65.
    if(bar != 62) {
        pad.(bar * 4, (row[1] * 4) - 0.75, pitches, amplitude,
            if(bar >= 120, 2.8, 1.6), if(bar >= 120, 4.5, 2.0));
    };
};

// Every rhythmic bass note creates its own kick. No random timing or velocity.
// The first row preserves the original seven-onset, two-bar bass/kick identity.
rhythms = (
    full: [0, 1.375, 2.5, 4, 5.5, 6.375, 7.5],
    light: [0, 2.5, 4, 6.375],
    cut: [0, 1.5, 3, 4, 5.5, 7],
    half: [0, 3.5, 4],
    sparse: [0],
    build: [0, 2.5, 4, 5.5, 6.375],
    stop: [0, 1.375, 2.5, 4],
    hinge: [0, 1.375, 2.5]
);
groove = { |bar, style = \full, level = 1, variant = 0|
    var start = bar * 4;
    var positions = rhythms[style];
    var snarePositions = [1, 3, 5, 7];
    var hatPositions = [0.5, 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5];
    if([\half, \sparse].includes(style)) {
        snarePositions = if(style == \half, [2, 6], [6]);
        hatPositions = if(style == \half, [1.5, 3.5, 5.5, 7.5], [3.5, 7.5]);
    };
    if(style == \light) { hatPositions = [0.5, 2.5, 4.5, 6.5] };
    if([\stop, \hinge].includes(style)) { snarePositions = [1, 3]; hatPositions = [0.5, 1.5, 2.5, 3.5] };
    positions.do { |offset, index|
        var harmony = harmonyAt.(start + offset);
        var root = harmony[3];
        var interval = if((index == 2) or: { index == 5 }, if(harmony[2] == \c, 3, 7), 0);
        var accent = if([0,4].includes(offset), 1, 0.84);
        // C/E moves from E to the chord's G, preserving the relative-major collection.
        // Only the low roots leap up an octave, once in alternate two-bar responses.
        if((variant % 2 == 1) and: { offset == 5.5 } and: { root < 30 }) { interval = 12 };
        add.(\bass, start + offset, 0.75, root + interval, 0.285 * level * accent, 0);
        add.(\kick, start + offset, 0.25, 36, 0.42 * level * accent, 0);
    };
    snarePositions.do { |offset|
        add.(\snare, start + offset, 0.25, 38,
            0.23 * level * if(offset % 4 == 3, 1.06, 0.92), -0.06);
    };
    hatPositions.do { |offset, index|
        add.(\hat, start + offset, 0.12, 42,
            level * [0.115, 0.085, 0.13, 0.095].wrapAt(index + variant),
            [-0.20, 0.27].wrapAt(index));
    };
    if((style == \full) and: { variant % 2 == 1 }) {
        add.(\ghost, start + 2.75, 0.14, 38, 0.070 * level, -0.14);
        add.(\hat, start + 7.25, 0.10, 42, 0.075 * level, 0.34);
    };
    if(style == \cut) {
        [2.75, 6.75, 7.75].do { |offset, index|
            add.(\ghost, start + offset, 0.12, 38, [0.06, 0.08, 0.055][index] * level, -0.18);
        };
    };
};

lamp = [[0,69,1.9,0.95], [3,76,1.5,0.82], [6,74,3.1,1.0]];
hook = [
    [0,57,1.85,1.0], [1.75,64,1.35,0.86], [3,62,2.95,0.98], [6.25,65,1.4,0.84],
    [8,69,2.4,0.96], [10.75,64,1.4,0.85], [12.5,62,2.7,0.98],
    [16,62,1.95,0.96], [18,69,1.6,0.89], [20,65,2.55,0.96], [23,64,0.95,0.82],
    [24,69,1.8,0.93], [26,67,1.0,0.85], [27.25,64,1.55,0.86], [29,62,2.5,1.0]
];
middle = [
    [0,65,2.8,0.96], [3,64,1.25,0.84], [4.25,62,3.3,0.96],
    [8,67,2.7,0.96], [10.75,69,1.35,0.86], [12,64,3.5,0.94],
    [16,65,2.85,0.95], [19,69,1.0,0.85], [20,72,1.85,1.0],
    [22,70,1.1,0.88], [23,69,1.0,0.85],
    [24,65,2.1,0.95], [26,64,2.25,0.84], [28,62,3.6,1.0]
];

// 1–8. The familiar three notes are first heard as a close piano figure.
line.(\piano, 0, lamp, 0.145, -0.12, 0, (wet: 0.45));
line.(\piano, 12, lamp, 0.125, -0.10, 0, (wet: 0.55));
groove.(4, \sparse, 0.52);
groove.(6, \light, 0.69);
line.(\lead, 24, [[0,57,2.75], [3,64,1.85,0.85], [5,62,2.5]], 0.16, 0,
    0, (attack: 0.016, release: 0.22, wet: 0.55, cutoff: 3900));
add.(\zap, 31.5, 0.16, 74, 0.032, 0.35);

// 9–24. The instrumental question yields to the complete recorded opening phrase.
8.do { |index| groove.(8 + (index * 2), \full, 0.92, index) };
line.(\lead, 32, hook.select { |row| row[0] < 10 }, 0.19, -0.015,
    0, (attack: 0.012, release: 0.18, wet: 0.38, cutoff: 4400));
line.(\piano, 42, [[0,74,1.0]], 0.09, 0.24, 0, (wet: 0.42));
// Gm9 under D–F–D, then Dm(add9) under A–E–D. Sparse low dyads mark the floor.
line.(\piano, 48, [[0,50,2.6], [0,57,2.6], [8,53,2.2], [16,50,2.8], [16,57,2.8]],
    0.078, -0.20, 0, (wet: 0.30));
line.(\lead, 78, [[0,57,1.4], [2,65,2.2], [4.5,64,1.3,0.84], [6,62,2.0],
    [9,69,1.8], [11,67,1.0,0.84], [12.25,64,1.1], [14,62,1.5]], 0.185, 0,
    0, (attack: 0.012, release: 0.2, wet: 0.4, cutoff: 4300));
line.(\piano, 86, [[0,77,1.3], [4,74,1.5]], 0.08, 0.27, 0, (wet: 0.6));

// 25–32. Two concise 3+3+2 replies, separated by space and register.
4.do { |index| groove.(24 + (index * 2), if(index == 3, \stop, \cut), 0.94, index) };
line.(\lead, 96, [[0,69,0.55], [0.75,64,0.55,0.84], [1.5,62,0.8],
    [3,65,1.2], [4.5,64,1.0,0.84], [6,62,1.4],
    [8,69,0.55], [8.75,72,0.55,0.86], [9.5,74,0.9], [11,69,1.2], [12.5,64,1.5]],
    0.195, -0.14, 0, (attack: 0.009, release: 0.11, wet: 0.28, cutoff: 5100));
line.(\lead, 110.5, [[0,77,0.7], [1.25,74,1.0], [3.5,72,0.7], [4.25,69,0.6],
    [5,65,1.8], [8,64,1.2], [9.5,62,1.3]], 0.105, 0.24,
    0, (color: 1, attack: 0.008, release: 0.15, wet: 0.55, cutoff: 4500));
line.(\piano, 123, [[0,57,1.1], [0,64,1.1], [1.5,62,1.4]], 0.11, -0.09, 0, (wet: 0.34));
[103.75, 111.5, 119.75].do { |beat, index| add.(\zap, beat, 0.16, 74 + (index * 2), 0.035, [-0.42,0.42,0.18][index]) };

// 33–40. A close room for the lamp vocal. The harmony opens toward F major.
groove.(32, \sparse, 0.53);
groove.(34, \sparse, 0.56);
groove.(36, \half, 0.61);
groove.(38, \light, 0.74);
line.(\piano, 128, [[0,55,2.8], [0,62,2.8], [8,53,3.4], [8,60,3.4]], 0.082, -0.14, 0, (wet: 0.28));
line.(\piano, 141, [[0,69,1.8], [3,76,1.8,0.82], [6,74,2.8], [11,69,1.4], [14,64,1.2]],
    0.135, -0.12, 0, (wet: 0.48));
line.(\lead, 156.25, [[0,57,1.15], [1.25,64,1.1,0.84], [2.5,62,1.0]], 0.145, 0.05,
    0, (attack: 0.018, release: 0.18, wet: 0.4, cutoff: 3500));

// 41–56. The complete hook is revealed. Counterphrases occupy its breaths.
8.do { |index| groove.(40 + (index * 2), \full, if(index < 4, 0.96, 1), index) };
line.(\lead, 160, hook, 0.195, -0.025, 0, (attack: 0.012, release: 0.18, wet: 0.38, cutoff: 4400));
line.(\lead, 192, hook, 0.20, -0.025, 0, (attack: 0.012, release: 0.18, wet: 0.42, cutoff: 4700));
line.(\lead, 160, [[5.85,74,0.7], [15.2,77,0.8], [22.7,74,0.65], [31.2,76,0.7]],
    0.084, 0.30, 0, (color: 1, attack: 0.006, release: 0.16, wet: 0.60, cutoff: 3800));
line.(\lead, 192, [[5.9,74,0.6], [15.25,76,0.65], [19.65,77,0.7], [22.7,74,0.6]],
    0.091, 0.30, 0, (color: 1, attack: 0.006, release: 0.15, wet: 0.58, cutoff: 4000));
line.(\piano, 160, [[0,50,2.6], [8,53,2.6], [16,58,2.6], [24,57,2.6],
    [32,50,2.6], [40,53,2.6], [48,58,2.6], [56,57,2.6]], 0.085, -0.25, 0, (wet: 0.33));
// One brief high answer marks the section's final cadence.
line.(\piano, 219, [[0,81,0.75], [1,77,0.75], [2,76,0.75], [3,74,1.4]], 0.10, 0.18, 0, (wet: 0.60));

// 57–64. Half-time weight falls away in stages. Beat 252 begins a full-bar breath.
groove.(56, \half, 0.87);
groove.(58, \half, 0.75);
groove.(60, \sparse, 0.64);
groove.(62, \hinge, 0.52);
line.(\lead, 224, [[0,69,3.4], [4,65,2.4,0.84], [8,67,3.3], [12,62,3.2],
    [16,57,3.8,0.85]], 0.17, -0.04, 0, (attack: 0.03, release: 0.40, wet: 0.75, cutoff: 3400));
line.(\piano, 242, [[0,69,2.4], [4,64,1.9,0.82], [7,62,2.2]], 0.115, -0.14, 0, (wet: 0.65));
// Short hinge ends on beat 251.5, leaving the next downbeat uncovered.
add.(\ghost, 250.75, 0.12, 38, 0.08, -0.25);
add.(\hat, 251.5, 0.12, 42, 0.09, 0.27);

// 65–80. A new connected eight-bar tune, first at the piano, then in the AM voice.
// Its longer F–E–D answer belongs to this central scene and the final return.
line.(\piano, 256, middle, 0.16, -0.08, 0, (wet: 0.55));
line.(\lead, 288, middle, 0.165, 0.015, 0, (attack: 0.025, release: 0.25, wet: 0.63, cutoff: 3500));
groove.(64, \sparse, 0.45);
groove.(68, \sparse, 0.47);
groove.(72, \half, 0.58);
groove.(74, \sparse, 0.54);
groove.(76, \half, 0.63);
groove.(78, \half, 0.67);
// Left-hand piano answers occur after melodic releases, never on every chord change.
line.(\piano, 263.5, [[0,53,1.3], [8,52,1.3], [24,50,1.3]], 0.09, -0.28, 0, (wet: 0.43));
line.(\piano, 288, [[7.5,72,1.1], [15.5,74,1.15], [23.8,77,1.3], [31.5,76,0.85]],
    0.095, 0.24, 0, (wet: 0.6));

// 81–88. The middle melody's first cell becomes a measured rebuilding sequence.
groove.(80, \light, 0.72);
groove.(82, \build, 0.80);
groove.(84, \full, 0.88, 1);
groove.(86, \stop, 0.96);
line.(\piano, 320, [[0,65,1.65], [2,64,1.3], [3.5,62,2.1], [8,67,1.8], [10,69,1.4], [12,64,2.0]],
    0.135, -0.16, 0, (wet: 0.38));
line.(\lead, 336, [[0,65,1.4], [1.5,69,1.0], [3,72,1.6], [5,70,1.0,0.85],
    [6.5,69,1.3], [8,65,1.65], [10,64,1.75], [12,62,1.75]],
    0.18, -0.02, 0, (attack: 0.013, release: 0.18, wet: 0.4, cutoff: 4700));
add.(\snare, 348, 0.2, 38, 0.16, -0.05);
add.(\ghost, 348.75, 0.14, 38, 0.07, 0.18);
add.(\snare, 349.5, 0.2, 38, 0.19, -0.07);
add.(\zap, 350.5, 0.2, 74, 0.04, -0.36);

// 89–104. The new tune rises an octave above the original hook's harmonic route.
// The full high vocal owns beats 388–400, with the AM voice held clear of it.
8.do { |index| groove.(88 + (index * 2), \full, 1, index) };
line.(\lead, 352, middle, 0.185, -0.03, 12,
    (attack: 0.014, release: 0.20, wet: 0.50, cutoff: 4600));
line.(\piano, 352, [[0,57,1.8], [3,64,1.8], [6,62,1.8],
    [16,62,1.8], [19,69,1.8], [22,65,1.8]], 0.105, -0.22, 0, (wet: 0.32));
line.(\piano, 384, [[0,50,2.4], [0,57,2.4], [8,53,2.4]], 0.09, -0.20, 0, (wet: 0.28));
line.(\lead, 400, [[0,77,2.8], [3,81,1.0,0.86], [4,84,1.7], [6,82,1.0,0.88],
    [7,81,1.0,0.84], [8,77,2.0], [10,76,2.1,0.88], [12,74,3.6]],
    0.18, -0.03, 0, (attack: 0.014, release: 0.22, wet: 0.55, cutoff: 4600));
line.(\piano, 407.5, [[0,62,1.4], [4,57,1.6], [6.5,64,1.0]], 0.095, 0.20, 0, (wet: 0.38));

// 105–112. A compact culmination trades the high tune back to the low hook.
groove.(104, \full, 1.02, 1);
groove.(106, \cut, 1.00);
groove.(108, \full, 0.96, 1);
groove.(110, \stop, 0.84);
line.(\lead, 416, [[0,57,1.7], [1.75,64,1.2,0.86], [3,62,2.2],
    [5.5,65,0.65], [6.25,69,0.65], [7,74,0.9],
    [8,77,2.3], [10.75,76,1.2,0.86], [12.25,74,2.8],
    [16,74,1.9], [18,69,1.4,0.86], [20,65,2.6], [23,64,0.8,0.84],
    [24,62,3.5]], 0.195, -0.025, 0, (attack: 0.01, release: 0.20, wet: 0.50, cutoff: 4700));
line.(\lead, 416, [[15.25,81,0.65], [22.8,77,0.65]], 0.088, 0.30, 0,
    (color: 1, attack: 0.008, release: 0.20, wet: 0.62, cutoff: 3900));
line.(\piano, 416, [[0,50,2.2], [8,53,2.2], [16,58,2.2], [24,57,2.2],
    [28,69,1.4], [30,64,1.5,0.84]], 0.105, -0.18, 0, (wet: 0.52));

// 113–120. F major returns briefly before each layer gives up its pulse.
groove.(112, \half, 0.74);
groove.(114, \sparse, 0.60);
groove.(116, \sparse, 0.49);
groove.(118, \sparse, 0.39);
line.(\piano, 448, [[0,65,2.8], [3,64,1.25,0.85], [4.25,62,3.3],
    [8,67,2.6], [11,64,3.1], [16,69,2.3], [19,76,2.0,0.84],
    [22,74,3.5], [28,69,2.5]], 0.13, -0.10, 0, (wet: 0.68));
line.(\lead, 472, [[0,57,2.4]], 0.10, 0.06, 0,
    (attack: 0.04, release: 0.50, wet: 0.9, cutoff: 2900));

// 121–128. The final sung echo has the room to itself. E5 remains above open D.
add.(\bass, 480, 1.0, 26, 0.14, 0);
add.(\kick, 480, 0.25, 36, 0.19, 0);
line.(\piano, 480, [[0,69,2.8], [3,74,2.7,0.85]], 0.105, -0.08, 0, (wet: 0.75));
line.(\piano, 496, [[0,74,2.6,0.85], [4,76,3.1]], 0.09, -0.04, 0, (wet: 0.92));

~swrEvents = events.asArray.sort { |a, b| a.beat < b.beat };
)
