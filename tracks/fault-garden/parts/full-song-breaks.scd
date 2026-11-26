// The same recorded break opens and closes the song at different densities.
(
var family = (thisProcess.nowExecutingPath.dirname +/+ "held-chorus-breaks.scd").load;
var prepare = family[\prepareHits], heldHits = family[\hits];
var intro, accepted, bassFeature, secondHook, breakdown, rebuild, finalHook, outro, bars;
var bassCall, bassAnswer, bassFill, backbeat, rollingFill, finalPickup;

intro = [[], [], [], [], [], [], [], prepare.([
    [2.46, \room, 0.29, -0.48, 0.180, -0.22],
    [3.18, \hatTight, 0.24, 0.83, 0.052, 0.18],
    [3.53, \snareSoft, 0.46, 0.81, 0.078],
    [3.76, \wire, 0.28, 1.12, 0.042, -0.18],
    [3.92, \wire, 0.23, 1.44, 0.025, 0.14]
])];

accepted = ((0..7) ++ [4, 5, 6, 7]).collect(heldHits);

// Two roomy kick figures and a reliable 2/4 leave the bass space to answer.
bassCall = [
    [0, \kickLow, 0.76, 0.94, 0.129], [0.52, \hatTight, 0.31],
    [1, \snare, 0.70, 0.96, 0.133], [1.55, \hat, 0.31],
    [2.19, \kickDry, 0.58, 1.02, 0.090], [2.51, \hatEdge, 0.29],
    [3, \snareHard, 0.73, 0.97, 0.126]
];
bassAnswer = [
    [0, \kick, 0.73, 0.96, 0.127], [1, \snare, 0.71, 0.98, 0.130],
    [1.74, \hatTight, 0.23], [2.51, \kickHat, 0.63, 1.00, 0.100],
    [3, \snareHard, 0.70, 0.97, 0.122], [3.55, \hatEdge, 0.26]
];
bassFill = [
    [[3.69, \wire, 0.24, 1.09, 0.043, -0.19]],
    [[3.51, \room, 0.27, -0.69, 0.077, 0.24],
        [3.81, \snareSoft, 0.38, 1.27, 0.043, -0.14]],
    [[3.66, \wire, 0.26, 1.21, 0.040, -0.12],
        [3.86, \wire, 0.23, 0.90, 0.028, 0.18]],
    [[3.51, \room, 0.30, -0.72, 0.066, -0.19],
        [3.74, \snareSoft, 0.40, 0.92, 0.038, 0.10],
        [3.89, \wire, 0.29, 1.28, 0.031, 0.24]]
];
bassFeature = 16.collect { |index|
    var rows = if(index.even) { bassCall } { bassAnswer };
    if((index % 4) == 3) {
        rows = rows.select { |row| row[0] < 3.5 } ++ bassFill[index.div(4)];
    };
    prepare.(rows)
};

secondHook = (0..11).collect { |index|
    if(index == 11) {
        // Leave the last beat clear before the chord rings by itself.
        accepted[index].select { |hit| hit[0] <= 2.51 }
    } {
        var groove = if(index < 2) { heldHits.(4 + index) } { accepted[index] };
        if(index == 5) {
            groove.select { |hit| hit[0] <= 3 }
                ++ prepare.([[3.52, \room, 0.35, -0.74, 0.135, 0.23]])
        } {
            groove
        }
    }
};

// Leave the minor bloom exposed. The few sounds here are reversed tails.
breakdown = [
    [], prepare.([[2.14, \room, 0.18, -0.41, 0.230, 0.32]]), [], [],
    [], prepare.([[3.05, \room, 0.22, -0.64, 0.174, -0.31]]), [], []
];

rebuild = [
    prepare.([[3, \snareSoft, 0.32, 0.75, 0.129]]),
    prepare.([[1, \snareSoft, 0.38, 0.81, 0.128], [3.54, \hatTight, 0.24]]),
    prepare.([[1, \snareSoft, 0.48, 0.83, 0.133], [2.50, \hat, 0.27],
        [3, \snare, 0.54, 0.86, 0.130]]),
    prepare.([[0, \kickLow, 0.58, 0.92, 0.134], [0.51, \hatTight, 0.29],
        [1, \snareSoft, 0.53, 0.89, 0.126], [2.53, \hat, 0.33],
        [3, \snare, 0.57, 0.92, 0.130], [3.71, \wire, 0.26, 1.31, 0.038]]),
    prepare.(bassCall), prepare.(bassAnswer), heldHits.(4),
    heldHits.(6).select { |hit| hit[0] <= 3 } ++ prepare.([
        [3.35, \room, 0.35, -0.74, 0.069, -0.24],
        [3.52, \snareSoft, 0.45, 0.91, 0.043, 0.16],
        [3.67, \wire, 0.41, 1.24, 0.034, -0.22],
        [3.80, \snareSoft, 0.42, 1.43, 0.033, 0.24],
        [3.93, \wire, 0.34, 1.55, 0.021, -0.14]
    ])
];

backbeat = [
    [0, \kick, 0.84, 1.01, 0.131], [0.48, \hat, 0.46],
    [0.76, \kickDry, 0.49, 1.14, 0.058], [1, \snareHard, 0.88, 1.04, 0.137],
    [1.52, \hatEdge, 0.48, 1.11, 0.077], [1.81, \kickLow, 0.53, 0.98, 0.077],
    [2, \kickHat, 0.75, 1.01, 0.113], [2.47, \hatOpen, 0.46, 1.02, 0.106],
    [2.78, \kickDry, 0.48, 1.10, 0.058], [3, \snare, 0.87, 1.02, 0.136]
];

// The final fill squeezes out a little more room each time, then the bar-80
// cutoff clears beat three for the bass and the C-sharp to C-natural turn.
rollingFill = [
    [3.38, \room, 0.35, -0.78, 0.073, -0.28],
    [3.58, \wire, 0.34, 0.83, 0.030, 0.25],
    [3.68, \snareSoft, 0.43, 1.02, 0.031, -0.24],
    [3.77, \wire, 0.38, 1.31, 0.030, 0.24],
    [3.85, \snareSoft, 0.45, 1.51, 0.028, -0.30],
    [3.94, \wire, 0.34, 1.68, 0.019, 0.20]
];
finalPickup = [
    [0, \kick, 0.79, 0.96, 0.129], [0.51, \hatTight, 0.37],
    [1, \snare, 0.84, 0.98, 0.122],
    [1.33, \snareSoft, 0.43, 1.28, 0.034, -0.17],
    [1.49, \wire, 0.36, 1.06, 0.041, 0.29],
    [1.65, \snareSoft, 0.43, 0.85, 0.039, -0.27],
    [1.81, \room, 0.31, -0.78, 0.054, 0.16]
];
finalHook = 16.collect { |index|
    switch(index,
        0, { heldHits.(4) },
        3, { prepare.(backbeat ++ [[3.53, \hatTight, 0.32], [3.81, \wire, 0.32, 1.31, 0.032]]) },
        7, { prepare.(backbeat ++ rollingFill) },
        11, { prepare.(backbeat ++ rollingFill.drop(2)) },
        13, { prepare.(backbeat ++ rollingFill.drop(1)) },
        14, { prepare.(backbeat ++ rollingFill) },
        15, { prepare.(finalPickup) },
        { heldHits.(4 + (index % 4)) }
    )
};

outro = [
    prepare.([[0, \kickLow, 0.67, 0.91, 0.153], [0.54, \hatOpen, 0.32, 0.83, 0.125],
        [3, \snareSoft, 0.39, 0.80, 0.145]]),
    prepare.([[2.52, \room, 0.23, -0.49, 0.215, 0.19]]), [], [], [], [], [], []
];

bars = intro ++ accepted ++ bassFeature ++ secondHook ++ breakdown ++ rebuild ++ finalHook ++ outro;
family[\hits] = { |bar| bars[bar] };
family
)
