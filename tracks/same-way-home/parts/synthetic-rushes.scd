// Phrase-ending rushes over the accepted fully synthetic drum voices.
// Timing is intentional and repeatable; quiet ghost taps retain their own role.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var baseEvents;
(file.absolutePath.dirname +/+ "../../../instruments/synthetic-drums.scd").load;
baseEvents = ~swhBreakEvents;
~swhCircuitInstruments[\rush] = \swhCircuitSnare;
~swhCircuitInstruments[\zap] = \swhCircuitZap;

~swhBreakEvents = { |style, bar|
    var events = baseEvents.(style, bar), cycle = bar % 8;
    var add = { |step, kind, amp, hold, rate = 1, pan = 0, send = 0.1, shade = 1|
        events = events.add([step, kind, amp, hold, rate, pan, 0, send, shade]);
    };
    var rush = { |steps, levels, rates, shades, pans|
        steps.do { |step, index|
            add.(step, \rush, levels.wrapAt(index), 0.035,
                rates.wrapAt(index), pans.wrapAt(index), 0.10, shades.wrapAt(index));
        };
    };
    if(style == \walk) {
        switch(cycle,
            1, {
                // Tighten an accelerating pickup into the next guitar cell.
                events = events.reject { |e| [\hat, \openhat].includes(e[1]) and: { e[0] >= 14 } };
                rush.([14,14.75,15.25,15.625,15.875],
                    [0.065,0.085,0.11,0.14,0.17], [1,1.04,0.98,1.08,1.12],
                    [0.95,1.03,0.93,1.10,1.18], [-0.12,-0.05,0.03,0.10,0.15]);
            },
            2, {
                // Small, quiet digital interruptions between the main hits.
                [6,6.25,6.5].do { |step, index|
                    add.(step, \ghost, [0.035,0.027,0.020][index], 0.04,
                        1, [-0.30,0.05,0.30][index], 0.07, [1.8,0.75,2.2][index]);
                };
                add.(9.5, \zap, 0.075, 0.12, 1.5, -0.16, 0.13, 1.2);
            },
            3, {
                // Replace the old three-hit fill with a longer, irregular rush.
                events = events.reject { |e|
                    ([\tomhi,\tomlo].includes(e[1]) and: { e[0] >= 13 })
                    or: { [\snare,\hat,\openhat].includes(e[1]) and: { e[0] >= 14.4 } }
                };
                rush.([12.75,13.5,14,14.5,15,15.25,15.5,15.75,15.875],
                    [0.08,0.13,0.10,0.17,0.12,0.16,0.14,0.20,0.12],
                    [1.20,1.12,1.04,0.96,0.90], [0.94,1.08,0.86,1.14],
                    [-0.16,-0.10,0,0.10,0.16,0.04,-0.08,0.12,0]);
            },
            5, {
                // Three against two: a brief rush resolves onto the backbeat.
                rush.([10,10 + (2/3),11 + (1/3)], [0.09,0.13,0.18],
                    [0.9,1.0,1.15], [0.9,1.0,1.1], [-0.12,0,0.12]);
            },
            6, {
                [3.25,3.5,3.75].do { |step,index|
                    add.(step, \ghost, [0.028,0.035,0.022][index], 0.035,
                        1, [0.28,-0.25,0.12][index], 0.06, [2.1,0.65,1.5][index]);
                };
            },
            7, {
                // The last backbeat dissolves into a rush, then a short clear gap.
                events = events.reject { |e|
                    ([\tomhi,\tomlo,\rim].includes(e[1]) and: { e[0] >= 13 })
                    or: { [\snare,\hat,\openhat,\ghost].includes(e[1]) and: { e[0] >= 10 } }
                };
                rush.([10.5,11.25,11.75,12.25,13,13.5,14,14.25,14.5,14.75],
                    [0.10,0.14,0.08,0.18,0.12,0.17,0.09,0.15,0.12,0.18],
                    [1,0.92,1.12,0.84,1.18], [1.1,0.85,1.2,1,0.92],
                    [-0.14,0.14,-0.08,0.08,0]);
                add.(15.25, \zap, 0.075, 0.10, 0.7, 0.18, 0.13, 0.85);
            }
        );
    };
    events.sort { |a,b| a[0] < b[0] };
};
)
