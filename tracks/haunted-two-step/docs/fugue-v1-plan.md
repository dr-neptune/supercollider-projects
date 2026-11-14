# Three-voice fugue — composition before EBow sound

User selected EBow-style guitar but explicitly asked to compose a very interesting fugue fitting the haunted two-step first. Source: `chat:2026-11-08-ebow-direction-compose-fugue-first`. Preserve improved cohesion, sparse loose drums and dirty palette. Less staccato, more melodic/harmonic presence are the latest listening constraints.

The next audible question is whether the sustained subject, answers and development can carry the song without a vocal. This is a32-bar/132BPM miniature, long enough to hear a complete fugal argument. Exact subject, three-voice choice, harmonic route and form are assistant composition choices. It is a separate score, not a replacement for the four-minute song.

The four-bar subject is F#4 (3beats), C#5 (1), B4 (2), A4 (4), C#5 (1), E4 (1), F#4 (4). A long falling line and a folded-down E→F# ending give the recurring identity. Existing F# minor/D/A/E destinations inform the harmony; contrapuntal entries determine actual chords rather than the fixed earlier loop.

| Bars | Writing |
| --- | --- |
| 1–4 | Middle voice states the subject alone. |
| 5–8 | Upper voice gives an exact fifth-up answer; middle voice introduces a recurring countersubject. |
| 9–12 | Lower tonic subject, upper countersubject in inverted position and middle free line. |
| 13–16 | Two descending motivic sequences; E# points into C# major at the end. |
| 17–20 | Scale-wise inversion: the subject's contour reverses over changing lower parts. |
| 21–28 | Two exact subject entries overlap two bars apart while the bass plays the subject at half speed; the later upper lines release the density. |
| 29–32 | Dmaj7 colour, a C#7 suspension resolving F#→E#, then a quiet F# minor ending. |

Modern extended harmony is intentional: ninth/seventh pedal colours, moving upper tones, a B→A9–8 resolution above the A bass in bar24 and a brief E(add9) second in bar26. This is a contemporary tonal fugue, not a claim of strict-species counterpoint.

Composition sources: `sketches/compose-fugue-v1.py` writes `parts/fugue-v1.json`, generated SC note data, three-part MusicXML and MIDI. Each line is monophonic and independently editable. The plain sustained guide reuses the native round voice's sine/second-harmonic core. No EBow sample/engine/guitar simulation, source acquisition or final sound-design choice in this pass.

Render: freeze composition, score, existing sparse drum derivative and runtime inputs in a distinct run; compile with pinned `bin/sclang`; native offline12-channel render; package sustained guide alone, guide over quieter unchanged sparse drums, individual dry lines and an actual-render eight-bar exposition excerpt. The music supplies the harmony; no extra pad or separate bass pattern. Direct guide is the clearest composition check. In-context music retains existing worn processing.

Verification: exact subject/real-answer/augmentation, scale inversion, repeated countersubject, monophonic voices, correct lengths, no crossed voices or parallel perfect fifths/octaves at sounding-note changes; explicitly list extended intervals rather than treating them as mistakes or silently claiming a strict counterpoint certificate. The final F# is prepared over D, held across the C# bass and resolves to E# one beat later, making a written4–3 suspension. Parse actual OSC to verify all158 voice notes/pitches/durations/routing and buffer lifecycle. Validate MIDI/XML against the same notes. Check48kHz/stereo, durations, finite/non-silent audio, headroom, clean ending, stem consistency, note onsets and preserved drum source. Technical checks do not establish musical fit. No full-song/live-runtime result claimed.

Theory references consulted for vocabulary/form: [University of Puget Sound, Fugue Analysis](https://musictheory.pugetsound.edu/mt21c/FugueAnalysis.html), [Open Music Theory, High Baroque Fugal Exposition](https://viva.pressbooks.pub/openmusictheorycopy/chapter/high-baroque-fugal-exposition/). All musical notes in this fugue are newly composed; no referenced composition sampled or transcribed.

## Completed listening pass

Final run `renders/fugue-v1-gglwnia3/`:158 notes (59upper/66middle/33lower),32bars/65.732s with release. Pinned SC3.14.1 export and12-channel native offline render completed; actualOSC notes/pitches/durations/routes match source. MIDI and MusicXML decode back to identical written notes, with32 complete measures per part and ties preserved. Rendered note interiors are non-silent, each voice starts at the expected time and parts remain monophonic in source. Seven delivered stereo48kfloat files have expected lengths, finite samples, headroom and quiet endings; drum/music stems sum to context. Source/runtime/sample snapshots unchanged at verification. One−4.301dB gain on all files, context peak−7.75dBFS; drum score level.52 vs previous.94 (−5.143dB). The dry guide remains at mix gain, without wear boost. Actual-context eight-bar excerpt has a documented edited exit; lower entry at7.273s.

Composition review removed three parallel perfect intervals from initial free writing by adjusting the free middle line and inversion bass; subject/countersubject identity preserved. Exact real answer, tonic returns, tonal inversion, octave-position counterline and half-speed/stretto subjects verified. The final held F# crosses D→C# bass and resolves to E# before the tonic. Intentional extended intervals are listed in the JSON audit; no musical-fit or strict-species guarantee.

Retained diagnostics: initial run `fugue-v1-qmozumvw/` compiled/rendered but failed stem-sum checking because only the mixed output had LeakDC. Applying its model to the old unfiltered stem sum reproduced the mix within1.78e−7 before the exit fade, confirming the cause. Printer corrected to apply LeakDC to each stem before summing; following runs verify the sum. `fugue-v1-8w4lekmk/` successfully checked the earlier160-note cadence, then was superseded by the more sustained158-note prepared ending; it is not the source of the delivered files. Frozen revisions, raw scores/audio and logs remain in each run. No live routing/player or guitar engine was modified or tested.
