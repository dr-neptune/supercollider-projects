# Solresol word and sentence demonstrations

Solresol is François Sudre's nineteenth-century constructed language, built from
the seven syllables **do re mi fa sol la si**. It can be spoken as syllables,
played as musical notes, or represented using other signs. Some words reverse
into opposite meanings. Word boundaries matter: Gajewski explicitly recommends
pausing between words.

The initial vocabulary study asks whether the small melodies, particularly the
reversed pairs, remain easy to distinguish. A sentence study now explores how
those word-sized melodies join into a complete phrase. Neither study assigns an
album track.

The user responded positively to the sentence demo and requested a track using
Solresol phrasing and musique concrète, choosing household objects and street
sounds. The proposed track is **Things That Answer**: see the
[composition plan](docs/composition-plan.md) and
[KOL-36](https://linear.app/kolmogorov/issue/KOL-36/track-proposal-things-that-answer-solresol-and-musique-concrete).
Its first planned experiment transfers the existing sentence into a tuned
recorded object. That sample-based experiment has not been rendered yet.

## Sentence study: I love you

`sketches/sentence-i-love-you.scd` plays **Dore milasi domi** — **I love you**:
**do–re | mi–la–si | do–mi**, or **C4 D4 | E4 A4 B4 | C4 E4**.

This sentence is assembled from Gajewski's grammar, rather than quoted from it:
the two-syllable table gives `dr` (I) and `dm` (you, singular); the sections on
passives, questions and negation establish `mls` as the verb love; the affirmative
clause uses subject–verb–complement order. `milasi` remains an unaccented verb.

The same voice, register, velocity, note hold and 116 BPM are retained. Word
boundaries have half a beat of extra space (about 0.259 seconds). The sentence
is two bars long and repeats after a two-beat pause. First entry: 0.35 seconds;
repeat: 5.522 seconds. These timing choices are the assistant's interpretation,
not prescribed Solresol prosody. Listen for three words forming one phrase.

Preview: `renders/solresol-sentence-i-love-you-twice-v1.wav` (about 10.66 seconds).
Evaluate the saved sketch in Emacs with `C-c r`; `C-c C-s` stops it. Offline export
uses `SOLRESOL_SENTENCE_SCORE_OSC`, separate from the vocabulary score's variable.
The first vocabulary preview and its original source remain intact.

Sentence render checks: pinned SuperCollider compilation and offline rendering
passed; 48 kHz stereo float, 10.6613 seconds, peak -16.59 dBFS, all samples finite
and non-silent, final half-second silent. All 14 rendered syllables matched their
expected pitches, and rendered event times matched the score's note placements.
Source/audio hashes and measurements are in `docs/sentence-i-love-you-v1.json`.
The user's positive listening response led to the composition plan above.
Live Emacs playback was not tested.

## Listening guide

The score plays eight bars at 116 BPM, one word per bar, with a 0.35-second lead-in
and a full release. The stereo preview lasts about 17.7 seconds.

| Entry (seconds) | Word | Meaning | Notes |
| --- | --- | --- | --- |
| 0.35 | si–mi | Good morning / afternoon | B4 E4 |
| 2.42 | mi–si | Good evening / night | E4 B4 |
| 4.49 | mi–sol | Well / good | E4 G4 |
| 6.56 | sol–mi | Wrong / ill | G4 E4 |
| 8.63 | sol–la | Always | G4 A4 |
| 10.69 | la–sol | Never | A4 G4 |
| 12.76 | do–re–mi | Day | C4 D4 E4 |
| 14.83 | sol–re–sol | Language | G4 D4 G4 |

The unaccented dictionary form is used throughout. This demonstration does not
attempt grammatical stress, tense, plural marking, or sentence construction.

## Sound and playback

The score reuses `instruments/electronic-voice.scd`'s `swhElectronicNote` voice.
Its quick attack and 0.72-second release are preserved. Each syllable has a
0.16-second hold, velocity 0.65, and color 0.9. There is no added accompaniment,
delay, or reverb. C major in the C4–B4 register and 116 BPM are choices made for
this demonstration, not linguistic requirements.

Open the saved `score.scd` in Emacs and use the project helper's `C-c r` to
restart and play. `C-c C-s` stops playback. The score also supports offline
export via `SOLRESOL_SCORE_OSC`; use the checkout's `bin/sclang` and pinned
`scsynth -N` at 48 kHz, WAV float, stereo. Rendered audio belongs in `renders/`.

## Sources

- [Boleslas Gajewski, Grammar of Solresol, translated by Stephen L. Rice](https://www.ifost.org.au/~gregb/solresol/sorsoeng.htm): seven syllables; two-syllable vocabulary; reversed meanings; day; musical communication and word separation.
- [Omniglot: Solresol](https://omniglot.com/writing/solresol.htm): historical overview and the meaning of the name *Solresol*.

The primary grammar is followed where modern summaries disagree about vocabulary.
No external samples, generated speech, or new dependencies are used.

## First render evidence

`renders/solresol-eight-words-c-major-v1.wav` was compiled with this checkout's
launcher and rendered with pinned SuperCollider 3.14.1: 48 kHz, stereo, 32-bit
float, 17.7027 seconds. Samples are finite and non-silent; peak is -16.49 dBFS;
the final half-second is silent. Windowed frequency analysis matched all 18
syllables to their expected notes. These are technical checks, with musical
judgment awaiting the user's listening response. Live Emacs playback was not
tested in this pass.

`docs/eight-words-c-major-v1.json` records the source and audio SHA-256 hashes,
analysis results, base commit, and temporary render-log locations. The files are
uncommitted. Experiment history: [KOL-33](https://linear.app/kolmogorov/issue/KOL-33/solresol-eight-word-musical-language-demo).
