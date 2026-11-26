// Eight bars at source beat 448. The strings supply the upper chord tones.
(
{ |events|
    var start = 448, finish = 480;
    var before = List.new, bridge = List.new, after = List.new;
    var bass = [
        // D-flat add9; the fifth anticipates the change of bass.
        [0,37,2.65,0.103], [4,37,1.65,0.081], [6.75,44,0.68,0.065],
        // A-flat over C, with more space around its second statement.
        [8,36,2.70,0.100], [12,36,1.82,0.083],
        // B-flat add9: the bass answers late, then touches its fifth.
        [16,34,3.05,0.105], [20.75,34,1.40,0.084], [23,41,0.58,0.066],
        // C sus4 resolves above the same C2; let its tail clear the downbeat.
        [24,36,2.70,0.100], [28,36,1.45,0.080]
    ];
    var kit = { |kind, hits, duration, rate, pan, send|
        hits.do { |hit|
            bridge.add((kind: kind, beat: start + hit[0], amp: hit[1],
                duration: duration, rate: rate, pan: pan, wet: send))
        }
    };
    events.do { |event|
        var at = event[\beat], outgoing;
        if(at < start) {
            outgoing = event;
            if([\pad, \bass].includes(event[\kind]) and: { (at + event[\duration]) > start }) {
                outgoing = event.copy;
                outgoing[\duration] = start - at;
                if(event[\kind] == \pad) { outgoing[\release] = 0.45 }
            };
            before.add(outgoing)
        };
        if(at >= finish) { after.add(event) }
    };
    bass.do { |note|
        bridge.add((kind: \bass, beat: start + note[0], pitch: note[1],
            duration: note[2], amp: note[3], pan: 0))
    };
    // The first kick waits a bar. The little late snaps give the slower pocket a gait.
    kit.(\kick, [[4,0.31],[8,0.34],[9.5,0.16],[12.75,0.23],
        [16,0.34],[19.5,0.17],[20.75,0.24],[24,0.32]], 0.46, 1, 0, 0.015);
    kit.(\snare, [[2.035,0.170],[6.035,0.143],[10.035,0.177],
        [18.035,0.182],[22.035,0.153],[26.035,0.170]], 0.24, 1.26, -0.045, 0.024);
    kit.(\ghost, [[5.72,0.044],[13.5,0.052],[21.72,0.045]], 0.14, 0.91, 0.065, 0.012);
    kit.(\hat, [[15.5,0.041],[17.5,0.052],[25.5,0.049],[27.5,0.038]],
        0.12, 0.85, 0.075, 0.025);
    before.asArray ++ bridge.asArray.sortBy(\beat) ++ after.asArray
}
)
