// Solresol: eight words, one word per bar, 116 BPM.
// Evaluate this saved file to listen; C-c C-s / CmdPeriod stops playback.
// Offline export: SOLRESOL_SCORE_OSC=/absolute/path/demo.osc ./bin/sclang -D <this file>
// Vocabulary follows Gajewski's Grammar (Stephen L. Rice's English translation).
(
var file = thisProcess.nowExecutingPath ?? {
    \Document.asClass.tryPerform(\current).tryPerform(\path)
};
var directory, project, voice, score;
var oscPath = "SOLRESOL_SCORE_OSC".getenv;
var beat = 60 / 116, leadIn = 0.35, tail = 0.8;
var pitches = (do: 60, re: 62, mi: 64, fa: 65, sol: 67, la: 69, si: 71);
var words = [
    (word: "simi", syllables: [\si, \mi], meaning: "good morning / afternoon"),
    (word: "misi", syllables: [\mi, \si], meaning: "good evening / night"),
    (word: "misol", syllables: [\mi, \sol], meaning: "well / good"),
    (word: "solmi", syllables: [\sol, \mi], meaning: "wrong / ill"),
    (word: "solla", syllables: [\sol, \la], meaning: "always"),
    (word: "lasol", syllables: [\la, \sol], meaning: "never"),
    (word: "doremi", syllables: [\do, \re, \mi], meaning: "day"),
    (word: "solresol", syllables: [\sol, \re, \sol], meaning: "language")
];

if(file.isNil) { Error("Save the Solresol score before evaluating it.").throw };
directory = file.absolutePath.dirname;
project = directory.dirname.dirname;
(project +/+ "instruments/electronic-voice.scd").load;
voice = SynthDescLib.global.at(\swhElectronicNote).def;

// C4..B4 is a listening choice, rather than a prescribed Solresol register.
// The existing voice's attack and 0.72-second release are kept intact.
// No harmony or echo: only the ordered note syllables carry the words.
~solresolWords = words;
~solresolDuration = leadIn + (words.size * 4 * beat) + tail;
~solresolPhrase = {
    Pseq([
        (type: \rest, dur: leadIn),
        Pseq(words.collect { |entry|
            Pseq([
                Pbind(\instrument, \swhElectronicNote,
                    \midinote, Pseq(entry[\syllables].collect { |syllable| pitches[syllable] }),
                    \dur, beat, \hold, 0.16, \velocity, 0.65, \color, 0.9),
                (type: \rest, dur: (4 - entry[\syllables].size) * beat)
            ])
        }),
        (type: \rest, dur: tail)
    ])
};

words.do { |entry, index|
    "% s: % = % (%)".format(
        (leadIn + (index * 4 * beat)).round(0.001), entry[\word],
        entry[\meaning], entry[\syllables].collect { |syllable| pitches[syllable] }
    ).postln;
};

if(oscPath.notNil) {
    score = ~solresolPhrase.().asScore(~solresolDuration);
    score.add([0, [\d_recv, voice.asBytes]]);
    score.sort;
    score.write(oscPath);
    "Solresol score exported: % seconds".format(~solresolDuration).postln;
    0.exit;
} {
    ~solresolLoading.stop;
    ~solresolDemo.stop;
    ~solresolLoading = Routine({
        s.bootSync;
        voice.add;
        s.sync;
        ~solresolDemo = ~solresolPhrase.().play(SystemClock);
    }).play(AppClock);
};
)
