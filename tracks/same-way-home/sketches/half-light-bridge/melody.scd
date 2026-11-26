// A half-time answer to the lamp call. Offsets are beats; decay is in seconds.
(
{ |notes|
    var start = 448, end = 480;
    var arranged = notes.reject { |note| note[\beat] >= start and: { note[\beat] < end } }.as(List);
    var play = { |phrase, pan, color, send|
        phrase.do { |row|
            arranged.add((beat: start + row[0], pitch: row[1], strength: row[2],
                decay: row[3], pan: pan, color: color, send: send))
        }
    };

    // F–C–B-flat enters an eighth late. E-flat above the last note colours D-flat.
    // The same spacing returns lower over A-flat/C, and opens upward over B-flat.
    play.([
        [0.5,53,0.95,0.86], [2,60,0.86,1.02], [4,58,0.82,1.25],
        [8.5,51,0.82,0.89], [10,58,0.72,0.96], [12,56,0.79,1.30],
        [16.5,53,0.92,0.87], [18,60,0.81,0.93], [20,62,0.93,1.23],
        [22.5,60,0.66,0.61],
        [24.5,55,0.81,1.02], [26,65,0.89,1.04], [28,64,0.77,0.63]
    ], -0.07, 0.41, 0.07);

    // A quieter second hand briefly sketches chords between the lead's breaths.
    // G under F then E makes the last suspension audible before the empty beat.
    play.([
        [6,63,0.50,0.64], [7,61,0.42,0.48],
        [12,63,0.48,0.98], [14.5,60,0.48,0.62],
        [20,58,0.51,0.94],
        [26,55,0.45,1.03], [28,55,0.39,0.57]
    ], 0.12, 0.29, 0.11);

    arranged.asArray.sort { |a,b| a[\beat] < b[\beat] }
}
)
