// Solresol sentence: Dore milasi domi. / I love you.
// Syllables: do-re | mi-la-si | do-mi. Heard twice, with short word pauses.
// Evaluate the saved file, or export with SOLRESOL_SENTENCE_SCORE_OSC.
(
var file = thisProcess.nowExecutingPath ?? {
    \Document.asClass.tryPerform(\current).tryPerform(\path)
};
var directory, project, voice, score, sentence, phraseBeats, elapsed;
var oscPath = "SOLRESOL_SENTENCE_SCORE_OSC".getenv;
var beat = 60 / 116, leadIn = 0.35, tail = 1.0, gapBeats = 0.5;
var pitches = (do: 60, re: 62, mi: 64, fa: 65, sol: 67, la: 69, si: 71);
var words = [
    (word: "dore", syllables: [\do, \re], meaning: "I"),
    (word: "milasi", syllables: [\mi, \la, \si], meaning: "love"),
    (word: "domi", syllables: [\do, \mi], meaning: "you (singular)")
];

if(file.isNil) { Error("Save the Solresol sentence before evaluating it.").throw };
directory = file.absolutePath.dirname.dirname;
project = directory.dirname.dirname;
(project +/+ "instruments/electronic-voice.scd").load;
voice = SynthDescLib.global.at(\swhElectronicNote).def;

// Gajewski/Rice: dr = I; dm = you; mls = love (unaccented verb).
// An affirmative clause puts the subject before the verb and complement after.
// This is a sentence assembled from those rules, not a quotation from the book.
// Musical choices: retain C4-B4, quarter-note syllables, and the original voice.
phraseBeats = words.sum { |entry| entry[\syllables].size }
    + ((words.size - 1) * gapBeats);
sentence = {
    Pseq(words.collect { |entry, index|
        Pseq([
            Pbind(\instrument, \swhElectronicNote,
                \midinote, Pseq(entry[\syllables].collect { |syllable| pitches[syllable] }),
                \dur, beat, \hold, 0.16, \velocity, 0.65, \color, 0.9),
            (type: \rest, dur: if(index < (words.size - 1)) { gapBeats * beat } { 0 })
        ])
    })
};
~solresolSentenceDuration = leadIn + (((phraseBeats * 2) + 2) * beat) + tail;
~solresolSentencePhrase = {
    Pseq([
        (type: \rest, dur: leadIn),
        sentence.(),
        (type: \rest, dur: 2 * beat),
        sentence.(),
        (type: \rest, dur: tail)
    ])
};

2.do { |repetition|
    elapsed = leadIn + (repetition * (phraseBeats + 2) * beat);
    words.do { |entry, index|
        "% s: take %, % = %".format(
            elapsed.round(0.001), repetition + 1, entry[\word], entry[\meaning]
        ).postln;
        elapsed = elapsed + (entry[\syllables].size * beat);
        if(index < (words.size - 1)) { elapsed = elapsed + (gapBeats * beat) };
    };
};

if(oscPath.notNil) {
    score = ~solresolSentencePhrase.().asScore(~solresolSentenceDuration);
    score.add([0, [\d_recv, voice.asBytes]]);
    score.sort;
    score.write(oscPath);
    "Solresol sentence exported: % seconds".format(~solresolSentenceDuration).postln;
    0.exit;
} {
    // Share the vocabulary demo's player so either file replaces the prior audition.
    ~solresolLoading.stop;
    ~solresolDemo.stop;
    ~solresolLoading = Routine({
        s.bootSync;
        voice.add;
        s.sync;
        ~solresolDemo = ~solresolSentencePhrase.().play(SystemClock);
    }).play(AppClock);
};
)
