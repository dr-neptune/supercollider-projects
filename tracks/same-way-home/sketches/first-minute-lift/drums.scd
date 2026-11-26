// Edit beats in the 110-bar cut. Use the same circuit kit, drum bus and dub return.
(
var kick = \swhCircuitKick, rim = \swhCircuitGhost;
var kit = [kick, rim, \swhCircuitSnare, \swhCircuitHat];
var beatSec = 60/156;
// Beat, voice, level, hold (seconds), tuning, pan, dub send.
var extra = [
    // Two feet and a rim anticipate the first full drum bar.
    [5.5,   kick, 0.205, 0.15, 1.045, 0, 0.020],
    [6.25,  kick, 0.275, 0.20, 0.985, 0, 0.030],
    [7.25,  rim, 0.118, 0.090, 1.14, -0.14, 0.085],
    [35.5,  kick, 0.275, 0.17, 1.015, 0, 0.022],
    [36.25, kick, 0.320, 0.20, 0.985, 0, 0.033],
    [37.25, rim, 0.123, 0.085, 1.09, 0.16, 0.075],

    // Three low points frame the accelerating hands and the release of their high A.
    [96,      kick, 0.350, 0.24, 0.96, 0, 0.028],
    [105.625, kick, 0.225, 0.13, 1.04, 0, 0.016],
    [116,     kick, 0.235, 0.19, 0.98, 0, 0.021],

    // The rim now calls first. A final kick doubles the returning bass downbeat.
    [132.75, rim, 0.105, 0.11, 0.89, -0.11, 0.070],
    [134.5,  kick, 0.190, 0.13, 1.04, 0, 0.018],
    [135.25, kick, 0.235, 0.16, 1.015, 0, 0.022],
    [136,    kick, 0.295, 0.22, 0.98, 0, 0.025]
];
{ |score, start, bars, bus, group, allocate|
    var first = start * 4, end = first + (bars * 4);
    if(first <= extra.last[0] and: { "SWN_LAYER".getenv != "lead" }) {
        var rows = List.new;
        score.score.do { |row|
            var at = first + ((row[0] - 0.12) / beatSec), cmd = row[1], newRow = row;
            if(cmd[0] == \s_new and: { kit.includes(cmd[1]) }) {
                // Bar 16 still has its five strokes. Move them two beats earlier:
                // the snare on beat 62 closes the phrase, with clear air before beat 64.
                case
                { at >= 62.99999 and: { at < 63.99999 } } {
                    newRow = [row[0] - (2 * beatSec), cmd]
                }
                { cmd[1] == kick and: { (at - 62.75).abs < 0.00001 } } { newRow = nil }
                { cmd[1] == kick and: { (at - 64).abs < 0.00001 } } {
                    cmd = cmd.copy;
                    cmd[cmd.indexOf(\amp) + 1] = 0.435;
                    cmd[cmd.indexOf(\hold) + 1] = 0.255;
                    cmd[cmd.indexOf(\rate) + 1] = 0.97;
                    newRow = [row[0], cmd]
                };
            };
            if(newRow.notNil) { rows.add(newRow) }
        };
        extra.do { |hit|
            if(hit[0] >= first and: { hit[0] < end }) {
                rows.add([0.12 + ((hit[0] - first) * beatSec),
                    [\s_new, hit[1], allocate.(), 0, group, \out, bus + 4, \roomBus, bus + 10,
                        \amp, hit[2], \hold, hit[3], \rate, hit[4], \pan, hit[5], \send, hit[6]]])
            }
        };
        score.score = rows.asArray
    }
}
)
