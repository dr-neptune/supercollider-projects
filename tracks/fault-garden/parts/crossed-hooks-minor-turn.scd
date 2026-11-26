// Lower the final A chord's inner C-sharp to C natural while A, E and B ring.
(
{ |voices|
    voices.collect { |note|
        if((note[0] == 44.39) and: { note[2] == 61 }) {
            var changed = note.copy;
            var turn = 46 - note[0];
            var later = note[7].select { |point| point[0] > turn }.collect { |point|
                var shifted = point.copy;
                shifted[1] = shifted[1] - 100;
                shifted
            };
            changed[7] = note[7].select { |point| point[0] < turn }
                ++ [[turn, -100, 0.68, 0.30, 0.13]] ++ later;
            changed
        } {
            note
        }
    }
}
)
