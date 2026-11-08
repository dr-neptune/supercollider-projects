# Slower chord reharmonization — KOL-34

The user found Flawed Science closer but still iffy, and asked to slow down
and turn every hook note into a chord using advanced harmonic theory.

This audition moves from **116 to 96 BPM**, with four upper notes on each of
the 32 original hook attacks. The original tune stays as the highest voice.
Eight bars are followed by one return downbeat, so the final dominant's
resolution can be heard. All choices below are an assistant proposal pending
the user's listening response.

## Listening

- Mix: `../renders/lattice-bloom-slow-chords-96bpm-bars09-16.wav`
- Chord voice alone: `../renders/lattice-bloom-slow-chords-96bpm-chords-only.wav`

Both are **26.845s**, stereo **48kHz float WAV**, with a 100ms lead-in. The
return chord enters around **20.1s**. Mix peak is **-7.76dBFS**, and the final
half-second peak is below 2e-7. The mix matches the earlier Flawed Science
preview's active eight-bar RMS; the isolated chord stem retains that mix gain.
Its 20ms alignment adjustment accounts for the output limiter's delay.

## What the harmony does

The two-bar soprano is unchanged: **D5–A4–C5–F5–E5–D5–A4–C5**.
Under it, D2–Bb1–G1–A1 root pedals create four harmonic regions. The bass keeps
the shared kick/bass attack pattern but repeats each region's root, giving
the upper voices room and keeping slash-chord identities clear.

- The opening **minor line cliche** moves an inner voice **D4–C#4–C4–B3**
  beneath the same D pedal: Dm(add9), Dm(maj9), Dm9 and Dm6/9. The movement is
  four actual semitone-connected notes, not just changing chord labels.
- The Bb region uses **Lydian #11 colour** and rootless upper structures.
  F is omitted when the high E extension needs space; thirds, sevenths and
  colour tones carry the harmony while the bass supplies the root.
- **Ebmaj9/G** introduces modal mixture in the G-minor region. **Em7b5/G**
  then acts as the minor predominant, moving through suspended and altered
  A-dominant colours before returning to D minor.
- The last A7(#9,b13) upper voicing is **G3–C#4–F4–C5**. The return chord
  is **F3–D4–E4–D5** over D2: the dominant seventh falls G→F, its third rises
  C#→D, and b13 falls F→E. The two semitone motions give the cadence its pull.
  A brief earlier D7(b9) also leads into G minor over the D pedal.

### Chord chart

Each row contains one two-bar hook statement, in attack order. Symbols include
the bass pedal; roots/fifths can be omitted from the upper voicing.

| Local bars | Bass | Chords on the eight hook attacks |
|---|---|---|
| 1–2 | D2 | Dm(add9), Dm(maj9), Dm9, Dm6/9, Em7b5/D, Dm9, D7(b9), Gm11/D |
| 3–4 | Bb1 | Bbmaj9, Bbmaj7(#11), C13/Bb, Bbmaj9, Bbmaj9(#11), Gm9/Bb, C13/Bb, Bbmaj13 |
| 5–6 | G1 | Gm9, Gm9, Gm11, Ebmaj9/G, Em7b5/G, Em7b5/G, A7sus4/G, A7(#9,b13)/G |
| 7–8 | A1 | A7sus4(b9), A7(b13), A7(#9,b13), A7(b13), A7(b9), A7sus4(b9), Bbmaj7/A, A7(#9,b13) |
| Return | D2 | Dm(add9) |

Exact MIDI voicings are in `slow-chord-harmony.scd`; the metadata records the
actual scheduled pitches and velocities for all 33 chord attacks.

## Instrument and articulation

The original Flawed Science scene A is **mono single-trigger/fingered
portamento**. A new Nix-prepared **flawed-science-poly** variant sets both
scenes to Poly (mode 0), retaining the authored oscillators, filters,
modulation and 3.906ms amplitude attack. Release is 160ms. Existing mono
presets and sample entries remain byte-identical in the new sound package.

Upper voices share the selected source, with the inner three at 72% of the
soprano's MIDI velocity. Host gain is 0.18. Gates follow the slowed hook,
capped at 90% of the next-attack gap to prevent same-pitch note-off collisions.
The existing Dark Bass and Tanzbar sources are reused. Drum rhythm positions,
sample gains, rates and gates are unchanged; the frame grid plays at 96 BPM.

## Reproduce and checks

Build `path:.#lattice-bloom-sounds` using the recipe beside the earlier Surge
sketch, with a distinct output link such as `result-lb-surge-chord-sounds`.
Use the same private-server capture procedure, pointing `LB_SOUNDS` at that
output and the launcher at `slow-chord-flawed-science.scd`. The wrapper sets
96 BPM, the polyphonic program, gain and `LB_SURGE_HARMONY` plan. Earlier
defaults remain available without those overrides in a fresh process.

The actual VST performance was recorded through pinned `bin/sclang`, after
both programs were ready. Four simultaneous chord notes were checked in the
event audit; the first chord's recorded spectrum contains the intended F3,
D4, E4 and D5 tone bands, including independent notes below the soprano.
There are **132 lead note-ons**, **25 bass attacks** and **123 drum hits**,
including the extra return chord/bass/kick. No held same-pitch gate collisions
occur. The eight recorded bar markers are within **16ms** of the 96 BPM
reference, below one 1024-frame private JACK period; no sample-perfect
wall-clock timing claim is made.

The Nix sound package build and x86_64-linux `flake check --no-build` passed.
Final natural completion, interruption during plugin loading, polyphonic
emergency stop and same-process reload passed. Owned server ports were
rebound and private runtimes removed. Logs
were inspected for synthesis errors, late packets and xruns. Delivered files
were checked for duration, channels, finite/non-silent samples, headroom and
clean release. Listening feedback establishes musical fit.

Internal trials are preserved separately. A root/fifth bass trial led to the
clearer root pedals. A cold first message exceeded the old startup margin;
message preparation now precedes choosing playback time. A subsequent marker
check exposed a logical/physical clock offset mismatch; bundles and the final
wait now use one logical-time anchor. The delivered take and lifecycle checks
were rerun after these corrections.

Source/audio/preset hashes, exact events, gain, trim offsets and evidence
paths are in `../docs/slow-chord-flawed-science.json`, with the native Orca
trace beside it. Work is uncommitted; main song, live receiver and Emacs
launcher are unchanged. No full-song integration or new interactive Emacs
result is claimed.

Engine/timing references:
[Surge play modes](https://surge-synthesizer.github.io/manual-xt/#play-mode),
[SuperCollider scheduling and server timing](https://doc.sccode.org/Guides/ServerTiming.html).
