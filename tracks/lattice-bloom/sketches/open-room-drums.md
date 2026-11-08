# Open distorted room drums — KOL-37

Listening question: does a sparse, physical drum groove make the accepted
96 BPM chord version feel more coherent?

The user likes the KOL-34 chords but finds the rhythmic/timbral combination
off, possibly because of the drums. They requested a substantial rework:
wide open, reverberant and distorted, referencing Autechre's
[Tankakern](https://autechre.warp.net/release/507622-autechre-quaristice).
This is an original drum composition using those requested qualities,
not a transcription or a reconstruction of the artist's production method.

## Listening

- `../renders/lattice-bloom-open-room-drums-96bpm-bars09-16.wav`: full mix.
- `../renders/lattice-bloom-open-room-drums-96bpm-drums-only.wav`: same drum
  balance isolated, including the room return.

Both are 29.345 seconds, stereo, 48 kHz float WAV: 100 ms lead-in, eight
bars, one return downbeat and 8.62 seconds of release. First main snare at
1.35 seconds; return chord at 20.1 seconds. Active eight-bar RMS matches
the KOL-34 mix; the drum isolation uses the same gain, without separate
normalization. Peaks are -9.16 dBFS for the mix and -10.56 dBFS for drums.

## The experiment

Chord and bass MIDI events, velocities, gates, presets, filters and host
gains are unchanged. Flawed Science Poly remains the four-note chord voice,
Dark Bass retains the D/Bb/G/A root-pedal pattern. Exact control events
were checked against the previous preview metadata.

The assistant's drum proposal replaces 123 sample triggers with 62:
20 centered kicks, eight low snare/clap pairs, 16 hats, six toms, three rims
and one additional snare splinter. Main snare lands on beat three of each
bar. A two-bar kick anchor repeats with displaced answers, selected
fractional-sixteenth pickups and a sparser third cell. Timekeeping hats
leave space for the room instead of filling the grid.

The existing pinned Tanzbar library supplies all sounds, including the
previously unused clap and tom. Individual hits blend their filtered
attack with driven body, and longer gates expose their decay. The room
uses separate sends, 21/37 ms predelays, asymmetric early reflections and
JPverb (2.8-second T60, size 2.6). Saturation before and after reverb adds
decay texture. The return is filtered above 210 Hz, widened by 1.4 in
mid/side terms, and ducked briefly by the incoming hits. Kick low end stays
centered. Exact parameters and event positions are in
`open-room-drum-plan.scd` and `../docs/open-room-drums.json`.

Existing sample credits/license and Nix sound preparation are unchanged.
Raw Tanzbar samples remain excluded from Git.

## Reproduction and checks

From the repository root, use a fresh, distinct evidence directory:

```bash
python3 tracks/lattice-bloom/sketches/open-room-capture.py \
  tracks/lattice-bloom/renders/room-check-new mix
```

The helper invokes this checkout's `bin/sclang`, uses the pinned sound
package at `result-lb-surge-chord-sounds`, and captures the actual Surge
performance after both presets initialize. The native Orca trace is the
same saved KOL-34 trace. Use `loading`, `emergency` or `reload` in place of
`mix` for the bounded lifecycle checks. Each run owns its server ports,
private audio runtime, VST temporary directory and XDG state.

The nine-channel raw file contains mix L/R, chords L/R, bass L/R, timing
markers and drums L/R. The delivered mix was trimmed from the actual start
marker; drum isolation compensates for the master's 20 ms limiter delay.
Eight audio bar markers remain within one 1024-frame audio driver period
of the 96 BPM plan (maximum offset 16 ms). Both exports have finite,
non-silent samples, headroom and a clean release below 0.000003 peak in
the final half-second. No direct listening-quality claim follows from
these measurements; musical fit awaits the user's response.

Natural completion, interruption during loading before preset readiness,
emergency stop during actual playback and same-process re-evaluation all
passed on the recorded source. Desktop Emacs also launched the updated
project interpreter, loaded both presets, recorded non-silent playback
and stopped cleanly on a dedicated server. Existing editor buffers and
interpreter were preserved; the interactive `C-c r` keybinding was not
exercised.

Final source snapshots, commands, raw recordings and verification scripts
are in `../renders/.kol37-room-drums/`. Hashes and measured results are in
`../docs/open-room-drums.json`. This is an uncommitted listening sketch;
the main song and live Orca receiver have not been integrated with it.

## Runtime correction and temporary evidence

The first take completed, but disk exhaustion invalidated follow-up checks.
`bin/sclang` previously imported the entire 3.8 GB checkout into Nix on
each launch, including ignored recordings. Its input now contains only
the flake and runtime recipes (about 120 KB), retaining the same pinned
interpreter/plugins. Unused store snapshots were garbage-collected, and
the final preview and all reported checks were rerun.

One older temporary comparison raw was lost during an unsuccessful
compression attempt under disk pressure. The shared `/tmp/lattice-bloom*`
evidence folders were subsequently observed cleared externally. Previous
delivered listening previews and project sources remain intact. Details
are recorded in the new experiment metadata; historical `/tmp` paths
should no longer be treated as retained evidence. Current evidence lives
in the project's ignored render folder.
