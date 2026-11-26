// Edit beats in the 110-bar cut. The first hand vaults a fourth and folds
// back a third; the other hand answers with the late cascade's inverted turn.
(
var notes = List.new;
var note = { |at, pitch, weight, decay, pan, shade, send|
    notes.add([at, pitch, weight * 0.075, decay, pan, shade, send])
};
var turn = { |at, times, pitches, weight, length, pan|
    times.do { |offset, i|
        note.(at + offset, pitches[i], weight * [1, 0.79, 0.92][i],
            length * [1.06, 0.8, 1.22][i], pan + [0, 0.035, -0.02][i],
            [0.77, 0.64, 0.73][i], [0.34, 0.28, 0.46][i])
    }
};

// Give the cloud a tune before the first backbeat. The third note hangs
// across the gap, and the low hand answers from the other side.
turn.(1,     [0, 0.625, 1.125], [72,77,74], 0.98, 0.91,  0.17);
turn.(4.75,  [0, 0.50,  0.875], [69,64,67], 0.83, 0.86, -0.26);
// Displace the same tune into the backbeat, then give the high C its space.
turn.(10.75, [0, 0.50,  0.875], [72,77,74], 0.93, 0.83,  0.20);
turn.(14.25, [0, 0.375, 0.875], [74,69,72], 0.84, 0.76, -0.22);

// Over the B-flat change, exchange the tune in two registers. Leave the
// empty following bar to the original grain flutter.
turn.(36.25, [0, 0.5, 1.0], [72,77,74], 0.97, 0.83,  0.20);
turn.(39.25, [0, 0.5, 1.0], [74,69,72], 0.87, 0.74, -0.24);
turn.(41.25, [0, 1/3, 2/3], [77,82,79], 1.04, 0.73,  0.23);
turn.(43.75, [0, 0.5, 1.0], [70,65,67], 0.85, 0.84, -0.26);
note.(46, 76, 0.86, 1.43, -0.03, 0.61, 0.53);

// Three steps of acceleration, then let the snare own the silence.
// The short sheet resolves down onto F, which stays above the returning pulse.
turn.(56,     [0, 0.5, 1],     [70,75,72], 0.91, 0.75, -0.19);
turn.(57.75,  [0, 1/3, 2/3],   [72,77,74], 0.97, 0.66,  0.18);
turn.(59.125, [0, 0.25, 0.50], [74,79,76], 1.01, 0.61, -0.13);
turn.(60,     [0, 0.25, 0.50], [76,81,77], 1.00, 0.63,  0.22);
note.(61.0, 79, 0.92, 0.72, 0.05, 0.74, 0.32);
note.(64, 77, 1.05, 2.05, 0.04, 0.74, 0.63);
turn.(70.125, [0, 0.375, 0.75], [74,69,72], 0.89, 0.84, -0.25);
turn.(73.125, [0, 0.5, 1.0],    [67,72,69], 0.82, 1.08,  0.17);

// After the first rush, the original call slips under the bass handover.
// The final D rings over the walking figure and the strings return to the cut.
turn.(128.5, [0, 0.75, 1.5],    [72,77,74], 0.93, 1.04,  0.19);
turn.(132.75,[0, 0.75, 1.375],  [65,60,62], 0.97, 1.11, -0.22);
turn.(136.5, [0, 0.50, 1.0],    [69,74,71], 0.88, 0.81,  0.16);
note.(139.25, 67, 0.72, 0.90, -0.20, 0.51, 0.37);
note.(141.50, 74, 0.86, 1.18,  0.06, 0.66, 0.48);

{ |score, start, bars, bus, group, allocate|
    var first = start * 4, end = first + (bars * 4);
    // Exchange the old answering/eighth-note figures for the new gestures
    // in these four windows. Keep the held C, first rush and grain sends.
    var exchanges = [[12,16], [36,40], [56,64], [132,136]];
    if(first < 144 and: { "SWN_LAYER".getenv != "backing" }) {
        var rows = score.score.reject { |row|
            var cmd = row[1];
            var beat = (((row[0] - 0.12) * 2.6) + first).round(0.000001);
            cmd[0] == \s_new and: { cmd[1] == \swhReflectionVoice and: {
                exchanges.any { |span| beat >= span[0] and: { beat < span[1] } }
            } }
        }.as(List);
        notes.do { |n|
            if(n[0] >= first and: { n[0] < end }) {
                rows.add([0.12 + ((n[0] - first) * (60/156)), [\s_new, \swhReflectionVoice,
                    allocate.(), 0, group, \out, bus, \grainBus, bus + 14,
                    \freq, n[1].midicps, \amp, n[2], \decay, n[3],
                    \pan, n[4], \color, n[5], \send, n[6]]])
            }
        };
        score.score = rows.asArray
    }
}
)
