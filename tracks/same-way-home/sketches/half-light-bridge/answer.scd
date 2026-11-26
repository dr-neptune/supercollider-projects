// Eight-bar answer between the B-flat call and the closing C suspension.
(
var start = 160, finish = 192;
var replacePassage = { |original, phrase|
    var before = original.select { |event| event[\beat] < start }.collect { |event|
        var outgoing = event;
        if([\pad, \bass].includes(event[\kind]) and: { event[\beat] + event[\duration] > start }) {
            outgoing = event.copy;
            outgoing[\duration] = start - event[\beat];
            if(event[\kind] == \pad) { outgoing[\release] = 0.45 }
        };
        outgoing
    };
    var after = original.select { |event| event[\beat] >= finish };
    before ++ phrase.asArray.sortBy(\beat) ++ after
};
var melody = { |notes|
    var phrase = List.new;
    var hand = { |rows, pan, color, send|
        rows.do { |n|
            phrase.add((beat: start + n[0], pitch: n[1], strength: n[2], decay: n[3],
                pan: pan, color: color, send: send))
        }
    };
    // The former answering hand takes the call. F4–C5–B-flat4 recalls the opening an octave higher.
    hand.([
        [0.5,62,0.88,0.92], [2,69,0.82,1.10], [4,67,0.86,1.40],
        [8.5,65,0.88,0.98], [10,72,0.91,1.50], [12.5,70,0.82,1.09],
        [15,67,0.60,0.58], [18.5,65,0.67,0.78], [20,69,0.63,0.98],
        [23,67,0.57,0.57], [26,65,0.57,1.02], [28.5,62,0.51,0.83]
    ], 0.12, 0.38, 0.10);
    // Under the rise, B-flat and F colour G minor; G and D open E-flat major.
    // The low hand comes forward again over D, then walks back to the old suspension.
    hand.([
        [1.5,58,0.51,0.92], [5.5,65,0.54,0.77], [7,62,0.46,0.52],
        [8,55,0.56,1.12], [11.5,62,0.56,1.05], [14,58,0.54,0.79],
        [16.5,58,0.86,0.96], [18,65,0.80,0.96], [20,62,0.85,1.09],
        [24.5,63,0.81,1.00], [26,67,0.76,1.05], [28.5,60,0.78,0.94],
        [30.5,58,0.63,0.58]
    ], -0.07, 0.41, 0.08);
    replacePassage.(notes, phrase)
};
var backing = { |events|
    var phrase = List.new;
    var drum = { |kind, hits, duration, rate, pan, send|
        hits.do { |n| phrase.add((kind: kind, beat: start + n[0], amp: n[1],
            duration: duration, rate: rate, pan: pan, wet: send)) }
    };
    // Gm9 -> E-flatmaj9 -> B-flat/D -> E-flat over B-flat. C arrives in the old closing phrase.
    [
        [0,43,2.85,0.106], [4.75,43,1.80,0.083], [7,38,0.70,0.067],
        [8,39,3.25,0.105], [13,39,1.68,0.084],
        [16,38,2.96,0.105], [20,38,1.90,0.083], [22.75,41,0.77,0.065],
        [24,34,2.75,0.104], [28.5,34,1.72,0.083]
    ].do { |n| phrase.add((kind: \bass, beat: start + n[0], pitch: n[1],
        duration: n[2], amp: n[3], pan: 0)) };
    drum.(\kick, [[0,0.27],[4.75,0.25],[7.25,0.13],[8,0.32],[13,0.22],
        [16,0.32],[20,0.25],[22.75,0.14],[24,0.28],[28.5,0.18]], 0.44, 1, 0, 0.015);
    drum.(\snare, [[2.035,0.16],[6.035,0.15],[10.035,0.175],[14.035,0.13],
        [18.035,0.18],[22.035,0.14],[26.035,0.16]], 0.24, 1.26, -0.045, 0.024);
    drum.(\ghost, [[7.72,0.04],[15.72,0.045],[21.72,0.04]], 0.14, 0.91, 0.065, 0.012);
    drum.(\hat, [[3.5,0.045],[9.5,0.043],[17.5,0.048],[23.5,0.042]], 0.12, 0.85, 0.075, 0.025);
    replacePassage.(events, phrase)
};
(melody: melody, backing: backing)
)
