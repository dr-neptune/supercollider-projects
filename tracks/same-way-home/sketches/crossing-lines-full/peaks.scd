// The first sheet peaks over the central A. The last sheet fans into two registers
// over B-flat before both release into the pulse hand's C at beat 520.
(
var directory = thisProcess.nowExecutingPath.dirname;
var encounter = (directory.dirname +/+ "encounter-heat/line.scd").load;
{ |base|
    var notes = encounter.(base).as(List);
    var upward = [0, 5, 2], mirror = [0, -5, -2];
    var play = { |beat, pitch, weight, decay, pan, accent|
        notes.add((beat: beat, pitch: pitch, strength: weight, decay: decay,
            pan: pan, color: if(accent, 0.88, 0.72), send: if(accent, 0.40, 0.28)))
    };
    var line = { |start, spacing, roots, intervals, level, decay, side|
        roots.do { |root, cell|
            intervals.do { |interval, stroke|
                var at = start + (((cell * intervals.size) + stroke) * spacing);
                play.(at, root + interval, level * [1, 0.76, 0.90][stroke],
                    decay * [1.10, 0.94, 1][stroke], side + (stroke * 0.035), stroke == 0)
            }
        }
    };

    // Over F, each call leaves room for its mirror. As B-flat arrives the upper
    // line slides D–E-flat; the lower line remembers the pitches in reverse motion.
    line.(498.25, 0.5,   [65], upward, 0.68, 0.72, 0.21);
    line.(500.25, 0.5,   [72], mirror, 0.62, 0.69, -0.27);
    line.(501.75, 0.375, [67], upward, 0.73, 0.62, 0.23);
    line.(503.25, 1/3,   [74], mirror, 0.65, 0.56, -0.28);
    line.(504.125, 1/3,  [74,75], upward, 0.81, 0.58, 0.24);
    line.(506.375, 1/3,  [75,74], mirror, 0.68, 0.56, -0.26);
    line.(508.875, 0.25, [74,75,76], upward, 0.83, 0.53, 0.26);

    // For the first time the two answers overlap. Five lower attacks in two
    // beats move against the upper hand's sixteenths, then the hands draw apart.
    line.(510.65, 0.4,   [72,71], mirror, 0.68, 0.49, -0.32);
    line.(512.125, 0.25, [75,76,77], upward, 0.88, 0.52, 0.31);
    line.(513.45, 0.4,   [70,72,73], mirror, 0.70, 0.45, -0.31);
    line.(514.75, 0.25,  [76,77,78], upward, 0.90, 0.50, 0.29);
    line.(517.125, 1/6,  [78,77], upward, 0.95, 0.43, 0.25);

    // One last turn in seven. D-flat above and B below enclose the coming C6.
    // A short silence leaves its entrance free of new counterline attacks.
    [77,82,79,80,85,82,83].do { |pitch, i|
        play.(518.75 + (i / 7), pitch, [0.92,0.72,0.85,0.96,0.89,0.76,0.93][i],
            [0.39,0.35,0.34,0.41,0.39,0.34,0.44][i], 0.23 - (i * 0.035), [0,3,6].includes(i))
    };
    notes.asArray.sort { |a,b| a[\beat] < b[\beat] }
}
)
