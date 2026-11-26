// The same eighth-note hand acquires a tune, crosses to the bass and loosens again.
(
{ |original|
    var notes = List.new;
    var anchor = original.detect { |n| n[\beat] == 255 and: { n[\pitch] == 81 } };
    // Chord-specific fingering keeps common tones under the same hand.
    var voicings = (
        f9: [65,69,72,76,79,81], f69: [65,69,72,74,79,81],
        fClose: [65,69,72,76,79,81], bb: [65,70,74,76,77,81],
        bbClose: [65,70,74,77,79,81], c69: [64,67,72,74,76,79],
        cClose: [64,67,72,74,76,79], sus: [67,69,72,74,77,79],
        common: [57,64,69,76,76,81]
    );
    var patterns = (
        rest: [], spark: [0,nil,nil,nil,nil,nil,2],
        outline: [0,nil,nil,1,nil,nil,2], reply: [nil,nil,1,2,nil,nil,0],
        walk: [0,1,nil,2,nil,1,2], lift: [0,1,2,3,nil,1,2],
        open: [0,1,2,3,2,1,3], high: [0,1,2,3,2,3,4,3],
        rise: [0,1,2,3,2,4,5], fall: [4,2,nil,3,1,nil,2],
        low: [0,nil,1,2,nil,nil,1], pickup: [nil,nil,nil,nil,nil,nil,0,1]
    );
    var weights = [0.78,0.51,0.55,0.86,0.50,0.57,0.85,0.53];
    var lengths = [0.91,0.58,0.66,1.12,0.61,0.66,1.24,0.59];
    var add = { |at, pitch, strength, decay, pan, color, send|
        notes.add((beat: at, pitch: pitch, strength: strength, decay: decay,
            pan: pan, color: color, send: send))
    };
    var play = { |firstBar, endBar, phrase, level, octave = 0, stretch = 1|
        (firstBar..(endBar - 1)).do { |bar|
            var start = bar * 4;
            var chord = ~swiChordSpans.detect { |span|
                start >= span[\beat] and: { start < (span[\beat] + span[\duration]) }
            };
            var pitches = voicings[chord[\name]];
            var shape = patterns[phrase.wrapAt(bar - firstBar)];
            shape.do { |degree, slot|
                var at = start + (slot * 0.5), accent = [0,3,6].includes(slot);
                // At a drum turnaround the upper hand lifts off the keys.
                if(degree.notNil and: { ~swhFlourishWindows.any { |w|
                    at >= w[0] and: { at < w[1] }
                }.not }) {
                    add.(at, pitches[degree] + octave, weights[slot] * level,
                        lengths[slot] * stretch, if(slot == 0, -0.11, if(accent, 0.085, -0.035)),
                        if(accent, 0.52, 0.35), if(accent, 0.40, 0.24));
                }
            };
        }
    };

    if(anchor.isNil) { Error("The held encounter A is missing").throw };
    notes.add(anchor);

    // Arrival. The low hand names the chord, then the higher hand finishes it.
    play.(0,8,[\rest,\spark,\rest,\outline,\rest,\reply,\spark,\rest],0.68,-12,1.42);
    play.(8,16,[\outline,\rest,\walk,\reply,\outline,\spark,\rest,\pickup],0.72,0,1.24);
    play.(16,30,[\walk,\reply,\lift,\rest,\walk,\outline,\open,\reply],0.86);
    play.(30,36,[\outline,\walk,\lift,\fall,\spark,\pickup],0.87);
    // The roof of each phrase gets higher, but the answering bar grows quieter.
    play.(36,48,[\walk,\lift,\open,\reply,\high,\fall,\outline,\rest],0.92);
    play.(48,56,[\walk,\lift,\high,\fall,\open,\rise,\reply,\spark],0.94);
    play.(56,58,[\outline,\rest],0.62,-12,1.40);

    // Bars 59–68 are supplied by the approved encounter sketch.
    play.(68,72,[\spark,\rest,\reply,\rest],0.66,0,1.34);
    play.(72,80,[\low,\reply,\walk,\rest,\outline,\lift,\walk,\pickup],0.78);
    // Return. A–E–D first sounds downstairs; the lead comes back in through the gaps.
    play.(80,88,[\rest,\reply,\walk,\outline,\rest,\reply,\lift,\walk],0.82);
    play.(88,104,[\walk,\lift,\open,\fall,\walk,\reply,\high,\rest],0.93);
    // Lower the hand briefly, then let an upper inversion take over the same rhythm.
    play.(104,108,[\low,\walk,\outline,\pickup],0.83,-12);
    play.(108,116,[\fall,\walk,\lift,\reply,\fall,\walk,\open,\rest],0.91);
    play.(116,120,[\walk,\open,\fall,\rest],0.88);

    // The last ascent. Keep the pedal strong when the upper line starts crossing it.
    play.(120,126,[\rest,\outline,\walk,\lift,\open,\high],0.94);
    play.(126,130,[\walk,\open,\high,\rise],0.99);
    add.(520,84,1.0,4.35,0.015,0.63,0.78);
    // One bar of ringout, then answers below the crest.
    play.(131,136,[\pickup,\low,\fall,\reply,\rest],0.77,0,1.25);
    play.(136,148,[\walk,\reply,\open,\rest,\outline,\fall,\spark,\rest],0.80);
    play.(148,154,[\outline,\reply,\rest,\low,\spark,\rest],0.65,-12,1.42);
    add.(616,57,0.56,1.95,-0.08,0.29,0.48);
    add.(617.5,64,0.51,2.00,0.08,0.30,0.55);
    add.(624,57,0.50,2.35,-0.07,0.26,0.55);
    add.(627,64,0.44,2.35,0.08,0.25,0.58);
    add.(632,57,0.37,2.90,-0.06,0.21,0.58);
    add.(635,64,0.30,2.40,0.09,0.21,0.61);
    notes.asArray.sort { |a,b| a[\beat] < b[\beat] }
}
)
