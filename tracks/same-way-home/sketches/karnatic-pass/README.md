# Carnatic-inspired drum audition

The user requested a small snippet with more intensive, busy drums using Karnatic rhythms. This audition uses bars 81–90 of The Lamp Reply at 156 BPM. The first eight bars change the drums; the following two bars give the cadence a landing in the existing arrangement.

The percussion moves through tisra, khanda and misra subdivisions, using three, five and seven slots per quarter-note pulse. Accents group the five slots as 3+2 and seven as 3+2+2. The final bar has a mora-inspired threefold cadence. Six strokes, one rest, six strokes, one rest and six strokes fill twenty fifth-of-a-beat slots and land on the next downbeat. These are original electronic-kit phrases adapting rhythmic ideas. The subdivision framework is described in the [IndianRaga percussion syllabus](https://indianraga.com/wp-content/uploads/2015/11/Carnatic-Percussion-Certification-Syllabus.pdf).

The original kick and principal backbeat anchor the new subdivisions. The existing synthesis, harmony, connected bass, melody, samples and effects form the context. No new library or instrument was installed. The full-song entry remains the previously delivered Lamp Reply version.

## Listen

The take is `tracks/same-way-home/renders/karnatic-drums-v1/`.

- `control.wav` contains the original passage.
- `candidate.wav` contains the busier drum arrangement.
- `current-then-karnatic.wav` plays both, with the new drums beginning at 28.305 seconds.

Each clip lasts 27.505 seconds, comprising 15.385 seconds of music plus the existing release. The subdivision changes occur around 3.20 and 6.27 seconds. The threefold ending starts at 10.89 seconds and lands at 12.43 seconds.

Control and candidate contain 60 and 178 drum onsets respectively in the changed eight bars. They use equal active-passage RMS, with a −0.003702 dB trim on the candidate. RMS matching is a comparison aid; the user's listening response determines the musical result.

## Reproduce

Run `render.py --project <main-checkout> --work <new-take-directory>` with the project Python environment. It freezes score, sample and runtime inputs, uses the checkout's `bin/sclang` and pinned server, and preserves compiler/server logs and verification. `SWK_MODE` and `SWK_SCORE_OSC` select the short score export directly.

The actual checks cover unchanged non-drum event data, cadence arithmetic, event bounds, finite stereo 48 kHz audio, expected duration, headroom and silent endings. This is an offline audition. Musical acceptance and full-song integration await listening feedback.
