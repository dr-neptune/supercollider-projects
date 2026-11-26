(
// Follow each pad voice separately so A4 can ring right through the middle turn.
var originalF = [57, 60, 64, 67], originalBb = [57, 62, 65, 69];
var chordF = [53, 60, 67, 69], chordG = [55, 62, 71, 69], chordBb = [58, 65, 72, 69];
{ |events|
    var arranged = List.new;
    events.do { |event|
        var beat = event[\beat], pitch = event[\pitch], voice, first, next;
        if(event[\kind] == \pad and: { [224, 240, 264].includes(beat) }) {
            voice = if(beat == 264, originalBb, originalF).indexOf(pitch);
            if(voice.isNil) { Error("Unrecognised encounter pad voice at beat " ++ beat).throw };
            first = event.copy;
            first[\pitch] = if(beat == 264, chordBb, chordF)[voice];
            arranged.add(first);
            // One beat after the high A, lift three pad voices under its sustain.
            if(beat == 240 and: { first[\pitch] != chordG[voice] }) {
                first[\duration] = 16.5;  // the original half-beat chord overlap
                next = event.copy;
                next[\beat] = 256;
                next[\pitch] = chordG[voice];
                next[\duration] = event[\duration] - 16;
                arranged.add(next)
            }
        } { arranged.add(event) }
    };
    arranged.asArray
}
)
