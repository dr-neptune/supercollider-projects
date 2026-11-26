// Rearticulate the Bass Replies melody. Keep its pitches and entrances, and
// let the low anchors, muted pickups, and accented answers decay differently.
(
var notes = (thisProcess.nowExecutingPath.dirname +/+ "crossed-hooks-bass-replies.scd").load;
// Beats × 100. Four answers lean up into pitch, the others land straight.
var answers = Dictionary.newFrom([
    200, -64, 1000, -53, 1800, 0, 2250, 0, 2600, 0,
    3400, -78, 3850, 0, 4200, 0, 4590, -57
]);
// Gate and gain multipliers, attack and release in seconds, then pressure and color.
var accents = (
    anchor: [0.85, 0.98, 0.014, 0.088, [[0, 0.78, 0.31], [0.25, 0.64, 0.19], [0.79, 0.55, 0.13]]],
    mute: [0.66, 0.85, 0.009, 0.039, [[0, 0.71, 0.31], [0.48, 0.48, 0.18]]],
    reply: [0.79, 0.98, 0.011, 0.056, [[0, 0.82, 0.34], [0.27, 0.66, 0.24], [0.73, 0.54, 0.19]]],
    answer: [0.92, 1.05, 0.012, 0.077, [[0, 0.86, 0.38], [0.25, 0.70, 0.26], [0.76, 0.59, 0.20]]],
    cadence: [0.94, 0.98, 0.017, 0.144, [[0, 0.76, 0.28], [0.29, 0.62, 0.17], [0.79, 0.51, 0.11]]]
);

notes.collect { |note, index|
    var onset = note[0], scoop = answers[(onset * 100).round.asInteger];
    var role = case
        { index == (notes.size - 1) } { \cadence }
        { (onset % 4) == 0 } { \anchor }
        { scoop.notNil } { \answer }
        { note[1] <= 0.22 } { \mute }
        { true } { \reply };
    var accent = accents[role];
    var gate = note[1] * accent[0];
    var points = accent[4].collect { |point, step|
        var offset = if(step == 0) { scoop ? 0 } { 0 };
        [point[0] * gate, offset, point[1], point[2], 0.08]
    };
    [onset, gate, note[2], note[3], note[4], note[5] * accent[1], accent[2], points, accent[3], 0.011]
}
)
