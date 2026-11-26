// The sheet lands on C6 at beat 520. Keep B-flat beneath it until beat four.
(
{ |events|
    var moved = List.new, bbStart = 504, cArrival = 520, waitBeats = 3;
    var followingSpan = 24;  // F continues from source bar 130 to 136
    events.do { |event|
        var beat = event[\beat], kind = event[\kind], pitch = event[\pitch], note;
        case
        { (beat == bbStart) and: { kind == \pad } } {
            note = event.copy;
            // The A4 and C5 in B-flat major ninth ring through the following F(add9).
            if([69, 76].includes(pitch)) {
                if(pitch == 76) { note[\pitch] = 72 };
                note[\duration] = event[\duration] + followingSpan
            } { note[\duration] = event[\duration] + waitBeats };
            moved.add(note)
        }
        { (beat == cArrival) and: { kind == \pad } } {
            var voices = [53, 60, 67], index = voices.indexOf(pitch);
            if(index.notNil) {
                note = event.copy;
                note[\beat] = beat + waitBeats;
                note[\duration] = event[\duration] - waitBeats;
                note[\pan] = [-0.45, -0.225, 0][index];
                moved.add(note)
            }
        }
        { (kind == \bass) and: { [bbStart, cArrival].includes(beat) } } {
            note = event.copy;
            if(beat == bbStart) {
                note[\duration] = event[\duration] + waitBeats
            } {
                note[\beat] = beat + waitBeats;
                note[\duration] = event[\duration] - waitBeats
            };
            moved.add(note)
        }
        { moved.add(event) }
    };
    moved.asArray
}
)
